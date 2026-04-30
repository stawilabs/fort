# Stawi Email Operations

This repository is not a standalone mailbox server. It becomes production-usable when deployed with the external systems below:

- `Postgres`: control-plane state, telemetry, message metadata.
- `NATS JetStream`: durable delivery, DMARC, complaint, and reputation queues.
- `Valkey`: warmup quotas and policy cooldowns.
- `External DNS`: a real authoritative provider. Cloudflare works today. The control plane now resolves the correct zone per domain, so one deployment can manage many sending domains across multiple zones.
- `Files service`: required for raw RFC822 message storage and attachment storage. Configure `FILES_SERVICE_URI`.
- `SMTP relay / MTA`: required for outbound submission. Configure `SMTP_RELAY_ADDRESS` to a local Postfix/Haraka relay or another SMTP submission endpoint.
- `Inbound SMTP MTA`: required to accept internet mail. Haraka or Postfix can receive SMTP and then POST raw RFC822 messages into `/v1/messages/inbound`.

## Mail APIs

- `POST /v1/messages/inbound`
- `POST /v1/messages/outbound`
- `GET /v1/messages/{id}`

Inbound and outbound `POST` requests support:

- `multipart/form-data` with:
  - `message`: raw RFC822 `.eml`
  - `tenant_id`: required when using shared ingress token instead of user auth
  - `envelope_from`
  - `envelope_recipient`: repeat for multiple recipients
  - `send_now=false` for outbound if you only want storage
- Or raw `message/rfc822` body with envelope data in query parameters.
- Helper scripts for stdin-driven MTA pipes are included:
  - `scripts/ingest-rfc822.sh`
  - `scripts/submit-rfc822.sh`

Authentication options:

- Normal service auth via the existing Connect/auth stack.
- Shared `X-Ingress-Token` matching `MAIL_INGRESS_TOKEN` for MTA-side ingest.

## Example inbound ingest

```bash
curl -X POST http://localhost:7000/v1/messages/inbound \
  -H "X-Ingress-Token: $MAIL_INGRESS_TOKEN" \
  -F tenant_id=tenant_123 \
  -F envelope_from=sender@example.com \
  -F envelope_recipient=user@example.net \
  -F message=@sample.eml
```

## Example outbound submit

```bash
curl -X POST http://localhost:7000/v1/messages/outbound \
  -H "Authorization: Bearer $TOKEN" \
  -F envelope_from=sender@example.com \
  -F envelope_recipient=user@example.net \
  -F message=@sample.eml
```

## Postfix wiring required outside this repo

The agent provides:

- a policy delegation server
- a transport map server
- delivery log tailing

You still need real Postfix configuration to call them:

```conf
smtpd_recipient_restrictions =
    check_policy_service inet:127.0.0.1:10025

transport_maps =
    tcp:127.0.0.1:10026

smtpd_policy_service_default_action = DUNNO
```

For inbound delivery, use a pipe, content filter, or local policy that posts accepted `.eml` messages to `/v1/messages/inbound`.

Committed examples are included in:

- [`deploy/postfix/main.cf.example`](../deploy/postfix/main.cf.example)
- [`deploy/postfix/master.cf.example`](../deploy/postfix/master.cf.example)
- [`deploy/postfix/postfix-ingest.env.example`](../deploy/postfix/postfix-ingest.env.example)
- [`scripts/postfix-pipe-to-stawi.sh`](../scripts/postfix-pipe-to-stawi.sh)

Example Postfix pipe invocation:

```bash
cat message.eml | \
  STAWI_INGEST_URL=http://127.0.0.1:7000 \
  MAIL_INGRESS_TOKEN=secret \
  ENVELOPE_FROM=sender@example.com \
  ./scripts/ingest-rfc822.sh tenant_123 user@example.net
```

Example Postfix-native flow:

1. Copy `deploy/postfix/main.cf.example` and `deploy/postfix/master.cf.example` into the MTA host.
2. Install `scripts/postfix-pipe-to-stawi.sh` and `scripts/ingest-rfc822.sh` somewhere Postfix can execute, for example `/opt/stawi/scripts/`.
3. Copy `deploy/postfix/postfix-ingest.env.example` to `/etc/stawi/postfix-ingest.env` and set the real tenant, token, and control-plane URL.
4. Reload Postfix.

With that in place:

- outbound mail uses the stawi agent policy and transport services
- accepted inbound mail is piped into `/v1/messages/inbound`
- raw RFC822 + attachments are stored in Files
