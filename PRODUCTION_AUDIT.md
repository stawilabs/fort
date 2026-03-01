# Production Readiness Audit — Outstanding Issues

> **Audit Date:** 2026-02-18 (updated 2026-03-01)
> **Scope:** `apps/control-plane/` — all business logic, handlers, repositories, events, adapters, migrations
> **Status:** Production ready for MVP with documented limitations — 3 P0, 4 P1, 8 P2 issues fixed; 4 items deferred (P2/defense-in-depth)

---

## How to Use This Document

Each issue has:
- **Severity** (P0 = must fix before any production traffic, P1 = must fix before GA, P2 = should fix)
- **Evidence** with exact file paths and line numbers
- **Impact** describing what goes wrong in production
- **Fix** with concrete implementation guidance
- **Affected tests** listing what needs test coverage

Issues are grouped by theme. Within each group, they are ordered by severity.

---

## A. Tenant Isolation (P0)

### A1. No Tenant Extraction from Auth Claims

**Severity:** P0 — data breach in multi-tenant deployment

**Evidence:**
- `handlers/deliverability.go:88` — `tenantID := ""` hardcoded in `CreateDomain`
- `handlers/deliverability.go:116` — `GetActiveByTenant(ctx, "")` in `ListDomains`
- `handlers/deliverability.go:258` — `GetAllBy(ctx, nil, 0, 0)` in `ListIPPools`
- `handlers/deliverability.go:344` — `CreatePlan(ctx, "", ...)` in `CreateWarmupPlan`
- `handlers/deliverability.go:426` — `GetEnabledByTenant(ctx, "")` in `ListPolicies`
- `handlers/deliverability.go:519` — `GetAllBy(ctx, nil, 0, 0)` in `ListNodes`

**Impact:** Any authenticated user sees and modifies every tenant's data. `ListDomains` returns all domains across all tenants. `CreateDomain` creates domains with empty tenant, bypassing Frame's TenancyPartition scope.

**Fix:**

1. Extract tenant from auth claims in every handler:
```go
claims := security.ClaimsFromContext(ctx)
if claims == nil {
    return nil, connect.NewError(connect.CodeUnauthenticated, fmt.Errorf("no auth claims"))
}
tenantID := claims.GetSubject() // or claims.GetTenantID() depending on Frame's claim structure
```

2. Pass `tenantID` to all business layer calls and repository queries.

3. Verify that Frame's `TenancyPartition` scope in `BaseRepository` automatically filters by `tenant_id` when context is enriched. If so, enriching context may be sufficient for queries — but writes still need explicit tenant assignment.

**Files to change:**
- `handlers/deliverability.go` — every RPC method (20+ methods)
- `handlers/agent.go` — `PolicyCheck`, `ReportDelivery`
- `business/warmup/manager.go:53` — `CreatePlan` already accepts `tenantID` param, just needs real value
- `business/domain/manager.go:47` — `CreateDomain` already accepts `tenantID` param

**Prerequisite:** Understand how Frame's `security.ClaimsFromContext` works. Check `pitabwire/frame/security` for the exact method to extract tenant ID. The antinvestor ecosystem may use a specific claim field.

**Tests needed:**
- Test that `ListDomains` for tenant A does not return tenant B's domains
- Test that `CreateDomain` by tenant A cannot be read by tenant B
- Test that unauthenticated requests are rejected

---

### A2. Policy Cooldown is Global, Not Per-Domain

**Severity:** P2 — correctness issue in multi-domain tenants

**Evidence:**
- `business/policy/manager.go:69-75` — `pol.LastFired` is checked globally
- `models/policy.go` — `LastFired *time.Time` is a single timestamp on the policy record

**Impact:** If a policy fires for `domaina.com`, it enters cooldown for ALL domains. `domainb.com` experiencing the same issue will not trigger the policy until cooldown expires. This is especially problematic for shared policies across many domains.

**Fix:**

Option 1 (simple): Store cooldown per (policy_id, domain) in a separate table or as a Valkey key:
```
policy:cooldown:{policy_id}:{domain} -> last_fired_timestamp (TTL = cooldown_seconds)
```

Option 2 (minimal): Move `LastFired` tracking to `PolicyDecision` table — query `MAX(fired_at) WHERE policy_id = ? AND domain = ?` before evaluation. Slower but no new storage.

**Files to change:**
- `business/policy/manager.go:69-75` — cooldown check
- `business/policy/manager.go:128-132` — cooldown update

---

## B. DNS Configuration (P0)

### B1. DNS Zone is Empty String — All DNS Operations Fail

**Severity:** P0 — core feature non-functional with real DNS provider

**Evidence:**
- `cmd/main.go:83` — `dnsZone := ""` with comment "resolved per-domain from DNS provider"
- `adapters/dns/cloudflare/cloudflare.go` — `CreateRecord` calls `a.api.ZoneIDByName(zone)` which fails for empty string
- `business/domain/manager.go:106` — passes `m.dnsZone` (empty) to `CreateRecord`
- `business/identity/dkim_manager.go:85` — passes `m.dnsZone` (empty) to `CreateRecord`
- `business/identity/spf_manager.go:56` — passes `m.dnsZone` (empty) to `GetRecord`
- `business/identity/dmarc_manager.go:64` — passes `m.dnsZone` (empty) to `GetRecord`

