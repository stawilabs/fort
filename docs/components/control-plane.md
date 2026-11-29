# Component: control-plane

`apps/control-plane/` is the central service. One binary, one Postgres database, one optional NATS, one Valkey.

## Layout

```
apps/control-plane/
├── cmd/main.go              service composition + lifecycle
├── config/config.go         env-driven config + production-readiness validation
├── migrations/              SQL only for what GORM cannot express, and data migrations
│   ├── 0001/20260218_initial_schema.sql
│   └── 0005/20261130_telemetry_tenancy_backfill.sql
├── service/
│   ├── handlers/            Connect RPC + REST handlers
│   ├── business/            domain-driven managers
│   ├── repository/          GORM repositories per model
│   ├── models/              GORM model structs
│   └── events/              event subscribers (queue + Frame events)
└── tests/                   service-level integration tests
```

## `cmd/main.go` — composition

`main.go` is the wiring file. Reading top-to-bottom shows how the system is assembled:

1. **Config**. `fconfig.LoadWithOIDC[appconfig.Config]` loads `.env` + OIDC discovery. `cfg.ValidateProductionReadiness()` then refuses to start in production unless DNS zone, webhook secret, durable queue URIs, and a non-`ALLOW_INSECURE` mode are all set.
2. **Frame service**. `frame.NewServiceWithContext` initializes the datastore, work manager, events manager, and cache manager.
3. **Migration mode**. If invoked with `--migrate`, run migrations and exit.
4. **Repositories**. One `New<Entity>Repository(ctx, dbPool, workMan)` per model.
5. **DNS adapter**. `createDNSAdapter` returns either `cloudflare.NewAdapter(token)` or — when running under `ALLOW_INSECURE` — the in-memory `fake.Adapter`.
6. **Business managers**. `domain`, `identity` (DKIM/SPF/DMARC), `reputation`, `policy`, `warmup`, `feedback` (DMARC + FBL ingesters), `mail`, and `scheduler`.
7. **External adapters**. `postmaster` (Google), `blocklist` (DNSBL), `fileservice` (raw RFC822 storage), `smtprelay` (outbound).
8. **Handlers**. RPC + REST mux assembled in `handlers/router.go`. Connect interceptors include OIDC auth from Frame.
9. **Event subscribers**. `events.Register*` subscribe to NATS topics for delivery / DMARC / complaints / reputation; in-process Frame events for state transitions.
10. **Run**. `svc.Run(ctx)` blocks. Scheduler runs in its own goroutine via `sched.Start(ctx)`.

## `config/config.go`

`Config` embeds Frame's `ConfigurationDefault` and adds:

- DNS: `CloudflareAPIToken`, `DNSZone` (preferred zone hint).
- Mail pipeline: `MailIngressToken`, `FilesServiceURI`, `SMTPRelayAddress`.
- Webhook auth: `WebhookSecret` (HMAC-SHA256).
- External: `GooglePostmasterClientID/Secret`, `BlocklistCheckIntervalMin`, `PostmasterPollIntervalMin`.
- Limits: `MaxMessageBytes`, `MaxIngressBodyBytes` (10MB default for webhook bodies).
- Queue URIs: one per signal topic (delivery / dmarc / complaint / reputation).
- `AllowInsecure`: lets local dev skip validation.

`ValidateProductionReadiness()` returns an error unless every production-only requirement is met. `cmd/main.go` fatals on that error.

## `service/handlers/`

Each file owns a Connect server (one per proto service) plus REST endpoints where applicable.

| File | Server / endpoints |
|---|---|
| `deliverability.go` | `DeliverabilityServer` — domain CRUD, DKIM rotation, IP pools, policies, warmup, reputation, MTA node operational controls (`PauseDomain`, `PausePool`, …). |
| `agent.go` | `AgentServer` — `PolicyCheck`, `ReportDelivery`, `RegisterNode`, `Heartbeat`, `GetRouting`. Called by sidecar agents and the Haraka plugin. |
| `mail.go` | `MailServer` — REST `/v1/messages/inbound`, `/outbound`, `/{id}` plus the `/webhooks/dmarc-report` HMAC-verified webhook. |
| `router.go` | Builds the HTTP mux: registers Connect handlers under `/connect/...`, REST routes, `/health`. Adds `io.LimitReader` (`MaxIngressBodyBytes`) to webhook routes. |
| `converters.go` | Protobuf ↔ model translations (only place that should know both shapes). |
| `helpers.go` | Tenant extraction from JWT claims, common error mapping. |
| `deliverability_test.go` | Handler-level tests using fake DNS adapter and in-memory queues. |

