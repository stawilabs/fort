# Overview

## What fort is

`fort` is a **deliverability control plane**. It governs sender identity, reputation, traffic shaping, and compliance for email infrastructure — without itself being an MTA.

It is shipped as two Go binaries plus a Haraka plugin:

| Binary | Role |
|---|---|
| `bin/control-plane` | Central service: API, business logic, persistence, schedulers, ingesters. |
| `bin/agent` | Sidecar that runs next to a Postfix host. Speaks Postfix policy/transport TCP protocols, tails `mail.log`, reports up to the control plane. |
| `plugins/haraka/stawi.js` | Node.js plugin that hooks Haraka's `mail`/`delivered`/`deferred`/`bounce` events and calls control-plane RPCs. |

## Mental model

```
                 Operators / API consumers
                         │  (Connect RPC + REST)
                         ▼
                ┌────────────────────────┐
                │   control-plane         │
                │  ┌──────────────────┐   │
                │  │ Domain manager   │   │   identity (DKIM/SPF/DMARC)
                │  │ Reputation       │   │   scoring, EMA
                │  │ Policy engine    │   │   conditions → actions
                │  │ Warmup           │   │   per-ISP daily quotas
                │  │ Feedback         │   │   DMARC, ARF, postmaster
                │  │ Mail pipeline    │   │   ingest + relay
                │  │ Scheduler        │   │   periodic tasks
                │  └──────────────────┘   │
                └─┬────────┬────────┬─────┘
                  │        │        │
        Postgres  │  NATS  │ Valkey │  ─ persistence / events / cache
                  │        │        │
        ┌─────────▼┐  ┌────▼───┐  ┌─▼──────────┐
        │ DNS API  │  │  ISP   │  │ Files svc  │  ─ external systems
        │  (CF)    │  │  FBLs  │  │ SMTP relay │
        └──────────┘  └────────┘  └────────────┘
                  ▲
                  │
            ┌─────┴──────┐
            │   agent    │  Postfix sidecar
            │  Haraka    │  Node plugin
            └────────────┘
                  ▲
                  │  policy delegation, transport map, log tail
            ┌─────┴────────┐
            │    MTA       │
            │ (Postfix /   │
            │   Haraka)    │
            └──────────────┘
```

## Architecture principles

These remain load-bearing in current code:

1. **API-first.** Every operation is an RPC. The eventual UI is a console over the API.
2. **Graceful degradation.** If the control plane is unreachable, the MTA must keep accepting and delivering mail with last-known-good config. Postfix policy default is `DUNNO` (allow), not deny.
3. **Eventual consistency.** Reputation signals lag 24–72 hours (DMARC reports especially). Design around trends, not point-in-time truth.
4. **Adapter pattern.** DNS providers, ISP feedback sources, MTAs sit behind narrow interfaces. New ones drop in without touching business logic.
5. **Policy over procedure.** Operators declare desired state via policy rules; the engine reconciles.
6. **Audit everything.** Policy decisions, state transitions, DNS publishes — all logged with timestamps and causality.

## Top-level layout

```
fort/
├── apps/
│   ├── control-plane/        primary service (cmd, config, service, migrations)
│   └── agent/                Postfix sidecar
├── adapters/
│   ├── dns/                  cloudflare, fake (in-memory test double), interface
│   └── external/             postmaster, blocklist, fileservice, smtprelay
├── pkg/                      protocol libraries
│   ├── dkim/   spf/   dmarc/   arf/   dsn/   isp/   dnsutil/   dnszone/
├── plugins/
│   └── haraka/               Node.js plugin for Haraka MTAs
├── proto/deliverability/v1/  Connect RPC schema (single .proto file)
├── gen/go/                   buf-generated Go code
├── internal/
│   ├── apperrors/            HTTP-coded error type with retriable classification
│   ├── events/               event names + payload structs
│   └── tests/                shared test helpers
├── deploy/
│   ├── docker/               compose stack for local dev
│   └── postfix/              main.cf / master.cf example, ingest env
└── scripts/                  ingest-rfc822.sh, submit-rfc822.sh, postfix-pipe-to-stawi.sh
```

## Core capabilities (what it does today)

- **Domain onboarding**: create a sending domain → publish DKIM/SPF/DMARC records via DNS adapter → verify propagation → activate.
- **DKIM lifecycle**: generate RSA-2048 keys with date-based selectors, publish, verify, retire on rotation.
- **SPF composition**: build records honoring the RFC 7208 10-lookup limit; report flat lookup count.
- **DMARC ingestion**: parse aggregate XML reports (gz/zip) into `dmarc_records`.
- **ARF / FBL ingestion**: parse complaint reports, push recipients to suppression, recompute reputation.
- **Reputation scoring**: composite 0–100 score weighted across bounce, deferral, complaint, DKIM, SPF, blocklist hits, external (Postmaster).
- **Policy engine**: evaluate condition trees against current signals; execute actions (suppress, throttle, alert) with cooldowns and cycle detection.
- **Warmup scheduler**: daily quota tracking per (IP pool, ISP), gated advancement.
- **Mail pipeline**: inbound/outbound HTTP API stores raw RFC822 + attachments via Files service and relays via configured SMTP relay.
- **MTA agent**: Postfix policy delegation server (`:10025`) and transport map server (`:10026`); `mail.log` tailer; spool for retry-on-failure.
- **External integrations**: Cloudflare DNS, Google Postmaster Tools, DNSBL checkers (Spamhaus/Barracuda/SpamCop/SORBS), Antinvestor Files service, generic SMTP relay.

## What it doesn't do

- It is **not an MTA**. It does not accept SMTP itself; an external Postfix/Haraka does.
- It does **not** route mail end-to-end on its own; it tells MTAs how to route via Postfix transport maps or Haraka `hook_get_mx`.
- DMARC policy progression and warmup-day advancement are tracked, not auto-applied without operator gates.

## Cross-references

- Glossary of every term used here: [GLOSSARY.md](GLOSSARY.md)
- Per-component map: [components/](components/)
- End-to-end subsystem walk-throughs: [subsystems/](subsystems/)