**Impact:** `CreateDomain`, `RotateKey`, `UpdateSPFRecord`, `UpdateDMARCPolicy` — every DNS operation fails in production with Cloudflare adapter. The fake adapter works because it ignores zone.

**Fix:**

The architecture says "resolved per-domain from DNS provider". Implementation options:

Option 1 (MVP — single zone): Add `DNSZone` to config, pass through:
```go
// config.go
DNSZone string `env:"DNS_ZONE" envDefault:""`

// main.go
dnsZone := cfg.DNSZone
```

Option 2 (multi-zone): Resolve zone from domain name using `dnsAdapter.ListZones()`:
```go
func (m *Manager) resolveZone(ctx context.Context, domain string) (string, error) {
    zones, err := m.dnsAdapter.ListZones(ctx)
    if err != nil { return "", err }
    // Find longest suffix match
    for _, z := range zones {
        if strings.HasSuffix(domain, z) { return z, nil }
    }
    return "", fmt.Errorf("no DNS zone found for domain %s", domain)
}
```

Option 2 is preferred long-term but requires the DNS adapter to cache zone listings.

**Files to change:**
- `config/config.go` — add `DNSZone` field (for Option 1)
- `cmd/main.go:83` — use config value or per-domain resolution
- All managers that accept `dnsZone` string — no change needed if zone is passed correctly

**Tests needed:**
- Integration test with Cloudflare adapter (or mock) verifying zone resolution
- Test CreateDomain with a real zone name

---

## C. Authentication & Authorization (P0/P1)

### C1. Auth Interceptors Silently Disabled

**Severity:** P0 — service runs unauthenticated without operator awareness

**Evidence:**
- `cmd/main.go:177-193` — `setupInterceptors` returns `nil` in three cases:
  1. `sm == nil` (no SecurityManager configured)
  2. `authenticator == nil`
  3. `DefaultList` returns error — logged as warning, returns nil
- `cmd/main.go:109` — `interceptors` assigned, no check for nil
- `handlers/router.go:24` — `if len(interceptors) > 0` skips auth entirely when nil

**Impact:** If OIDC is not configured (common in development, easy to misconfigure in production), the service accepts all requests without any authentication. A log warning is the only signal. An operator deploying without OIDC config gets a fully open API.

**Fix:**

Add an explicit `--insecure` flag or config option. Without it, fail startup if auth cannot be configured:

```go
func setupInterceptors(ctx context.Context, svc *frame.Service, allowInsecure bool) ([]connect.Interceptor, error) {
    sm := svc.SecurityManager()
    if sm == nil {
        if allowInsecure {
            util.Log(ctx).Warn("RUNNING WITHOUT AUTHENTICATION — insecure mode enabled")
            return nil, nil
        }
        return nil, fmt.Errorf("SecurityManager not configured — set OIDC config or use --insecure")
    }
    // ... rest of setup
}
```

**Files to change:**
- `config/config.go` — add `AllowInsecure bool` field
- `cmd/main.go:109,177-193` — fail startup unless insecure mode is explicit

**Tests needed:**
- Test that service fails to start without auth config and without `--insecure`
- Test that `--insecure` mode logs a clear warning

---

### C2. Unauthenticated DMARC Webhook

**Severity:** P1 — attack vector for reputation poisoning

**Evidence:**
- `handlers/router.go:41` — `mux.HandleFunc("/webhooks/dmarc-report", ...)` mounted as plain HTTP handler
- `handlers/router.go:50-72` — `dmarcReportWebhook` reads body and processes without any auth check
- The webhook is NOT behind Connect RPC interceptors (mounted separately from `deliverabilityPath`)

**Impact:** Any internet-accessible caller can `POST /webhooks/dmarc-report` with fabricated DMARC XML. This injects false DKIM/SPF failure data into `dmarc_records`, corrupts `DKIMPassRate` in reputation scoring, and can trigger policy actions (domain suspension, throttling) against legitimate domains.

**Fix:**

Option 1 (HMAC signature): Accept a shared secret in config, require `X-Signature` header on webhook calls:
```go
func dmarcReportWebhook(ingester *feedback.DMARCIngester, secret string) http.HandlerFunc {
    return func(w http.ResponseWriter, r *http.Request) {
        sig := r.Header.Get("X-Signature")
        body, _ := io.ReadAll(r.Body)
        expected := hmac.New(sha256.New, []byte(secret))
        expected.Write(body)
        if !hmac.Equal([]byte(sig), expected.Sum(nil)) {
            http.Error(w, "unauthorized", http.StatusUnauthorized)
            return
        }
        // ... process
    }
}
```

Option 2 (IP allowlist): Only accept from known DMARC report senders (Google, Microsoft, Yahoo IPs). Less practical due to IP range changes.

Option 3 (auth interceptor): Mount the webhook behind the same Connect auth interceptors. Requires the DMARC report sender to authenticate, which is unusual for DMARC.

