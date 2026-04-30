# Subsystem: reputation

The reputation subsystem turns delivery signals into a numeric score per entity (domain, IP, pool, IP+ISP). The score drives policy decisions (auto-throttle on degradation), warmup advancement gates, and operator-facing health views.

Code: `apps/control-plane/service/business/reputation/`

```
reputation/
├── aggregator.go     ingests signals → recomputes → persists snapshots
├── scorer.go         deterministic scoring formula
├── ema.go            exponential moving average smoothing
└── ema_test.go
```

## What "signals" means

The aggregator pulls from five sources, all reading recent (last 24h by default) windows:

| Signal | Source | Repository / table |
|---|---|---|
| Bounce rate | `delivery_events` where `status=bounced` | `repository/delivery_events.go` |
| Deferral rate | `delivery_events` where `status=deferred` | same |
| Complaint rate | `complaint_events` | `repository/complaint_events.go` |
| DKIM pass rate | `dmarc_records` aggregate (`dkim_result`) | `repository/dmarc_records.go` |
| SPF pass rate | `dmarc_records` aggregate (`spf_result`) | same |
| Blocklist hits | `adapters/external/blocklist` lookups | live, periodic |
| External score | `adapters/external/postmaster` | live, periodic |

## Scoring formula

`scorer.go::ComputeScore(Signals) float64` — pure function, no I/O.

Weights (from the code, not the design doc):

```
WeightBounceRate    = 0.25
WeightDeferralRate  = 0.10
WeightComplaintRate = 0.25
WeightDKIMPassRate  = 0.15
WeightSPFPassRate   = 0.10
WeightBlocklistHits = 0.10
WeightExternalScore = 0.05
```

For `*Rate` inputs that range 0–1, the scorer converts to "goodness" (`(1 - rate) * 100` or `rate * 100`), then weights and sums.

Blocklist penalty:

| Hits | Goodness contribution |
|---|---|
| 0 | 100 |
| 1 | 50 |
| 2 | 25 |
| 3+ | 0 |

Final score is clamped to `[0, 100]`.

## Bands

`scorer.go::ScoreToBand(score) string`:

| Score | Band |
|---|---|
| ≥ 90 | `excellent` |
| ≥ 75 | `good` |
| ≥ 50 | `fair` |
| ≥ 25 | `poor` |
| else | `critical` |

> **Heads-up:** the proto enum `ReputationBand` defines `BAD` rather than `POOR`. The string the scorer returns is `"poor"`. Treat them as the same band; they don't round-trip through the proto cleanly today.

## EMA smoothing

`ema.go` applies an exponential moving average over recent snapshots so transient blips don't dominate. Default α corresponds to ~7-day half-life for short-window decisions and ~30-day for longer-term trend display. Each `Aggregate` run reads the previous snapshot's score, computes the new raw score, and stores both the raw and the smoothed value.

## End-to-end flow

```
                      delivery_events
                      complaint_events
                      dmarc_records
                              │
                  (last 24h window query)
                              │
                              ▼
  ┌────────────────────────────────────────┐
  │  reputation.Aggregator.Recompute(ent)  │
  │   1. fetch raw signals                 │
  │   2. read latest snapshot              │
  │   3. add live signals (blocklist,      │
  │      postmaster) for this entity       │
  │   4. ComputeScore(...)                 │
  │   5. EMA(prev, raw)                    │
  │   6. persist snapshot                  │
  │   7. emit ReputationUpdated event      │
  └────────────────────────────────────────┘
                              │
                ┌─────────────┼─────────────┐
                ▼             ▼             ▼
           policy           warmup       operator UI
           re-eval        advancement     (later)
```

## When recompute runs

- After every batch of `delivery_events` ingested (`events/delivery_ingester.go` triggers it for the affected entities).
- After complaint ingestion.
- After DMARC ingestion.
- On a periodic schedule for live signals (blocklist, postmaster) so domains get fresh scores even with no traffic.

The `ReputationUpdated` Frame event is what causes the policy engine to re-evaluate — see [policy-engine.md](policy-engine.md).

## Storage

`reputation_snapshots` has indexes on `(entity_type, entity_id, captured_at DESC)`. `GetLatestByDomain` reads exactly one row. History queries use a time-range scan with `LIMIT`.

The audit (issue `H2`) replaced a hardcoded `SPFPassRate=1.0` placeholder with a real query against `dmarc_records` — that's why the SPF weight matters now.

## Testing

`ema_test.go` covers the smoothing math directly. The aggregator is harder to test in isolation; coverage comes via the integration suite that spins up testcontainers Postgres and seeds known signal volumes.

## Cross-references

- The signal pipeline that feeds this: [feedback.md](feedback.md).
- How scores drive operator action: [policy-engine.md](policy-engine.md).
- Score consumed by warmup advancement gates: [warmup.md](warmup.md).