Auth: the Frame `connectInterceptors` package provides OIDC validation. `c1` from the production audit ensures startup fails when interceptors are not configured.

## `service/business/`

Each subdirectory is a "manager" that orchestrates repositories + adapters. Managers are the only place transactions, retries, or external calls live.

| Subdir | Manager | What it owns |
|---|---|---|
| `domain/` | `domain.Manager` | Domain onboarding, verification, state transitions. Calls DNS adapter for record publishes and `pkg/dnsutil` for propagation checks. |
| `identity/` | `dkim_manager.go`, `spf_manager.go`, `dmarc_manager.go` | DKIM key generation/rotation, SPF composition, DMARC record publication. Backed by `pkg/{dkim,spf}` and the DNS adapter. |
| `reputation/` | `aggregator.go`, `scorer.go`, `ema.go` | Score computation + EMA smoothing. See [`subsystems/reputation.md`](../subsystems/reputation.md). |
| `policy/` | `manager.go`, `evaluator.go`, `actions.go`, `cycle_detector.go` | Condition-tree evaluation + action execution + cooldowns. See [`subsystems/policy-engine.md`](../subsystems/policy-engine.md). |
| `warmup/` | `manager.go`, `quota.go` | Per-ISP daily quota tracking and day advancement. See [`subsystems/warmup.md`](../subsystems/warmup.md). |
| `feedback/` | `dmarc_ingester.go`, `fbl_ingester.go` | Parse + persist DMARC reports and ARF complaints. |
| `mail/` | `manager.go` | Inbound/outbound message ingestion, raw blob upload via Files service, SMTP-relay submission. |
| `scheduler/` | `scheduler.go` | Periodic tasks: DKIM rotation watch, blocklist polling, partition creation, warmup advancement, postmaster polling. |

## `service/repository/`

Standard pattern per model:

```go
type <Entity>Repository interface {
    Create(ctx, *Model) error
    GetByID(ctx, id) (*Model, error)
    Update(ctx, *Model) error
    List(ctx, ...) ([]Model, error)
    // plus entity-specific helpers
}

type <entity>Repository struct {
    base repository.BaseRepository[Model]  // from Frame
}
```

Notable specializations are listed in [DATA_MODEL.md](../DATA_MODEL.md).

`migrate.go` pins which models GORM `AutoMigrate` runs, then chains to SQL migrations under `MIGRATION_PATH` (a single directory, or the migrations root whose numbered subdirectories are applied in order).

## `service/events/`

Event subscribers — both NATS JetStream (durable signals) and in-process Frame events (low-latency state changes).

| File | Subscribes to | Action |
|---|---|---|
| `delivery_ingester.go` | `signals.delivery` | Inserts to `delivery_events` (idempotent), updates per-IP/domain stats. |
| `dmarc_ingester.go` | `signals.dmarc` | Parses XML attachment, inserts to `dmarc_records`, kicks reputation recompute. |
| `complaint_ingester.go` | `signals.complaint` | Inserts to `complaint_events`, updates suppression list. |
| `reputation_signal.go` | `signals.reputation` | Generic signal channel for cross-cutting reputation updates. |
| `domain_state_changed.go` | Frame event | Emits state-transition log; can drive notifications. |
| `dkim_rotation_needed.go` | Frame event | Triggered by scheduler; enqueues rotation work. |
| `reputation_updated.go` | Frame event | Re-evaluates affected policies. |

## Lifecycle invariants

- **Tenant scoping** is enforced in `helpers.go` via JWT claim extraction. Every handler routes through this. Audit fix `A1` made this mandatory.
- **DNS zone resolution** is delegated to `pkg/dnszone`, never hardcoded. The `DNSZone` config field is a hint; the resolver still calls `adapter.ListZones()` for longest-suffix match.
- **Idempotency** for high-volume ingest paths (delivery events, DMARC records) is enforced at the database level via unique indexes + `ON CONFLICT DO NOTHING`.
- **Webhook authentication**: `/webhooks/dmarc-report` requires HMAC-SHA256 over the body using `WEBHOOK_SECRET`. Audit fix `C2`.

## Testing

- `service/handlers/deliverability_test.go` — handler-level happy-path tests with the fake DNS adapter.
- `service/business/policy/evaluator_test.go` — condition tree truth-table coverage.
- `service/business/reputation/ema_test.go` — EMA math.
- `service/repository/*_test.go` — repository tests via testcontainers Postgres.

Run with `make test`; expect Docker to be running for the testcontainers-backed tests.