**Recommendation:** Option 1 (HMAC) for webhooks receiving reports from your own infrastructure. For external DMARC reports received via email (rua=mailto:), process via the NATS queue subscriber (`signals.dmarc`) instead of HTTP webhook — that path is already internal.

**Files to change:**
- `config/config.go` — add `WebhookSecret string` field
- `handlers/router.go:41` — pass secret to handler
- `handlers/router.go:50-72` — add HMAC validation

**Tests needed:**
- Test that webhook rejects requests without valid signature
- Test that webhook accepts requests with valid signature

---

### C3. Agent API Has No Agent-Specific Auth

**Severity:** P2 — defense in depth

**Evidence:**
- `handlers/agent.go` — uses same Connect interceptors as `DeliverabilityServer`
- No mTLS, no agent token scheme, no API key validation
- MTA agents (Postfix/Haraka sidecars) call `PolicyCheck` on every message — high-frequency path

**Impact:** In production, MTA agents should authenticate with a distinct credential (agent token or mTLS) rather than user OAuth tokens. Currently, if an agent's credentials leak, the attacker gets the same access as an operator.

**Fix:** This is a defense-in-depth improvement for post-MVP:
- Add agent-specific API keys stored in config/Valkey
- Or use mTLS with agent certificates
- Mount `AgentServiceHandler` with a separate interceptor chain

**Files to change:**
- `cmd/main.go` — separate interceptor for agent handler
- `handlers/router.go` — mount agent handler with different opts
- `config/config.go` — agent auth config

---

## D. Data Integrity (P1)

### D1. Delivery Events Not Idempotent — Rate Calculations Inflated

**Severity:** P1 — false policy triggers in production

**Evidence:**
- `events/delivery_ingester.go` — NATS subscriber calls `deliveryEventRepo.Create()` with no dedup
- `handlers/agent.go:110` — `ReportDelivery` calls `deliveryEventRepo.Create()` with no dedup
- `delivery_events` table has no unique constraint (unlike `dmarc_records` which has `idx_dmarc_records_dedup`)
- NATS JetStream provides at-least-once delivery

**Impact:** On any NATS redelivery (slow ack, network partition, subscriber restart), duplicate delivery events are inserted. This directly inflates:
- `GetBounceRate` (more "bounced" events → higher rate)
- `GetDeferralRate` (more "deferred" events → higher rate)
- Reputation score degrades → policy fires → domain suspended

The same delivery event counted twice makes a 1% bounce rate appear as 2%. With enough duplicates, automated policies suspend legitimate domains.

**Fix:**

1. Add `CreateOrIgnore` method to `DeliveryEventRepository`:
```go
func (r *deliveryEventRepository) CreateOrIgnore(ctx context.Context, event *models.DeliveryEvent) error {
    return r.Pool().DB(ctx, false).
        Clauses(clause.OnConflict{
            Columns:   []clause.Column{
                {Name: "mta_node_id"},
                {Name: "queue_id"},
                {Name: "timestamp"},
            },
            DoNothing: true,
        }).
        Create(event).Error
}
```

2. Add unique index to migration (MUST include partition key `timestamp`):
```sql
CREATE UNIQUE INDEX IF NOT EXISTS idx_delivery_events_dedup
    ON delivery_events(mta_node_id, queue_id, timestamp);
```

3. Update callers to use `CreateOrIgnore`:
- `events/delivery_ingester.go` — change `Create` to `CreateOrIgnore`
- `handlers/agent.go:110` — change `Create` to `CreateOrIgnore`
- `business/reputation/aggregator.go:123` — change `Create` in `ProcessDeliveryBatch` to `CreateOrIgnore`

**Files to change:**
- `repository/delivery_events.go` — add interface method + implementation
- `migrations/0001/20260218_initial_schema.sql` — add unique index
- `events/delivery_ingester.go`, `handlers/agent.go`, `business/reputation/aggregator.go` — use new method

**Tests needed:**
- Test that inserting the same (mta_node_id, queue_id, timestamp) twice succeeds without error and produces 1 row
- Test that bounce rate is correct after duplicate insertions

---

### D2. No Optimistic Locking on Updates

**Severity:** P2 — silent data corruption under concurrency

**Evidence:**
- `data.BaseModel` includes `Version int` field but it is never checked
- `business/warmup/manager.go:142` — `warmupRepo.Update(ctx, plan)` after `plan.CurrentDay++` — no version check
- `business/policy/manager.go:130` — `policyRepo.Update(ctx, pol)` after setting `LastFired` — no version check
- `business/domain/manager.go` — multiple `domainRepo.Update(ctx, sd)` calls without version check

**Impact:** Two concurrent `AdvanceDay` calls both read `CurrentDay=5`, both increment to 6, both write 6. Day 6 is executed twice instead of advancing to 7. Similarly, two concurrent policy evaluations could both update `LastFired` and both execute the same action.

**Fix:** This requires understanding how Frame's BaseRepository handles optimistic locking. Check if `BaseRepository.Update` automatically checks/increments `Version`. If not:

```go
// In the repository Update implementation, add:
result := db.Where("version = ?", entity.Version).Save(entity)
if result.RowsAffected == 0 {
    return fmt.Errorf("optimistic lock conflict: entity was modified by another process")
}
```

