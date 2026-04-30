# Component: adapters

Adapters are narrow interfaces over external systems. The control plane swaps real implementations for fakes in tests, and (in time) swaps providers without touching business logic.

## DNS adapters — `adapters/dns/`

```
adapters/dns/
├── interface.go        Adapter, Record, Zone types
├── cloudflare/
│   └── cloudflare.go   real implementation against Cloudflare's API
└── fake/
    └── fake.go         in-memory test double; records all calls
```

### Interface

`Adapter` (in `interface.go`) declares:

```go
type Adapter interface {
    CreateRecord(ctx, zone string, record Record) (id string, err error)
    UpdateRecord(ctx, zone string, record Record) error
    DeleteRecord(ctx, zone, name, recordType string) error
    GetRecord(ctx, zone, name, recordType string) (*Record, error)
    ListRecords(ctx, zone string) ([]Record, error)
    ListZones(ctx) ([]Zone, error)
}
```

`Record` carries `Name`, `Type` (TXT/CNAME/A/AAAA/MX), `Value`, `TTL`, optional provider `ID`.

### Cloudflare (`adapters/dns/cloudflare/`)

Wraps `github.com/cloudflare/cloudflare-go` v0.116.0. `NewAdapter(apiToken)` builds an authenticated client. Each method maps directly to a Cloudflare API call. `ListZones()` is what the `dnszone` resolver uses to find the right zone for a given FQDN.

Production wiring: set `CLOUDFLARE_API_TOKEN` in env. The token must have `Zone.DNS:Edit` on the zones the operator wants to manage.

### Fake (`adapters/dns/fake/`)

In-memory map of zones → records. Records every method call into a `Calls` slice for test assertions. `Reset()` clears state. Used by:
- handler-level tests (`apps/control-plane/service/handlers/deliverability_test.go`)
- domain manager tests
- `pkg/dnszone` resolver tests

It implements the same `dns.Adapter` interface; nothing else changes.

### Adding a new DNS provider

1. New subdir: `adapters/dns/<provider>/`.
2. Implement the six methods.
3. Wire it into `apps/control-plane/cmd/main.go::createDNSAdapter` based on a config switch.
4. The `dnszone` resolver and all business managers work unchanged.

## External adapters — `adapters/external/`

Each subdir is one external system the control plane talks to.

```
adapters/external/
├── postmaster/      Google Postmaster Tools API
├── blocklist/       DNSBL lookups
├── fileservice/     Antinvestor Files service for raw RFC822 + attachments
└── smtprelay/       outbound SMTP submission
```

### postmaster — `adapters/external/postmaster/client.go`

Google Postmaster Tools integration.

- `New(credentialsJSON)` — service-account auth via `google.golang.org/api`.
- `GetDomainReputation(ctx, domain)` — returns spam complaint rate, SPF/DKIM/DMARC pass rates, classification (HIGH/MEDIUM/LOW/BAD).
- Used by the scheduler on `POSTMASTER_POLL_INTERVAL_MIN` (default 360 = 6h).
- **Note:** Google Postmaster Tools v2 removed the IP-reputation and domain-reputation endpoints in late 2025. The remaining `domainStats.query` and compliance endpoints are what fort uses today.

### blocklist — `adapters/external/blocklist/checker.go`

DNS-based blocklist checker.

- `CheckIP(ctx, ip, lists)` — reverses IP octets, does an `A` lookup against each blocklist FQDN.
- Default lists: Spamhaus (`zen.spamhaus.org`), Barracuda (`b.barracudacentral.org`), SpamCop (`bl.spamcop.net`), SORBS (`dnsbl.sorbs.net`).
- Returns `[]CheckResult{Listed bool, ResponseCode string}`.
- `IsListed(results)` — true if any result is listed.
- Used by the reputation scorer (blocklist-hits weight) and run on `BLOCKLIST_CHECK_INTERVAL_MIN` (default 60).

### fileservice — `adapters/external/fileservice/client.go`

Antinvestor Files service client (Connect RPC).

- `New(uri, ...)` — creates a `filesv1.FilesServiceClient`.
- `Upload(ctx, UploadRequest)` — streams chunks; returns `MediaID` + `ContentURI`.
- Metadata always includes `organization_id` and `labels[source]=stawi-email`.
- Used by the mail manager to persist raw RFC822 + attachments. `MailMessage` records hold the returned URI as a stable reference; nothing in the control plane stores message bodies directly in Postgres.

### smtprelay — `adapters/external/smtprelay/client.go`

Thin SMTP submission client used by outbound mail flow.

- `New(addr, username, password)` — initializes; AUTH is optional.
- `Send(ctx, from, recipients, raw)` — wraps `net/smtp.SendMail`. STARTTLS-aware via the relay address.
- Configured with `SMTP_RELAY_ADDRESS`, `SMTP_RELAY_USERNAME`, `SMTP_RELAY_PASSWORD`.
- The relay is meant to be a trusted local MTA (Postfix/Haraka) that does the actual delivery; fort hands off submission, tracks the result via the agent's log tailer, and reconciles in the reputation/policy paths.

## Why these are separate dirs

Each subsystem (DNS, FBL feed, file storage, SMTP) has its own evolution path: different APIs, auth shapes, retry semantics. Keeping each behind a narrow client struct means the rest of the codebase stays free of vendor-specific types — and the (planned) addition of more providers (Route53, Azure DNS, AWS SES feedback, etc.) is a copy-the-pattern exercise.
