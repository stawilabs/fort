# Subsystem: policy engine

Policies are operator-declared rules of `condition tree → action[]`. The engine evaluates them against current signals (reputation, bounce/complaint rates, DMARC numbers) and executes actions when conditions match.

Code: `apps/control-plane/service/business/policy/`

```
policy/
├── manager.go            loading, ordering, top-level evaluation
├── evaluator.go          condition-tree truth evaluation
├── evaluator_test.go     truth-table coverage
├── actions.go            action executor (suppress, throttle, alert, …)
└── cycle_detector.go     guard against runaway feedback loops
```

## Policy shape (stored in DB)

A `Policy` row carries:

- `priority` (int) — lower runs first.
- `enabled` (bool).
- `conditions` (JSONB) — a tree.
- `actions` (JSONB) — list of executable actions.
- `cooldown_seconds` (int) — minimum interval between fires.

Conditions are an AND/OR tree of leaf comparisons:

```json
{
  "all": [
    { "metric": "bounce_rate", "op": "gt", "value": 0.05 },
    { "any": [
        { "metric": "complaint_rate", "op": "gt", "value": 0.001 },
        { "metric": "reputation_score", "op": "lt", "value": 50 }
    ]}
  ]
}
```

Operators supported by `evaluator.go`:

| Op | Meaning |
|---|---|
| `eq` / `neq` | equal / not equal |
| `gt` / `gte` / `lt` / `lte` | numeric comparison |
| `in` | membership in a list |
| `contains` | substring or array membership |

Actions (in `actions.go::Execute`):

| Action | Effect |
|---|---|
| `suppress_recipient` | Add to suppression list. |
| `pause_domain` / `resume_domain` | Flip `SendingDomain.state`. |
| `pause_pool` / `resume_pool` | Flip `IPPool.state`. |
| `throttle` | Reduce per-ISP rate cap for a window (Valkey). |
| `alert` | Emit `AlertFired` Frame event for downstream notification. |

## Evaluation flow

```
ReputationUpdated event   ──┐
DeliveryEvent batch       ──┤
ComplaintEvent batch      ──┤   (any of these triggers re-eval)
operator manual run       ──┘
                              │
                              ▼
        manager.EvaluateForDomain(ctx, domain_id)
                              │
        load all enabled policies, sort by priority
                              │
        for each policy:
          ├─ check Valkey: cooldown elapsed for (policy_id, domain_id)?
          ├─ check cycle detector: < 3 fires in last 5 min?
          ├─ compile conditions (cached in Valkey)
          ├─ load signals (delivery / complaint / reputation, last 24h)
          ├─ evaluator.Evaluate(tree, signals) → bool
          └─ if true:
                executor.Execute(actions)
                policy_decisions.Append(audit row)
                set cooldown key in Valkey
                cycle detector record fire
```

## Why cycle detection

Without a guard, a policy that throttles in response to a high deferral rate could itself increase deferrals (because throttling causes queue backup), which would re-fire the policy, which would throttle harder, and so on. `cycle_detector.go` halts a policy after `policyCycleMaxDepth` (default 3) fires within `policyCycleWindow` (default 5 minutes).

The audit (issue `D3`) noted that the detector is in-memory only — fine for a single replica, but not coordinated across multiple control-plane instances. That's deferred post-MVP.

## Why per-domain cooldowns

Audit fix `A2` replaced a global cooldown with per-`(policy_id, domain_id)` cooldown keys in Valkey. Otherwise a policy that fires on tenant A's domain would silence the same policy for tenant B for the cooldown window.

## Signal sources

The evaluator can ask for these metrics by name:

| Metric name | Source |
|---|---|
| `bounce_rate` | computed from `delivery_events` over `policySignalLookback` (24h) |
| `deferral_rate` | same |
| `complaint_rate` | `complaint_events` over the same window |
| `dkim_pass_rate` | `dmarc_records` |
| `spf_pass_rate` | `dmarc_records` |
| `reputation_score` | latest `reputation_snapshots` row |
| `reputation_band` | latest snapshot's band |

JSON validation at `CreatePolicy` time (audit fix `E2`) catches typos in metric names before they make it to evaluation.

## Audit trail

Every fire writes a `policy_decisions` row: `(policy_id, domain_id, fired_at, conditions_snapshot, actions_taken, context)`. Append-only, queryable for ops.

## Testing

`evaluator_test.go` covers:

- AND/OR tree truth tables.
- Each operator with edge cases (`eq` on floats with epsilon, `in` with empty list, `contains` on non-string fields).
- Malformed condition shapes (rejected at validation time).

## Cross-references

- Where reputation comes from: [reputation.md](reputation.md).
- How policies trigger throttling that warmup must respect: [warmup.md](warmup.md).
- Auth and tenant scoping in handlers: [components/control-plane.md](../components/control-plane.md).