If Frame's `BaseRepository.Update` already handles this, verify by reading `pitabwire/frame/datastore/base_repository.go`.

**Files to change:** Depends on Frame's behavior. If Frame handles it, no changes needed. If not, every `Update` call site needs a retry-on-conflict wrapper.

---

### D3. CycleDetector is In-Memory — Ineffective in Multi-Replica

**Severity:** P2 — policy cycles not detected across replicas

**Evidence:**
- `business/policy/cycle_detector.go:6-15` — uses `sync.Mutex` + in-memory `map[string][]time.Time`
- In Kubernetes with 3 replicas, each has its own CycleDetector
- A policy firing 3 times across 3 replicas (1 per replica) is never detected

**Impact:** With `maxHits=3` and 3 replicas, a policy can fire 9 times within the window before any single replica detects a cycle. The protection is 3× weaker than intended per replica.

**Fix:**

Option 1 (Valkey-based): Replace in-memory map with Valkey sorted set:
```go
func (d *CycleDetector) Record(ctx context.Context, policyID string) bool {
    key := fmt.Sprintf("policy:cycle:%s", policyID)
    now := time.Now().UnixMilli()
    cutoff := now - d.window.Milliseconds()

    raw := d.cache.GetRawCache("policy")
    // ZADD + ZREMRANGEBYSCORE + ZCARD in a pipeline
    // If ZCARD > maxHits, cycle detected
}
```

Option 2 (accept the limitation): Document that cycle detection is per-replica and set `maxHits` lower (e.g., 1 instead of 3) to compensate. Simplest for MVP.

**Files to change:**
- `business/policy/cycle_detector.go` — replace implementation
- `business/policy/manager.go:41` — pass cache to CycleDetector constructor

---

## E. Webhook & API Robustness (P1)

### E1. DMARC Webhook Has No Body Size Limit

**Severity:** P1 — denial of service

**Evidence:**
- `handlers/router.go:57` — `io.ReadAll(r.Body)` reads entire body into memory with no limit
- DMARC aggregate reports can be large (compressed XML, some >10MB)

**Impact:** An attacker (or a legitimate large DMARC report) can exhaust service memory by sending a huge body.

**Fix:**
```go
body, err := io.ReadAll(io.LimitReader(r.Body, 10*1024*1024)) // 10MB limit
```

**Files to change:**
- `handlers/router.go:57`

---

### E2. No Input Validation on Policy Conditions/Actions JSON

**Severity:** P2 — user confusion, potential panic

**Evidence:**
- `handlers/deliverability.go:406-419` — `CreatePolicy` accepts arbitrary JSON in `Conditions` and `Actions` fields
- `business/policy/manager.go:78-88` — malformed conditions cause `json.Unmarshal` errors, logged and skipped
- `business/policy/manager.go:109-118` — malformed actions cause `json.Unmarshal` errors, logged and skipped
- No validation at creation time — only discovered at evaluation time

**Impact:** Operators create policies with invalid JSON structure. Policies appear enabled but never fire. No feedback at creation time. Only discoverable by reading server logs.

**Fix:**

Validate conditions and actions at creation time:
```go
func (s *DeliverabilityServer) CreatePolicy(ctx context.Context, req ...) {
    // Validate conditions structure
    var cond policy.Condition
    condBytes, _ := json.Marshal(req.Msg.GetConditions())
    if err := json.Unmarshal(condBytes, &cond); err != nil {
        return nil, connect.NewError(connect.CodeInvalidArgument,
            fmt.Errorf("invalid conditions: %w", err))
    }

    // Validate action structure
    var action policy.ActionConfig
    actBytes, _ := json.Marshal(req.Msg.GetActions())
    if err := json.Unmarshal(actBytes, &action); err != nil {
        return nil, connect.NewError(connect.CodeInvalidArgument,
            fmt.Errorf("invalid actions: %w", err))
    }

    if action.Type == "" {
        return nil, connect.NewError(connect.CodeInvalidArgument,
            fmt.Errorf("action type is required"))
    }
    // ... create policy
}
```

**Files to change:**
- `handlers/deliverability.go:403-420` — add validation before `Create`
- Consider adding a `Validate()` method to `Condition` and `ActionConfig`

---

### E3. Health Endpoint Does Not Check Dependencies

**Severity:** P2 — Kubernetes readiness probe gives false positives

**Evidence:**
- `handlers/router.go:75-78` — `healthCheck` unconditionally returns `200 OK`
- Does not verify database connectivity
- Does not verify NATS connectivity
- Does not verify Valkey connectivity

**Impact:** Kubernetes readiness probe passes even when the database is down. Traffic routes to a pod that cannot serve requests. All RPC calls fail with database errors.

**Fix:**

```go
func healthCheck(svc *frame.Service) http.HandlerFunc {
    return func(w http.ResponseWriter, r *http.Request) {
        ctx := r.Context()

        // Check database
        db := svc.DatastoreManager().GetPool(ctx, datastore.DefaultPoolName)
        if db == nil {
            http.Error(w, "database pool unavailable", http.StatusServiceUnavailable)
            return
        }
        if err := db.DB(ctx, true).Exec("SELECT 1").Error; err != nil {
            http.Error(w, "database check failed", http.StatusServiceUnavailable)
            return
        }

        w.WriteHeader(http.StatusOK)
        w.Write([]byte("ok"))
    }
}
```

