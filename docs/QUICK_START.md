# Quick start

Get the control plane running locally and make a request against it.

## Prerequisites

- Go 1.26 or newer (`go.mod` declares `go 1.26`).
- Docker + Docker Compose (for Postgres / NATS / Valkey).
- [`buf`](https://buf.build/) for protobuf code generation.
- Standard Go toolchain extras: `goimports`, `golines`, `golangci-lint` (the `Makefile` calls them).

## 1. Bring up dependencies

```bash
docker compose -f deploy/docker/docker-compose.yml up -d
```

This starts Postgres (the control-plane state store), NATS JetStream (durable signal queues), and Valkey (cache for warmup quotas + policy cooldowns).

## 2. Configure env

```bash
cp .env.example .env
# Then fill in values you actually need locally.
```

Important defaults from `.env.example`:

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `:7000` | HTTP listen port |
| `DATABASE_PRIMARY_URL` | `postgres://dev:dev@localhost:5432/stawi_email_dev?sslmode=disable` | Postgres |
| `DO_MIGRATION` | `true` | Run migrations on startup |
| `MIGRATION_PATH` | `apps/control-plane/migrations` | SQL migrations root (numbered subdirectories are applied in order) |
| `EVENTS_QUEUE_URL` | `nats://localhost:4222` | NATS connection |
| `CACHE_URL` | `redis://localhost:6379` | Valkey/Redis |
| `QUEUE_*_URI` | `mem://...` | In-process queue defaults; switch to NATS URIs for prod |
| `CLOUDFLARE_API_TOKEN` | empty | Required for real DNS work |
| `WEBHOOK_SECRET` | empty | HMAC for `/webhooks/dmarc-report` |
| `MAIL_INGRESS_TOKEN` | empty | Shared secret for MTA-side mail ingest |
| `FILES_SERVICE_URI` | empty | Antinvestor Files service for raw RFC822 storage |
| `SMTP_RELAY_ADDRESS` | empty | Outbound relay used by mail pipeline |

For pure local hacking with no DNS/files/relay, leave the empty values empty — `ValidateProductionReadiness()` only fails when `ALLOW_INSECURE` is false. Set `ALLOW_INSECURE=true` for local dev.

## 3. Generate protobuf code (one-off)

```bash
make proto
# or:  buf generate
```

Outputs go into `gen/go/deliverability/v1/`.

## 4. Build and run the control plane

```bash
make build
./bin/control-plane
```

Or skip the build:

```bash
go run ./apps/control-plane/cmd
```

Migrations apply on startup if `DO_MIGRATION=true`. Watch logs for `service started` and listener confirmation on `:7000`.

## 5. Hit the API

The mail-pipeline endpoints are HTTP REST and easiest to test:

```bash
# Inbound (MTA-side)
curl -X POST http://localhost:7000/v1/messages/inbound \
  -H "X-Ingress-Token: $MAIL_INGRESS_TOKEN" \
  -F tenant_id=tenant_local \
  -F envelope_from=sender@example.com \
  -F envelope_recipient=user@example.net \
  -F message=@sample.eml
```

The control-plane RPC services use Connect (HTTP/JSON or gRPC). Routes:

```
/connect/deliverability.v1.DeliverabilityService/<RpcName>
/connect/deliverability.v1.AgentService/<RpcName>
/v1/messages/inbound        REST (multipart or message/rfc822 body)
/v1/messages/outbound       REST
/v1/messages/{id}           REST
/webhooks/dmarc-report      REST, HMAC-SHA256 signed
/health                     liveness + DB connectivity
```

See [`components/api.md`](components/api.md) for the full RPC inventory.

## 6. Run the agent against your local Postfix (optional)

```bash
go run ./apps/agent/cmd
```

The agent expects:

- `CONTROL_PLANE_URI` (default `http://localhost:7000`)
- `MAIL_LOG_PATH` (default `/var/log/mail.log`)
- `POLICY_SERVER_PORT` (default `10025`)
- `TRANSPORT_MAP_PORT` (default `10026`)

Then in `main.cf`:

```conf
smtpd_recipient_restrictions = check_policy_service inet:127.0.0.1:10025
transport_maps               = tcp:127.0.0.1:10026
smtpd_policy_service_default_action = DUNNO
```

Reload Postfix; agent registers via `RegisterNode` RPC and starts heartbeating.

## 7. Tests

```bash
make test          # all tests with race detection
make lint          # golangci-lint
go test ./pkg/...  # protocol library unit tests, no docker needed
```

Integration tests under `internal/tests` and `apps/control-plane/service/repository/*_test.go` use `testcontainers-go` to spin Postgres up; Docker must be running.

## What's next

- [`OPERATIONS.md`](OPERATIONS.md) — full external-system wiring
- [`components/control-plane.md`](components/control-plane.md) — what's wired up in `main.go` and where the logic lives
- [`subsystems/identity.md`](subsystems/identity.md) — domain onboarding walkthrough
