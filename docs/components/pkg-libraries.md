# Component: pkg — protocol libraries

`pkg/` is the kit of email-protocol primitives that the control plane and agent build on. Each subpackage is small, deliberately stateless, and unit-tested without any infrastructure.

```
pkg/
├── dkim/      key generation, DNS record formatting
├── spf/       record composition + lookup-count validation
├── dmarc/     aggregate report XML parser
├── arf/       ARF feedback report parser (RFC 5965)
├── dsn/       delivery status notification classification
├── isp/       recipient-domain → ISP classifier
├── dnsutil/   propagation checking against multiple resolvers
└── dnszone/   FQDN → managing zone resolver
```

## `pkg/dkim`

`generate.go`:

| Function | Purpose |
|---|---|
| `GenerateRSA2048()` | Returns `(privateKeyDER, publicKeyBase64)`. Used by the DKIM manager when onboarding a domain or rotating a key. |
| `GenerateSelector()` | Returns date-format selector `s{YYYYMMDD}`, e.g. `s20260218`. Selectors are unique by day. |
| `FormatDNSName(selector, domain)` | Returns `<selector>._domainkey.<domain>`. |
| `FormatDNSValue(algo, pubKey)` | Returns the TXT value: `v=DKIM1; k=rsa; p=<pubkey-base64>`. |

Ed25519 is feasible (the proto enum has slots for it) but only RSA-2048 is implemented today.

## `pkg/spf`

`builder.go`:

| Function | Purpose |
|---|---|
| `Compose(input)` | Builds an `v=spf1 ...` record from IP4/IP6 addresses + includes + the configured terminator (default `~all`). |
| `CountLookups(record)` | Counts DNS-lookup-generating mechanisms (`include`, `a`, `mx`, `redirect`, `exists`, `ptr`). The RFC 7208 hard limit is 10. |

The composer does **not** flatten `include:` chains — that would defeat the readability of the record. It does refuse to emit records whose static lookup count already exceeds 10.

## `pkg/dmarc`

`parser.go` parses the XML body of a DMARC aggregate report (RFC 7489).

```go
type Feedback struct {
    ReportMetadata struct{ OrgName, Email, ReportID string; DateRange struct{ Begin, End int64 } }
    PolicyPublished struct{ Domain, Adkim, Aspf, P, Sp string; Pct int }
    Records []Record   // one per source IP
}

type Record struct {
    Row struct{ SourceIP string; Count int; PolicyEvaluated struct{ Disposition, Dkim, Spf string } }
    Identifiers struct{ HeaderFrom string }
    AuthResults struct{ DKIM []DKIMAuth; SPF []SPFAuth }
}
```

The parser is lenient: malformed XML or missing optional fields don't abort the run; the ingester logs and skips bad rows.

## `pkg/arf`

`parser.go` parses ARF (RFC 5965) feedback reports — multipart emails with three parts: human-readable text, a `message/feedback-report` machine-readable section, and the original (or just headers of the) offending message.

Returned struct fields include:
- `FeedbackType` (`abuse`, `fraud`, `not-spam`, etc.)
- `UserAgent`, `Version`
- `OriginalRcptTo`, `OriginalFrom`
- `SourceIP`, `ArrivalDate`
- `OriginalMessage` (best-effort)

The FBL ingester (`business/feedback/fbl_ingester.go`) drives this parser, then writes to `complaint_events` and updates the `suppressions` table.

## `pkg/dsn`

`classify.go` maps DSN status codes to behavior buckets.

```go
func Classify(status string) Classification
```

`Classification` carries `Class` (1-5), `Retriable` (true for 4xx), and a human-readable description. Special handling:

- `5.x.x` → hard bounce, non-retriable.
- `4.x.x` → soft bounce, retriable.
- `5.2.x`, `5.5.x` → quota / policy rejection, special category.
- `5.7.x` → security / policy reject (often DMARC, SPF, DKIM failures).

The agent's log tailer uses this to label each `delivery_event` with the right status and to decide whether to trigger an immediate suppression.

## `pkg/isp`

`classify.go` maps a recipient domain to an ISP bucket.

```go
func Classify(domain string) string  // → "gmail" | "outlook" | "yahoo" | "other"
```

The map covers the common Gmail (gmail.com, googlemail.com), Outlook (outlook.com, hotmail.com, live.com, msn.com), Yahoo (yahoo.com, ymail.com, rocketmail.com), and a default `other`. The ISP is the dimension along which warmup quotas and reputation scores are tracked, so even a coarse classifier matters for routing logic.

## `pkg/dnsutil`

`checker.go::CheckPropagation(ctx, fqdn, expected, resolvers)` queries a list of public resolvers (Google `8.8.8.8`, Cloudflare `1.1.1.1`, etc.) and returns a slice of `PropagationResult{Resolver, Propagated}`. Three retries per resolver with a 5s timeout.

Used by:
- domain manager when verifying DKIM/SPF/DMARC records went live.
- the scheduler when watching DKIM-rotation activations.

## `pkg/dnszone`

`resolver.go::Resolve(ctx, adapter, configuredZone, fqdn)` answers "given this FQDN, which DNS zone should I publish to?"

Algorithm:

1. If `configuredZone` is non-empty and `fqdn` is a subdomain of it, return `configuredZone`.
2. Otherwise call `adapter.ListZones()` and pick the longest-suffix match.
3. Normalize trailing dots and case before comparing.

This is what fixed audit issue **B1** (DNS zone empty string) — the configured `DNSZone` is now a hint, not a hard requirement.

## Why this is its own package tree

Two reasons:

1. The protocols (DKIM, SPF, DMARC, ARF, DSN) are stable, well-specified, and need to be testable without Postgres or Cloudflare. Keeping them in `pkg/` enforces that.
2. Other Antinvestor services may want to reuse e.g. the DSN classifier or the SPF lookup counter. `pkg/` is the public-ish surface; nothing in `apps/`, `internal/`, or `adapters/` is.
