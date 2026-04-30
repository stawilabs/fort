# Component: Haraka plugin

`plugins/haraka/` is the Node.js plugin loaded by a Haraka MTA to integrate with the fort control plane. It's the Haraka-side equivalent of the Postfix sidecar agent — the plugin lives *inside* the Haraka process rather than as a separate sidecar.

```
plugins/haraka/
├── stawi.js                main plugin file
├── package.json            haraka-plugin-stawi v0.1.0, no external deps
└── config/
    └── stawi.ini           operator-edited config (control-plane URL, node id, heartbeat interval)
```

## What it does

The plugin registers four Haraka hooks and one heartbeat goroutine.

| Haraka hook | Plugin method | Action |
|---|---|---|
| `mail` (MAIL FROM) | `check_sender` | Calls `PolicyCheck` on the control plane. Returns `OK` (allow), `DENYSOFT` (defer), or `DENY` (reject). |
| `delivered` | `on_delivered` | Reports a `sent` `DeliveryEvent` upstream. |
| `deferred` | `on_deferred` | Reports a `deferred` `DeliveryEvent`, including DSN code. |
| `bounce` | `on_bounce` | Reports a `bounced` `DeliveryEvent`, classifies via DSN code. |

Plus, on init:

- A heartbeat loop calls `RegisterNode` once and then `NodeHeartbeat` every `heartbeat_interval` seconds (default 30).

## RPC transport

The plugin uses Node's built-in `http` module — **no external dependencies**, on purpose, to keep operator install minimal. RPC calls are JSON-over-HTTP at:

```
POST {control_plane_url}/connect/deliverability.v1.AgentService/<Method>
```

Auth is via OAuth2 client-credentials handed in via config (the plugin caches the token until it expires).

## Why "in-process" not "sidecar" for Haraka

Haraka is a Node MTA that already supports first-class plugins with hooks at every protocol stage. There is no equivalent of Postfix's policy delegation TCP protocol — `hook_mail`, `hook_get_mx`, `hook_delivered`, `hook_deferred`, `hook_bounce` are the integration points. Running a separate sidecar would mean serializing every event through local TCP for no benefit. So fort takes the path Haraka already provides.

## Routing (planned)

`hook_get_mx` is the Haraka-native point for routing decisions (per-recipient IP pool selection, custom relay). The current `stawi.js` does not implement `hook_get_mx`; routing relies on Haraka's outbound configuration today. When fort grows multi-pool routing for Haraka deployments, that's the hook to add.

## Config (`config/stawi.ini`)

```
[stawi]
control_plane_url = http://localhost:7000
node_id           = haraka-1
heartbeat_interval = 30
```

These are read by the plugin via `this.config.get('stawi.ini', 'ini')` — the standard Haraka config-loading idiom.

## Status

- Hook registration, policy check, event reporting, heartbeat: **implemented**.
- Per-recipient routing via `hook_get_mx`: **not implemented**.
- TLS for control-plane RPC calls: relies on `control_plane_url` scheme; no certificate pinning.

## Cross-references

- The Postfix-side equivalent: [agent.md](agent.md).
- Where the RPCs land in the control plane: [api.md](api.md) → `AgentService`.
