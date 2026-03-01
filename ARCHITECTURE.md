# Stawi Email — Deliverability Control Plane Architecture

> **Status:** Proposed | **Date:** 2026-02-17 | **Author:** Architecture Review

## Table of Contents

1. [System Identity](#1-system-identity)
2. [Architecture Principles](#2-architecture-principles)
3. [System Context](#3-system-context)
4. [Domain Model](#4-domain-model)
5. [Subsystem Architecture](#5-subsystem-architecture)
6. [Data Architecture](#6-data-architecture)
7. [Edge Cases & Pain Points](#7-edge-cases--pain-points)
8. [Integration Protocols](#8-integration-protocols)
9. [Policy Engine Design](#9-policy-engine-design)
10. [Deployment Architecture](#10-deployment-architecture)
11. [MVP Phasing](#11-mvp-phasing)
12. [ADRs](#12-architecture-decision-records)

---

## 1. System Identity

### What This Is

A **control plane and policy engine** for email delivery infrastructure. It does not send email. It governs how email is sent by managing sender identity, reputation, compliance, and traffic behavior across heterogeneous MTA fleets.

### Mental Model

```
Kubernetes is to containers
  as
Stawi Email is to email delivery infrastructure
```

### What It Controls

| Dimension         | Examples                                          |
|-------------------|---------------------------------------------------|
| Identity          | DKIM selectors, SPF records, DMARC policies       |
| Reputation        | IP scores, domain health, complaint rates          |
| Traffic           | Per-ISP rate limits, warmup schedules, pool routing|
| Compliance        | FBL processing, suppression, abuse response        |
| Infrastructure    | MTA fleet behavior, queue health, connection mgmt  |

---

## 2. Architecture Principles

1. **API-first, UI-second** — Every operation is an API call. The UI is an operator console.
2. **Graceful degradation** — If the control plane is down, MTAs continue with last-known-good config. Never become a single point of failure for mail flow.
3. **Eventual consistency** — Reputation is inherently lagging. Design for signals, not truths.
4. **Adapter pattern** — Every external system (MTA, DNS, ISP) is behind an adapter interface. No vendor lock-in.
5. **Policy over procedure** — Operators declare desired state; the engine reconciles.
6. **Audit everything** — Every policy decision, config change, and reputation signal is logged with timestamps and causality.

---

## 3. System Context

### C4 Context Diagram

```
                    ┌─────────────────────┐
                    │     Operators /      │
                    │     API Consumers    │
                    └──────────┬──────────┘
                               │ Connect RPC / REST
                               ▼
              ┌────────────────────────────────┐
              │                                │
              │   STAWI EMAIL CONTROL PLANE    │
              │                                │
              │  ┌──────────┐  ┌───────────┐   │
              │  │ Policy   │  │ Reputation │   │
              │  │ Engine   │  │ Aggregator │   │
              │  └──────────┘  └───────────┘   │
              │  ┌──────────┐  ┌───────────┐   │
              │  │ Identity │  │ Feedback   │   │
              │  │ Manager  │  │ Processor  │   │
              │  └──────────┘  └───────────┘   │
              │  ┌──────────┐  ┌───────────┐   │
              │  │ MTA      │  │ Warmup     │   │
              │  │ Adapters │  │ Scheduler  │   │
              │  └──────────┘  └───────────┘   │
              │                                │
              └──┬──────┬──────┬──────┬────────┘
                 │      │      │      │
        ┌────────▼┐  ┌──▼───┐ ┌▼────┐ ┌▼──────────────┐
        │  MTA    │  │ DNS  │ │ ISP │ │ Antinvestor   │
        │  Fleet  │  │ APIs │ │ FBL │ │ Notification  │
        │         │  │      │ │     │ │ Service       │
        │Postfix  │  │CF    │ │Gmail│ │               │
        │Haraka   │  │R53   │ │MSFT │ │               │
        │PowerMTA │  │Azure │ │Yahoo│ │               │
        │Postal   │  │      │ │     │ │               │
        └─────────┘  └──────┘ └─────┘ └───────────────┘
```

### Integration with Antinvestor Ecosystem

Stawi Email integrates as a peer service in the antinvestor platform:

```
┌─────────────────────────────────────────────────┐
│              Antinvestor Platform                │
│                                                 │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │ Profile  │  │ Settings │  │ Notif.   │      │
│  │ Service  │  │ Service  │  │ Service  │      │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘      │
│       │              │              │            │
│       └──────────────┼──────────────┘            │
│                      │                           │
│              ┌───────▼───────┐                   │
│              │ Stawi Email   │                   │
│              │ Deliverability│                   │
│              │ Control Plane │                   │
│              └───────────────┘                   │
└─────────────────────────────────────────────────┘
```

- **Notification Service** — Stawi Email provides delivery intelligence; notifications flow through it
- **Profile Service** — Sender identity and contact resolution
- **Settings Service** — Per-tenant delivery configuration and preferences
- **Common types** — Uses `common.v1` for STATE, STATUS, ContactLink, SearchRequest, PageCursor

---

## 4. Domain Model

### Core Entities

```
┌─────────────────────────────────────────────────────────┐
│                     TENANT (Organization)                │
│  id, name, state, plan                                  │
│                                                         │
│  ┌──────────────┐     ┌──────────────┐                  │
│  │ SendingDomain│────<│  IPPool      │                  │
│  │              │     │              │                  │
│  │ domain       │     │ name         │                  │
│  │ spf_record   │     │ purpose      │                  │
│  │ dmarc_policy │     │ warmup_state │                  │
│  │ dmarc_pct    │     │              │                  │
│  │ verified     │     │ ┌──────────┐ │                  │
│  │              │     │ │ IPAddress│ │                  │
│  │ ┌──────────┐ │     │ │          │ │                  │
│  │ │DKIMKey   │ │     │ │ ip       │ │                  │
│  │ │          │ │     │ │ ptr      │ │                  │
│  │ │ selector │ │     │ │ state    │ │                  │
│  │ │ algorithm│ │     │ │ warmup_  │ │                  │
│  │ │ state    │ │     │ │   day    │ │                  │
│  │ │ created  │ │     │ └──────────┘ │                  │
│  │ │ retired  │ │     └──────────────┘                  │
│  │ └──────────┘ │                                       │
│  └──────────────┘                                       │
│                                                         │
│  ┌──────────────┐     ┌──────────────┐                  │
│  │ Policy       │     │ WarmupPlan   │                  │
│  │              │     │              │                  │
│  │ name         │     │ ip_pool      │                  │
│  │ conditions   │     │ domain       │                  │
│  │ actions      │     │ isp_schedules│                  │
│  │ priority     │     │ current_day  │                  │
│  │ enabled      │     │ state        │                  │
│  └──────────────┘     └──────────────┘                  │
│                                                         │
│  ┌──────────────┐     ┌──────────────┐                  │
│  │ MTANode      │     │ DNSProvider  │                  │
│  │              │     │              │                  │
│  │ type         │     │ type (cf/r53)│                  │
│  │ host         │     │ credentials  │                  │
│  │ port         │     │ zones[]      │                  │
│  │ state        │     │              │                  │
│  │ ip_pools[]   │     │              │                  │
│  └──────────────┘     └──────────────┘                  │
└─────────────────────────────────────────────────────────┘
```

### Time-Series Entities (Telemetry)

```
┌────────────────────────────────────────────────────────┐
│ ReputationSignal                                       │
│   timestamp, domain, ip, source, score, raw_data       │
│                                                        │
│ DeliveryEvent                                          │
│   timestamp, mta_node, queue_id, recipient_domain,     │
│   ip, status (sent|deferred|bounced|expired),          │
│   dsn_code, dsn_class, response_text                   │
│                                                        │
│ ComplaintEvent                                         │
│   timestamp, domain, ip, campaign_id, recipient,       │
│   source_isp, feedback_type                            │
│                                                        │
│ DMARCRecord                                            │
│   report_id, reporter_org, date_range,                 │
│   source_ip, count, disposition,                       │
│   dkim_result, spf_result, selector                    │
│                                                        │
│ WarmupProgress                                         │
│   date, ip_pool, ip, isp, planned_volume,              │
│   actual_volume, deferral_rate, bounce_rate            │
│                                                        │
│ PolicyDecision                                         │
│   timestamp, policy_id, trigger, action,               │
│   affected_entity, context                             │
└────────────────────────────────────────────────────────┘
```

### State Machines

#### SendingDomain Lifecycle

```
CREATED ──verify──> PENDING_VERIFICATION ──dns_confirmed──> ACTIVE
   │                       │                                   │
   │                  ──timeout──> VERIFICATION_FAILED          │
   │                                                           │
   └──────────────────────────────────────── SUSPENDED ◄──policy──┘
                                                │
                                           ──resolve──> ACTIVE
```

#### DKIM Key Lifecycle

```
GENERATED ──publish_dns──> PROPAGATING ──confirmed──> ACTIVE
                                                        │
                                                   ──rotate──> RETIRING ──grace_period──> RETIRED
                                                                  │
                                                             ──emergency──> REVOKED
```

#### IP Warmup Lifecycle

```
NEW ──assign_plan──> WARMING ──complete──> WARM
                       │                     │
                  ──stall──> PAUSED       ──decay──> COOLING ──resume──> WARMING
                       │                                         │
                  ──resolve──> WARMING                   ──timeout──> NEW
```

#### DMARC Policy Progression

```
NONE ──healthy_30d──> QUARANTINE_10 ──healthy_14d──> QUARANTINE_100
                                                         │
                                              ──healthy_30d──> REJECT
                                                         │
                                                    ──regression──> QUARANTINE_100
```

---

## 5. Subsystem Architecture

### 5.1 MTA Adapter Layer

Each MTA type gets an adapter implementing a common interface.

```go
// Adapter interface — every MTA must implement this
type MTAAdapter interface {
    // Configuration control
    SetTransportRoute(ctx context.Context, domain string, route TransportRoute) error
    RemoveTransportRoute(ctx context.Context, domain string) error

    // Rate control
    SetRateLimit(ctx context.Context, pool string, domain string, limit RateLimit) error
    PauseDomain(ctx context.Context, domain string) error
    ResumeDomain(ctx context.Context, domain string) error
    PausePool(ctx context.Context, pool string) error
    ResumePool(ctx context.Context, pool string) error

    // Queue inspection
    GetQueueStats(ctx context.Context) (*QueueStats, error)
    GetQueueByDomain(ctx context.Context, domain string) (*DomainQueue, error)
    DrainQueue(ctx context.Context, pool string) error

    // Telemetry
    StreamDeliveryEvents(ctx context.Context) (<-chan DeliveryEvent, error)

    // Health
    Ping(ctx context.Context) error
    GetNodeInfo(ctx context.Context) (*NodeInfo, error)
}
```

#### Postfix Adapter

Runs as a **sidecar agent** alongside each Postfix instance:

```
┌─────────────────────────────────────────────┐
│              Postfix Host                    │
│                                             │
│  ┌─────────────┐    ┌───────────────────┐   │
│  │   Postfix   │◄──►│ Stawi Agent       │   │
│  │             │    │                   │   │
│  │  main.cf:   │    │ • TCP policy srv  │   │
│  │  policy_svc │    │   (:9998)         │   │
│  │  transport  │    │ • TCP transport   │   │
│  │  _maps=tcp  │    │   map (:3000)     │   │
│  │             │    │ • Log tailer      │   │
│  │             │    │ • Queue inspector │   │
│  │             │    │   (postqueue -j)  │   │
│  │             │    │ • gRPC upstream   │   │
│  │             │    │   to control plane│   │
│  └─────────────┘    └───────────────────┘   │
└─────────────────────────────────────────────┘
```

**Policy Delegation Server** (TCP :9998):
- Receives `name=value\n` pairs from Postfix
- Checks: sender domain state, IP pool limits, per-ISP rate caps, warmup quotas
- Returns: `DUNNO` (allow), `DEFER` (throttle), `REJECT` (block)
- **Critical edge case**: Default action on control plane unreachable = `DUNNO` (never block mail because control plane is down)
- Timeout: 10s max — Postfix blocks delivery during policy check

**TCP Transport Map** (TCP :3000):
- Receives: `get <recipient_domain>\n`
- Returns: `200 smtp:[pool_ip]:25` for routing decisions
- Enables per-recipient-domain IP pool assignment
- **Edge case**: Must respond within 100s or Postfix uses default transport

**Log Tailer**:
- Streams `/var/log/mail.log` via inotify
- Parses: queue_id, recipient, relay, DSN code, status, delay breakdown
- Classifies: hard_bounce (5xx), soft_bounce (4xx), delivered (2xx), expired
- Forwards to control plane via NATS

**Queue Inspector**:
- Periodic `postqueue -j` (JSON output, Postfix 3.1+)
- Reports: queue depth by domain, deferred count, hold count
- **Edge case**: Large queues (>100K) — paginate inspection, sample don't scan

#### Haraka Adapter

Runs as a **Haraka plugin** (JavaScript):

```
┌─────────────────────────────────────────────┐
│              Haraka Process                  │
│                                             │
│  ┌─────────────────────────────────────┐    │
│  │  stawi-deliverability plugin        │    │
│  │                                     │    │
│  │  hook_get_mx:                       │    │
│  │    → query control plane for route  │    │
│  │    → return {exchange, bind, port}  │    │
│  │                                     │    │
│  │  hook_delivered:                    │    │
│  │    → report success event           │    │
│  │                                     │    │
│  │  hook_deferred:                     │    │
│  │    → report deferral event          │    │
│  │    → check if throttle needed       │    │
│  │                                     │    │
│  │  hook_bounce:                       │    │
│  │    → classify bounce                │    │
│  │    → report bounce event            │    │
│  │                                     │    │
│  │  hook_mail (MAIL FROM):             │    │
│  │    → validate sender domain active  │    │
│  │    → check warmup quota             │    │
│  └─────────────────────────────────────┘    │
└─────────────────────────────────────────────┘
```

**Key Haraka-specific concerns:**
- `hook_get_mx` is the primary routing control — return `{exchange, bind, bind_helo}` for IP pool selection
- Set `always_split: true` in outbound config for per-recipient routing
- Set `pool_timeout: 0` when using dynamic `get_mx` routing
- Plugin communicates with control plane via HTTP/gRPC (not TCP tables)
- **Edge case**: If control plane unreachable, cache last-known routes locally with TTL

### 5.2 DNS & Identity Manager

```
┌──────────────────────────────────────────────┐
│           Identity Manager                    │
│                                              │
│  ┌────────────────┐  ┌────────────────────┐  │
│  │ DKIM Manager   │  │ SPF Manager        │  │
│  │                │  │                    │  │
│  │ • generate key │  │ • compose record   │  │
│  │ • stage rotate │  │ • check 10-lookup  │  │
│  │ • verify prop. │  │ • flatten if needed│  │
│  │ • retire old   │  │ • validate align.  │  │
│  └────────────────┘  └────────────────────┘  │
│                                              │
│  ┌────────────────┐  ┌────────────────────┐  │
│  │ DMARC Manager  │  │ DNS Adapter Layer  │  │
│  │                │  │                    │  │
│  │ • policy prog. │  │ • Cloudflare       │  │
│  │ • alignment    │  │ • Route53          │  │
│  │ • rua config   │  │ • Azure DNS        │  │
│  │ • pct stepping │  │ • BIND (RFC2136)   │  │
│  └────────────────┘  └────────────────────┘  │
└──────────────────────────────────────────────┘
```

#### DNS Adapter Interface

```go
type DNSAdapter interface {
    // Record management
    CreateRecord(ctx context.Context, zone string, record DNSRecord) error
    UpdateRecord(ctx context.Context, zone string, record DNSRecord) error
    DeleteRecord(ctx context.Context, zone string, name string, recordType string) error
    GetRecord(ctx context.Context, zone string, name string, recordType string) (*DNSRecord, error)
    ListRecords(ctx context.Context, zone string) ([]DNSRecord, error)

    // TTL management
    SetTTL(ctx context.Context, zone string, name string, ttl int) error

    // Verification
    VerifyPropagation(ctx context.Context, fqdn string, expectedValue string) (bool, error)

    // Zone info
    ListZones(ctx context.Context) ([]Zone, error)
}
```

#### DKIM Rotation State Machine (Automated)

```
                     ┌─────────────────────────────────────────────┐
                     │          DKIM Rotation Orchestrator          │
                     └─────────────────────────────────────────────┘

Day -7:  Lower old selector TTL to 300s
           │
Day -2:  Generate new key pair (RSA-2048 or Ed25519)
         Publish new selector to DNS
           │
Day -1:  Verify propagation from multiple vantage points
         ╔══════════════════════════════════════════════════╗
         ║  EDGE CASE: Propagation check MUST query from   ║
         ║  multiple resolvers (Google 8.8.8.8, CF 1.1.1.1,║
         ║  local). Some ISPs cache aggressively.          ║
         ║  Retry with backoff. Do NOT proceed if any      ║
         ║  vantage point fails.                           ║
         ╚══════════════════════════════════════════════════╝
           │
Day 0:   Configure MTA to dual-sign (old + new selector)
         ╔══════════════════════════════════════════════════╗
         ║  EDGE CASE: Dual-signing period is critical.    ║
         ║  Messages in deferred queues may be re-signed   ║
         ║  with new key but original sig used old.        ║
         ║  Both keys MUST be in DNS simultaneously.       ║
         ╚══════════════════════════════════════════════════╝
           │
Day +1:  Switch to new-only signing
         Monitor DMARC reports for pass/fail rates on new selector
           │
Day +7:  Verify no DKIM failures on new selector in DMARC data
         ╔══════════════════════════════════════════════════╗
         ║  EDGE CASE: Some DMARC reporters lag by 48-72h. ║
         ║  Grace period must account for this latency.     ║
         ║  Check reports from ALL major ISPs, not just one.║
         ╚══════════════════════════════════════════════════╝
           │
Day +14: Remove old selector from DNS (or publish p= empty to revoke)
         Destroy old private key
         Restore DNS TTLs to normal
```

#### SPF Record Management

```
┌──────────────────────────────────────────────────────┐
│                   SPF Manager                         │
│                                                      │
│  Rules:                                              │
│  1. Count all lookup-generating mechanisms:           │
│     include, a, mx, ptr (deprecated), exists,        │
│     redirect                                         │
│  2. HARD LIMIT: ≤ 10 total (RFC 7208)               │
│  3. Void lookup limit: ≤ 2 (NXDOMAIN responses)     │
│  4. Each include: chains recursively share the        │
│     same 10-lookup budget                            │
│                                                      │
│  Strategy (in priority order):                        │
│                                                      │
│  A. Subdomain isolation (PREFERRED)                  │
│     marketing.example.com → own SPF (10 lookups)     │
│     tx.example.com        → own SPF (10 lookups)     │
│     support.example.com   → own SPF (10 lookups)     │
│     Each subdomain gets a fresh 10-lookup budget.    │
│                                                      │
│  B. Direct IP references                             │
│     Replace include:provider with ip4:/ip6:           │
│     Only for IPs you control (stable addresses).     │
│                                                      │
│  C. SPF macro flattening (LAST RESORT)               │
│     Resolve includes → ip4/ip6 blocks                │
│     ╔════════════════════════════════════════════╗    │
│     ║  WARNING: Flattened records go stale when  ║    │
│     ║  providers change IPs. Must re-resolve on  ║    │
│     ║  schedule (daily) and alert on changes.    ║    │
│     ║  Track provider IP ranges via their SPF    ║    │
│     ║  records. Diff on each run.                ║    │
│     ╚════════════════════════════════════════════╝    │
│                                                      │
│  Validation:                                         │
│  • Before publishing: walk the SPF tree, count       │
│    lookups, reject if > 10                           │
│  • After publishing: verify via external DNS query   │
│  • Periodic: re-walk and alert if providers added    │
│    new includes that push over limit                 │
└──────────────────────────────────────────────────────┘
```

#### DMARC Policy Progression

```go
// DMARC progression is NOT automatic — requires health gates
type DMARCProgression struct {
    CurrentPolicy   string  // none, quarantine, reject
    CurrentPct      int     // 0-100
    SPFPassRate     float64 // must be > 98% to progress
    DKIMPassRate    float64 // must be > 98% to progress
    ComplaintRate   float64 // must be < 0.1% to progress
    DaysAtLevel     int     // minimum days before progression
}

// Progression gates:
// none → quarantine(10%):  SPF>98%, DKIM>98%, complaints<0.1%, 30 days
// quarantine(10%) → quarantine(50%):  same gates, 14 days
// quarantine(50%) → quarantine(100%): same gates, 14 days
// quarantine(100%) → reject: same gates, 30 days
//
// REGRESSION triggers (any of):
//   SPF pass rate drops below 95%
//   DKIM pass rate drops below 95%
//   Complaint rate exceeds 0.2%
//   → Step back one level, alert operator
```

### 5.3 Feedback Ingestion Pipeline

```
┌──────────────────────────────────────────────────────────┐
│                 Feedback Ingestion                        │
│                                                          │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────────┐  │
│  │ DMARC RUA   │  │ ISP FBL      │  │ Google         │  │
│  │ Receiver    │  │ Receiver     │  │ Postmaster     │  │
│  │             │  │              │  │ Poller         │  │
│  │ • IMAP/POP  │  │ • IMAP/POP   │  │                │  │
│  │ • Extract   │  │ • ARF parse  │  │ • OAuth2       │  │
│  │   .gz/.zip  │  │ • Normalize  │  │ • v2 API       │  │
│  │ • Parse XML │  │              │  │ • domainStats  │  │
│  │ • Normalize │  │ ┌──────────┐ │  │   .query       │  │
│  │             │  │ │ Gmail:   │ │  │ • compliance   │  │
│  │             │  │ │ No ARF!  │ │  │   Status       │  │
│  │             │  │ │ Use GPT  │ │  │                │  │
│  │             │  │ │ API +    │ │  │ ╔════════════╗ │  │
│  │             │  │ │ Feedback │ │  │ ║ NOTE: v2   ║ │  │
│  │             │  │ │ -ID hdr  │ │  │ ║ removed IP ║ │  │
│  │             │  │ └──────────┘ │  │ ║ and domain ║ │  │
│  │             │  │              │  │ ║ reputation ║ │  │
│  │             │  │ ┌──────────┐ │  │ ║ endpoints  ║ │  │
│  │             │  │ │ Yahoo:   │ │  │ ╚════════════╝ │  │
│  │             │  │ │ ARF via  │ │  │                │  │
│  │             │  │ │ DKIM sig │ │  └────────────────┘  │
│  │             │  │ └──────────┘ │                      │
│  │             │  │              │  ┌────────────────┐  │
│  │             │  │ ┌──────────┐ │  │ Outlook SNDS   │  │
│  │             │  │ │ MSFT:    │ │  │ Poller         │  │
│  │             │  │ │ ARF via  │ │  │                │  │
│  │             │  │ │ JMRP +   │ │  │ • IP reputation│  │
│  │             │  │ │ SNDS     │ │  │ • Trap hits    │  │
│  │             │  │ └──────────┘ │  │ • Sample msgs  │  │
│  └─────────────┘  └──────────────┘  └────────────────┘  │
│         │                │                  │            │
│         ▼                ▼                  ▼            │
│  ┌──────────────────────────────────────────────────┐   │
│  │         Normalized Signal Store (NATS)            │   │
│  │                                                   │   │
│  │  topic: signals.dmarc                             │   │
│  │  topic: signals.complaint                         │   │
│  │  topic: signals.reputation                        │   │
│  │  topic: signals.blocklist                         │   │
│  └──────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────┘
```

**Edge cases in feedback ingestion:**

| Source | Edge Case | Mitigation |
|--------|-----------|------------|
| DMARC RUA | Reports arrive 24-72h late; some ISPs send weekly | Watermark timestamps; don't alarm on gaps < 72h |
| DMARC RUA | Reports compressed as .gz or .zip (inconsistent) | Try both decompression methods; handle nested zips |
| DMARC RUA | Large reports (>10MB from high-volume senders) | Stream parse XML, don't load entirely in memory |
| DMARC RUA | Malformed XML from small ISPs | Lenient parser; log and skip unparseable records |
| Gmail FBL | No per-message complaints; only aggregate spam rate | Correlate via Feedback-ID header to campaign/tenant |
| Gmail Postmaster | v2 API removed IP/domain reputation endpoints | Derive reputation from spam rate + compliance signals |
| Yahoo FBL | Matches via DKIM — if you rotate selectors, re-register | Track FBL registrations per selector; auto-update on rotation |
| MSFT SNDS | Requires IP ownership verification | Automate re-verification when IPs change |
| Blocklists | Many exist; different query methods (DNSBL, HTTP) | Prioritize top 10: Spamhaus, Barracuda, SURBL, etc. |
| ARF parsing | Part 3 (original message) may be redacted | Extract what's available; correlate via Message-ID if present |

### 5.4 Reputation Aggregator

```
┌──────────────────────────────────────────────────────────┐
│              Reputation Aggregator                        │
│                                                          │
│  Subscribes to: signals.dmarc                            │
│                 signals.complaint                         │
│                 signals.reputation                        │
│                 signals.delivery (from MTA adapters)      │
│                 signals.blocklist                         │
│                                                          │
│  Computes per (domain, ip) tuple:                        │
│                                                          │
│  ┌──────────────────────────────────────────────────┐    │
│  │ Reputation Score (composite)                      │    │
│  │                                                   │    │
│  │  Component           Weight   Source               │    │
│  │  ─────────────────   ──────   ────────────────     │    │
│  │  Bounce rate         0.20     MTA delivery events  │    │
│  │  Deferral rate       0.15     MTA delivery events  │    │
│  │  Complaint rate      0.25     FBL + Postmaster     │    │
│  │  DKIM pass rate      0.10     DMARC reports        │    │
│  │  SPF pass rate       0.10     DMARC reports        │    │
│  │  Blocklist presence  0.15     DNSBL checks         │    │
│  │  Engagement proxy    0.05     (optional, if avail) │    │
│  │                                                   │    │
│  │  Score: 0-100                                     │    │
│  │  Bands: CRITICAL(0-20) BAD(20-40) FAIR(40-60)    │    │
│  │         GOOD(60-80) EXCELLENT(80-100)             │    │
│  └──────────────────────────────────────────────────┘    │
│                                                          │
│  Dimensions tracked independently:                       │
│  • Per sending domain                                    │
│  • Per IP address                                        │
│  • Per IP pool                                           │
│  • Per ISP (gmail, outlook, yahoo, other)                │
│  • Per DKIM selector                                     │
│                                                          │
│  ╔══════════════════════════════════════════════════════╗ │
│  ║ EDGE CASE: Reputation is LAGGING. A score computed  ║ │
│  ║ today reflects behavior from 1-3 days ago. The      ║ │
│  ║ policy engine must act on TRENDS, not point values. ║ │
│  ║                                                     ║ │
│  ║ Use exponential moving average (EMA) with           ║ │
│  ║ configurable decay factor. Recent signals weighted  ║ │
│  ║ more heavily. Window: 7-day EMA for alerting,       ║ │
│  ║ 30-day EMA for reputation score.                    ║ │
│  ╚══════════════════════════════════════════════════════╝ │
│                                                          │
│  Emits:                                                  │
│  • reputation.updated (domain, ip, new_score)            │
│  • reputation.threshold_crossed (domain, ip, direction)  │
│  • reputation.blocklist_hit (ip, list, action_needed)    │
└──────────────────────────────────────────────────────────┘
```

### 5.5 Warmup Scheduler

```
┌──────────────────────────────────────────────────────────┐
│                  Warmup Scheduler                         │
│                                                          │
│  A warmup plan is per (ip_pool, sending_domain, isp):    │
│                                                          │
│  Example plan:                                           │
│  ┌─────────────────────────────────────────────────┐     │
│  │  IP Pool: pool-a                                │     │
│  │  Domain:  marketing.example.com                 │     │
│  │                                                 │     │
│  │  Day │ Gmail  │ Outlook │ Yahoo  │ Other        │     │
│  │  ────┼────────┼─────────┼────────┼──────        │     │
│  │   1  │   100  │    50   │   50   │  200         │     │
│  │   2  │   300  │   150   │  150   │  500         │     │
│  │   3  │   800  │   400   │  400   │ 1000         │     │
│  │   4  │  2000  │  1000   │  800   │ 2000         │     │
│  │   5  │  5000  │  2500   │ 2000   │ 5000         │     │
│  │  ... │  ...   │  ...    │  ...   │  ...         │     │
│  │  30  │ 50000  │ 25000   │ 20000  │ 50000        │     │
│  └─────────────────────────────────────────────────┘     │
│                                                          │
│  Enforcement mechanism:                                   │
│  • Warmup quotas are checked in the MTA policy layer     │
│  • Policy server (Postfix) or hook_mail (Haraka) checks: │
│    "for this (pool, domain, isp), how many sent today?"  │
│  • If quota reached → DEFER (Postfix) or DENYSOFT        │
│                                                          │
│  Progression rules:                                       │
│  • Advance to next day only if:                          │
│    - Previous day's volume was ≥ 80% of target           │
│    - Deferral rate for that ISP was < 5%                 │
│    - Bounce rate was < 2%                                │
│    - No blocklist hits for that IP                       │
│                                                          │
│  ╔══════════════════════════════════════════════════════╗ │
│  ║ EDGE CASES:                                         ║ │
│  ║                                                     ║ │
│  ║ 1. ISP-specific throttling signals:                 ║ │
│  ║    Gmail returns 421 "try again later" when you     ║ │
│  ║    exceed their invisible rate limit. This is NOT   ║ │
│  ║    a bounce — it's a signal to slow down.           ║ │
│  ║    → Detect 421/450 responses → auto-reduce today's ║ │
│  ║      warmup target by 30% → do NOT advance day.     ║ │
│  ║                                                     ║ │
│  ║ 2. Weekend volume drop:                             ║ │
│  ║    If the customer doesn't have enough email to     ║ │
│  ║    fill the warmup quota, the day should not auto-  ║ │
│  ║    advance. Hold at current day.                    ║ │
│  ║                                                     ║ │
│  ║ 3. IP cooling:                                      ║ │
│  ║    If an IP goes unused for > 30 days, its warmup   ║ │
│  ║    state should decay. Not back to day 0, but back  ║ │
│  ║    by ~50% of days achieved. Reputation doesn't     ║ │
│  ║    disappear overnight but it does decay.           ║ │
│  ║                                                     ║ │
│  ║ 4. Shared IP pools (multi-tenant):                  ║ │
│  ║    Warmup quotas must be GLOBAL for the IP, not     ║ │
│  ║    per-tenant. Sum of all tenants' sends through    ║ │
│  ║    that IP must not exceed the warmup target.       ║ │
│  ║    → Track sends per IP across all tenants.         ║ │
│  ║    → Fair-share allocation per tenant within quota. ║ │
│  ╚══════════════════════════════════════════════════════╝ │
└──────────────────────────────────────────────────────────┘
```

---

## 6. Data Architecture

### PostgreSQL Schema Design

```sql
-- ============================================================
-- TENANT & CONFIGURATION
-- ============================================================

CREATE TABLE tenants (
    id          VARCHAR(40) PRIMARY KEY,
    name        VARCHAR(255) NOT NULL,
    state       VARCHAR(20) NOT NULL DEFAULT 'CREATED',
    plan        VARCHAR(50),
    properties  JSONB DEFAULT '{}',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at  TIMESTAMPTZ
);

CREATE TABLE dns_providers (
    id          VARCHAR(40) PRIMARY KEY,
    tenant_id   VARCHAR(40) NOT NULL REFERENCES tenants(id),
    type        VARCHAR(20) NOT NULL,  -- cloudflare, route53, azure, bind
    name        VARCHAR(255) NOT NULL,
    credentials JSONB NOT NULL,        -- encrypted at application layer
    zones       JSONB DEFAULT '[]',
    state       VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE mta_nodes (
    id          VARCHAR(40) PRIMARY KEY,
    tenant_id   VARCHAR(40) NOT NULL REFERENCES tenants(id),
    type        VARCHAR(20) NOT NULL,  -- postfix, haraka, powermta, postal
    hostname    VARCHAR(255) NOT NULL,
    agent_port  INT NOT NULL DEFAULT 9090,
    state       VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    last_seen   TIMESTAMPTZ,
    properties  JSONB DEFAULT '{}',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- SENDING IDENTITY
-- ============================================================

CREATE TABLE sending_domains (
    id              VARCHAR(40) PRIMARY KEY,
    tenant_id       VARCHAR(40) NOT NULL REFERENCES tenants(id),
    domain          VARCHAR(255) NOT NULL,
    state           VARCHAR(30) NOT NULL DEFAULT 'CREATED',
    -- SPF
    spf_record      TEXT,
    spf_lookup_count INT,
    spf_verified_at TIMESTAMPTZ,
    -- DMARC
    dmarc_policy    VARCHAR(20) DEFAULT 'none',  -- none, quarantine, reject
    dmarc_pct       INT DEFAULT 100,
    dmarc_rua       VARCHAR(255),
    dmarc_verified_at TIMESTAMPTZ,
    -- Metadata
    properties      JSONB DEFAULT '{}',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(tenant_id, domain)
);

CREATE TABLE dkim_keys (
    id              VARCHAR(40) PRIMARY KEY,
    domain_id       VARCHAR(40) NOT NULL REFERENCES sending_domains(id),
    selector        VARCHAR(63) NOT NULL,
    algorithm       VARCHAR(10) NOT NULL DEFAULT 'rsa',  -- rsa, ed25519
    key_size        INT DEFAULT 2048,
    public_key      TEXT NOT NULL,
    private_key_ref VARCHAR(255) NOT NULL,  -- reference to secret store, NEVER raw key
    state           VARCHAR(20) NOT NULL DEFAULT 'GENERATED',
    dns_published_at    TIMESTAMPTZ,
    dns_verified_at     TIMESTAMPTZ,
    activated_at        TIMESTAMPTZ,
    retirement_started  TIMESTAMPTZ,
    retired_at          TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(domain_id, selector)
);

-- ============================================================
-- IP MANAGEMENT
-- ============================================================

CREATE TABLE ip_pools (
    id          VARCHAR(40) PRIMARY KEY,
    tenant_id   VARCHAR(40) NOT NULL REFERENCES tenants(id),
    name        VARCHAR(255) NOT NULL,
    purpose     VARCHAR(50),  -- transactional, marketing, warmup
    state       VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    properties  JSONB DEFAULT '{}',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(tenant_id, name)
);

CREATE TABLE ip_addresses (
    id          VARCHAR(40) PRIMARY KEY,
    pool_id     VARCHAR(40) NOT NULL REFERENCES ip_pools(id),
    ip          INET NOT NULL,
    ptr_record  VARCHAR(255),
    state       VARCHAR(20) NOT NULL DEFAULT 'NEW',
    warmup_day  INT DEFAULT 0,
    warmup_state VARCHAR(20) DEFAULT 'NEW',  -- NEW, WARMING, PAUSED, WARM, COOLING
    last_used   TIMESTAMPTZ,
    properties  JSONB DEFAULT '{}',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(ip)
);

-- Maps sending domains to IP pools (many-to-many)
CREATE TABLE domain_pool_assignments (
    id          VARCHAR(40) PRIMARY KEY,
    domain_id   VARCHAR(40) NOT NULL REFERENCES sending_domains(id),
    pool_id     VARCHAR(40) NOT NULL REFERENCES ip_pools(id),
    priority    INT DEFAULT 0,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(domain_id, pool_id)
);

-- ============================================================
-- POLICY ENGINE
-- ============================================================

CREATE TABLE policies (
    id          VARCHAR(40) PRIMARY KEY,
    tenant_id   VARCHAR(40) NOT NULL REFERENCES tenants(id),
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    priority    INT NOT NULL DEFAULT 100,  -- lower = higher priority
    enabled     BOOLEAN NOT NULL DEFAULT true,
    conditions  JSONB NOT NULL,  -- structured condition tree
    actions     JSONB NOT NULL,  -- array of actions
    cooldown_seconds INT DEFAULT 0,  -- min time between firings
    last_fired  TIMESTAMPTZ,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- WARMUP PLANS
-- ============================================================

CREATE TABLE warmup_plans (
    id          VARCHAR(40) PRIMARY KEY,
    pool_id     VARCHAR(40) NOT NULL REFERENCES ip_pools(id),
    domain_id   VARCHAR(40) REFERENCES sending_domains(id),  -- nullable = all domains
    schedule    JSONB NOT NULL,  -- {gmail: [{day:1, limit:100}, ...], outlook: [...]}
    current_day INT DEFAULT 0,
    state       VARCHAR(20) DEFAULT 'PENDING',  -- PENDING, ACTIVE, PAUSED, COMPLETED
    started_at  TIMESTAMPTZ,
    paused_at   TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- TELEMETRY (time-partitioned)
-- ============================================================

CREATE TABLE delivery_events (
    id              BIGSERIAL,
    tenant_id       VARCHAR(40) NOT NULL,
    mta_node_id     VARCHAR(40),
    timestamp       TIMESTAMPTZ NOT NULL,
    queue_id        VARCHAR(50),
    sender_domain   VARCHAR(255),
    recipient_domain VARCHAR(255),
    ip              INET,
    pool_id         VARCHAR(40),
    status          VARCHAR(20) NOT NULL,  -- sent, deferred, bounced, expired
    dsn_code        VARCHAR(10),
    dsn_class       VARCHAR(20),  -- hard_bounce, soft_bounce, policy, quota, etc.
    response_text   TEXT,
    delay_total     FLOAT,
    delay_queue     FLOAT,
    delay_connect   FLOAT,
    delay_transfer  FLOAT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

-- Create monthly partitions
CREATE TABLE delivery_events_2026_02 PARTITION OF delivery_events
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');

CREATE TABLE complaint_events (
    id              BIGSERIAL,
    tenant_id       VARCHAR(40) NOT NULL,
    timestamp       TIMESTAMPTZ NOT NULL,
    domain          VARCHAR(255),
    ip              INET,
    source_isp      VARCHAR(50),
    feedback_type   VARCHAR(20),  -- abuse, fraud, not-spam
    campaign_id     VARCHAR(100),
    message_id      VARCHAR(255),
    recipient       VARCHAR(255),
    raw_data        JSONB,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

CREATE TABLE dmarc_records (
    id              BIGSERIAL,
    tenant_id       VARCHAR(40) NOT NULL,
    report_id       VARCHAR(255),
    reporter_org    VARCHAR(255),
    report_begin    TIMESTAMPTZ,
    report_end      TIMESTAMPTZ,
    source_ip       INET,
    message_count   INT,
    disposition     VARCHAR(20),
    dkim_result     VARCHAR(20),
    spf_result      VARCHAR(20),
    dkim_selector   VARCHAR(63),
    header_from     VARCHAR(255),
    envelope_from   VARCHAR(255),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (report_begin);

CREATE TABLE reputation_snapshots (
    id              BIGSERIAL,
    tenant_id       VARCHAR(40) NOT NULL,
    timestamp       TIMESTAMPTZ NOT NULL,
    domain          VARCHAR(255),
    ip              INET,
    isp             VARCHAR(50),  -- gmail, outlook, yahoo, other, ALL
    score           FLOAT,
    bounce_rate     FLOAT,
    deferral_rate   FLOAT,
    complaint_rate  FLOAT,
    dkim_pass_rate  FLOAT,
    spf_pass_rate   FLOAT,
    blocklist_count INT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

CREATE TABLE policy_decisions (
    id              BIGSERIAL,
    tenant_id       VARCHAR(40) NOT NULL,
    timestamp       TIMESTAMPTZ NOT NULL,
    policy_id       VARCHAR(40),
    policy_name     VARCHAR(255),
    trigger_signal  VARCHAR(100),
    action_taken    VARCHAR(50),
    affected_entity VARCHAR(255),
    context         JSONB,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

-- ============================================================
-- INDEXES
-- ============================================================

CREATE INDEX idx_delivery_events_domain_ts ON delivery_events(sender_domain, timestamp);
CREATE INDEX idx_delivery_events_ip_ts ON delivery_events(ip, timestamp);
CREATE INDEX idx_delivery_events_status ON delivery_events(status, timestamp);
CREATE INDEX idx_complaint_events_domain_ts ON complaint_events(domain, timestamp);
CREATE INDEX idx_dmarc_records_domain_ts ON dmarc_records(header_from, report_begin);
CREATE INDEX idx_reputation_domain_ts ON reputation_snapshots(domain, timestamp);
CREATE INDEX idx_reputation_ip_ts ON reputation_snapshots(ip, timestamp);

-- ============================================================
-- SUPPRESSION
-- ============================================================

CREATE TABLE suppression_list (
    id          VARCHAR(40) PRIMARY KEY,
    tenant_id   VARCHAR(40) NOT NULL REFERENCES tenants(id),
    email       VARCHAR(255) NOT NULL,
    reason      VARCHAR(30) NOT NULL,  -- complaint, hard_bounce, manual, abuse
    source      VARCHAR(50),  -- fbl_gmail, fbl_outlook, bounce_detection, operator
    source_id   VARCHAR(255),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(tenant_id, email)
);

CREATE INDEX idx_suppression_email ON suppression_list(email);
```

### Valkey (Cache) Usage

| Key Pattern | Purpose | TTL |
|-------------|---------|-----|
| `warmup:{pool_id}:{ip}:{isp}:{date}` | Today's send count for warmup enforcement | 24h |
| `rate:{ip}:{recipient_domain}:{minute}` | Per-minute rate counter | 2min |
| `reputation:{domain}:{ip}` | Cached reputation score | 5min |
| `policy:active:{tenant_id}` | Active policy set | 60s |
| `suppression:{tenant_id}:{email_hash}` | Suppression check cache | 1h |
| `dkim:active:{domain}` | Current active DKIM selector | 5min |
| `dns:propagation:{fqdn}` | DNS propagation check result | 5min |
| `mta:health:{node_id}` | MTA node health status | 30s |

### NATS Topics

| Topic | Publisher | Subscriber | Durability |
|-------|-----------|------------|------------|
| `signals.delivery` | MTA adapters | Reputation aggregator, Warmup scheduler | JetStream |
| `signals.dmarc` | DMARC ingester | Reputation aggregator | JetStream |
| `signals.complaint` | FBL ingester | Reputation aggregator, Suppression | JetStream |
| `signals.reputation` | Postmaster/SNDS pollers | Reputation aggregator | JetStream |
| `signals.blocklist` | Blocklist checker | Reputation aggregator, Policy engine | JetStream |
| `reputation.updated` | Reputation aggregator | Policy engine, UI (via SSE) | JetStream |
| `reputation.threshold_crossed` | Reputation aggregator | Policy engine | JetStream |
| `policy.decision` | Policy engine | Audit log, MTA adapters | JetStream |
| `policy.action.pause_domain` | Policy engine | MTA adapters | JetStream |
| `policy.action.throttle` | Policy engine | MTA adapters | JetStream |
| `identity.dkim.rotate` | DKIM scheduler | Identity manager | JetStream |
| `identity.dns.changed` | Identity manager | Verification workers | JetStream |
| `warmup.day_advanced` | Warmup scheduler | Audit log, UI | JetStream |
| `warmup.stalled` | Warmup scheduler | Policy engine, alerting | JetStream |

---

## 7. Edge Cases & Pain Points (Comprehensive)

This section catalogs every known pain point that can cause production incidents.

### 7.1 DNS Propagation Failures

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| DKIM record published but not yet visible to all resolvers | DKIM failures for subset of recipients | Multi-resolver verification before activating. Wait for ALL major public resolvers (Google, Cloudflare, OpenDNS) to return correct value. |
| Cloudflare proxy mode on TXT records | TXT records not proxied but settings confusing | Validate record type compatibility with provider. Auto-detect proxy mode. |
| TTL floor on DNS provider | Cannot lower TTL below provider minimum (e.g., CF 60s minimum) | Account for provider TTL floors in rotation timing. Add buffer. |
| DNS provider API rate limit | Bulk operations (many domains) hit rate limits | Implement per-provider rate limiting with backoff. Queue DNS operations. |
| DNS provider outage | Cannot publish records | Retry with exponential backoff. Alert operator. Do NOT proceed with rotation steps that depend on DNS publication. |
| Split DNS / internal vs external | Internal resolvers see different records | Test from external resolvers only for deliverability-relevant records. |

### 7.2 DKIM Rotation Failures

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| New key published, old key removed too early | Messages signed with old key fail DKIM | Enforce minimum 7-day grace period. Block early retirement. |
| MTA fails to reload new signing config | Messages still signed with old key | Verify MTA is signing with new selector by sending test message and checking received headers. |
| Dual-signing not supported by MTA version | Can only sign with one selector at a time | For MTAs without dual-sign, use longer overlap period (14 days). Accept brief verification failures. |
| Key compromise | Attacker can sign as your domain | Immediate revocation: publish empty `p=` tag. Generate and publish new key. Skip grace period. Alert all operators. |
| Ed25519 key not recognized by receiver | DKIM fails at receivers not supporting Ed25519 | Default to RSA-2048. Only use Ed25519 as secondary (dual-sign with RSA primary). |

### 7.3 SPF Complexity

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| include chain exceeds 10 lookups | SPF permerror — treated as fail by many receivers | Pre-validate before publishing. Count recursively. Block publish if > 10. |
| Provider changes their SPF IPs | Flattened record becomes stale | Daily re-resolution check. Diff against published flat record. Alert on drift. |
| Void lookup limit (> 2 NXDOMAIN) | SPF permerror | Track includes that resolve to NXDOMAIN. Remove dead includes. |
| SPF record > 255 bytes per TXT string | DNS truncation or lookup failure | Split into multiple TXT strings (concatenated per RFC 7208). But prefer subdomain strategy to keep records short. |
| Third-party adds new includes to their SPF | Your include of their record inherits new lookups, pushing you over 10 | Monitor external SPF records for changes. Alert when your total approaches 10. |

### 7.4 Warmup Failures

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| ISP throttles during warmup (421 responses) | Volume target not met | Detect 4xx deferrals as throttle signals. Reduce target 30%. Do not advance day. |
| Customer doesn't have enough volume to fill warmup | Day never advances | Allow partial-fill days with lower threshold (50% with healthy metrics). Time-based advancement as fallback. |
| One bad campaign ruins warmup for shared IP | Complaint spike, reputation damage | Per-campaign complaint tracking. Auto-pause specific campaigns before pool-wide damage. Policy: if campaign complaint rate > 0.3%, pause campaign only. |
| IP unused for > 30 days | Warmup decay | Decay function: current_day = max(0, current_day - (idle_days - 30) * 0.5). Restart warmup at decayed level. |
| Clock skew between MTA agent and control plane | Warmup counter off by 1 day | Use UTC everywhere. Daily counter resets at 00:00 UTC. Agents sync via NTP. Counter key includes date string. |
| Burst at day boundary | Double the expected volume if counted across midnight | Atomic Valkey counters with date in key. New key each UTC day. |

### 7.5 Multi-Tenant Pool Isolation

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| Bad tenant's high complaint rate poisons shared IP | All tenants on that IP suffer | Per-tenant complaint tracking. Auto-eject tenant from shared pool if complaint rate > 0.2%. Move to isolation pool. |
| Tenant sends spam from shared pool | IP blocklisted | Content policy (out of scope for control plane) BUT track bounce/complaint per tenant. Auto-pause tenant at threshold. |
| Warmup quota exhausted by single greedy tenant | Other tenants can't send | Fair-share allocation: each tenant gets proportional share of daily warmup quota. Track per-tenant-per-IP. |
| Tenant leaves, IP goes underutilized | Warmup decay | Monitor per-IP volume. Alert on utilization drops. Consolidate pools proactively. |

### 7.6 Control Plane Availability

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| Control plane down, Postfix policy server unreachable | Mail delivery blocked if policy check is required | **CRITICAL**: Policy server default action = `DUNNO`. Postfix config: `smtpd_policy_service_default_action = DUNNO`. Mail MUST flow even if control plane is down. |
| Control plane down, Haraka plugin can't reach API | get_mx hook fails | Plugin caches last-known routes locally with 1h TTL. Falls back to cached routes. Logs warning. |
| Control plane down, DNS rotation in progress | Rotation stalls mid-procedure | Each rotation step is idempotent and recorded. On recovery, resume from last completed step. |
| Network partition between agent and control plane | Agents operating on stale state | Agents report staleness age. UI shows "last seen" per agent. Alert if > 5 minutes stale. |
| Database failover | Temporary write unavailability | Telemetry events buffered in NATS JetStream. Policy decisions served from Valkey cache. Reads from replica. |

### 7.7 FBL/Reporting Edge Cases

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| DMARC report mailbox overflows | Reports lost | Dedicated mailbox with high quota. Monitor mailbox size. Archive processed reports. |
| Corrupt/malformed DMARC XML | Parser crash | Lenient XML parser. Skip individual records on parse error. Log malformed reports for debugging. |
| FBL registration invalidated by DKIM rotation | FBL complaints no longer received | Yahoo registers by DKIM selector. On rotation, re-register new selector. Track FBL registrations per selector. |
| Gmail changes Postmaster API (again) | Integration breaks | Versioned API client. Feature flag for each data source. Graceful degradation: missing source = lower confidence, not failure. |
| Duplicate DMARC reports (same period, same reporter) | Inflated counts | Deduplicate by (report_id, reporter_org). Idempotent ingestion. |
| DMARC forensic reports contain PII | Compliance risk | Strip recipient addresses. Hash before storage. Make forensic ingestion opt-in. |

### 7.8 Operational Pain Points

| Scenario | Impact | Mitigation |
|----------|--------|------------|
| Operator accidentally pauses all pools | All outbound mail stops | Confirmation prompts for destructive actions. Audit log. "Undo" within 60s. |
| Policy engine creates feedback loop | Policy A triggers action that triggers Policy B that triggers action that reverses Policy A | Cooldown periods per policy. Max-fire-count per hour. Cycle detection: if same entity affected by > 3 policies in 5 minutes, pause evaluation and alert. |
| Alert fatigue from reputation fluctuations | Operators ignore real problems | Configurable alert thresholds. Hysteresis: alert on crossing threshold, don't re-alert until recovered and re-crossed. |
| Timezone confusion in warmup tracking | Volume counts span two days | UTC everywhere. All timestamps in UTC. UI converts for display only. |
| Secret rotation for DNS API credentials | Stale credentials → DNS operations fail | Credential health checks on schedule. Proactive expiry alerting. Support credential rotation without downtime. |

---

## 8. Integration Protocols

### 8.1 Postfix Agent Protocol

```
┌─────────────────────────────────────────────────────────────┐
│                   Postfix Agent ↔ Control Plane              │
│                                                             │
│  Agent → Control Plane (gRPC/ConnectRPC):                   │
│    rpc ReportDeliveryEvent(DeliveryEvent) → Ack             │
│    rpc ReportQueueStats(QueueStats) → Ack                   │
│    rpc GetPolicyDecision(PolicyRequest) → PolicyResponse    │
│    rpc GetTransportRoute(RouteRequest) → RouteResponse      │
│    rpc Heartbeat(NodeStatus) → HeartbeatResponse            │
│                                                             │
│  Control Plane → Agent (via NATS subscription):              │
│    topic: commands.{node_id}.pause_domain                   │
│    topic: commands.{node_id}.resume_domain                  │
│    topic: commands.{node_id}.set_rate_limit                 │
│    topic: commands.{node_id}.drain_queue                    │
│    topic: commands.{node_id}.reload_config                  │
│                                                             │
│  Policy Delegation (Postfix → Agent, TCP :9998):            │
│    Protocol: Postfix smtpd_access_policy (text key=value)   │
│    Latency requirement: < 50ms p99                          │
│    Failure mode: DUNNO (passthrough)                        │
│                                                             │
│  Transport Map (Postfix → Agent, TCP :3000):                │
│    Protocol: Postfix TCP table (get key\n → 200 value\n)    │
│    Latency requirement: < 20ms p99                          │
│    Failure mode: 400 (temporary error → default transport)  │
└─────────────────────────────────────────────────────────────┘
```

### 8.2 Haraka Plugin Protocol

```
┌─────────────────────────────────────────────────────────────┐
│              Haraka Plugin ↔ Control Plane                    │
│                                                             │
│  Plugin → Control Plane (HTTP/gRPC):                        │
│    POST /api/v1/policy/check                                │
│      {sender_domain, recipient_domain, ip_pool, volume}     │
│      → {action: allow|defer|reject, route: {...}}           │
│                                                             │
│    POST /api/v1/events/delivery                             │
│      {queue_id, status, recipient_domain, dsn, ...}         │
│                                                             │
│    GET /api/v1/route/{recipient_domain}                     │
│      → {exchange, bind_ip, bind_helo, port}                 │
│                                                             │
│  Caching:                                                    │
│    Routes: 5 min local cache                                │
│    Policy: 30s local cache for rate limit counters          │
│    On failure: use cached values, log warning               │
└─────────────────────────────────────────────────────────────┘
```

---

## 9. Policy Engine Design

### Policy Structure

```json
{
  "id": "pol-001",
  "name": "Gmail throttle on reputation drop",
  "priority": 10,
  "enabled": true,
  "conditions": {
    "all": [
      {"field": "reputation.isp", "op": "eq", "value": "gmail"},
      {"field": "reputation.score", "op": "lt", "value": 40},
      {"field": "reputation.trend", "op": "eq", "value": "declining"}
    ]
  },
  "actions": [
    {
      "type": "throttle",
      "target": "ip_pool",
      "params": {
        "isp": "gmail",
        "rate_pct": 50,
        "duration_hours": 24
      }
    },
    {
      "type": "alert",
      "params": {
        "severity": "warning",
        "message": "Gmail reputation declining for {domain}. Throttling to 50%."
      }
    }
  ],
  "cooldown_seconds": 3600
}
```

### Condition Operators

| Operator | Description | Example |
|----------|-------------|---------|
| `eq` | Equals | `reputation.isp eq gmail` |
| `neq` | Not equals | `status neq WARM` |
| `lt` / `lte` | Less than | `complaint_rate lt 0.002` |
| `gt` / `gte` | Greater than | `warmup_day gt 7` |
| `in` | In set | `isp in [gmail, outlook, yahoo]` |
| `contains` | String contains | `dsn_code contains 4.7` |
| `trend` | Direction over window | `reputation.trend eq declining` |

### Available Actions

| Action | Effect | Reversible? |
|--------|--------|-------------|
| `throttle` | Reduce rate to % of normal | Yes (auto-expires) |
| `pause_domain` | Stop all sending for domain | Yes (manual or policy) |
| `pause_pool` | Stop all sending from IP pool | Yes |
| `pause_campaign` | Stop specific campaign/tenant | Yes |
| `eject_from_pool` | Move tenant to isolation pool | Manual reversal |
| `suppress_recipient` | Add to suppression list | Manual removal |
| `alert` | Send notification to operator | N/A |
| `advance_dmarc` | Progress DMARC policy | Semi-reversible |
| `regress_dmarc` | Step back DMARC policy | Reversible |
| `rotate_dkim` | Trigger DKIM key rotation | Irreversible (but safe) |

### Built-in Policies (Shipped by Default)

These policies should be active out-of-the-box:

```yaml
builtin_policies:
  - name: "Auto-pause on complaint rate spike"
    conditions:
      all:
        - field: "complaint_rate_24h"
          op: "gt"
          value: 0.003  # 0.3%
    actions:
      - type: "pause_domain"
      - type: "alert"
        params: { severity: "critical" }
    cooldown_seconds: 0  # immediate, no cooldown

  - name: "Auto-throttle on high deferral rate"
    conditions:
      all:
        - field: "deferral_rate_1h"
          op: "gt"
          value: 0.15  # 15%
        - field: "volume_1h"
          op: "gt"
          value: 100  # ignore low volume noise
    actions:
      - type: "throttle"
        params: { rate_pct: 30, duration_hours: 2 }

  - name: "Auto-pause on blocklist hit"
    conditions:
      any:
        - field: "blocklist.spamhaus_sbl"
          op: "eq"
          value: true
        - field: "blocklist.spamhaus_xbl"
          op: "eq"
          value: true
    actions:
      - type: "pause_pool"
      - type: "alert"
        params: { severity: "critical" }

  - name: "Warmup stall detection"
    conditions:
      all:
        - field: "warmup.state"
          op: "eq"
          value: "WARMING"
        - field: "warmup.days_at_current"
          op: "gt"
          value: 5
    actions:
      - type: "alert"
        params: { severity: "warning", message: "Warmup stalled at day {warmup_day}" }

  - name: "Auto-suppress on hard bounce"
    conditions:
      all:
        - field: "delivery.status"
          op: "eq"
          value: "bounced"
        - field: "delivery.dsn_class"
          op: "in"
          value: ["mailbox_not_found", "domain_not_found"]
    actions:
      - type: "suppress_recipient"
        params: { reason: "hard_bounce" }
```

### Policy Evaluation Loop

```
┌──────────────────────────────────────────────────────────┐
│              Policy Engine Evaluation                      │
│                                                          │
│  Trigger: reputation.updated event                       │
│           OR signals.delivery (batched per minute)       │
│           OR signals.complaint                           │
│           OR manual trigger via API                      │
│                                                          │
│  1. Load active policies for tenant (from Valkey cache)  │
│  2. Sort by priority (lower number = higher priority)    │
│  3. For each policy:                                     │
│     a. Check cooldown (skip if recently fired)           │
│     b. Evaluate conditions against current signals       │
│     c. If match:                                         │
│        - Execute actions                                 │
│        - Record decision (audit log)                     │
│        - Update cooldown timer                           │
│  4. Cycle detection:                                     │
│     - Track entity-action pairs in sliding window        │
│     - If same entity hit > 3 times in 5 min → halt      │
│     - Alert operator: "Policy evaluation cycle detected" │
│                                                          │
│  ╔══════════════════════════════════════════════════════╗ │
│  ║ CRITICAL: Policy evaluation MUST be idempotent.     ║ │
│  ║ Running the same evaluation twice with same signals ║ │
│  ║ must produce the same result. Actions must be       ║ │
│  ║ idempotent (pause an already-paused domain = noop). ║ │
│  ╚══════════════════════════════════════════════════════╝ │
└──────────────────────────────────────────────────────────┘
```

---

## 10. Deployment Architecture

### Kubernetes Deployment

```
┌─────────────────────────────────────────────────────────┐
│                  Kubernetes Cluster                       │
│                                                         │
│  ┌─────────────────────────────────────────────────┐    │
│  │ Namespace: stawi-email                           │    │
│  │                                                 │    │
│  │  ┌──────────────┐  ┌──────────────┐             │    │
│  │  │ control-plane│  │ identity-mgr │             │    │
│  │  │ (Deployment) │  │ (Deployment) │             │    │
│  │  │ replicas: 2  │  │ replicas: 1  │             │    │
│  │  └──────────────┘  └──────────────┘             │    │
│  │                                                 │    │
│  │  ┌──────────────┐  ┌──────────────┐             │    │
│  │  │ policy-engine│  │ reputation-  │             │    │
│  │  │ (Deployment) │  │ aggregator   │             │    │
│  │  │ replicas: 2  │  │ (Deployment) │             │    │
│  │  └──────────────┘  │ replicas: 1  │             │    │
│  │                    └──────────────┘             │    │
│  │  ┌──────────────┐  ┌──────────────┐             │    │
│  │  │ feedback-    │  │ warmup-      │             │    │
│  │  │ ingester     │  │ scheduler    │             │    │
│  │  │ (Deployment) │  │ (Deployment) │             │    │
│  │  │ replicas: 1  │  │ replicas: 1  │             │    │
│  │  └──────────────┘  └──────────────┘             │    │
│  │                                                 │    │
│  │  ┌──────────────┐  ┌──────────────┐             │    │
│  │  │ PostgreSQL   │  │ NATS         │             │    │
│  │  │ (StatefulSet)│  │ (StatefulSet)│             │    │
│  │  └──────────────┘  └──────────────┘             │    │
│  │                                                 │    │
│  │  ┌──────────────┐                               │    │
│  │  │ Valkey       │                               │    │
│  │  │ (StatefulSet)│                               │    │
│  │  └──────────────┘                               │    │
│  └─────────────────────────────────────────────────┘    │
│                                                         │
│  MTA Nodes (outside cluster or in separate namespace):   │
│  ┌──────────────┐  ┌──────────────┐                     │
│  │ Postfix +    │  │ Haraka +     │                     │
│  │ Stawi Agent  │  │ Stawi Plugin │                     │
│  │ (DaemonSet   │  │ (DaemonSet   │                     │
│  │  or external)│  │  or external)│                     │
│  └──────────────┘  └──────────────┘                     │
└─────────────────────────────────────────────────────────┘
```

### Service Decomposition (Start as Modular Monolith)

**Phase 1 (MVP): Single Binary**

```go
// cmd/stawi-email/main.go
// Single binary, multiple internal modules
// Deployed as one service initially

ctx, svc := frame.NewService(
    frame.WithName("stawi-email"),
    frame.WithDatastore(),
    frame.WithCacheManager(),
    frame.WithRegisterEvents(...),
    frame.WithRegisterSubscriber("signals.delivery", ...),
    frame.WithRegisterSubscriber("signals.dmarc", ...),
    frame.WithHTTPHandler(api.NewRouter()),
)
```

Internal package structure:
```
apps/default/
├── handlers/           # Connect RPC handlers (API surface)
│   ├── domains.go
│   ├── ippools.go
│   ├── policies.go
│   ├── health.go
│   └── warmup.go
├── business/           # Domain logic
│   ├── identity/       # DKIM, SPF, DMARC management
│   ├── reputation/     # Score computation
│   ├── policy/         # Policy engine evaluation
│   ├── warmup/         # Warmup scheduling
│   └── feedback/       # FBL/DMARC parsing
├── repository/         # Data access
│   ├── domains.go
│   ├── ippools.go
│   ├── telemetry.go
│   └── policies.go
├── models/             # Domain models
├── events/             # Event handlers (NATS subscribers)
│   ├── delivery.go
│   ├── complaint.go
│   └── reputation.go
└── adapters/           # External system adapters
    ├── dns/
    │   ├── interface.go
    │   ├── cloudflare.go
    │   └── route53.go
    ├── mta/
    │   ├── interface.go
    │   ├── postfix_agent.go  # gRPC client to agent
    │   └── haraka_client.go
    └── external/
        ├── postmaster.go     # Google Postmaster API
        ├── snds.go           # Microsoft SNDS
        └── blocklist.go      # DNSBL checker

pkg/                    # Shared across apps
├── dmarc/             # DMARC XML parser
├── arf/               # ARF (FBL) parser
├── spf/               # SPF record builder & validator
└── dkim/              # DKIM key generation
```

**Phase 2: Extract MTA Agent as Separate Binary**
```
cmd/stawi-agent/main.go    # Runs alongside each MTA
cmd/stawi-email/main.go    # Control plane
```

**Phase 3: Extract High-Throughput Paths**
```
cmd/stawi-agent/main.go           # MTA sidecar
cmd/stawi-control-plane/main.go   # API + policy engine
cmd/stawi-ingester/main.go        # Telemetry + feedback ingestion
```

---

## 11. MVP Phasing

### Phase 1 — Foundation (Weeks 1-8)

**Goal:** Manage sending domains with DNS automation and basic health visibility.

| Component | Scope |
|-----------|-------|
| **API** | CRUD for tenants, sending domains, IP pools, IP addresses, MTA nodes |
| **DNS: Cloudflare adapter** | Create/update/delete DNS records via Cloudflare API |
| **DKIM** | Key generation (RSA-2048), DNS publication, propagation verification, manual rotation |
| **SPF** | Record composition, 10-lookup validation, publication |
| **DMARC** | Record creation, policy setting (manual progression) |
| **Postfix agent** | Policy delegation server, transport map server, log tailer, queue inspector |
| **Haraka plugin** | hook_get_mx routing, hook_delivered/deferred/bounce reporting |
| **Telemetry** | Delivery event ingestion, storage in time-partitioned tables |
| **DMARC ingestion** | Email receiver, XML parser, storage |
| **Policy engine** | Built-in policies only (complaint pause, bounce suppression, blocklist pause) |
| **UI** | Domain list + health, IP pool view, delivery metrics dashboard, DMARC report view |
| **Health** | Per-domain health score (bounce rate, deferral rate, DKIM/SPF pass rates) |

**Deliverables:**
- Operator can add a sending domain → system auto-creates DKIM, SPF, DMARC records
- Operator can verify domain setup → system confirms all DNS records are correct
- Postfix/Haraka sends through the control plane → delivery events tracked
- DMARC reports ingested → alignment visibility
- Basic dashboard showing domain health

### Phase 2 — Intelligence (Weeks 9-16)

| Component | Scope |
|-----------|-------|
| **Google Postmaster** | OAuth2 integration, v2 API polling, spam rate tracking |
| **Warmup scheduler** | Plan creation, per-ISP daily quotas, progression gates, stall detection |
| **FBL ingestion** | Yahoo ARF, Microsoft JMRP/SNDS, Gmail Feedback-ID correlation |
| **Reputation aggregator** | Composite scoring, EMA computation, threshold alerting |
| **DKIM auto-rotation** | Scheduled rotation with dual-signing, grace period, verification |
| **Custom policies** | Operator-defined condition/action policies via API |
| **DMARC progression** | Health-gated automatic none→quarantine→reject |
| **Blocklist monitoring** | DNSBL checks for Spamhaus, Barracuda, SURBL |
| **Alerting** | Webhook/email notifications for threshold crossings |

### Phase 3 — Scale & Multi-Tenant (Weeks 17-24)

| Component | Scope |
|-----------|-------|
| **Multi-tenant isolation** | Per-tenant complaint tracking, auto-eject from shared pools |
| **PowerMTA adapter** | REST API integration |
| **Route53 / Azure DNS** | Additional DNS provider adapters |
| **SPF flattening** | Automated with daily re-resolution and drift alerting |
| **Suppression management** | API for suppression lists, bulk import/export |
| **Audit log** | Complete history of all policy decisions and config changes |
| **Compliance reporting** | Export DMARC compliance, authentication rates, complaint summaries |
| **Antinvestor integration** | Full integration with notification service for delivery intelligence |

---

## 12. Architecture Decision Records

### ADR-001: Go + Frame as Primary Stack

**Status:** Accepted

**Context:** Need to build a control plane with real-time policy decisions, high-throughput telemetry ingestion, and multiple integration adapters.

**Decision:** Use Go with the pitabwire/frame framework. PostgreSQL for persistence, NATS JetStream for messaging, Valkey for caching.

**Rationale:**
- Frame provides datastore, queue, cache, security, and event abstractions
- Go's concurrency model suits the TCP servers (policy delegation, transport maps)
- Existing ecosystem (antinvestor) uses Frame — consistency and integration
- Single binary deployment matches self-hosted/on-prem requirement

### ADR-002: Modular Monolith First

**Status:** Accepted

**Context:** System has 6+ logical subsystems. Could deploy as microservices from day one.

**Decision:** Start as a single Go binary with clear internal module boundaries. Extract the MTA agent as a separate binary (it must run on MTA hosts). Control plane stays monolithic until Phase 3.

**Rationale:**
- Team size is small (1-3 initially)
- Latency between policy engine and reputation aggregator should be minimal
- Deployment simplicity matters for self-hosted customers
- Can extract services later along NATS topic boundaries

### ADR-003: NATS JetStream for All Inter-Component Messaging

**Status:** Accepted

**Context:** Telemetry events, policy decisions, and commands need to flow between components reliably.

**Decision:** NATS JetStream for all async messaging. No Kafka.

**Rationale:**
- Lightweight, single binary, easy to self-host
- JetStream provides durability, replay, and consumer groups
- Frame has native NATS support via gocloud.dev/pubsub
- Kafka would be overkill for this scale and adds operational burden for self-hosted customers

### ADR-004: Agent-Based MTA Integration

**Status:** Accepted

**Context:** Need to control Postfix and Haraka behavior. Options: (a) SSH into MTA and modify config files, (b) Run agent process alongside MTA, (c) MTA calls out to control plane directly.

**Decision:** Deploy a Stawi Agent as a sidecar process on each MTA host. For Haraka, a native JavaScript plugin communicates with the control plane. For Postfix, the agent provides TCP policy and transport map servers.

**Rationale:**
- Agents can serve Postfix's synchronous TCP protocols with low latency
- Agents can tail logs locally (no remote log shipping needed initially)
- Agents can cache state for graceful degradation when control plane is unreachable
- Haraka's plugin model is rich enough that a native plugin is more appropriate than an external agent

### ADR-005: Graceful Degradation Over Strict Control

**Status:** Accepted

**Context:** The control plane sits in the critical path of email delivery (policy decisions, routing). If it fails, mail stops flowing.

**Decision:** Every MTA integration point defaults to "allow" on control plane failure. Cached state with TTL provides continuity. Mail delivery NEVER stops because the control plane is down.

**Rationale:**
- Email is business-critical infrastructure
- A control plane that blocks mail is worse than no control plane
- Operators can always manually manage MTAs if needed
- Stale cache (minutes old) is acceptable for routing and rate limits

### ADR-006: Protobuf API Definitions in Antinvestor APIs Repository

**Status:** Accepted

**Context:** Need to define the API surface for the deliverability control plane.

**Decision:** Create protobuf definitions in `/home/j/code/antinvestor/apis/proto/deliverability/` following the existing patterns (buf.yaml, gnostic annotations, buf.validate, common.v1 types).

**Rationale:**
- Consistent with all other antinvestor services
- Enables code generation for Go (connect-go), TypeScript, and other clients
- Shared types (STATE, STATUS, ContactLink, SearchRequest) already exist in common.v1
- OpenAPI generation via gnostic annotations provides REST compatibility

### ADR-007: Time-Partitioned Tables for Telemetry

**Status:** Accepted

**Context:** Delivery events, complaint events, and reputation snapshots are high-volume, time-oriented data.

**Decision:** Use PostgreSQL native table partitioning (PARTITION BY RANGE on timestamp). Monthly partitions. Auto-create partitions 3 months ahead. Drop partitions older than retention period.

**Rationale:**
- Avoids separate time-series database (reduces operational complexity)
- PostgreSQL partitioning provides good query performance for time-bounded queries
- Partition drop is O(1) vs DELETE which is expensive
- No need for InfluxDB/TimescaleDB at expected scale (millions of events/day, not billions)

### ADR-008: Subdomain Strategy Over SPF Flattening

**Status:** Accepted

**Context:** SPF 10-lookup limit is a common pain point. Two approaches: flatten SPF records, or use subdomains.

**Decision:** Recommend and automate subdomain isolation as the primary strategy. Offer SPF flattening as a last-resort option with mandatory drift monitoring.

**Rationale:**
- Subdomains give each use case a fresh 10-lookup budget
- Flattened records go stale when providers change IPs (operational risk)
- Subdomains are a best practice recommended by M3AAWG
- Flattening adds a dependency on periodic re-resolution (another failure mode)

---

## Appendix A: Protobuf Service Definition (Draft)

```protobuf
syntax = "proto3";

package deliverability.v1;

import "common/v1/common.proto";
import "buf/validate/validate.proto";

// ===== DOMAIN MANAGEMENT =====

message SendingDomain {
  string id = 1;
  string tenant_id = 2;
  string domain = 3;
  string state = 4;
  // SPF
  string spf_record = 10;
  int32 spf_lookup_count = 11;
  // DMARC
  string dmarc_policy = 20;
  int32 dmarc_pct = 21;
  string dmarc_rua = 22;
  // Verification
  bool spf_verified = 30;
  bool dkim_verified = 31;
  bool dmarc_verified = 32;
  // Health
  float health_score = 40;
  google.protobuf.Struct extras = 100;
}

message DKIMKey {
  string id = 1;
  string domain_id = 2;
  string selector = 3;
  string algorithm = 4;
  string state = 5;  // GENERATED, PROPAGATING, ACTIVE, RETIRING, RETIRED, REVOKED
  string public_key = 6;
  google.protobuf.Timestamp activated_at = 10;
  google.protobuf.Timestamp retired_at = 11;
}

// ===== IP MANAGEMENT =====

message IPPool {
  string id = 1;
  string tenant_id = 2;
  string name = 3;
  string purpose = 4;
  string state = 5;
  repeated IPAddress addresses = 10;
}

message IPAddress {
  string id = 1;
  string pool_id = 2;
  string ip = 3;
  string ptr_record = 4;
  string state = 5;
  string warmup_state = 6;
  int32 warmup_day = 7;
}

// ===== POLICY =====

message Policy {
  string id = 1;
  string tenant_id = 2;
  string name = 3;
  string description = 4;
  int32 priority = 5;
  bool enabled = 6;
  google.protobuf.Struct conditions = 10;
  google.protobuf.Struct actions = 11;
  int32 cooldown_seconds = 12;
}

// ===== REPUTATION =====

message ReputationSnapshot {
  string domain = 1;
  string ip = 2;
  string isp = 3;
  float score = 4;
  string band = 5;  // CRITICAL, BAD, FAIR, GOOD, EXCELLENT
  float bounce_rate = 10;
  float deferral_rate = 11;
  float complaint_rate = 12;
  float dkim_pass_rate = 13;
  float spf_pass_rate = 14;
  int32 blocklist_count = 15;
  google.protobuf.Timestamp computed_at = 20;
}

// ===== WARMUP =====

message WarmupPlan {
  string id = 1;
  string pool_id = 2;
  string domain_id = 3;
  string state = 4;
  int32 current_day = 5;
  google.protobuf.Struct schedule = 10;  // per-ISP daily limits
}

// ===== MTA NODES =====

message MTANode {
  string id = 1;
  string tenant_id = 2;
  string type = 3;  // postfix, haraka, powermta, postal
  string hostname = 4;
  string state = 5;
  google.protobuf.Timestamp last_seen = 10;
}

// ===== SERVICE =====

service DeliverabilityService {
  // Domain management
  rpc CreateDomain(CreateDomainRequest) returns (CreateDomainResponse);
  rpc GetDomain(GetDomainRequest) returns (GetDomainResponse);
  rpc ListDomains(common.v1.SearchRequest) returns (stream ListDomainsResponse);
  rpc VerifyDomain(VerifyDomainRequest) returns (VerifyDomainResponse);
  rpc DeleteDomain(DeleteDomainRequest) returns (DeleteDomainResponse);

  // DKIM
  rpc RotateDKIM(RotateDKIMRequest) returns (RotateDKIMResponse);
  rpc ListDKIMKeys(ListDKIMKeysRequest) returns (ListDKIMKeysResponse);

  // IP Pools
  rpc CreateIPPool(CreateIPPoolRequest) returns (CreateIPPoolResponse);
  rpc GetIPPool(GetIPPoolRequest) returns (GetIPPoolResponse);
  rpc ListIPPools(common.v1.SearchRequest) returns (stream ListIPPoolsResponse);
  rpc AddIPToPool(AddIPToPoolRequest) returns (AddIPToPoolResponse);
  rpc RemoveIPFromPool(RemoveIPFromPoolRequest) returns (RemoveIPFromPoolResponse);

  // Warmup
  rpc CreateWarmupPlan(CreateWarmupPlanRequest) returns (CreateWarmupPlanResponse);
  rpc GetWarmupPlan(GetWarmupPlanRequest) returns (GetWarmupPlanResponse);
  rpc PauseWarmup(PauseWarmupRequest) returns (PauseWarmupResponse);
  rpc ResumeWarmup(ResumeWarmupRequest) returns (ResumeWarmupResponse);

  // Policies
  rpc CreatePolicy(CreatePolicyRequest) returns (CreatePolicyResponse);
  rpc UpdatePolicy(UpdatePolicyRequest) returns (UpdatePolicyResponse);
  rpc ListPolicies(common.v1.SearchRequest) returns (stream ListPoliciesResponse);
  rpc DeletePolicy(DeletePolicyRequest) returns (DeletePolicyResponse);

  // Reputation
  rpc GetReputation(GetReputationRequest) returns (GetReputationResponse);
  rpc GetReputationHistory(GetReputationHistoryRequest) returns (stream ReputationSnapshot);

  // MTA Nodes
  rpc RegisterNode(RegisterNodeRequest) returns (RegisterNodeResponse);
  rpc ListNodes(common.v1.SearchRequest) returns (stream ListNodesResponse);
  rpc NodeHeartbeat(NodeHeartbeatRequest) returns (NodeHeartbeatResponse);

  // Operations
  rpc PauseDomain(PauseDomainRequest) returns (PauseDomainResponse);
  rpc ResumeDomain(ResumeDomainRequest) returns (ResumeDomainResponse);
  rpc PausePool(PausePoolRequest) returns (PausePoolResponse);
  rpc ResumePool(ResumePoolRequest) returns (ResumePoolResponse);

  // Health
  rpc GetDomainHealth(GetDomainHealthRequest) returns (GetDomainHealthResponse);
  rpc GetSystemHealth(GetSystemHealthRequest) returns (GetSystemHealthResponse);
}

// Agent service — exposed by each MTA agent for control plane to call
service AgentService {
  rpc ReportDeliveryEvents(stream DeliveryEvent) returns (Ack);
  rpc ReportQueueStats(QueueStats) returns (Ack);
  rpc ExecuteCommand(Command) returns (CommandResponse);
  rpc Heartbeat(NodeStatus) returns (HeartbeatResponse);
}
```

---

## Appendix B: Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| Control plane becomes SPOF for mail delivery | Medium | Critical | Graceful degradation (ADR-005). All agents default to allow. |
| Google changes Postmaster API again | High | Medium | Versioned API client. Feature-flagged data sources. Degrade gracefully. |
| Customer misconfigures policy, causes mail outage | Medium | High | Confirmation prompts. Built-in safeguards (can't pause ALL pools). Undo within 60s. |
| DKIM private key leaked from database | Low | Critical | Never store raw private keys. Use secret manager reference. Encrypt at rest. |
| Multi-tenant pool poisoning | High | High | Per-tenant monitoring. Auto-eject policies. Complaint rate circuit breakers. |
| SPF flattened record goes stale | High | Medium | Daily re-resolution. Drift alerting. Prefer subdomain strategy. |
| DMARC report mailbox fills up | Medium | Medium | Monitor mailbox size. Archive after processing. Dedicated high-quota mailbox. |
| Agent loses connectivity to control plane | Medium | Low | Local cache with TTL. Stale data acceptable for minutes. Alert on prolonged disconnection. |
| Policy engine feedback loop | Low | Medium | Cooldown timers. Cycle detection. Max-fire limits. |
| Database partition not created in time | Low | High | Auto-create partitions 3 months ahead. Alerting on partition creation failure. |

---

*This architecture document is a living document. Update it as decisions are made and validated.*
