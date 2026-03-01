# Stawi Email — Implementation Guide for Developers

> **Purpose:** This document provides everything a developer needs to build the Stawi Email
> Deliverability Control Plane. It is written to be self-contained — follow it top to bottom.
>
> **Prerequisite reading:** `ARCHITECTURE.md` in this same directory for the system design.
> This document covers the **how** — exact code patterns, file structures, commands, and
> step-by-step implementation for every subsystem.

---

## Table of Contents

1. [Project Setup](#1-project-setup)
2. [Code Patterns & Conventions](#2-code-patterns--conventions)
3. [Protobuf API Definitions](#3-protobuf-api-definitions)
4. [Data Models & Repository Layer](#4-data-models--repository-layer)
5. [Service Initialization & Lifecycle](#5-service-initialization--lifecycle)
6. [DNS Adapter Implementation](#6-dns-adapter-implementation)
7. [Identity Manager (DKIM/SPF/DMARC)](#7-identity-manager-dkimspfdmarc)
8. [MTA Agent — Postfix](#8-mta-agent--postfix)
9. [MTA Plugin — Haraka](#9-mta-plugin--haraka)
10. [Feedback Ingestion Pipeline](#10-feedback-ingestion-pipeline)
11. [Reputation Aggregator](#11-reputation-aggregator)
12. [Policy Engine](#12-policy-engine)
13. [Warmup Scheduler](#13-warmup-scheduler)
14. [Testing Strategy](#14-testing-strategy)
15. [Deployment & Docker](#15-deployment--docker)
16. [Common Mistakes & How to Avoid Them](#16-common-mistakes--how-to-avoid-them)
17. [Glossary](#17-glossary)

---

## 1. Project Setup

### 1.1 Repository Structure

This project lives at `stawi.email` and follows the antinvestor multi-app monorepo pattern.

```
stawi.email/
├── go.mod
├── go.sum
├── ARCHITECTURE.md          # System design (read first)
├── ADR.md                   # This file
│
├── apps/
│   ├── control-plane/       # Main control plane binary
│   │   ├── cmd/
│   │   │   └── main.go
│   │   ├── config/
│   │   │   └── config.go
│   │   └── service/
│   │       ├── handlers/    # Connect RPC + HTTP handlers
│   │       ├── business/    # Domain logic
│   │       ├── repository/  # Data access (GORM)
│   │       ├── models/      # GORM model structs
│   │       └── events/      # NATS event handlers
│   │
│   └── agent/               # MTA sidecar agent binary
│       ├── cmd/
│       │   └── main.go
│       ├── config/
│       │   └── config.go
│       └── service/
│           ├── postfix/     # Postfix TCP servers (policy + transport)
│           ├── logtail/     # Postfix log parser
│           ├── queue/       # Queue inspector (postqueue -j)
│           └── upstream/    # gRPC client to control plane
│
├── plugins/
│   └── haraka/              # Haraka JavaScript plugin
│       ├── package.json
│       └── stawi.js
│
├── pkg/                     # Shared Go packages (used by both apps)
│   ├── dkim/                # DKIM key generation & signing
│   ├── spf/                 # SPF record builder & validator
│   ├── dmarc/               # DMARC XML report parser
│   ├── arf/                 # ARF (Feedback Loop) parser
│   ├── dnsutil/             # DNS propagation checker
│   ├── isp/                 # ISP classification (gmail, outlook, yahoo, other)
│   └── dsn/                 # DSN code classifier
│
├── adapters/                # External system adapters
│   ├── dns/
│   │   ├── interface.go     # DNSAdapter interface
│   │   ├── cloudflare/
│   │   │   └── cloudflare.go
│   │   └── route53/
│   │       └── route53.go
│   └── external/
│       ├── postmaster/      # Google Postmaster Tools API v2
│       ├── snds/            # Microsoft SNDS
│       └── blocklist/       # DNSBL checker
│
├── internal/                # Shared internal code (not importable outside module)
│   ├── events/              # Shared event definitions
│   ├── apperrors/           # Error types with retriable classification
│   └── tests/               # Shared test utilities
│
├── migrations/              # SQL migration files
│   ├── 000001_initial_schema.up.sql
│   ├── 000001_initial_schema.down.sql
│   └── ...
│
├── deploy/
│   ├── docker/
│   │   ├── Dockerfile.control-plane
│   │   ├── Dockerfile.agent
│   │   └── docker-compose.yml
│   └── k8s/
│       ├── control-plane.yaml
│       ├── agent-daemonset.yaml
│       └── infrastructure.yaml
│
└── scripts/
    ├── generate.sh          # buf generate
    └── migrate.sh           # database migrations
```

### 1.2 Initialize the Go Module

```bash
cd /home/j/code/stawi.email

# Initialize go module
go mod init github.com/antinvestor/stawi-email

# Add core dependencies
go get github.com/pitabwire/frame@latest
go get github.com/pitabwire/util@latest
go get connectrpc.com/connect@latest
go get google.golang.org/protobuf@latest
go get gorm.io/gorm@latest

# Add DNS provider SDKs
go get github.com/cloudflare/cloudflare-go@latest

# Add crypto for DKIM
go get crypto/rsa
go get crypto/ed25519

# Add XML parsing for DMARC
go get encoding/xml

# Add testing dependencies
go get github.com/stretchr/testify@latest
```

### 1.3 Development Dependencies

```bash
# Install buf CLI (protobuf tooling)
# See: https://buf.build/docs/installation
go install github.com/bufbuild/buf/cmd/buf@latest

# Install connect-go code generator
go install connectrpc.com/connect/cmd/protoc-gen-connect-go@latest
go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
```

### 1.4 Local Development Environment

```yaml
# deploy/docker/docker-compose.yml
services:
  postgres:
    image: postgres:16
    environment:
      POSTGRES_DB: stawi_email_dev
      POSTGRES_USER: dev
      POSTGRES_PASSWORD: dev
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data

  nats:
    image: nats:latest
    command: ["--jetstream", "--store_dir=/data", "-m", "8222"]
    ports:
      - "4222:4222"
      - "8222:8222"

  valkey:
    image: valkey/valkey:latest
    ports:
      - "6379:6379"

volumes:
  pgdata:
```

Start with:
```bash
docker compose -f deploy/docker/docker-compose.yml up -d
```

### 1.5 Environment Variables for Local Development

Create a `.env` file (never commit this):

```bash
# .env — local development only
SERVICE_NAME=stawi-email-control-plane
LOG_LEVEL=debug
LOG_FORMAT=text
PORT=:7000

# Database
DATABASE_URL=postgres://dev:dev@localhost:5432/stawi_email_dev?sslmode=disable
DO_MIGRATION=true

# NATS
EVENTS_QUEUE_URL=nats://localhost:4222

# Valkey
CACHE_URL=redis://localhost:6379

# Cloudflare (for DNS adapter — get from CF dashboard)
CLOUDFLARE_API_TOKEN=your-token-here

# Google Postmaster (OAuth2)
GOOGLE_POSTMASTER_CLIENT_ID=
GOOGLE_POSTMASTER_CLIENT_SECRET=
```

---

## 2. Code Patterns & Conventions

These patterns are mandatory. They match the existing antinvestor ecosystem exactly.

### 2.1 Configuration Pattern

Every app has a config struct that embeds `config.ConfigurationDefault`:

```go
// apps/control-plane/config/config.go
package config

import (
    "github.com/pitabwire/frame/config"
)

// ControlPlaneConfig holds all configuration for the control plane service.
// Fields are populated from environment variables via the env tags.
// envDefault provides the fallback value when the env var is not set.
type ControlPlaneConfig struct {
    config.ConfigurationDefault

    // --- External Service URIs ---
    // These point to other antinvestor services this control plane needs.
    NotificationServiceURI string `envDefault:"127.0.0.1:7005" env:"NOTIFICATION_SERVICE_URI"`
    ProfileServiceURI      string `envDefault:"127.0.0.1:7005" env:"PROFILE_SERVICE_URI"`
    SettingsServiceURI     string `envDefault:"127.0.0.1:7005" env:"SETTINGS_SERVICE_URI"`

    // --- Queue URIs ---
    // "mem://" prefix = in-memory (development only)
    // "nats://" prefix = NATS JetStream (production)
    //
    // IMPORTANT: The queue NAME is the logical identifier used in code.
    // The queue URI is the physical connection string.
    // They are always configured as a pair.
    QueueDeliveryEventsName string `envDefault:"signals.delivery" env:"QUEUE_DELIVERY_EVENTS_NAME"`
    QueueDeliveryEventsURI  string `envDefault:"mem://signals.delivery" env:"QUEUE_DELIVERY_EVENTS_URI"`

    QueueDMARCSignalsName string `envDefault:"signals.dmarc" env:"QUEUE_DMARC_SIGNALS_NAME"`
    QueueDMARCSignalsURI  string `envDefault:"mem://signals.dmarc" env:"QUEUE_DMARC_SIGNALS_URI"`

    QueueComplaintSignalsName string `envDefault:"signals.complaint" env:"QUEUE_COMPLAINT_SIGNALS_NAME"`
    QueueComplaintSignalsURI  string `envDefault:"mem://signals.complaint" env:"QUEUE_COMPLAINT_SIGNALS_URI"`

    QueueReputationSignalsName string `envDefault:"signals.reputation" env:"QUEUE_REPUTATION_SIGNALS_NAME"`
    QueueReputationSignalsURI  string `envDefault:"mem://signals.reputation" env:"QUEUE_REPUTATION_SIGNALS_URI"`

    QueuePolicyDecisionsName string `envDefault:"policy.decision" env:"QUEUE_POLICY_DECISIONS_NAME"`
    QueuePolicyDecisionsURI  string `envDefault:"mem://policy.decision" env:"QUEUE_POLICY_DECISIONS_URI"`

    // --- DNS Provider ---
    CloudflareAPIToken string `envDefault:"" env:"CLOUDFLARE_API_TOKEN"`

    // --- Google Postmaster ---
    GooglePostmasterClientID     string `envDefault:"" env:"GOOGLE_POSTMASTER_CLIENT_ID"`
    GooglePostmasterClientSecret string `envDefault:"" env:"GOOGLE_POSTMASTER_CLIENT_SECRET"`

    // --- Operational ---
    // How often to check blocklists (in minutes)
    BlocklistCheckIntervalMin int `envDefault:"60" env:"BLOCKLIST_CHECK_INTERVAL_MIN"`
    // How often to poll Google Postmaster (in minutes)
    PostmasterPollIntervalMin int `envDefault:"360" env:"POSTMASTER_POLL_INTERVAL_MIN"`
}
```

**Rules:**
- Every env var gets an `envDefault` tag — the service MUST start with zero configuration for development
- Queue URIs default to `mem://` for local dev, switched to `nats://` in production via env vars
- Secrets (API tokens, passwords) default to empty string — never hardcode secrets
- Service URIs default to localhost ports matching the ecosystem

### 2.2 Error Handling Pattern

```go
// internal/apperrors/errors.go
package apperrors

import "fmt"

// Error codes follow HTTP status conventions.
// 400-499 = client errors (non-retriable, fix your request)
// 500-599 = server errors (retriable, try again later)
type Error struct {
    Code    int
    Message string
    Cause   error
}

func (e *Error) Error() string {
    if e.Cause != nil {
        return fmt.Sprintf("[%d] %s: %v", e.Code, e.Message, e.Cause)
    }
    return fmt.Sprintf("[%d] %s", e.Code, e.Message)
}

func (e *Error) Unwrap() error { return e.Cause }

// IsRetriable returns true for 500-level errors.
// This is checked by queue workers to decide whether to requeue or discard.
func (e *Error) IsRetriable() bool {
    return e.Code >= 500 && e.Code < 600
}

// Extend creates a new error with the same code but a more specific message.
func (e *Error) Extend(msg string) *Error {
    return &Error{Code: e.Code, Message: msg, Cause: e}
}

// --- Non-retriable errors (400s) ---
// Use these when the request itself is wrong.

var ErrBadRequest      = &Error{Code: 400, Message: "bad request"}
var ErrNotFound        = &Error{Code: 404, Message: "not found"}
var ErrConflict        = &Error{Code: 409, Message: "conflict"}
var ErrUnprocessable   = &Error{Code: 422, Message: "unprocessable entity"}

// --- Retriable errors (500s) ---
// Use these when something downstream failed but might work on retry.

var ErrInternal        = &Error{Code: 500, Message: "internal error"}
var ErrBadGateway      = &Error{Code: 502, Message: "bad gateway"}
var ErrServiceUnavail  = &Error{Code: 503, Message: "service unavailable"}
var ErrGatewayTimeout  = &Error{Code: 504, Message: "gateway timeout"}
```

**When to use which:**
| Situation | Error | Why |
|-----------|-------|-----|
| Domain already exists | `ErrConflict` | Client should not retry with same domain |
| DNS provider API returned 500 | `ErrBadGateway` | Retry later, provider might recover |
| DKIM key not found | `ErrNotFound` | Client error, won't fix itself |
| NATS publish failed | `ErrServiceUnavail` | Queue might recover, retry |
| Invalid SPF record format | `ErrBadRequest` | Fix the input |
| Database write failed | `ErrInternal` | Might be transient |

### 2.3 Data Model Pattern

Every model embeds `data.BaseModel` from Frame. This gives you:
- Auto-generated `ID` (xid format, globally unique, sortable)
- `CreatedAt`, `ModifiedAt` timestamps
- `DeletedAt` for soft deletes
- `TenantID`, `PartitionID`, `AccessID` for multi-tenancy (auto-populated from JWT claims)
- `Version` for optimistic locking

```go
// apps/control-plane/service/models/sending_domain.go
package models

import (
    "time"

    "github.com/pitabwire/frame/data"
)

// SendingDomain represents a domain configured for sending email.
//
// State machine:
//   CREATED -> PENDING_VERIFICATION -> ACTIVE -> SUSPENDED
//                    |                              |
//                    +-> VERIFICATION_FAILED        +-> ACTIVE (on resolve)
//
// A domain in SUSPENDED state cannot send email. The policy engine
// can suspend a domain automatically (e.g., complaint rate too high).
type SendingDomain struct {
    data.BaseModel

    Domain string `gorm:"type:varchar(255);not null;uniqueIndex:idx_tenant_domain,composite:tenant_domain"`
    State  string `gorm:"type:varchar(30);not null;default:'CREATED'"`

    // SPF
    SPFRecord      string `gorm:"type:text"`
    SPFLookupCount int    `gorm:"type:int"`
    SPFVerifiedAt  *time.Time

    // DMARC
    DMARCPolicy     string `gorm:"type:varchar(20);default:'none'"` // none, quarantine, reject
    DMARCPct        int    `gorm:"type:int;default:100"`
    DMARCRUA        string `gorm:"type:varchar(255)"`
    DMARCVerifiedAt *time.Time

    // Properties stores arbitrary metadata as JSONB
    Properties data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

// TableName overrides GORM's default table name.
func (SendingDomain) TableName() string {
    return "sending_domains"
}
```

**Rules for models:**
- Always embed `data.BaseModel` — never create your own ID/timestamp fields
- Use `*time.Time` (pointer) for nullable timestamp columns
- Use `data.JSONMap` for JSONB columns — it handles marshaling/unmarshaling
- Define `TableName()` explicitly — never rely on GORM's pluralization
- Add GORM tags for constraints: `uniqueIndex`, `not null`, `default`
- Document the state machine in the struct comment

### 2.4 Repository Pattern

Use Frame's generic `BaseRepository[T]` for all CRUD. Only write custom repository methods for complex queries.

```go
// apps/control-plane/service/repository/domains.go
package repository

import (
    "context"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/pitabwire/frame/datastore"
    "github.com/pitabwire/frame/datastore/pool"
    "github.com/pitabwire/frame/workerpool"
)

// DomainRepository handles all database operations for SendingDomain.
//
// It embeds BaseRepository which provides:
//   GetByID, Create, Update, Delete, Search, Count, GetAllBy, GetLastestBy
//
// Only add custom methods here for queries that BaseRepository can't express.
type DomainRepository struct {
    datastore.BaseRepository[models.SendingDomain]
}

// NewDomainRepository creates a repository instance.
// pool = the database connection pool (from svc.DatastoreManager().GetPool(ctx, ""))
// wm = the worker pool manager (from svc.WorkManager())
func NewDomainRepository(pool pool.Pool, wm workerpool.Manager) *DomainRepository {
    return &DomainRepository{
        BaseRepository: datastore.NewBaseRepository[models.SendingDomain](pool, wm),
    }
}

// GetByDomain finds a sending domain by its domain name within a tenant.
// Returns nil, nil if not found.
func (r *DomainRepository) GetByDomain(ctx context.Context, domain string) (*models.SendingDomain, error) {
    // GetLastestBy returns the most recently created record matching the filter.
    // The second argument is the column name, third is the value.
    return r.GetLastestBy(ctx, "domain", domain)
}

// GetActiveByTenant returns all active sending domains for a tenant.
func (r *DomainRepository) GetActiveByTenant(ctx context.Context, tenantID string) ([]models.SendingDomain, error) {
    // GetAllBy returns all records matching the filter.
    return r.GetAllBy(ctx, "tenant_id = ? AND state = ?", tenantID, "ACTIVE")
}

// CountByState counts domains in a given state for a tenant.
func (r *DomainRepository) CountByState(ctx context.Context, tenantID string, state string) (int64, error) {
    return r.CountBy(ctx, "tenant_id = ? AND state = ?", tenantID, state)
}
```

**Rules for repositories:**
- One repository per model
- Always use `BaseRepository[T]` — never write raw GORM queries unless absolutely necessary
- Constructor takes `pool.Pool` and `workerpool.Manager` — these come from Frame
- Return `(*Model, error)` for single results, `([]Model, error)` for lists
- Never put business logic in repositories — only data access

### 2.5 Business Logic Pattern

Business logic lives in the `business/` package. Each business struct takes repositories and adapters as dependencies.

```go
// apps/control-plane/service/business/domain_manager.go
package business

import (
    "context"
    "fmt"

    "github.com/antinvestor/stawi-email/adapters/dns"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    "github.com/antinvestor/stawi-email/internal/apperrors"
    "github.com/antinvestor/stawi-email/pkg/dkim"
    "github.com/antinvestor/stawi-email/pkg/spf"
    "github.com/pitabwire/frame/events"
)

// DomainManager handles all business logic for sending domain lifecycle.
// It orchestrates between repositories, DNS adapters, and event emission.
type DomainManager struct {
    domainRepo *repository.DomainRepository
    dkimRepo   *repository.DKIMKeyRepository
    dnsAdapter dns.Adapter
    eventsMan  events.Manager
}

func NewDomainManager(
    domainRepo *repository.DomainRepository,
    dkimRepo *repository.DKIMKeyRepository,
    dnsAdapter dns.Adapter,
    eventsMan events.Manager,
) *DomainManager {
    return &DomainManager{
        domainRepo: domainRepo,
        dkimRepo:   dkimRepo,
        dnsAdapter: dnsAdapter,
        eventsMan:  eventsMan,
    }
}

// CreateDomain registers a new sending domain and sets up its DNS records.
//
// This is the main entry point when an operator adds a domain.
// It performs these steps:
//   1. Validate the domain name
//   2. Check for duplicates
//   3. Create the database record
//   4. Generate DKIM key pair
//   5. Compose SPF record
//   6. Compose DMARC record
//   7. Publish all DNS records via the DNS adapter
//   8. Update domain state to PENDING_VERIFICATION
//
// If any DNS operation fails, the domain stays in CREATED state.
// The operator can retry verification later via VerifyDomain().
func (dm *DomainManager) CreateDomain(ctx context.Context, domain string) (*models.SendingDomain, error) {
    // Step 1: Validate
    if domain == "" {
        return nil, apperrors.ErrBadRequest.Extend("domain name is required")
    }

    // Step 2: Check duplicate
    existing, err := dm.domainRepo.GetByDomain(ctx, domain)
    if err != nil {
        return nil, apperrors.ErrInternal.Extend(fmt.Sprintf("checking domain: %v", err))
    }
    if existing != nil {
        return nil, apperrors.ErrConflict.Extend(fmt.Sprintf("domain %s already exists", domain))
    }

    // Step 3: Create record
    sd := &models.SendingDomain{
        Domain:      domain,
        State:       "CREATED",
        DMARCPolicy: "none",
        DMARCPct:    100,
    }
    if err := dm.domainRepo.Create(ctx, sd); err != nil {
        return nil, apperrors.ErrInternal.Extend(fmt.Sprintf("creating domain: %v", err))
    }

    // Step 4: Generate DKIM key
    keyPair, err := dkim.GenerateRSA2048()
    if err != nil {
        return nil, apperrors.ErrInternal.Extend(fmt.Sprintf("generating DKIM key: %v", err))
    }

    dkimKey := &models.DKIMKey{
        DomainID:  sd.ID,
        Selector:  dkim.GenerateSelector(), // e.g., "s20260217"
        Algorithm: "rsa",
        KeySize:   2048,
        PublicKey: keyPair.PublicKeyBase64,
        // IMPORTANT: Never store the raw private key in the database.
        // Store a reference to the secret store (Vault, K8s secret, etc.)
        PrivateKeyRef: fmt.Sprintf("vault:stawi/dkim/%s/%s", domain, keyPair.Selector),
        State:         "GENERATED",
    }
    if err := dm.dkimRepo.Create(ctx, dkimKey); err != nil {
        return nil, apperrors.ErrInternal.Extend(fmt.Sprintf("storing DKIM key: %v", err))
    }

    // Step 5: Compose SPF record
    spfRecord := spf.Compose(spf.ComposerInput{
        Domain:  domain,
        IPPools: nil, // No IPs assigned yet — will be updated when IPs are assigned
    })
    sd.SPFRecord = spfRecord
    sd.SPFLookupCount = spf.CountLookups(spfRecord)

    // Step 6: Compose DMARC
    // Start with p=none (monitoring only). The policy engine will
    // progressively advance this as health metrics improve.
    sd.DMARCRUA = fmt.Sprintf("mailto:dmarc-reports@%s", domain)

    // Step 7: Publish DNS records
    dnsErr := dm.publishDNSRecords(ctx, sd, dkimKey)
    if dnsErr != nil {
        // DNS failed but domain record exists. Operator can retry.
        // Log the error but don't fail the domain creation.
        // The domain stays in CREATED state.
        _ = dm.eventsMan.Emit(ctx, "domain.dns_publish_failed", map[string]any{
            "domain_id": sd.ID,
            "domain":    domain,
            "error":     dnsErr.Error(),
        })
        // Update domain with SPF/DMARC config even though DNS publish failed
        _ = dm.domainRepo.Update(ctx, sd)
        return sd, nil
    }

    // Step 8: DNS published successfully — move to pending verification
    sd.State = "PENDING_VERIFICATION"
    if err := dm.domainRepo.Update(ctx, sd); err != nil {
        return nil, apperrors.ErrInternal.Extend(fmt.Sprintf("updating domain state: %v", err))
    }

    return sd, nil
}

func (dm *DomainManager) publishDNSRecords(ctx context.Context, sd *models.SendingDomain, dkimKey *models.DKIMKey) error {
    zone := sd.Domain

    // Publish DKIM record
    // Format: selector._domainkey.domain TXT "v=DKIM1; k=rsa; p=BASE64PUBLIC"
    dkimFQDN := fmt.Sprintf("%s._domainkey.%s", dkimKey.Selector, sd.Domain)
    dkimValue := fmt.Sprintf("v=DKIM1; k=%s; p=%s", dkimKey.Algorithm, dkimKey.PublicKey)
    if err := dm.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
        Name:  dkimFQDN,
        Type:  "TXT",
        Value: dkimValue,
        TTL:   3600,
    }); err != nil {
        return fmt.Errorf("publishing DKIM record: %w", err)
    }

    // Publish SPF record
    // Format: domain TXT "v=spf1 ... ~all"
    if sd.SPFRecord != "" {
        if err := dm.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
            Name:  sd.Domain,
            Type:  "TXT",
            Value: sd.SPFRecord,
            TTL:   3600,
        }); err != nil {
            return fmt.Errorf("publishing SPF record: %w", err)
        }
    }

    // Publish DMARC record
    // Format: _dmarc.domain TXT "v=DMARC1; p=none; rua=mailto:..."
    dmarcValue := fmt.Sprintf("v=DMARC1; p=%s; pct=%d; rua=%s",
        sd.DMARCPolicy, sd.DMARCPct, sd.DMARCRUA)
    if err := dm.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
        Name:  fmt.Sprintf("_dmarc.%s", sd.Domain),
        Type:  "TXT",
        Value: dmarcValue,
        TTL:   3600,
    }); err != nil {
        return fmt.Errorf("publishing DMARC record: %w", err)
    }

    return nil
}
```

**Rules for business logic:**
- One manager per domain concept (DomainManager, WarmupManager, PolicyManager, etc.)
- Constructor takes all dependencies — never access globals
- Every public method documents its steps in comments
- Errors are wrapped with context using `apperrors`
- DNS failures don't cascade — domain creation succeeds even if DNS fails
- State transitions are explicit and documented

### 2.6 Event Handler Pattern

Events connect subsystems asynchronously. Every event implements Frame's `events.EventI` interface.

```go
// internal/events/reputation_updated.go
package events

import (
    "context"
    "encoding/json"
    "fmt"

    "github.com/pitabwire/frame/events"
)

const ReputationUpdatedEventName = "reputation.updated"

// ReputationUpdatedPayload is the data published when a reputation score changes.
type ReputationUpdatedPayload struct {
    TenantID string  `json:"tenant_id"`
    Domain   string  `json:"domain"`
    IP       string  `json:"ip"`
    ISP      string  `json:"isp"`
    OldScore float64 `json:"old_score"`
    NewScore float64 `json:"new_score"`
    Band     string  `json:"band"` // CRITICAL, BAD, FAIR, GOOD, EXCELLENT
}

// ReputationUpdatedEvent handles reputation change events.
// When a reputation score changes, the policy engine evaluates
// whether any policies should fire (e.g., throttle on low score).
type ReputationUpdatedEvent struct {
    policyEvaluator PolicyEvaluator // interface to policy engine
}

// PolicyEvaluator is an interface so we can test without the real policy engine.
type PolicyEvaluator interface {
    EvaluateForDomain(ctx context.Context, tenantID, domain string) error
}

func NewReputationUpdatedEvent(pe PolicyEvaluator) *ReputationUpdatedEvent {
    return &ReputationUpdatedEvent{policyEvaluator: pe}
}

// Name returns the event's unique identifier.
// This MUST match exactly what publishers use in eventsMan.Emit(ctx, name, ...).
func (e *ReputationUpdatedEvent) Name() string {
    return ReputationUpdatedEventName
}

// PayloadType returns a zero-value instance of the payload struct.
// Frame uses this to deserialize the message.
func (e *ReputationUpdatedEvent) PayloadType() any {
    return &ReputationUpdatedPayload{}
}

// Validate checks that the payload has required fields.
// Called before Execute. Return an error to reject the event.
func (e *ReputationUpdatedEvent) Validate(ctx context.Context, payload any) error {
    p, ok := payload.(*ReputationUpdatedPayload)
    if !ok {
        return fmt.Errorf("invalid payload type: expected *ReputationUpdatedPayload, got %T", payload)
    }
    if p.Domain == "" {
        return fmt.Errorf("domain is required")
    }
    if p.TenantID == "" {
        return fmt.Errorf("tenant_id is required")
    }
    return nil
}

// Execute is called when the event is received from the queue.
// This is where the actual work happens.
func (e *ReputationUpdatedEvent) Execute(ctx context.Context, payload any) error {
    p := payload.(*ReputationUpdatedPayload)

    // Trigger policy evaluation for this domain
    return e.policyEvaluator.EvaluateForDomain(ctx, p.TenantID, p.Domain)
}
```

**Publishing an event:**
```go
// Anywhere you have access to eventsMan:
err := eventsMan.Emit(ctx, events.ReputationUpdatedEventName, &events.ReputationUpdatedPayload{
    TenantID: "tenant-123",
    Domain:   "example.com",
    IP:       "203.0.113.10",
    NewScore: 35.0,
    Band:     "BAD",
})
```

### 2.7 Queue Worker Pattern

For high-throughput data ingestion (delivery events from MTA agents), use a direct queue subscriber instead of the events system.

```go
// apps/control-plane/service/events/delivery_ingester.go
package events

import (
    "context"
    "encoding/json"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/pitabwire/util"
)

// DeliveryEventIngester implements queue.SubscribeWorker.
// It receives delivery events from MTA agents and persists them.
//
// This is a HOT PATH — every email delivery generates one event.
// Keep processing fast. Do NOT call external APIs here.
type DeliveryEventIngester struct {
    telemetryRepo *repository.TelemetryRepository
}

func NewDeliveryEventIngester(telemetryRepo *repository.TelemetryRepository) *DeliveryEventIngester {
    return &DeliveryEventIngester{telemetryRepo: telemetryRepo}
}

// Handle processes a single delivery event from the queue.
//
// The queue.SubscribeWorker contract:
//   - Return nil = message acknowledged, removed from queue
//   - Return error = message will be redelivered (with backoff)
//
// IMPORTANT: This method must be idempotent. The same event may be
// delivered more than once (at-least-once semantics).
func (d *DeliveryEventIngester) Handle(ctx context.Context, metadata map[string]string, payload []byte) error {
    var event models.DeliveryEvent
    if err := json.Unmarshal(payload, &event); err != nil {
        // Bad payload — log and discard (don't retry, it won't fix itself)
        util.Log(ctx).With("err", err).Error("failed to unmarshal delivery event")
        return nil // return nil to ack the message
    }

    // Persist to time-partitioned table
    if err := d.telemetryRepo.InsertDeliveryEvent(ctx, &event); err != nil {
        // Database error — retry by returning error
        return err
    }

    return nil
}
```

**Registering the worker in main.go:**
```go
deliveryIngester := events.NewDeliveryEventIngester(telemetryRepo)

serviceOptions := []frame.Option{
    frame.WithRegisterSubscriber(
        cfg.QueueDeliveryEventsName,  // logical name: "signals.delivery"
        cfg.QueueDeliveryEventsURI,   // connection: "nats://localhost:4222"
        deliveryIngester,             // implements queue.SubscribeWorker
    ),
}
```

### 2.8 HTTP Handler Pattern

For webhook endpoints and operator API (non-RPC routes):

```go
// apps/control-plane/service/handlers/health.go
package handlers

import (
    "encoding/json"
    "net/http"
)

// Server holds all handler dependencies.
type Server struct {
    domainManager  *business.DomainManager
    warmupManager  *business.WarmupManager
    policyManager  *business.PolicyManager
}

func NewServer(dm *business.DomainManager, wm *business.WarmupManager, pm *business.PolicyManager) *Server {
    return &Server{
        domainManager: dm,
        warmupManager: wm,
        policyManager: pm,
    }
}

// NewRouterV1 creates the HTTP route table.
// This is passed to frame.WithHTTPHandler().
func (s *Server) NewRouterV1() *http.ServeMux {
    mux := http.NewServeMux()

    // Health check
    mux.HandleFunc("GET /health", s.handleHealth)

    // Domain CRUD (REST endpoints alongside Connect RPC)
    mux.HandleFunc("GET /api/v1/domains", s.handleListDomains)
    mux.HandleFunc("POST /api/v1/domains", s.handleCreateDomain)
    mux.HandleFunc("GET /api/v1/domains/{id}", s.handleGetDomain)
    mux.HandleFunc("POST /api/v1/domains/{id}/verify", s.handleVerifyDomain)

    // Webhook receivers
    mux.HandleFunc("POST /webhooks/dmarc-report", s.handleDMARCReportWebhook)

    return mux
}

func (s *Server) handleHealth(w http.ResponseWriter, r *http.Request) {
    w.Header().Set("Content-Type", "application/json")
    json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
}

func (s *Server) handleGetDomain(w http.ResponseWriter, r *http.Request) {
    id := r.PathValue("id") // Go 1.22+ path parameter extraction
    domain, err := s.domainManager.GetByID(r.Context(), id)
    if err != nil {
        http.Error(w, err.Error(), http.StatusInternalServerError)
        return
    }
    if domain == nil {
        http.Error(w, "not found", http.StatusNotFound)
        return
    }
    w.Header().Set("Content-Type", "application/json")
    json.NewEncoder(w).Encode(domain)
}
```

---

## 3. Protobuf API Definitions

### 3.1 Where to Create Them

Protobuf definitions go in the shared antinvestor APIs repository:

```
/home/j/code/antinvestor/apis/proto/deliverability/
├── buf.yaml
└── deliverability/
    └── v1/
        └── deliverability.proto
```

### 3.2 buf.yaml

```yaml
# /home/j/code/antinvestor/apis/proto/deliverability/buf.yaml
version: v2
name: buf.build/antinvestor/deliverability
deps:
  - buf.build/antinvestor/common
  - buf.build/bufbuild/protovalidate
  - buf.build/gnostic/gnostic
lint:
  use: [STANDARD]
  except: [FIELD_NOT_REQUIRED, PACKAGE_NO_IMPORT_CYCLE]
breaking:
  use: [FILE]
  except: [EXTENSION_NO_DELETE, FIELD_SAME_DEFAULT]
```

And add `deliverability` to the workspace:

```yaml
# /home/j/code/antinvestor/apis/proto/buf.work.yaml
version: v1
directories:
  - common
  - notification
  - deliverability   # <-- add this line
  # ... other services
```

### 3.3 Protobuf Conventions

These rules are non-negotiable — they match the existing ecosystem:

1. **Package naming:** `deliverability.v1`
2. **Go package:** `github.com/antinvestor/apis/go/deliverability/v1;deliverabilityv1`
3. **ID validation:** All string IDs use pattern `[0-9a-z_-]{3,40}`
4. **Annotations:** Every service and RPC gets `gnostic.openapi.v3` annotations
5. **Security:** All services declare BearerAuth security scheme
6. **Common types:** Import and use `common.v1.SearchRequest`, `common.v1.StatusRequest`, etc.
7. **Streaming:** List/Search RPCs return `stream` responses
8. **Extras field:** Every major message has a `google.protobuf.Struct extras` field for extensibility

### 3.4 Full Protobuf Definition

```protobuf
// /home/j/code/antinvestor/apis/proto/deliverability/deliverability/v1/deliverability.proto
syntax = "proto3";

package deliverability.v1;

import "buf/validate/validate.proto";
import "common/v1/common.proto";
import "google/protobuf/struct.proto";
import "google/protobuf/timestamp.proto";
import "gnostic/openapi/v3/annotations.proto";

option go_package = "github.com/antinvestor/apis/go/deliverability/v1;deliverabilityv1";

option (gnostic.openapi.v3.document) = {
  info: {
    title: "Stawi Email Deliverability Control Plane"
    version: "v1.0.0"
    description: "Control plane and policy engine for email delivery infrastructure."
    contact: { name: "Stawi Email", url: "https://stawi.email" }
  }
  components: {
    security_schemes: {
      additional_properties: [
        {
          name: "BearerAuth"
          value: {
            security_scheme: {
              type: "http"
              scheme: "bearer"
              bearer_format: "JWT"
            }
          }
        }
      ]
    }
  }
};

// ===========================
// ENUMS
// ===========================

// DomainState tracks where a sending domain is in its lifecycle.
enum DomainState {
  DOMAIN_STATE_UNSPECIFIED = 0;
  DOMAIN_STATE_CREATED = 1;
  DOMAIN_STATE_PENDING_VERIFICATION = 2;
  DOMAIN_STATE_ACTIVE = 3;
  DOMAIN_STATE_SUSPENDED = 4;
  DOMAIN_STATE_VERIFICATION_FAILED = 5;
}

// DKIMKeyState tracks where a DKIM key is in its rotation lifecycle.
enum DKIMKeyState {
  DKIM_KEY_STATE_UNSPECIFIED = 0;
  DKIM_KEY_STATE_GENERATED = 1;
  DKIM_KEY_STATE_PROPAGATING = 2;
  DKIM_KEY_STATE_ACTIVE = 3;
  DKIM_KEY_STATE_RETIRING = 4;
  DKIM_KEY_STATE_RETIRED = 5;
  DKIM_KEY_STATE_REVOKED = 6;
}

// WarmupState tracks where an IP is in its warmup lifecycle.
enum WarmupState {
  WARMUP_STATE_UNSPECIFIED = 0;
  WARMUP_STATE_NEW = 1;
  WARMUP_STATE_WARMING = 2;
  WARMUP_STATE_PAUSED = 3;
  WARMUP_STATE_WARM = 4;
  WARMUP_STATE_COOLING = 5;
}

// ReputationBand is a human-readable reputation classification.
enum ReputationBand {
  REPUTATION_BAND_UNSPECIFIED = 0;
  REPUTATION_BAND_CRITICAL = 1;  // 0-20
  REPUTATION_BAND_BAD = 2;       // 20-40
  REPUTATION_BAND_FAIR = 3;      // 40-60
  REPUTATION_BAND_GOOD = 4;      // 60-80
  REPUTATION_BAND_EXCELLENT = 5; // 80-100
}

// ===========================
// MESSAGES — Domain Management
// ===========================

message SendingDomain {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string tenant_id = 2;
  string domain = 3;
  DomainState state = 4;

  // SPF
  string spf_record = 10;
  int32 spf_lookup_count = 11;
  bool spf_verified = 12;

  // DMARC
  string dmarc_policy = 20;  // none, quarantine, reject
  int32 dmarc_pct = 21;
  string dmarc_rua = 22;
  bool dmarc_verified = 23;

  // DKIM
  bool dkim_verified = 30;

  // Health
  float health_score = 40;
  ReputationBand reputation_band = 41;

  google.protobuf.Timestamp created_at = 90;
  google.protobuf.Timestamp modified_at = 91;
  google.protobuf.Struct extras = 100;
}

message DKIMKey {
  string id = 1;
  string domain_id = 2;
  string selector = 3;
  string algorithm = 4;
  DKIMKeyState state = 5;
  string public_key = 6;  // Base64 encoded
  google.protobuf.Timestamp activated_at = 10;
  google.protobuf.Timestamp retired_at = 11;
  google.protobuf.Timestamp created_at = 90;
}

// ===========================
// MESSAGES — IP Management
// ===========================

message IPPool {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string tenant_id = 2;
  string name = 3;
  string purpose = 4;  // transactional, marketing, warmup
  common.v1.STATE state = 5;
  repeated IPAddress addresses = 10;
  google.protobuf.Timestamp created_at = 90;
  google.protobuf.Struct extras = 100;
}

message IPAddress {
  string id = 1;
  string pool_id = 2;
  string ip = 3;
  string ptr_record = 4;
  WarmupState warmup_state = 5;
  int32 warmup_day = 6;
  google.protobuf.Timestamp last_used = 10;
  google.protobuf.Timestamp created_at = 90;
}

// ===========================
// MESSAGES — Policy
// ===========================

message Policy {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string tenant_id = 2;
  string name = 3;
  string description = 4;
  int32 priority = 5;     // lower = higher priority
  bool enabled = 6;
  google.protobuf.Struct conditions = 10;
  google.protobuf.Struct actions = 11;
  int32 cooldown_seconds = 12;
  google.protobuf.Timestamp last_fired = 13;
  google.protobuf.Timestamp created_at = 90;
  google.protobuf.Struct extras = 100;
}

// ===========================
// MESSAGES — Reputation
// ===========================

message ReputationSnapshot {
  string domain = 1;
  string ip = 2;
  string isp = 3;
  float score = 4;
  ReputationBand band = 5;
  float bounce_rate = 10;
  float deferral_rate = 11;
  float complaint_rate = 12;
  float dkim_pass_rate = 13;
  float spf_pass_rate = 14;
  int32 blocklist_count = 15;
  google.protobuf.Timestamp computed_at = 20;
}

// ===========================
// MESSAGES — Warmup
// ===========================

message WarmupPlan {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string pool_id = 2;
  string domain_id = 3;   // optional — empty means all domains
  WarmupState state = 4;
  int32 current_day = 5;
  google.protobuf.Struct schedule = 10;  // per-ISP daily limits
  google.protobuf.Timestamp started_at = 11;
  google.protobuf.Timestamp created_at = 90;
}

// ===========================
// MESSAGES — MTA Nodes
// ===========================

message MTANode {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string tenant_id = 2;
  string type = 3;       // postfix, haraka, powermta, postal
  string hostname = 4;
  common.v1.STATE state = 5;
  google.protobuf.Timestamp last_seen = 10;
  google.protobuf.Struct extras = 100;
}

// ===========================
// MESSAGES — Delivery Telemetry
// ===========================

message DeliveryEvent {
  string mta_node_id = 1;
  string queue_id = 2;
  string sender_domain = 3;
  string recipient_domain = 4;
  string ip = 5;
  string pool_id = 6;
  string status = 7;       // sent, deferred, bounced, expired
  string dsn_code = 8;     // e.g., "5.1.1"
  string dsn_class = 9;    // hard_bounce, soft_bounce, policy, quota
  string response_text = 10;
  google.protobuf.Timestamp timestamp = 20;
}

// ===========================
// REQUEST/RESPONSE MESSAGES
// ===========================

// --- Domain ---
message CreateDomainRequest {
  string domain = 1 [(buf.validate.field).string.min_len = 3];
  string dns_provider_id = 2;  // which DNS adapter to use
  google.protobuf.Struct extras = 100;
}
message CreateDomainResponse { SendingDomain data = 1; }

message GetDomainRequest {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
}
message GetDomainResponse { SendingDomain data = 1; }

message ListDomainsResponse { SendingDomain data = 1; }

message VerifyDomainRequest {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
}
message VerifyDomainResponse {
  SendingDomain data = 1;
  bool spf_ok = 2;
  bool dkim_ok = 3;
  bool dmarc_ok = 4;
  repeated string issues = 5;  // human-readable issue descriptions
}

message DeleteDomainRequest {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
}
message DeleteDomainResponse {}

// --- DKIM ---
message RotateDKIMRequest {
  string domain_id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string algorithm = 2;  // rsa (default) or ed25519
}
message RotateDKIMResponse { DKIMKey data = 1; }

message ListDKIMKeysRequest {
  string domain_id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
}
message ListDKIMKeysResponse { repeated DKIMKey data = 1; }

// --- IP Pool ---
message CreateIPPoolRequest {
  string name = 1 [(buf.validate.field).string.min_len = 1];
  string purpose = 2;
  google.protobuf.Struct extras = 100;
}
message CreateIPPoolResponse { IPPool data = 1; }

message GetIPPoolRequest {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
}
message GetIPPoolResponse { IPPool data = 1; }

message ListIPPoolsResponse { IPPool data = 1; }

message AddIPToPoolRequest {
  string pool_id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string ip = 2 [(buf.validate.field).string.min_len = 7];
  string ptr_record = 3;
}
message AddIPToPoolResponse { IPAddress data = 1; }

message RemoveIPFromPoolRequest {
  string pool_id = 1;
  string ip_id = 2;
}
message RemoveIPFromPoolResponse {}

// --- Warmup ---
message CreateWarmupPlanRequest {
  string pool_id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string domain_id = 2;
  google.protobuf.Struct schedule = 3;  // per-ISP daily limits
}
message CreateWarmupPlanResponse { WarmupPlan data = 1; }

message GetWarmupPlanRequest {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
}
message GetWarmupPlanResponse { WarmupPlan data = 1; }

message PauseWarmupRequest { string id = 1; }
message PauseWarmupResponse { WarmupPlan data = 1; }

message ResumeWarmupRequest { string id = 1; }
message ResumeWarmupResponse { WarmupPlan data = 1; }

// --- Policy ---
message CreatePolicyRequest {
  string name = 1 [(buf.validate.field).string.min_len = 1];
  string description = 2;
  int32 priority = 3;
  google.protobuf.Struct conditions = 10;
  google.protobuf.Struct actions = 11;
  int32 cooldown_seconds = 12;
}
message CreatePolicyResponse { Policy data = 1; }

message UpdatePolicyRequest {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
  string name = 2;
  string description = 3;
  int32 priority = 4;
  bool enabled = 5;
  google.protobuf.Struct conditions = 10;
  google.protobuf.Struct actions = 11;
  int32 cooldown_seconds = 12;
}
message UpdatePolicyResponse { Policy data = 1; }

message ListPoliciesResponse { Policy data = 1; }

message DeletePolicyRequest {
  string id = 1 [(buf.validate.field).string = { min_len: 3, max_len: 40, pattern: "^[0-9a-z_-]+$" }];
}
message DeletePolicyResponse {}

// --- Reputation ---
message GetReputationRequest {
  string domain = 1;
  string ip = 2;      // optional — filter by IP
  string isp = 3;     // optional — filter by ISP (gmail, outlook, yahoo)
}
message GetReputationResponse { ReputationSnapshot data = 1; }

message GetReputationHistoryRequest {
  string domain = 1;
  string ip = 2;
  string isp = 3;
  google.protobuf.Timestamp start = 10;
  google.protobuf.Timestamp end = 11;
}
// Returns stream of snapshots

// --- MTA Node ---
message RegisterNodeRequest {
  string type = 1;
  string hostname = 2;
  int32 agent_port = 3;
  google.protobuf.Struct extras = 100;
}
message RegisterNodeResponse { MTANode data = 1; }

message ListNodesResponse { MTANode data = 1; }

message NodeHeartbeatRequest {
  string node_id = 1;
  google.protobuf.Struct stats = 2;  // queue depth, active connections, etc.
}
message NodeHeartbeatResponse {
  google.protobuf.Timestamp server_time = 1;
  // Commands the agent should execute (e.g., pause a domain)
  repeated google.protobuf.Struct pending_commands = 2;
}

// --- Operations ---
message PauseDomainRequest { string domain_id = 1; string reason = 2; }
message PauseDomainResponse { SendingDomain data = 1; }

message ResumeDomainRequest { string domain_id = 1; }
message ResumeDomainResponse { SendingDomain data = 1; }

message PausePoolRequest { string pool_id = 1; string reason = 2; }
message PausePoolResponse { IPPool data = 1; }

message ResumePoolRequest { string pool_id = 1; }
message ResumePoolResponse { IPPool data = 1; }

// --- Health ---
message GetDomainHealthRequest { string domain_id = 1; }
message GetDomainHealthResponse {
  SendingDomain domain = 1;
  ReputationSnapshot reputation = 2;
  repeated DKIMKey dkim_keys = 3;
  bool spf_valid = 4;
  bool dmarc_valid = 5;
  repeated string warnings = 6;
}

message GetSystemHealthRequest {}
message GetSystemHealthResponse {
  int32 total_domains = 1;
  int32 active_domains = 2;
  int32 suspended_domains = 3;
  int32 total_mta_nodes = 4;
  int32 healthy_mta_nodes = 5;
  int32 total_ip_addresses = 6;
  int32 warming_ip_addresses = 7;
  int32 active_policies = 8;
  repeated string alerts = 9;
}

// ===========================
// SERVICE DEFINITION
// ===========================

service DeliverabilityService {
  // --- Domain Management ---
  rpc CreateDomain(CreateDomainRequest) returns (CreateDomainResponse) {
    option idempotency_level = IDEMPOTENT;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "createDomain"
      summary: "Register a new sending domain"
      description: "Creates a sending domain and publishes DKIM, SPF, and DMARC DNS records."
      tags: "Domains"
    };
  }
  rpc GetDomain(GetDomainRequest) returns (GetDomainResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "getDomain"
      summary: "Get a sending domain by ID"
      tags: "Domains"
    };
  }
  rpc ListDomains(common.v1.SearchRequest) returns (stream ListDomainsResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "listDomains"
      summary: "List all sending domains"
      tags: "Domains"
    };
  }
  rpc VerifyDomain(VerifyDomainRequest) returns (VerifyDomainResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "verifyDomain"
      summary: "Verify DNS records for a domain"
      description: "Checks that DKIM, SPF, and DMARC records are correctly published and propagated."
      tags: "Domains"
    };
  }
  rpc DeleteDomain(DeleteDomainRequest) returns (DeleteDomainResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "deleteDomain"
      summary: "Delete a sending domain"
      tags: "Domains"
    };
  }

  // --- DKIM ---
  rpc RotateDKIM(RotateDKIMRequest) returns (RotateDKIMResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "rotateDKIM"
      summary: "Initiate DKIM key rotation"
      description: "Generates a new DKIM key, publishes it, and begins the rotation process."
      tags: "Identity"
    };
  }
  rpc ListDKIMKeys(ListDKIMKeysRequest) returns (ListDKIMKeysResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "listDKIMKeys"
      summary: "List DKIM keys for a domain"
      tags: "Identity"
    };
  }

  // --- IP Pools ---
  rpc CreateIPPool(CreateIPPoolRequest) returns (CreateIPPoolResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "createIPPool"
      summary: "Create an IP pool"
      tags: "IP Pools"
    };
  }
  rpc GetIPPool(GetIPPoolRequest) returns (GetIPPoolResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "getIPPool"
      summary: "Get an IP pool by ID"
      tags: "IP Pools"
    };
  }
  rpc ListIPPools(common.v1.SearchRequest) returns (stream ListIPPoolsResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "listIPPools"
      summary: "List all IP pools"
      tags: "IP Pools"
    };
  }
  rpc AddIPToPool(AddIPToPoolRequest) returns (AddIPToPoolResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "addIPToPool"
      summary: "Add an IP address to a pool"
      tags: "IP Pools"
    };
  }
  rpc RemoveIPFromPool(RemoveIPFromPoolRequest) returns (RemoveIPFromPoolResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "removeIPFromPool"
      summary: "Remove an IP address from a pool"
      tags: "IP Pools"
    };
  }

  // --- Warmup ---
  rpc CreateWarmupPlan(CreateWarmupPlanRequest) returns (CreateWarmupPlanResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "createWarmupPlan"
      summary: "Create a warmup plan for an IP pool"
      tags: "Warmup"
    };
  }
  rpc GetWarmupPlan(GetWarmupPlanRequest) returns (GetWarmupPlanResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "getWarmupPlan"
      summary: "Get a warmup plan by ID"
      tags: "Warmup"
    };
  }
  rpc PauseWarmup(PauseWarmupRequest) returns (PauseWarmupResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "pauseWarmup"
      summary: "Pause a warmup plan"
      tags: "Warmup"
    };
  }
  rpc ResumeWarmup(ResumeWarmupRequest) returns (ResumeWarmupResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "resumeWarmup"
      summary: "Resume a paused warmup plan"
      tags: "Warmup"
    };
  }

  // --- Policies ---
  rpc CreatePolicy(CreatePolicyRequest) returns (CreatePolicyResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "createPolicy"
      summary: "Create a deliverability policy"
      tags: "Policies"
    };
  }
  rpc UpdatePolicy(UpdatePolicyRequest) returns (UpdatePolicyResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "updatePolicy"
      summary: "Update a policy"
      tags: "Policies"
    };
  }
  rpc ListPolicies(common.v1.SearchRequest) returns (stream ListPoliciesResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "listPolicies"
      summary: "List all policies"
      tags: "Policies"
    };
  }
  rpc DeletePolicy(DeletePolicyRequest) returns (DeletePolicyResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "deletePolicy"
      summary: "Delete a policy"
      tags: "Policies"
    };
  }

  // --- Reputation ---
  rpc GetReputation(GetReputationRequest) returns (GetReputationResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "getReputation"
      summary: "Get current reputation for a domain/IP"
      tags: "Reputation"
    };
  }
  rpc GetReputationHistory(GetReputationHistoryRequest) returns (stream ReputationSnapshot) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "getReputationHistory"
      summary: "Get reputation history over time"
      tags: "Reputation"
    };
  }

  // --- MTA Nodes ---
  rpc RegisterNode(RegisterNodeRequest) returns (RegisterNodeResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "registerNode"
      summary: "Register an MTA node with the control plane"
      tags: "MTA Nodes"
    };
  }
  rpc ListNodes(common.v1.SearchRequest) returns (stream ListNodesResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "listNodes"
      summary: "List all MTA nodes"
      tags: "MTA Nodes"
    };
  }
  rpc NodeHeartbeat(NodeHeartbeatRequest) returns (NodeHeartbeatResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "nodeHeartbeat"
      summary: "MTA agent heartbeat"
      description: "Called periodically by MTA agents to report health and receive pending commands."
      tags: "MTA Nodes"
    };
  }

  // --- Operations ---
  rpc PauseDomain(PauseDomainRequest) returns (PauseDomainResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "pauseDomain"
      summary: "Pause sending for a domain"
      tags: "Operations"
    };
  }
  rpc ResumeDomain(ResumeDomainRequest) returns (ResumeDomainResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "resumeDomain"
      summary: "Resume sending for a domain"
      tags: "Operations"
    };
  }
  rpc PausePool(PausePoolRequest) returns (PausePoolResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "pausePool"
      summary: "Pause all sending from an IP pool"
      tags: "Operations"
    };
  }
  rpc ResumePool(ResumePoolRequest) returns (ResumePoolResponse) {
    option (gnostic.openapi.v3.operation) = {
      operation_id: "resumePool"
      summary: "Resume sending from an IP pool"
      tags: "Operations"
    };
  }

  // --- Health ---
  rpc GetDomainHealth(GetDomainHealthRequest) returns (GetDomainHealthResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "getDomainHealth"
      summary: "Get comprehensive health report for a domain"
      tags: "Health"
    };
  }
  rpc GetSystemHealth(GetSystemHealthRequest) returns (GetSystemHealthResponse) {
    option idempotency_level = NO_SIDE_EFFECTS;
    option (gnostic.openapi.v3.operation) = {
      operation_id: "getSystemHealth"
      summary: "Get overall system health"
      tags: "Health"
    };
  }
}
```

---

*Continued in ADR-part2.md — covers sections 4-9 (Data Models, Service Init, DNS Adapter, Identity Manager, Postfix Agent, Haraka Plugin)*
