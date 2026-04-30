# Glossary

Domain vocabulary used across `fort` and its docs. Where a term is implemented in code, the source file is given.

## Email authentication

| Term | Meaning |
|---|---|
| **DKIM** (DomainKeys Identified Mail) | Cryptographic per-message authentication via DNS-published public keys. RFC 6376. |
| **DKIM selector** | Identifier for one DKIM key. fort uses date-format selectors `s{YYYYMMDD}`. See `pkg/dkim/generate.go:GenerateSelector`. |
| **DKIM rotation** | Replacing an active key with a new one. Lifecycle: `GENERATED → PROPAGATING → ACTIVE → RETIRING → RETIRED` (`REVOKED` for emergencies). |
| **SPF** (Sender Policy Framework) | DNS TXT record authorizing IPs/hosts to send mail from a domain. RFC 7208. |
| **SPF lookup count** | Number of DNS-resolving mechanisms a record triggers (`include`, `a`, `mx`, `exists`, `redirect`, `ptr`). RFC 7208 hard limit is 10. See `pkg/spf/builder.go:CountLookups`. |
| **DMARC** | Policy framework binding SPF/DKIM authentication to alignment rules + reporting. RFC 7489. |
| **DMARC policy** | One of `none` / `quarantine` / `reject`. fort tracks current policy and progression criteria. |
| **DMARC pct** | Percentage of non-aligned mail to which the policy applies (graduated rollout). |
| **DMARC aggregate report (RUA)** | XML report aggregated per-source-IP, sent by receivers daily. Parsed in `pkg/dmarc/parser.go`. |
| **DMARC alignment** | DKIM/SPF identifier matches the From: domain. Required for DMARC pass. |

## Reputation & feedback

| Term | Meaning |
|---|---|
| **Reputation score** | Composite 0–100 health metric. See `apps/control-plane/service/business/reputation/scorer.go:ComputeScore`. |
| **Reputation band** | Coarse classification of a score. **Code thresholds (current):** `excellent ≥ 90`, `good ≥ 75`, `fair ≥ 50`, `poor ≥ 25`, else `critical`. (Note: the proto `ReputationBand` enum uses `BAD` rather than `POOR`; the code path returns `"poor"`.) |
| **Bounce rate** | Hard + soft bounces ÷ total sends. Score weight 0.25. |
| **Deferral rate** | Temporary failures (4xx) ÷ total sends. Score weight 0.10. |
| **Complaint rate** | FBL complaints ÷ total sends. Score weight 0.25. |
| **DKIM pass rate** | Fraction of messages that authenticated DKIM, from DMARC reports. Score weight 0.15. |
| **SPF pass rate** | Same, for SPF. Score weight 0.10. |
| **Blocklist hits** | Count of DNSBLs an IP appears on. Score weight 0.10. Penalties: 0 hits → 100, 1 → 50, 2 → 25, 3+ → 0. |
| **External score** | 0–100 normalized score from sources like Google Postmaster. Score weight 0.05. |
| **EMA** (Exponential Moving Average) | Smoothing applied to score history so transient blips don't dominate. See `business/reputation/ema.go`. |
| **FBL** (Feedback Loop) | ISP channel that reports recipients flagging mail as spam. |
| **ARF** (Abuse Reporting Format, RFC 5965) | Standardized multipart/report email format for FBL complaints. Parsed in `pkg/arf/parser.go`. |
| **SNDS** (Microsoft Smart Network Data Services) | IP reputation feed from Microsoft. (Integration is a planned external source.) |
| **Google Postmaster Tools** | Google's reputation API. Adapter at `adapters/external/postmaster/client.go`. |
| **DNSBL** | DNS-based blocklist (Spamhaus, Barracuda, SpamCop, SORBS). Lookup at `adapters/external/blocklist/checker.go`. |

## Traffic management