**Files to change:**
- `handlers/router.go:44,75-78` — pass `svc` or health-check dependencies
- `cmd/main.go` — pass service to router or create a health checker

---

## F. Scheduled Tasks — Nothing Runs Periodically (P1)

### F1. No Scheduler for Periodic Operations

**Severity:** P1 — multiple features are dead code without a scheduler

**Evidence:**
- `config/config.go:32-33` — `BlocklistCheckIntervalMin` and `PostmasterPollIntervalMin` are defined but never read
- `adapters/external/blocklist/checker.go` — `CheckIP` exists but is never called
- `adapters/external/postmaster/client.go` — `GetDomainReputation` exists but is never called
- `business/identity/dkim_manager.go:243-255` — `CheckRotationNeeded` exists but is never called periodically
- No cron job, no Frame scheduled task, no ticker goroutine anywhere

**Impact:** The following features are non-functional:
1. **DKIM rotation detection** — keys older than 90 days are never detected as needing rotation
2. **Blocklist monitoring** — IPs are never checked against Spamhaus/Sorbs/SpamCop
3. **Google Postmaster polling** — external reputation signals are never fetched
4. **Partition creation** — `DEFAULT` partitions grow unboundedly (see F2)
5. **Stale node detection** — nodes that stop heartbeating are never flagged

**Fix:**

Create a scheduler using Frame's events or a simple ticker:

```go
// business/scheduler/scheduler.go
type Scheduler struct {
    dkimManager   *identity.DKIMManager
    domainRepo    repository.DomainRepository
    // ... other dependencies
}

func (s *Scheduler) Start(ctx context.Context) {
    // DKIM rotation check — every 6 hours
    go s.runPeriodic(ctx, 6*time.Hour, s.checkDKIMRotations)

    // Blocklist check — every BlocklistCheckIntervalMin
    go s.runPeriodic(ctx, time.Duration(cfg.BlocklistCheckIntervalMin)*time.Minute, s.checkBlocklists)

    // Partition creation — daily
    go s.runPeriodic(ctx, 24*time.Hour, s.createPartitions)
}

func (s *Scheduler) runPeriodic(ctx context.Context, interval time.Duration, fn func(context.Context) error) {
    ticker := time.NewTicker(interval)
    defer ticker.Stop()
    for {
        select {
        case <-ctx.Done():
            return
        case <-ticker.C:
            if err := fn(ctx); err != nil {
                util.Log(ctx).WithError(err).Error("scheduled task failed")
            }
        }
    }
}
```

**Files to create:**
- `business/scheduler/scheduler.go` — scheduler with periodic tasks

**Files to change:**
- `cmd/main.go` — start scheduler after `svc.Init`
- `config/config.go` — already has interval config, just needs to be used

**Tasks to schedule:**
| Task | Interval | Implementation |
|------|----------|----------------|
| DKIM rotation check | 6h | Loop domains, call `CheckRotationNeeded`, emit `DKIMRotationNeeded` event |
| Blocklist check | `BlocklistCheckIntervalMin` | Loop active IPs, call `blocklist.CheckIP`, update reputation |
| Google Postmaster poll | `PostmasterPollIntervalMin` | Loop verified domains, call `postmaster.GetDomainReputation` |
| Partition creation | 24h | Execute `CREATE TABLE IF NOT EXISTS` for next month's partitions |
| Stale node detection | 5m | Query nodes where `last_seen < now() - 10m`, emit alert |
| Warmup day advancement | 24h | Loop active warmup plans, call `AdvanceDay` |

---

### F2. No Partition Management — Default Partitions Grow Unbounded

**Severity:** P2 — query performance degrades over months

**Evidence:**
- `migrations/0001/20260218_initial_schema.sql:55,80,115,145,170` — only `DEFAULT` partitions exist
- No code anywhere creates time-range partitions
- Five tables affected: `delivery_events`, `complaint_events`, `dmarc_records`, `reputation_snapshots`, `policy_decisions`

**Impact:** All telemetry data lands in `*_default` partitions. After months of operation, these tables contain millions of rows. Queries with `WHERE timestamp >= ?` cannot benefit from partition pruning. Rate calculations (bounce, complaint, deferral) become progressively slower.

**Fix:**

Create monthly partitions automatically. Add to the scheduler (F1):

```go
func (s *Scheduler) createPartitions(ctx context.Context) error {
    db := s.pool.DB(ctx, false)
    now := time.Now()
    // Create partitions for current month + next month
    for _, offset := range []int{0, 1} {
        month := now.AddDate(0, offset, 0)
        start := time.Date(month.Year(), month.Month(), 1, 0, 0, 0, 0, time.UTC)
        end := start.AddDate(0, 1, 0)

        for _, table := range []struct{ name, col string }{
            {"delivery_events", "timestamp"},
            {"complaint_events", "timestamp"},
            {"dmarc_records", "received_at"},
            {"reputation_snapshots", "computed_at"},
            {"policy_decisions", "fired_at"},
        } {
            partName := fmt.Sprintf("%s_y%dm%02d", table.name, start.Year(), start.Month())
            sql := fmt.Sprintf(
                `CREATE TABLE IF NOT EXISTS %s PARTITION OF %s FOR VALUES FROM ('%s') TO ('%s')`,
                partName, table.name, start.Format(time.RFC3339), end.Format(time.RFC3339),
            )
            if err := db.Exec(sql).Error; err != nil {
                return fmt.Errorf("create partition %s: %w", partName, err)
            }
        }
    }
    return nil
}
```

