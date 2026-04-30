# Component: API

The API is defined in `proto/deliverability/v1/deliverability.proto` (single file, ~600 lines) and code-generated into `gen/go/deliverability/v1/`.

Two services live in the same proto package:

| Service | Audience | Where served |
|---|---|---|
| `DeliverabilityService` | Operators, internal tools, the future console UI | `apps/control-plane/service/handlers/deliverability.go` |
| `AgentService` | Sidecar agents and Haraka plugins | `apps/control-plane/service/handlers/agent.go` |

Plus a small REST surface for mail ingress and webhooks (see bottom of this doc).

## DeliverabilityService

### Domain CRUD

| RPC | Purpose |
|---|---|
| `CreateDomain` | Onboard a new sending domain. Triggers DKIM keypair generation, SPF + DMARC publication. |
| `GetDomain` | Fetch domain by ID. |
| `ListDomains` | Paged list scoped to the caller's tenant. |
| `VerifyDomain` | Check current DNS state and transition to `ACTIVE` if all records propagated. |
| `DeleteDomain` | Soft-delete (Frame `BaseModel` does soft-delete). |

### DKIM

| RPC | Purpose |
|---|---|
| `RotateDKIM` | Generate a new selector + key, publish, mark old `RETIRING`. |
| `ListDKIMKeys` | All keys for a domain, including retired ones. |

### IP pools and addresses

| RPC | Purpose |
|---|---|
| `CreateIPPool`, `GetIPPool`, `ListIPPools` | Pool CRUD. |
| `AddIPToPool`, `RemoveIPFromPool` | Per-IP membership management. |

### Warmup

| RPC | Purpose |
|---|---|
| `CreateWarmupPlan` | Schedule per-(pool, domain) ramp-up. |
| `GetWarmupPlan` | Current plan and progress. |
| `PauseWarmup`, `ResumeWarmup` | Operator control. |

### Policy

| RPC | Purpose |
|---|---|
| `CreatePolicy`, `UpdatePolicy`, `ListPolicies`, `DeletePolicy` | Standard CRUD. Conditions and actions are stored as JSON. |

### Reputation

| RPC | Purpose |
|---|---|
| `GetReputation` | Latest snapshot for an entity (domain / IP / pool / IP+ISP). |
| `GetReputationHistory` | Snapshots over a time window for trend display. |

### Node management

| RPC | Purpose |
|---|---|
| `RegisterNode` | Called by a starting agent / Haraka plugin. Returns node ID. |
| `ListNodes` | Operator view. |
| `NodeHeartbeat` | Liveness — reused by `AgentService.Heartbeat`. |

### Operational controls

| RPC | Purpose |
|---|---|
| `PauseDomain`, `ResumeDomain` | Halt sending for a domain. |
| `PausePool`, `ResumePool` | Halt sending for an IP pool. |
| `CheckSuppression` | Is this recipient on the suppression list? |
| `GetDomainHealth` | Composite health for a domain. |
| `GetSystemHealth` | Liveness + dependency check. |

## AgentService

The four RPCs that sidecars and Haraka plugins call. All require auth.

| RPC | Caller use case |
|---|---|
| `PolicyCheck` | "Should I accept this MAIL FROM / RCPT TO?" Returns `DUNNO` / `DEFER` / `REJECT` plus optional reason. |
| `ReportDelivery` | Batch upload of `DeliveryEvent`s parsed from logs (Postfix sidecar) or hooks (Haraka). |
| `GetRouting` | (Optional) Recipient domain → transport / nexthop. Currently a stub. |
| `Heartbeat` | Periodic liveness ping. |

## Enums

Defined in the same proto file:

| Enum | Values |
|---|---|
| `DomainState` | `CREATED`, `PENDING_VERIFICATION`, `ACTIVE`, `SUSPENDED`, `VERIFICATION_FAILED` |
| `DKIMKeyState` | `GENERATED`, `PROPAGATING`, `ACTIVE`, `RETIRING`, `RETIRED`, `REVOKED` |
| `WarmupState` | `NEW`, `WARMING`, `PAUSED`, `WARM`, `COOLING` |
| `ReputationBand` | `CRITICAL`, `BAD`, `FAIR`, `GOOD`, `EXCELLENT` |

> The reputation scorer in `business/reputation/scorer.go` returns string bands `"critical"`, `"poor"`, `"fair"`, `"good"`, `"excellent"`. The proto's `BAD` and the code's `"poor"` cover the same band; they don't currently round-trip cleanly.

## Code generation

Configured in `buf.gen.yaml`:

- `buf.build/protocolbuffers/go` → message types
- `buf.build/connectrpc/go` → Connect client + handler interfaces

`buf.yaml` declares module `buf.build/antinvestor/deliverability`. Standard buf lint rules apply (with `FIELD_NOT_REQUIRED` and `PACKAGE_NO_IMPORT_CYCLE` disabled).

Run `make proto` (or `buf generate`) to regenerate after editing the `.proto`.

## REST endpoints

These exist alongside Connect RPC and are routed in `handlers/router.go`:

| Method + path | Purpose | Auth |
|---|---|---|
| `POST /v1/messages/inbound` | MTA-side mail ingress (multipart or `message/rfc822`). | OIDC or `X-Ingress-Token: $MAIL_INGRESS_TOKEN` |
| `POST /v1/messages/outbound` | Operator submits mail for outbound relay. | OIDC |
| `GET /v1/messages/{id}` | Fetch stored message metadata. | OIDC |
| `POST /webhooks/dmarc-report` | External DMARC RUA receiver pushes parsed payloads. | HMAC-SHA256 over body using `WEBHOOK_SECRET` |
| `GET /health` | Liveness + DB connectivity. | none |

The mail-ingress and webhook endpoints have an `io.LimitReader` cap (`MaxIngressBodyBytes`, default 10MB) — audit fix `E1`.

## Cross-references

- Wiring of these handlers: [control-plane.md](control-plane.md).
- The two services that *call* `AgentService`: [agent.md](agent.md), [haraka-plugin.md](haraka-plugin.md).
- Authentication and tenant scoping: see "Lifecycle invariants" in [control-plane.md](control-plane.md).
