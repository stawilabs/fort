# Data model

Persistent state lives in Postgres and is managed via GORM models (`apps/control-plane/service/models/`) plus SQL migrations (`apps/control-plane/migrations/`). Short-TTL state lives in Valkey. Durable signal queues live in NATS JetStream.

## Models (Postgres)

Every model embeds Frame's `data.BaseModel` (ID, CreatedAt, ModifiedAt, DeletedAt, TenantID, PartitionID, AccessID, Version).

| File | Model | Purpose |
|---|---|---|
| `sending_domain.go` | `SendingDomain` | Tenant-owned domain. Tracks state, DKIM/SPF/DMARC config, last verification. |
| `dkim_key.go` | `DKIMKey` | One DKIM keypair (selector, algorithm, public/private, state). |
| `ip_pool.go` | `IPPool` | Named group of IPs with shared warmup state and purpose. |
| `ip_address.go` | `IPAddress` | One sending IP. PTR, state, warmup day. |
| `mta_node.go` | `MTANode` | Registered agent / Haraka node. Heartbeat timestamp. |
| `policy.go` | `Policy` | Condition tree + actions. Priority, enabled flag. |
| `warmup_plan.go` | `WarmupPlan` | Per-(pool, domain) ramp schedule with per-ISP day curves. |
| `dns_provider.go` | `DNSProvider` | Per-tenant DNS adapter credentials (currently Cloudflare). |
| `suppression.go` | `Suppression` | Recipient addresses to skip (hard bounce / complaint). |
| `tenant.go` | `Tenant` | Organization / customer. |
| `mail_message.go` | `MailMessage` | Inbound or outbound message metadata + reference to raw blob. |
| `message_attachment.go` | `MessageAttachment` | Per-attachment metadata + Files-service URI. |
| `telemetry.go` | `DeliveryEvent`, `ComplaintEvent`, `DMARCRecord`, `ReputationSnapshot`, `PolicyDecision` | Time-series signals + audit trail. |

## Repositories

One repository per model in `apps/control-plane/service/repository/`. They wrap GORM with the Frame `BaseRepository[T]` pattern. Notable additions beyond plain CRUD:

- `domains.go` — state-transition helpers (`MarkPending`, `MarkActive`, `MarkSuspended`).
- `dkim_keys.go` — selector lookup, list-active-by-domain.
- `delivery_events.go` — bulk insert with `ON CONFLICT DO NOTHING` for idempotency on (tenant, queue_id, status).
- `dmarc_records.go` — dedup on `(report_id, reporter_org)`.
- `reputation_snapshots.go` — `GetLatestByDomain`, range queries for history.
- `policy_decisions.go` — append-only audit trail.

## Migrations

```
apps/control-plane/migrations/
├── 0001/20260218_initial_schema.sql            ← only what GORM cannot express
└── 0005/20261130_telemetry_tenancy_backfill.sql ← one-off data backfill
```

The schema comes from the models: GORM `AutoMigrate` creates and alters every table, and frame installs its tenancy RLS policy on each. SQL holds only what GORM cannot express (the range-partitioned telemetry tables, their indexes, indexes over BaseModel columns) and data migrations. `repository.Migrate` runs AutoMigrate for the core models, applies 0001, AutoMigrates the telemetry models, then applies the remaining (data) directories under `MIGRATION_PATH` in order. The control-plane image sets `MIGRATION_PATH=/migrations`.

## State machines

These are tracked in code via the `state` column on the relevant model.

### `SendingDomain.state`

```
CREATED ──verify──> PENDING_VERIFICATION ──dns_confirmed──> ACTIVE
   │                       │                                   │
   │                  ──timeout──> VERIFICATION_FAILED          │
   │                                                           │
   └──────────────────────────────────────── SUSPENDED ◄──policy──┘
                                                │
                                           ──resolve──> ACTIVE
```

### `DKIMKey.state`

```
GENERATED ──publish_dns──> PROPAGATING ──confirmed──> ACTIVE
                                                        │
                                                   ──rotate──> RETIRING ──grace──> RETIRED
                                                                  │
                                                             ──emergency──> REVOKED
```

### `IPAddress` warmup state (`WarmupState` enum)

```
NEW ──assign_plan──> WARMING ──complete──> WARM
                       │                     │
                  ──stall──> PAUSED       ──decay──> COOLING ──resume──> WARMING
                       │                                         │
                  ──resolve──> WARMING                   ──timeout──> NEW
```

### DMARC policy progression *(operator-gated, not auto-applied)*

```
none ──healthy 30d──> quarantine pct=10 ──healthy 14d──> quarantine pct=50
                                                                │
                                                       healthy 14d
                                                                ▼
                                                       quarantine pct=100
                                                                │
                                                       healthy 30d
                                                                ▼
                                                            reject
```

Regression triggers (any of) → step back one level + alert: SPF pass < 95%, DKIM pass < 95%, complaint > 0.2%.

## Time-series tables

Designed for high-volume append + recent-window read.

| Table | Source | Dedup key |
|---|---|---|
| `delivery_events` | Agent log tailer / Haraka plugin | `(tenant_id, queue_id, status)` |
| `complaint_events` | ARF / FBL ingester | `(tenant_id, source_ip, message_id)` |
| `dmarc_records` | DMARC RUA ingester | `(report_id, reporter_org, source_ip)` |
| `reputation_snapshots` | Reputation aggregator | `(entity_type, entity_id, timestamp)` |
| `policy_decisions` | Policy engine | append-only |

The scheduler (`business/scheduler/scheduler.go`) creates monthly partitions ahead of time so writes always have a destination.

## Cache (Valkey)

Short-TTL operational state:

| Key shape | Purpose | TTL |
|---|---|---|
| `warmup:quota:{pool}:{isp}:{date}` | Atomic counter of today's sends per ISP | until end-of-day |
| `policy:cooldown:{policy_id}:{domain}` | Per-policy/domain cooldown gate | configured per policy |
| `policy:cache:{policy_id}` | Compiled policy condition tree | minutes |
| `node:liveness:{node_id}` | Agent heartbeat | 90s sliding |

## Event topics (NATS JetStream)

Configured via `QUEUE_*_URI` (default `mem://` for local dev, `nats://` for prod):

| Topic env | Default name | Producer | Consumer |
|---|---|---|---|
| `QUEUE_DELIVERY_EVENTS` | `signals.delivery` | Agent / Haraka | `events/delivery_ingester.go` |
| `QUEUE_DMARC_SIGNALS` | `signals.dmarc` | DMARC webhook + RUA ingester | `events/dmarc_ingester.go` |
| `QUEUE_COMPLAINT_SIGNALS` | `signals.complaint` | FBL ingester | `events/complaint_ingester.go` |
| `QUEUE_REPUTATION_SIGNALS` | `signals.reputation` | Reputation aggregator | `events/reputation_signal.go` |

In-process Frame events (not durable) carry low-latency state-change notifications: `ReputationUpdated`, `DomainStateChanged`, `DKIMRotationNeeded`. See `internal/events/names.go`.

## Cross-references

- Code-level walkthrough of model wiring: [components/control-plane.md](components/control-plane.md)
- How signals flow into reputation: [subsystems/reputation.md](subsystems/reputation.md)
- How policies read time-series tables: [subsystems/policy-engine.md](subsystems/policy-engine.md)