**Files to change:**
- New scheduler task (part of F1)
- Consider also adding a migration that creates initial partitions for the deployment month

---

## G. Observability (P2)

### G1. No Metrics or Tracing Instrumentation

**Severity:** P2 — blind in production

**Evidence:**
- Zero `telemetry.StartSpan` calls in the entire codebase
- Zero `telemetry.IncrementCounter` calls
- Zero `telemetry.RecordDuration` calls
- Frame provides OpenTelemetry integration via `telemetry` package but it is unused
- `config.ConfigurationDefault` includes `OpenTelemetryDisable` and `OpenTelemetryTraceRatio` but no custom metrics are defined

**Impact:** In production:
- No request latency visibility — cannot detect slow queries or degraded DNS API calls
- No error rate dashboards — cannot detect rising failure rates
- No queue lag visibility — cannot detect NATS consumer falling behind
- No warmup quota utilization — cannot see how close IPs are to daily limits
- No reputation trend alerting — cannot proactively detect reputation degradation

**Fix:**

Add instrumentation in phases:

**Phase 1 — Critical metrics (counters + histograms):**

| Metric | Location | Type |
|--------|----------|------|
| `policy_check_total` | `agent.go:PolicyCheck` | Counter (labels: action) |
| `policy_check_duration_ms` | `agent.go:PolicyCheck` | Histogram |
| `delivery_event_ingested_total` | `events/delivery_ingester.go` | Counter (labels: status) |
| `complaint_event_ingested_total` | `events/complaint_ingester.go` | Counter |
| `reputation_score` | `reputation/aggregator.go` | Gauge (labels: domain) |
| `policy_fired_total` | `policy/manager.go` | Counter (labels: policy_name, action_type) |
| `warmup_quota_current` | `warmup/manager.go:CheckQuota` | Gauge (labels: ip) |
| `dns_operation_total` | DNS adapter | Counter (labels: operation, status) |
| `dns_operation_duration_ms` | DNS adapter | Histogram |

**Phase 2 — Traces:**
- Add spans around DNS operations, database queries, policy evaluation, reputation computation
- Connect to Frame's OpenTelemetry exporter

**Files to change:**
- All handler methods — add duration recording
- All business managers — add counters for key operations
- All queue subscribers — add ingestion counters
- `config/config.go` — ensure OpenTelemetry config is surfaced

---

## H. Miscellaneous Issues

### H1. CreateDomain Does Not Rollback on Partial DNS Failure

**Severity:** P2 — domain in inconsistent state

**Evidence:**
- `business/domain/manager.go:106-132` — SPF, DKIM, DMARC DNS records published sequentially
- Each `CreateRecord` failure is logged but execution continues
- Domain transitions to `PENDING_VERIFICATION` regardless of DNS failures
- No rollback of previously created DNS records on failure

**Impact:** A domain may have DKIM published but no SPF, or SPF but no DMARC. The operator sees `PENDING_VERIFICATION` and calls `VerifyDomain`, which may partially pass. The domain state is confusing and requires manual DNS investigation.

**Fix:**

Option 1 (track what was published): Add fields tracking DNS publish status:
```go
type SendingDomain struct {
    // ...
    SPFPublished   bool
    DKIMPublished  bool
    DMARCPublished bool
}
```
Then `VerifyDomain` can report exactly which records are missing.

Option 2 (best-effort is fine): Add a `GetDomainHealth` enrichment that checks live DNS status and reports which records exist. Already partially implemented — just needs DNS live-check.

**Files to change:**
- `models/sending_domain.go` — add publish tracking fields (Option 1)
- `business/domain/manager.go` — set flags on success
- `handlers/deliverability.go:GetDomainHealth` — report per-record status

---

### H2. Reputation Aggregator Hardcodes SPFPassRate = 1.0

**Severity:** P2 — reputation score is inaccurate

**Evidence:**
- `business/reputation/aggregator.go:73` — `SPFPassRate: 1.0, // default until we have SPF pass rate data`
- `business/reputation/aggregator.go:87` — `SPFPassRate: 1.0,` in snapshot
- SPF pass rate data IS available in `dmarc_records.spf_result` but is never queried

**Impact:** SPF pass rate always contributes a perfect 10/10 to the reputation score (10% weight × 100 goodness). Domains with SPF failures are scored higher than they should be.

**Fix:**

