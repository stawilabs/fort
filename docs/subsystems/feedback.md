# Subsystem: feedback ingestion

"Feedback" is everything that comes back *from* receivers and ISPs after mail leaves the system: DMARC aggregate reports, ARF complaint reports, ISP postmaster data. The feedback subsystem normalizes those inputs into rows that the reputation aggregator and policy engine can read.

Code: `apps/control-plane/service/business/feedback/`

```
feedback/
├── dmarc_ingester.go   parses DMARC RUA reports
└── fbl_ingester.go     parses ARF complaint reports
```

Plus the Postmaster external integration in `adapters/external/postmaster/`.

## Three feedback shapes

### 1. DMARC aggregate reports (RUA)

XML reports sent by receivers (Gmail, Yahoo, Microsoft, plus ~50 smaller ones) on a daily-ish cadence. Each report aggregates per-source-IP results: how many messages from this IP claimed to be from your domain, how many DKIM-aligned, how many SPF-aligned, what disposition the receiver applied.

How they arrive in fort:
- A separate IMAP/POP receiver (operator-run, not in this repo) downloads attachments, decompresses gz/zip, and POSTs each XML to `/webhooks/dmarc-report`.
- HMAC-SHA256 over the body using `WEBHOOK_SECRET` authenticates the webhook (audit fix `C2`).
- The handler validates the signature, pushes to `signals.dmarc` JetStream topic.
- `events/dmarc_ingester.go` consumes; calls `pkg/dmarc.Parse`; for each row writes to `dmarc_records`.

Dedup key: `(report_id, reporter_org, source_ip)`. Reports often arrive multiple times.

### 2. ARF / FBL complaints

When a receiver's user marks a message as spam, the receiver's FBL pipeline emits an ARF (RFC 5965) email — a `multipart/report` with three parts: human text, machine-readable report, and the original message (or its headers).

How they arrive in fort:
- The same operator-run receiver pulls from FBL inboxes (per-ISP).
- It posts the raw multipart message to a feedback ingestion endpoint (or pushes onto NATS directly in production).
- `events/complaint_ingester.go` reads from `signals.complaint`; calls `pkg/arf.Parse`; writes to `complaint_events`; appends recipient to `suppressions`.
- Triggers reputation recompute for the affected (domain, IP).

Per-ISP quirks:
- Gmail does not send ARF. It uses Postmaster Tools + Feedback-ID header instead — see Postmaster below.
- Yahoo uses ARF but only for senders authenticated via DKIM with their FBL-registered key.
- Microsoft (Outlook/Hotmail) uses JMRP ARF + SNDS data.

### 3. Postmaster + SNDS (HTTP polling)

The outliers above push email; these are pulled.

- **Google Postmaster Tools**: scheduler runs `adapters/external/postmaster/client.go::GetDomainReputation` every `POSTMASTER_POLL_INTERVAL_MIN` (default 360 = 6h). Returns spam complaint rate, SPF/DKIM/DMARC pass rates, classification. Stored as a `reputation_snapshots` row tagged with source `postmaster`.
- **Microsoft SNDS**: not yet implemented. Planned similar shape.

Audit issue `H4` deferred deeper Postmaster integration to wait for v3 API; v2 removed IP and domain reputation endpoints in late 2025.

## Storage

| Table | Source | Used by |
|---|---|---|
| `dmarc_records` | DMARC ingester | reputation (DKIM/SPF pass rates), policy |
| `complaint_events` | FBL ingester | reputation (complaint rate), policy, suppressions |
| `suppressions` | FBL ingester (subset of bounces from `delivery_events` too) | mail pipeline gate, policy `check_suppression` |
| `reputation_snapshots` (source=postmaster) | postmaster poller | reputation (external_score) |

## Webhook authentication

`/webhooks/dmarc-report` requires:

```
X-Signature: sha256=<hex hmac of body using WEBHOOK_SECRET>
```

`router.go` wraps the body in `io.LimitReader(MaxIngressBodyBytes)` (default 10MB) before signature verification (audit fix `E1`). A larger report stream-processes via the parser without buffering in memory.

## Edge cases the parsers handle

- DMARC reports compressed as `.gz` or `.zip` (some ISPs even nest zip-of-gz). The webhook caller is expected to have decompressed; the parser receives plain XML.
- Reports >10MB arrive. The XML parser is streaming, not load-into-memory. The webhook size cap can be raised per deployment if needed.
- Malformed XML — `pkg/dmarc.Parse` is lenient; missing optional fields are dropped, the record is logged, processing continues.
- Late reports (3+ days lag) — common for some ISPs. `dmarc_records.captured_at` is set from the `DateRange` in the report, not now-time. Reputation queries use that timestamp so late reports still affect the right window.
- ARF without an authoritative source IP — the parser tries the `Source-IP` header first, then falls back to extracting from `Received` headers, then null. A null source IP doesn't enter the IP-level reputation aggregator.

## Cross-references

- The receivers that feed this aren't in this repo; they are operator-deployed, with the agent's support tooling (`OPERATIONS.md`).
- Where the parsed signals go next: [reputation.md](reputation.md).
- Suppression list consumed by the mail pipeline: `business/mail/manager.go` and the `CheckSuppression` RPC.