| Term | Meaning |
|---|---|
| **IP pool** | Named group of sending IPs sharing a reputation context and warmup state. |
| **Warmup plan** | Per-(pool, domain) schedule of daily volume increases per ISP. See `business/warmup/manager.go`. |
| **Warmup day** | Current step in a plan; advancement is gated by health metrics. |
| **Warmup quota** | Daily send limit to a given ISP from a given pool. Enforced via Valkey atomic counters. |
| **Warmup gate** | Health requirement (e.g. deferral < 5%, bounce < 2%) that must hold before advancing a day. |
| **ISP classifier** | Maps recipient domain → ISP bucket. See `pkg/isp/classify.go`. |
| **Policy** | Operator-declared rule of `condition → action[]`. Stored in `policies` table. |
| **Policy cooldown** | Per-(policy, domain) minimum interval between fires. Stored in Valkey. |
| **Cycle detector** | Guard that halts a policy after N fires within a window (default 3 in 5 minutes). See `business/policy/cycle_detector.go`. |
| **Suppression** | List of recipient addresses to skip (hard bounces, complaints). |
| **Throttle action** | Reduce sending rate for a window. |
| **Pause domain / pool** | Halt sends from a domain or IP pool until resumed. |

## Control-plane architecture

| Term | Meaning |
|---|---|
| **Control plane** | The central service in `apps/control-plane`. Stores state, decides policy, talks to adapters. Does not deliver mail itself. |
| **Agent** | The sidecar in `apps/agent` that runs next to a Postfix host and translates between Postfix's TCP protocols and the control-plane RPCs. |
| **MTA adapter** | Conceptual layer for plugging in different MTAs. Today: Postfix (via agent), Haraka (via plugin). |
| **DNS adapter** | Backend for publishing DNS records. Interface in `adapters/dns/interface.go`. Real backend: Cloudflare. Test backend: `fake`. |
| **Sidecar** | Process running on the same host as the MTA, communicating over local TCP. The agent is a sidecar. |
| **Policy delegation** | Postfix asks the agent (then the control plane) "should I accept this?" via Postfix's policy delegation TCP protocol. Agent endpoint default `:10025`. |
| **Transport map** | TCP-table protocol Postfix uses to look up next-hop per recipient domain. Agent endpoint default `:10026`. |
| **Heartbeat** | Periodic `NodeHeartbeat` RPC from agent → control plane (default every 30s). |

## Data & infrastructure

| Term | Meaning |
|---|---|
| **Tenant** | Customer / organization. All persisted entities are scoped by `tenant_id`. |
| **BaseModel** | Frame framework's embedded struct providing `ID`, `CreatedAt`, `ModifiedAt`, `DeletedAt`, `TenantID`, `PartitionID`, `AccessID`, `Version`. |
| **Telemetry** | Time-series of delivery signals (delivery events, complaints, DMARC records). Partitioned monthly. |
| **Delivery event** | One outbound attempt's result (sent / deferred / bounced / expired). Schema in `models/telemetry.go` and `repository/delivery_events.go`. |
| **Complaint event** | FBL complaint with source IP and (when known) campaign / message. |
| **Reputation snapshot** | A single (entity, timestamp) score record. Persisted, not just derived on read. |
| **Policy decision** | Audit row written every time a policy fires: trigger, action taken, affected entity, context. |
| **Partition** | Postgres time-range partition of telemetry tables. Created monthly by the scheduler. |
| **Frame** | The Antinvestor Go framework (`github.com/pitabwire/frame`) providing config loading, datastore manager, cache manager, work manager, events manager, OIDC interceptors. |
| **Connect RPC** | The HTTP/2 + Protobuf RPC framework used. Generated client/server live under `gen/go/.../*connect/`. |
| **Valkey** | Open-source Redis fork. Used for short-TTL state: warmup counters, policy cooldowns, evaluator cache. |
| **NATS JetStream** | Durable persistent queue used for delivery events, DMARC reports, complaints, reputation signals. |

## Operational

| Term | Meaning |
|---|---|
| **Graceful degradation** | If the control plane is unreachable, MTAs keep delivering using last-known-good config and Postfix's `DUNNO` default. |
| **Eventual consistency** | Reputation signals lag 24–72 hours (DMARC especially). Don't alarm on short gaps. |
| **DNS propagation** | Delay (minutes to hours) before a published DNS record is visible everywhere. fort verifies via multiple resolvers in `pkg/dnsutil/checker.go`. |
| **Idempotency** | A repeated request produces the same result. fort uses unique indexes + `ON CONFLICT DO NOTHING` for delivery event ingestion. |
| **Mail ingress token** | Shared secret (`MAIL_INGRESS_TOKEN`) accepted via `X-Ingress-Token` header for MTA-side mail submission, as an alternative to user auth. |
| **Webhook secret** | HMAC-SHA256 key (`WEBHOOK_SECRET`) used to authenticate `/webhooks/dmarc-report` payloads. |