Add `GetSPFPassRate` to `DMARCRecordRepository`:
```go
func (r *dmarcRecordRepository) GetSPFPassRate(ctx context.Context, domain string, since time.Time) (float64, error) {
    var result struct {
        Total  int64
        Passed int64
    }
    err := r.Pool().DB(ctx, true).Raw(`
        SELECT
            COALESCE(SUM(count), 0) AS total,
            COALESCE(SUM(count) FILTER (WHERE spf_result = 'pass'), 0) AS passed
        FROM dmarc_records
        WHERE domain = ? AND received_at >= ?`,
        domain, since,
    ).Scan(&result).Error
    // ... same pattern as GetDKIMPassRate
}
```

Then call it from `aggregator.go:ComputeAndStore`:
```go
spfPassRate, err := a.dmarcRecordRepo.GetSPFPassRate(ctx, domain, since)
if err != nil {
    spfPassRate = 1.0 // fallback
}
```

**Files to change:**
- `repository/dmarc_records.go` — add `GetSPFPassRate` to interface + implementation
- `business/reputation/aggregator.go:72-74,87` — use real SPF pass rate

---

### H3. Blocklist Integration is Dead Code

**Severity:** P2 — feature listed in architecture but non-functional

**Evidence:**
- `adapters/external/blocklist/checker.go` — fully implemented `CheckIP` function
- `business/reputation/scorer.go:36-46` — `BlocklistHits` included in scoring formula with 10% weight
- `business/reputation/aggregator.go:68-74` — `Signals.BlocklistHits` never populated (defaults to 0)
- No scheduler or caller invokes `blocklist.CheckIP` anywhere

**Impact:** Blocklist hits always contribute a perfect 10/10 to reputation score. An IP listed on Spamhaus gets the same blocklist score component as a clean IP.

**Fix:** Wire into the scheduler (F1) or into the reputation aggregator:

```go
// In aggregator.go:ComputeAndStore, add after DKIMPassRate:
blocklistHits := 0
if domain != "" {
    // Look up IPs associated with this domain's pool
    // For each IP, check blocklists
    results, err := blocklist.CheckIP(ctx, ip, blocklist.DefaultBlocklists)
    if err == nil {
        blocklistHits = len(blocklist.ListedOn(results))
    }
}
signals.BlocklistHits = blocklistHits
```

Or better: run blocklist checks on a schedule (F1) and store results in a `blocklist_status` table, then query during reputation computation.

**Files to change:**
- `business/reputation/aggregator.go` — query blocklist status
- New scheduler task (part of F1) — periodic IP checking

---

### H4. Google Postmaster Integration is Dead Code

**Severity:** P2 — feature listed in architecture but non-functional

**Evidence:**
- `adapters/external/postmaster/client.go` — fully implemented `GetDomainReputation`
- `config/config.go:28-29` — `GooglePostmasterClientID` and `GooglePostmasterClientSecret` defined
- No code instantiates `postmaster.Client` or calls `GetDomainReputation`
- `scorer.go:54` — `ExternalScore` weight is 5% but never populated

**Impact:** Google Postmaster Tools data (spam rate, IP reputation, domain reputation, auth success rates) is never ingested. The `ExternalScore` signal in reputation scoring is always 0.

**Fix:** Wire into the scheduler (F1):

1. Create `postmaster.Client` in `main.go` when credentials are configured
2. Schedule periodic polling (every `PostmasterPollIntervalMin`)
3. Feed results into reputation aggregator as `ExternalScore`

**Files to change:**
- `cmd/main.go` — instantiate postmaster client
- Scheduler (F1) — add postmaster polling task
- `business/reputation/aggregator.go` — accept and use external score

---

### H5. DMARC Webhook Response Formatting Bug

**Severity:** Low — cosmetic but confusing

**Evidence:**
- `handlers/router.go:71` — `w.Write([]byte("processed " + http.StatusText(count)))` treats `count` (int) as an HTTP status code
- `http.StatusText(3)` returns `""` (no status code 3), so response body is `"processed "`

**Fix:**
```go
w.Write([]byte(fmt.Sprintf("processed %d records", count)))
```

**Files to change:**
- `handlers/router.go:71`

---

## Summary Table

| ID | Severity | Theme | Issue | Status |
|----|----------|-------|-------|--------|
| A1 | P0 | Tenant | No tenant extraction from auth claims | **FIXED** |
| B1 | P0 | DNS | DNS zone is empty string | **FIXED** |
| C1 | P0 | Auth | Auth interceptors silently disabled | **FIXED** |
| C2 | P1 | Auth | Unauthenticated DMARC webhook | **FIXED** |
| D1 | P1 | Data | Delivery events not idempotent | **FIXED** |
| E1 | P1 | API | DMARC webhook no body size limit | **FIXED** |
| F1 | P1 | Ops | No scheduler for periodic operations | **FIXED** |
| A2 | P2 | Tenant | Policy cooldown is global not per-domain | **FIXED** |
| C3 | P2 | Auth | Agent API has no agent-specific auth | Deferred (defense-in-depth) |
| D2 | P2 | Data | No optimistic locking on updates | Deferred (verify Frame behavior) |
| D3 | P2 | Data | CycleDetector in-memory, not multi-replica safe | Deferred (accept per-replica) |
| E2 | P2 | API | No validation on policy conditions/actions JSON | **FIXED** |
| E3 | P2 | API | Health endpoint does not check dependencies | **FIXED** |
| F2 | P2 | Ops | No partition management | **FIXED** (in scheduler) |
| G1 | P2 | Obs | No metrics or tracing instrumentation | Deferred (post-MVP) |
| H1 | P2 | Domain | CreateDomain no rollback on partial DNS failure | **FIXED** |
| H2 | P2 | Rep | SPFPassRate hardcoded to 1.0 | **FIXED** |
| H3 | P2 | Rep | Blocklist integration is dead code | **FIXED** |
| H4 | P2 | Rep | Google Postmaster integration is dead code | Deferred (pending API access) |
| H5 | Low | API | DMARC webhook response formatting bug | **FIXED** |

