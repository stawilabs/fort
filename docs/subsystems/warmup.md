# Subsystem: warmup

A new sending IP has zero reputation history. ISPs are suspicious of sudden volume, so fort enforces a per-ISP daily quota that grows over a planned schedule. The warmup subsystem owns those quotas and the gate-checked advancement.

Code: `apps/control-plane/service/business/warmup/`

```
warmup/
├── manager.go    plan CRUD, day advancement, pause/resume
└── quota.go      per-ISP per-day quota lookup + atomic counter helpers
```

## Concepts

- A **WarmupPlan** is created per `(IP pool, sending domain)`. It declares per-ISP day curves: e.g. for Gmail — day 1: 50, day 2: 100, day 3: 500, …
- A **warmup day** is the current step in the plan. Advancement is gated by health metrics from the previous day.
- A **quota** is the daily send cap to a given ISP from a given pool. Enforced via Valkey atomic counters.

## Plan creation

```
CreateWarmupPlan RPC
  │
  ▼
warmup.Manager.CreatePlan(ctx, pool_id, domain_id, schedule)
  │
  ├─ persist WarmupPlan (state=NEW)
  └─ emit WarmupPlanCreated (informational)
```

`StartWarmup` (when the operator decides to begin) flips state to `WARMING`, sets `current_day=1`.

## Quota enforcement

When the agent (or Haraka plugin) calls `PolicyCheck`, the path includes:

```
quota.go::CheckAndIncrement(ctx, pool_id, isp, today)
  │
  ▼
key = "warmup:quota:{pool_id}:{isp}:{YYYYMMDD}"
limit = plan.IsScheduleForToday()  → integer cap for current day
  │
  ▼
INCR key
EXPIRE key 86400          (audit fix: TTL must be set, key was leaking)
  │
  ├─ value ≤ limit  → allow (DUNNO)
  └─ value > limit  → defer (DEFER, "warmup quota exhausted")
```

Audit issue `A1`-related: the TTL is set on every increment to make sure stale quotas don't persist across days.

## Day advancement

The scheduler runs a daily check that walks every `WARMING` plan and decides whether to advance.

`manager.go::AdvanceIfReady(ctx, plan)`:

1. Compute yesterday's signals for the (pool, ISP) tuples covered by the plan.
2. Apply the gates:
   - **Volume gate**: actual volume ≥ 80% of the day's target. Otherwise the IP isn't "earning" the next step.
   - **Deferral gate**: deferral rate < 5%.
   - **Bounce gate**: bounce rate < 2%.
3. If all pass → `current_day++` and set `state=WARMING`. Persist.
4. If gates fail → keep on the same day; emit `WarmupStalled` for operator visibility.
5. If `current_day > last_day in schedule` → `state=WARM`; warmup complete.

The plan can also transition to:
- `PAUSED` via `PauseWarmup` RPC.
- `COOLING` if reputation degrades enough (planned; today this is operator-driven).

## Per-ISP scheduling

Schedules are typically different per ISP because Gmail tolerates different ramps than Outlook. Internally the schedule is a map `isp → [day:limit, day:limit, …]`. The ISP for a given send is decided by `pkg/isp.Classify(recipient_domain)`.

## Interaction with the policy engine

A throttle action from the policy engine (e.g. "complaints high → cut volume to 50%") imposes a temporary cap that is **stricter than** the warmup quota. Both checks run; the lower number wins. There is no conflict resolution beyond "min(quota, throttle)".

## Storage

Plan rows in Postgres:

```
warmup_plans:
  id, tenant_id, pool_id, domain_id,
  schedule (JSONB),
  current_day (int),
  state (NEW/WARMING/PAUSED/WARM/COOLING),
  started_at, paused_at, completed_at
```

Quota counters live in Valkey only (ephemeral). The scheduler scrapes them daily into telemetry for trending.

## Cross-references

- IP/pool models: `models/ip_address.go`, `models/ip_pool.go`.
- ISP classifier: [components/pkg-libraries.md](../components/pkg-libraries.md) → `pkg/isp`.
- The throttle action that can override quotas downward: [policy-engine.md](policy-engine.md).
- Daily-advance scheduling: `business/scheduler/scheduler.go`.
