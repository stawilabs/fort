# Component: agent

`apps/agent/` is the Postfix-side sidecar. One binary per Postfix host. It speaks Postfix's local TCP protocols, tails the mail log, and turns everything into Connect RPC calls to the control plane.

## Layout

```
apps/agent/
├── cmd/main.go              composition + lifecycle (errgroup over four loops)
├── config/config.go         env-driven config
└── service/
    ├── postfix/             policy delegation server, transport map, shared TCP
    ├── logtail/             mail.log tailer + spool-on-failure
    └── upstream/            HTTP/Connect client to the control plane
```

## `cmd/main.go` — composition

The agent runs four cooperating loops under an `errgroup.Group`. If any returns, the whole process exits.

1. **Frame service** — health checks and metrics endpoint.
2. **Policy server** (`postfix.PolicyServer`) — TCP `:10025`, Postfix policy delegation protocol.
3. **Transport map server** (`postfix.TransportMapServer`) — TCP `:10026`, Postfix `tcp_table` protocol.
4. **Log tailer** (`logtail.Tailer`) — reads `MAIL_LOG_PATH` (default `/var/log/mail.log`) and ships parsed events upstream.

Before the loops start, `main.go`:

- Auto-detects hostname (`os.Hostname()`) for `NodeHostname` if unset.
- Calls `RegisterNode` upstream so the control plane knows the node's type, hostname, and policy port.
- Starts a heartbeat goroutine that calls `NodeHeartbeat` every 30s.

## `config/config.go`

| Field | Env | Default | Notes |
|---|---|---|---|
| `ControlPlaneURI` | `CONTROL_PLANE_URI` | `http://localhost:7000` | Control-plane base URL |
| `NodeType` | `NODE_TYPE` | `postfix` | Reported in `RegisterNode` |
| `NodeHostname` | `NODE_HOSTNAME` | `os.Hostname()` | Reported in `RegisterNode` |
| `PolicyServerPort` | `POLICY_SERVER_PORT` | `10025` | Postfix `check_policy_service` |
| `TransportMapPort` | `TRANSPORT_MAP_PORT` | `10026` | Postfix `transport_maps` |
| `MailLogPath` | `MAIL_LOG_PATH` | `/var/log/mail.log` | inotify watch target |
| `MailEventSpoolDir` | `MAIL_EVENT_SPOOL_DIR` | (none) | On-disk batch retry directory |
| `ListenerIdleTimeoutSeconds` | … | 30 | Per-connection idle timeout |
| `MaxConcurrentConnections` | … | 256 | Per-listener concurrency cap |

## `service/postfix/`

| File | Role |
|---|---|
| `policy_server.go` | Listens on `PolicyServerPort`. Parses `name=value\n` lines until blank line, calls `upstream.PolicyCheck(ctx, request)`, writes `action=DUNNO|DEFER|REJECT [reason]` back. **Default action on upstream failure: `DUNNO`** (never block mail because the control plane is down). 10s upstream timeout. |
| `transport_map.go` | Listens on `TransportMapPort`. Receives `get <key>\n`, returns `200 <transport>` for routing decisions. Currently a skeleton that returns the configured default; control-plane-driven routing is wired but not the primary path. |
| `server.go` | Shared TCP server with idle timeout + concurrency limits. |

### Why `DUNNO` is the default

If the control plane is unreachable, the agent must still allow Postfix to make a decision. Postfix's `smtpd_policy_service_default_action = DUNNO` plus the agent's own default-on-error path together implement graceful degradation (architecture principle #2).

## `service/logtail/`

| File | Role |
|---|---|
| `tailer.go` | Tails `mail.log` via inotify. Tracks line offset to a sidecar file so the agent can resume after restart without re-reading. Parses Postfix log lines for `status=sent|deferred|bounced|expired`, queue id, recipient, relay, DSN code, delay. Batches events and ships via `upstream.ReportDelivery`. |
| `spool.go` | If upstream rejects or times out, persist the batch to `MailEventSpoolDir` as a JSON file. Replay on next loop iteration. Bounded retry. |

The tailer parses Postfix-format lines (`Apr 28 12:34:56 host postfix/smtp[12345]: ABC123: to=<u@d>, relay=..., delay=..., dsn=2.0.0, status=sent (250 2.0.0 Ok)`). DSN classification is delegated to `pkg/dsn`.

## `service/upstream/`

`client.go` wraps the Connect-generated `AgentServiceClient`:

- `RegisterNode(ctx, type, hostname, policy_port)` → returns node ID.
- `Heartbeat(ctx, node_id)` — 30s loop.
- `PolicyCheck(ctx, sender, recipient, client_ip)` → action + optional reason.
- `ReportDelivery(ctx, []DeliveryEvent)` — batched.

OIDC auth is provided by the Antinvestor common connection libs; the agent reads its credential just like the control plane reads its own.

## How to wire Postfix to it

```conf
# main.cf
smtpd_recipient_restrictions = check_policy_service inet:127.0.0.1:10025
transport_maps               = tcp:127.0.0.1:10026
smtpd_policy_service_default_action = DUNNO
```

Full examples are committed at `deploy/postfix/main.cf.example` and `master.cf.example`. See [OPERATIONS.md](../OPERATIONS.md) for the rest of the wiring.

## Status notes

- Policy delegation is **fully implemented** and used in production paths.
- Transport map is **a working server** but the control-plane-driven routing logic is shallow today; most operators rely on Postfix-native transport tables and use the agent only for policy + logs.
- The Haraka deployment path uses `plugins/haraka/stawi.js` instead of this sidecar — see [haraka-plugin.md](haraka-plugin.md).