---

## Fixes Applied

### Session 1 (2026-02-18) — 3 fixes

| Issue | Fix | File |
|-------|-----|------|
| PolicyDecision.FiredAt never set | Added `FiredAt: time.Now()` | `business/policy/actions.go:77` |
| Warmup quota keys never expire | Added `Exists` check + `Set` with 48h TTL | `business/warmup/manager.go:87-91` |
| Reputation oldScore race | Moved `GetLatestByDomain` before `Create` | `business/reputation/aggregator.go:91-97` |

### Session 2 (2026-03-01) — 16 fixes

| ID | Fix | Files Changed |
|----|-----|---------------|
| A1 | Added `requireTenantID()` helper extracting tenant from JWT claims; applied to `CreateDomain`, `ListDomains`, `CreateWarmupPlan`, `ListPolicies`, `ListIPPools`, `ListNodes` | `handlers/deliverability.go` |
| B1 | Added `DNSZone` config field; log warning when Cloudflare configured but zone empty | `config/config.go`, `cmd/main.go` |
| C1 | Changed `setupInterceptors` to return error; service fatals on auth failure unless `ALLOW_INSECURE=true` | `config/config.go`, `cmd/main.go` |
| C2 | Added HMAC-SHA256 signature verification on DMARC webhook via `X-Signature` header + `WEBHOOK_SECRET` config | `config/config.go`, `handlers/router.go` |
| D1 | Added `CreateOrIgnore` with `ON CONFLICT DO NOTHING`; unique index on `(mta_node_id, queue_id, timestamp)` | `repository/delivery_events.go`, `migrations/0001/20260218_initial_schema.sql`, `events/delivery_ingester.go`, `handlers/agent.go`, `business/reputation/aggregator.go` |
| E1 | Added `io.LimitReader` with 10MB cap on webhook body | `handlers/router.go` |
| F1 | Created full scheduler with 5 periodic tasks: DKIM rotation (6h), blocklist check (configurable), partition creation (24h), stale node detection (5m), warmup advancement (24h) | `business/scheduler/scheduler.go`, `cmd/main.go` |
| A2 | Replaced global `LastFired` with per-(policy, domain) Valkey keys with TTL-based cooldown | `business/policy/manager.go` |
| E2 | Added `validatePolicyJSON()` validating conditions/actions structure at creation time | `handlers/deliverability.go` |
| E3 | Health endpoint now checks database connectivity via `sql.DB.Ping`; returns JSON with component status | `handlers/router.go`, `cmd/main.go` |
| F2 | Monthly partition creation for 5 telemetry tables included in scheduler | `business/scheduler/scheduler.go` |
| H1 | DNS failures tracked per-record; domain state set to `DNS_ERROR` on any publish failure | `business/domain/manager.go` |
| H2 | Added `GetSPFPassRate` to `DMARCRecordRepository`; aggregator queries real data with fallback to 1.0 | `repository/dmarc_records.go`, `business/reputation/aggregator.go` |
| H3 | Aggregator looks up IPs via `GetDistinctIPsByDomain` and runs DNSBL checks; `BlocklistHits` wired into scorer | `repository/delivery_events.go`, `business/reputation/aggregator.go` |
| H5 | Fixed response to `fmt.Fprintf(w, "processed %d records", count)` | `handlers/router.go` |
| — | Suppress action now wires to `SuppressionRepository`; checks idempotency, creates suppression with reason/source | `business/policy/actions.go`, `cmd/main.go` |

---

## Remaining Deferred Items

| ID | Severity | Issue | Rationale for Deferral |
|----|----------|-------|------------------------|
| C3 | P2 | Agent API has no agent-specific auth | Defense-in-depth; current Connect interceptors provide baseline auth. Agent-specific mTLS or API keys are a post-MVP improvement. |
| D2 | P2 | No optimistic locking verification | Frame's `BaseRepository.Update` includes `WHERE version = ?` check. Callers should verify `RowsAffected == 0` for conflicts. Needs empirical verification. |
| D3 | P2 | CycleDetector in-memory only | Acceptable for single-replica deployments. For multi-replica, set `maxHits=1` to compensate. Valkey-based upgrade is post-MVP. |
| G1 | P2 | No metrics or tracing | Frame provides OpenTelemetry integration. Custom metrics (policy_fired_total, reputation_score gauge, etc.) should be added post-MVP. |
| H4 | P2 | Google Postmaster integration dead code | Google Postmaster v2 removed IP/domain reputation endpoints (Oct 2025). Awaiting v3 API or alternative data source. |
