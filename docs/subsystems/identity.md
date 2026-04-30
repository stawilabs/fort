# Subsystem: identity (DKIM / SPF / DMARC)

The "identity" subsystem manages everything a domain needs to authenticate as itself: DKIM keypairs, SPF records, DMARC policy. It wraps `pkg/dkim`, `pkg/spf`, and the DNS adapter.

Code lives in `apps/control-plane/service/business/identity/`:

```
identity/
├── dkim_manager.go
├── spf_manager.go
└── dmarc_manager.go
```

The domain manager (`business/domain/manager.go`) is the orchestrator: when you call `CreateDomain`, it talks to all three identity managers.

## Domain onboarding flow

```
CreateDomain RPC
  │
  ▼
domain.Manager.Onboard(ctx, tenant, domain)
  │
  ├─► identity.DKIMManager.Provision(domain)
  │     ├─ pkg/dkim.GenerateRSA2048()
  │     ├─ pkg/dkim.GenerateSelector()           → s20260430
  │     ├─ pkg/dnszone.Resolve(adapter, hint, fqdn)
  │     ├─ adapter.CreateRecord(zone, TXT, ...)  → publish DKIM
  │     └─ persist DKIMKey (state=GENERATED)
  │
  ├─► identity.SPFManager.Provision(domain)
  │     ├─ pkg/spf.Compose(input)
  │     ├─ pkg/spf.CountLookups(record)          → reject if >10
  │     └─ adapter.CreateRecord(zone, TXT, ...)  → publish SPF
  │
  ├─► identity.DMARCManager.Provision(domain)
  │     └─ adapter.CreateRecord(zone, TXT, "v=DMARC1; p=none; rua=mailto:...; pct=100")
  │
  └─► persist SendingDomain (state=PENDING_VERIFICATION)
```

`VerifyDomain` is the second step — the operator (or scheduler) calls it later to confirm propagation:

```
VerifyDomain RPC
  │
  ▼
domain.Manager.Verify(ctx, domain_id)
  │
  ├─► pkg/dnsutil.CheckPropagation(fqdn, expected, [8.8.8.8, 1.1.1.1, ...])
  │   for DKIM, SPF, DMARC records
  │
  ├─► if all propagated → SendingDomain.state = ACTIVE; DKIMKey.state = ACTIVE
  ├─► else if past timeout → state = VERIFICATION_FAILED
  └─► else stay PENDING_VERIFICATION
```

## DKIM rotation

Triggered by:
- explicit `RotateDKIM` RPC, or
- the scheduler when an active key is older than the configured rotation interval (then emits `DKIMRotationNeeded` event).

Steps in `dkim_manager.go::Rotate`:

1. Generate new keypair, new date-format selector.
2. Publish new TXT record at `<new-selector>._domainkey.<domain>` (state `PROPAGATING`).
3. Wait until propagation check passes (uses `pkg/dnsutil`).
4. Activate the new key (`state=ACTIVE`); set the previous active key to `RETIRING`.
5. After grace period (configurable, days), delete the retired record from DNS and mark the old key `RETIRED`.

The dual-publish window matters: any messages still queued in MTAs that were signed with the old selector must still validate. The "retiring" state keeps the DNS record live until grace expires.

## SPF management

The SPF record format is built from:

- IP4/IP6 ranges of the IP pools assigned to the domain.
- Static `include:` directives for upstream relays (Antinvestor, third-party providers).
- A configurable terminator (default `~all` softfail; production target `-all`).

`pkg/spf.CountLookups` enforces the RFC 7208 limit. The composer refuses to build a record that already exceeds 10. There is no automatic flattening; subdomain isolation (publishing different SPF to `marketing.example.com` vs `tx.example.com`) is the recommended escape hatch.

## DMARC management

`dmarc_manager.go` publishes the initial `p=none` policy with:

- `rua=mailto:dmarc-rua@<reporting-domain>` — aggregate reports come back here.
- `pct=100` — sample 100% of mail.
- alignment defaults: `adkim=r`, `aspf=r` (relaxed).

DMARC policy progression (`none` → `quarantine` 10% → 50% → 100% → `reject`) is **tracked but operator-gated**. The scheduler and reputation aggregator can recommend a step up, but no code today auto-strengthens DMARC. Regression triggers (SPF pass < 95%, DKIM pass < 95%, complaints > 0.2%) flip the recommendation back.

## Verification quirks

- **Multi-resolver checks**: never trust a single resolver. `pkg/dnsutil` queries Google + Cloudflare + a local resolver.
- **Trailing dots and case**: zone resolution normalizes both. The DNS adapter then preserves whatever the provider's API expects.
- **Cloudflare zone discovery**: `adapter.ListZones()` returns every zone the API token has access to. Longest-suffix match decides which zone owns a given FQDN — see `pkg/dnszone/resolver.go`. A configured `DNSZone` env value is preferred when it's a valid suffix.

## Testing patterns

- Domain manager unit tests use the in-memory `adapters/dns/fake` — every published record is recorded into `Calls` for assertions.
- `pkg/spf` tests cover boundary cases of the lookup counter (chained includes, redirects, `exists`, `ptr`).
- DMARC parser fuzz inputs cover gz, zip-of-gz, and malformed XML.

## Cross-references

- Models: `models/sending_domain.go`, `models/dkim_key.go`.
- DNS adapter: [components/adapters.md](../components/adapters.md).
- Verifying records propagated: `pkg/dnsutil/checker.go`.
- The protocol primitives: [components/pkg-libraries.md](../components/pkg-libraries.md).
