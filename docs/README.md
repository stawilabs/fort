# fort — Documentation

`fort` is the **Stawi Email Deliverability Control Plane**: a control plane and policy engine for email delivery infrastructure. It does not send email itself; it governs how email is sent across heterogeneous MTA fleets (Postfix, Haraka), DNS providers, and ISP feedback channels.

> Mental model: *Kubernetes is to containers as fort is to email delivery infrastructure.*

## Where to start

| If you are… | Read |
|---|---|
| New to the system | [OVERVIEW.md](OVERVIEW.md) |
| Setting up local dev | [QUICK_START.md](QUICK_START.md) |
| Wiring an MTA / running it in prod | [OPERATIONS.md](OPERATIONS.md) |
| Looking up a term | [GLOSSARY.md](GLOSSARY.md) |
| Designing against the schema | [DATA_MODEL.md](DATA_MODEL.md) |

## Documentation layout

```
docs/
├── README.md            ← you are here
├── OVERVIEW.md          system identity, mental model, principles
├── QUICK_START.md       run it on your laptop in 10 minutes
├── OPERATIONS.md        external systems & MTA wiring
├── GLOSSARY.md          domain vocabulary
├── DATA_MODEL.md        entities, relationships, state machines
│
├── components/          what's in each top-level directory
│   ├── control-plane.md     apps/control-plane/
│   ├── agent.md             apps/agent/
│   ├── adapters.md          adapters/dns/, adapters/external/
│   ├── pkg-libraries.md     pkg/{dkim,spf,dmarc,arf,dsn,isp,dnsutil,dnszone}
│   ├── haraka-plugin.md     plugins/haraka/
│   └── api.md               proto/deliverability/v1/, gen/go/
│
└── subsystems/          how a feature works end-to-end
    ├── identity.md          DKIM / SPF / DMARC management
    ├── reputation.md        signal aggregation and scoring
    ├── policy-engine.md     condition evaluation, actions, cycle detection
    ├── warmup.md            ramp-up scheduler
    └── feedback.md          DMARC + ARF + ISP feedback ingestion
```

The docs in this directory describe **the system as it stands today** and follow the code.

## Reading order if you have an hour

1. `OVERVIEW.md` — what this is
2. `components/control-plane.md` + `components/agent.md` — the two binaries
3. `subsystems/identity.md` — the most domain-heavy subsystem
4. `subsystems/policy-engine.md` — the most behavior-heavy subsystem
5. `DATA_MODEL.md` — close the loop on what is persisted

## Conventions used in these docs

- **File paths** are relative to the repo root.
- Code references use `path/to/file.go:Symbol` so editors and IDEs can jump.
- Where a doc describes future or intended behavior, it is labeled **(planned)**. Everything else describes shipped code.
