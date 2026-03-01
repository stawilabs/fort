# Stawi Email — Implementation Guide Part 2

> Sections 4-9: Data Models, Service Init, DNS Adapter, Identity Manager, Postfix Agent, Haraka Plugin

---

## 4. Data Models & Repository Layer

### 4.1 Complete Model Definitions

Every model file goes in `apps/control-plane/service/models/`.

```go
// apps/control-plane/service/models/tenant.go
package models

import "github.com/pitabwire/frame/data"

type Tenant struct {
    data.BaseModel
    Name       string       `gorm:"type:varchar(255);not null"`
    State      string       `gorm:"type:varchar(20);not null;default:'CREATED'"`
    Plan       string       `gorm:"type:varchar(50)"`
    Properties data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (Tenant) TableName() string { return "tenants" }
```

```go
// apps/control-plane/service/models/sending_domain.go
package models

import (
    "time"
    "github.com/pitabwire/frame/data"
)

type SendingDomain struct {
    data.BaseModel
    Domain          string     `gorm:"type:varchar(255);not null;uniqueIndex:idx_tenant_domain"`
    State           string     `gorm:"type:varchar(30);not null;default:'CREATED'"`
    SPFRecord       string     `gorm:"type:text"`
    SPFLookupCount  int
    SPFVerifiedAt   *time.Time
    DMARCPolicy     string     `gorm:"type:varchar(20);default:'none'"`
    DMARCPct        int        `gorm:"default:100"`
    DMARCRUA        string     `gorm:"type:varchar(255)"`
    DMARCVerifiedAt *time.Time
    Properties      data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (SendingDomain) TableName() string { return "sending_domains" }

// IsActive returns true if the domain can send email.
func (sd *SendingDomain) IsActive() bool { return sd.State == "ACTIVE" }

// IsSuspended returns true if the domain is suspended by policy.
func (sd *SendingDomain) IsSuspended() bool { return sd.State == "SUSPENDED" }
```

```go
// apps/control-plane/service/models/dkim_key.go
package models

import (
    "time"
    "github.com/pitabwire/frame/data"
)

type DKIMKey struct {
    data.BaseModel
    DomainID          string     `gorm:"type:varchar(50);not null;index"`
    Selector          string     `gorm:"type:varchar(63);not null;uniqueIndex:idx_domain_selector"`
    Algorithm         string     `gorm:"type:varchar(10);not null;default:'rsa'"`
    KeySize           int        `gorm:"default:2048"`
    PublicKey         string     `gorm:"type:text;not null"`
    PrivateKeyRef     string     `gorm:"type:varchar(255);not null"`
    State             string     `gorm:"type:varchar(20);not null;default:'GENERATED'"`
    DNSPublishedAt    *time.Time
    DNSVerifiedAt     *time.Time
    ActivatedAt       *time.Time
    RetirementStarted *time.Time
    RetiredAt         *time.Time
}

func (DKIMKey) TableName() string { return "dkim_keys" }

// IsActive returns true if this key is the current signing key.
func (dk *DKIMKey) IsActive() bool { return dk.State == "ACTIVE" }
```

```go
// apps/control-plane/service/models/ip_pool.go
package models

import "github.com/pitabwire/frame/data"

type IPPool struct {
    data.BaseModel
    Name       string       `gorm:"type:varchar(255);not null;uniqueIndex:idx_tenant_pool"`
    Purpose    string       `gorm:"type:varchar(50)"`
    State      string       `gorm:"type:varchar(20);not null;default:'ACTIVE'"`
    Properties data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (IPPool) TableName() string { return "ip_pools" }
```

```go
// apps/control-plane/service/models/ip_address.go
package models

import (
    "time"
    "github.com/pitabwire/frame/data"
)

type IPAddress struct {
    data.BaseModel
    PoolID      string     `gorm:"type:varchar(50);not null;index"`
    IP          string     `gorm:"type:varchar(45);not null;uniqueIndex"` // IPv4 or IPv6
    PTRRecord   string     `gorm:"type:varchar(255)"`
    State       string     `gorm:"type:varchar(20);not null;default:'NEW'"`
    WarmupState string     `gorm:"type:varchar(20);default:'NEW'"`
    WarmupDay   int        `gorm:"default:0"`
    LastUsed    *time.Time
    Properties  data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (IPAddress) TableName() string { return "ip_addresses" }
```

```go
// apps/control-plane/service/models/mta_node.go
package models

import (
    "time"
    "github.com/pitabwire/frame/data"
)

type MTANode struct {
    data.BaseModel
    Type       string       `gorm:"type:varchar(20);not null"`
    Hostname   string       `gorm:"type:varchar(255);not null"`
    AgentPort  int          `gorm:"not null;default:9090"`
    State      string       `gorm:"type:varchar(20);not null;default:'ACTIVE'"`
    LastSeen   *time.Time
    Properties data.JSONMap `gorm:"type:jsonb;default:'{}'"`
}

func (MTANode) TableName() string { return "mta_nodes" }
```

```go
// apps/control-plane/service/models/policy.go
package models

import (
    "time"
    "github.com/pitabwire/frame/data"
)

type Policy struct {
    data.BaseModel
    Name            string       `gorm:"type:varchar(255);not null"`
    Description     string       `gorm:"type:text"`
    Priority        int          `gorm:"not null;default:100"`
    Enabled         bool         `gorm:"not null;default:true"`
    Conditions      data.JSONMap `gorm:"type:jsonb;not null"`
    Actions         data.JSONMap `gorm:"type:jsonb;not null"`
    CooldownSeconds int          `gorm:"default:0"`
    LastFired       *time.Time
}

func (Policy) TableName() string { return "policies" }
```

```go
// apps/control-plane/service/models/warmup_plan.go
package models

import (
    "time"
    "github.com/pitabwire/frame/data"
)

type WarmupPlan struct {
    data.BaseModel
    PoolID      string       `gorm:"type:varchar(50);not null;index"`
    DomainID    string       `gorm:"type:varchar(50);index"` // nullable = all domains
    Schedule    data.JSONMap `gorm:"type:jsonb;not null"`
    CurrentDay  int          `gorm:"default:0"`
    State       string       `gorm:"type:varchar(20);default:'PENDING'"`
    StartedAt   *time.Time
    PausedAt    *time.Time
    CompletedAt *time.Time
}

func (WarmupPlan) TableName() string { return "warmup_plans" }
```

```go
// apps/control-plane/service/models/telemetry.go
package models

import (
    "time"
)

// DeliveryEvent is a telemetry record — NOT a GORM model.
// It does NOT embed BaseModel because:
//   1. It uses BIGSERIAL (auto-increment) not xid
//   2. It is insert-only, never updated
//   3. It goes into time-partitioned tables
//   4. It has no soft delete
//
// We use raw SQL for inserts into partitioned tables.
type DeliveryEvent struct {
    TenantID        string    `json:"tenant_id"`
    MTANodeID       string    `json:"mta_node_id"`
    Timestamp       time.Time `json:"timestamp"`
    QueueID         string    `json:"queue_id"`
    SenderDomain    string    `json:"sender_domain"`
    RecipientDomain string    `json:"recipient_domain"`
    IP              string    `json:"ip"`
    PoolID          string    `json:"pool_id"`
    Status          string    `json:"status"`     // sent, deferred, bounced, expired
    DSNCode         string    `json:"dsn_code"`   // e.g., "5.1.1"
    DSNClass        string    `json:"dsn_class"`  // hard_bounce, soft_bounce, etc.
    ResponseText    string    `json:"response_text"`
    DelayTotal      float64   `json:"delay_total"`
    DelayQueue      float64   `json:"delay_queue"`
    DelayConnect    float64   `json:"delay_connect"`
    DelayTransfer   float64   `json:"delay_transfer"`
}

// ComplaintEvent records a spam complaint from an ISP feedback loop.
type ComplaintEvent struct {
    TenantID     string    `json:"tenant_id"`
    Timestamp    time.Time `json:"timestamp"`
    Domain       string    `json:"domain"`
    IP           string    `json:"ip"`
    SourceISP    string    `json:"source_isp"`
    FeedbackType string    `json:"feedback_type"` // abuse, fraud, not-spam
    CampaignID   string    `json:"campaign_id"`
    MessageID    string    `json:"message_id"`
    Recipient    string    `json:"recipient"`
}

// DMARCRecord is a parsed record from a DMARC aggregate report.
type DMARCRecord struct {
    TenantID     string    `json:"tenant_id"`
    ReportID     string    `json:"report_id"`
    ReporterOrg  string    `json:"reporter_org"`
    ReportBegin  time.Time `json:"report_begin"`
    ReportEnd    time.Time `json:"report_end"`
    SourceIP     string    `json:"source_ip"`
    MessageCount int       `json:"message_count"`
    Disposition  string    `json:"disposition"`  // none, quarantine, reject
    DKIMResult   string    `json:"dkim_result"`  // pass, fail
    SPFResult    string    `json:"spf_result"`
    DKIMSelector string    `json:"dkim_selector"`
    HeaderFrom   string    `json:"header_from"`
    EnvelopeFrom string    `json:"envelope_from"`
}
```

### 4.2 Telemetry Repository (Raw SQL)

Telemetry tables use PostgreSQL partitioning. GORM doesn't handle partitioned inserts well, so use raw SQL:

```go
// apps/control-plane/service/repository/telemetry.go
package repository

import (
    "context"
    "fmt"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/pitabwire/frame/datastore/pool"
    "gorm.io/gorm"
)

type TelemetryRepository struct {
    pool pool.Pool
}

func NewTelemetryRepository(pool pool.Pool) *TelemetryRepository {
    return &TelemetryRepository{pool: pool}
}

// InsertDeliveryEvent inserts into the partitioned delivery_events table.
// PostgreSQL automatically routes to the correct partition based on timestamp.
func (r *TelemetryRepository) InsertDeliveryEvent(ctx context.Context, event *models.DeliveryEvent) error {
    db := r.pool.DB(ctx, false) // false = read-write connection
    return db.Exec(`
        INSERT INTO delivery_events (
            tenant_id, mta_node_id, timestamp, queue_id,
            sender_domain, recipient_domain, ip, pool_id,
            status, dsn_code, dsn_class, response_text,
            delay_total, delay_queue, delay_connect, delay_transfer
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        event.TenantID, event.MTANodeID, event.Timestamp, event.QueueID,
        event.SenderDomain, event.RecipientDomain, event.IP, event.PoolID,
        event.Status, event.DSNCode, event.DSNClass, event.ResponseText,
        event.DelayTotal, event.DelayQueue, event.DelayConnect, event.DelayTransfer,
    ).Error
}

// GetBounceRate calculates the bounce rate for a domain over a time window.
//
// bounce_rate = count(status='bounced') / count(all) for the given domain.
//
// Returns 0.0 if no events exist (avoid division by zero).
func (r *TelemetryRepository) GetBounceRate(ctx context.Context, domain string, hours int) (float64, error) {
    db := r.pool.DB(ctx, true) // true = read-only (can use replica)

    var result struct {
        Total   int64
        Bounced int64
    }

    err := db.Raw(`
        SELECT
            COUNT(*) as total,
            COUNT(*) FILTER (WHERE status = 'bounced') as bounced
        FROM delivery_events
        WHERE sender_domain = ?
          AND timestamp > NOW() - INTERVAL '1 hour' * ?`,
        domain, hours,
    ).Scan(&result).Error

    if err != nil {
        return 0, err
    }
    if result.Total == 0 {
        return 0, nil
    }
    return float64(result.Bounced) / float64(result.Total), nil
}

// GetDeferralRate calculates the deferral rate similarly.
func (r *TelemetryRepository) GetDeferralRate(ctx context.Context, domain string, hours int) (float64, error) {
    db := r.pool.DB(ctx, true)

    var result struct {
        Total    int64
        Deferred int64
    }

    err := db.Raw(`
        SELECT
            COUNT(*) as total,
            COUNT(*) FILTER (WHERE status = 'deferred') as deferred
        FROM delivery_events
        WHERE sender_domain = ?
          AND timestamp > NOW() - INTERVAL '1 hour' * ?`,
        domain, hours,
    ).Scan(&result).Error

    if err != nil {
        return 0, err
    }
    if result.Total == 0 {
        return 0, nil
    }
    return float64(result.Deferred) / float64(result.Total), nil
}

// GetSendCountByISP returns sends per ISP for warmup tracking.
// This powers the warmup scheduler's quota enforcement.
func (r *TelemetryRepository) GetSendCountByISP(
    ctx context.Context,
    ip string,
    date string, // "2026-02-17" format
) (map[string]int64, error) {
    db := r.pool.DB(ctx, true)

    type Row struct {
        ISP   string
        Count int64
    }
    var rows []Row

    // Classify recipient domains into ISP buckets.
    // This uses a CASE expression — see pkg/isp for the domain-to-ISP mapping.
    err := db.Raw(`
        SELECT
            CASE
                WHEN recipient_domain IN ('gmail.com','googlemail.com') THEN 'gmail'
                WHEN recipient_domain IN ('outlook.com','hotmail.com','live.com','msn.com') THEN 'outlook'
                WHEN recipient_domain IN ('yahoo.com','ymail.com','aol.com') THEN 'yahoo'
                ELSE 'other'
            END as isp,
            COUNT(*) as count
        FROM delivery_events
        WHERE ip = ?
          AND timestamp >= ?::date
          AND timestamp < (?::date + INTERVAL '1 day')
          AND status = 'sent'
        GROUP BY 1`,
        ip, date, date,
    ).Scan(&rows).Error

    if err != nil {
        return nil, err
    }

    result := make(map[string]int64)
    for _, row := range rows {
        result[row.ISP] = row.Count
    }
    return result, nil
}
```

### 4.3 Database Migrations

Migrations go in `migrations/` and are applied by Frame's `Migrate()` method.

```sql
-- migrations/000001_initial_schema.up.sql

-- Core entities
CREATE TABLE IF NOT EXISTS tenants (
    id          VARCHAR(50) PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version     INT DEFAULT 0,
    tenant_id   VARCHAR(50),
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    name        VARCHAR(255) NOT NULL,
    state       VARCHAR(20) NOT NULL DEFAULT 'CREATED',
    plan        VARCHAR(50),
    properties  JSONB DEFAULT '{}'
);

CREATE TABLE IF NOT EXISTS sending_domains (
    id              VARCHAR(50) PRIMARY KEY,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version         INT DEFAULT 0,
    tenant_id       VARCHAR(50),
    partition_id    VARCHAR(50),
    access_id       VARCHAR(50),
    deleted_at      TIMESTAMPTZ,
    domain          VARCHAR(255) NOT NULL,
    state           VARCHAR(30) NOT NULL DEFAULT 'CREATED',
    spf_record      TEXT,
    spf_lookup_count INT,
    spf_verified_at TIMESTAMPTZ,
    dmarc_policy    VARCHAR(20) DEFAULT 'none',
    dmarc_pct       INT DEFAULT 100,
    dmarc_rua       VARCHAR(255),
    dmarc_verified_at TIMESTAMPTZ,
    properties      JSONB DEFAULT '{}'
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_tenant_domain
    ON sending_domains(tenant_id, domain) WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS dkim_keys (
    id                  VARCHAR(50) PRIMARY KEY,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version             INT DEFAULT 0,
    tenant_id           VARCHAR(50),
    partition_id        VARCHAR(50),
    access_id           VARCHAR(50),
    deleted_at          TIMESTAMPTZ,
    domain_id           VARCHAR(50) NOT NULL REFERENCES sending_domains(id),
    selector            VARCHAR(63) NOT NULL,
    algorithm           VARCHAR(10) NOT NULL DEFAULT 'rsa',
    key_size            INT DEFAULT 2048,
    public_key          TEXT NOT NULL,
    private_key_ref     VARCHAR(255) NOT NULL,
    state               VARCHAR(20) NOT NULL DEFAULT 'GENERATED',
    dns_published_at    TIMESTAMPTZ,
    dns_verified_at     TIMESTAMPTZ,
    activated_at        TIMESTAMPTZ,
    retirement_started  TIMESTAMPTZ,
    retired_at          TIMESTAMPTZ
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_domain_selector
    ON dkim_keys(domain_id, selector) WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS ip_pools (
    id          VARCHAR(50) PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version     INT DEFAULT 0,
    tenant_id   VARCHAR(50),
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    name        VARCHAR(255) NOT NULL,
    purpose     VARCHAR(50),
    state       VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    properties  JSONB DEFAULT '{}'
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_tenant_pool
    ON ip_pools(tenant_id, name) WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS ip_addresses (
    id          VARCHAR(50) PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version     INT DEFAULT 0,
    tenant_id   VARCHAR(50),
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    pool_id     VARCHAR(50) NOT NULL REFERENCES ip_pools(id),
    ip          VARCHAR(45) NOT NULL,
    ptr_record  VARCHAR(255),
    state       VARCHAR(20) NOT NULL DEFAULT 'NEW',
    warmup_state VARCHAR(20) DEFAULT 'NEW',
    warmup_day  INT DEFAULT 0,
    last_used   TIMESTAMPTZ,
    properties  JSONB DEFAULT '{}'
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_ip_unique
    ON ip_addresses(ip) WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS mta_nodes (
    id          VARCHAR(50) PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version     INT DEFAULT 0,
    tenant_id   VARCHAR(50),
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    type        VARCHAR(20) NOT NULL,
    hostname    VARCHAR(255) NOT NULL,
    agent_port  INT NOT NULL DEFAULT 9090,
    state       VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    last_seen   TIMESTAMPTZ,
    properties  JSONB DEFAULT '{}'
);

CREATE TABLE IF NOT EXISTS policies (
    id              VARCHAR(50) PRIMARY KEY,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version         INT DEFAULT 0,
    tenant_id       VARCHAR(50),
    partition_id    VARCHAR(50),
    access_id       VARCHAR(50),
    deleted_at      TIMESTAMPTZ,
    name            VARCHAR(255) NOT NULL,
    description     TEXT,
    priority        INT NOT NULL DEFAULT 100,
    enabled         BOOLEAN NOT NULL DEFAULT true,
    conditions      JSONB NOT NULL,
    actions         JSONB NOT NULL,
    cooldown_seconds INT DEFAULT 0,
    last_fired      TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS warmup_plans (
    id          VARCHAR(50) PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version     INT DEFAULT 0,
    tenant_id   VARCHAR(50),
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    pool_id     VARCHAR(50) NOT NULL REFERENCES ip_pools(id),
    domain_id   VARCHAR(50) REFERENCES sending_domains(id),
    schedule    JSONB NOT NULL,
    current_day INT DEFAULT 0,
    state       VARCHAR(20) DEFAULT 'PENDING',
    started_at  TIMESTAMPTZ,
    paused_at   TIMESTAMPTZ,
    completed_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS suppression_list (
    id          VARCHAR(50) PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version     INT DEFAULT 0,
    tenant_id   VARCHAR(50) NOT NULL,
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    email       VARCHAR(255) NOT NULL,
    reason      VARCHAR(30) NOT NULL,
    source      VARCHAR(50),
    source_id   VARCHAR(255)
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_suppression_tenant_email
    ON suppression_list(tenant_id, email) WHERE deleted_at IS NULL;

-- Telemetry tables (partitioned)
-- NOTE: BaseModel columns are NOT included here — these are not GORM models.

CREATE TABLE IF NOT EXISTS delivery_events (
    id              BIGSERIAL,
    tenant_id       VARCHAR(50) NOT NULL,
    mta_node_id     VARCHAR(50),
    timestamp       TIMESTAMPTZ NOT NULL,
    queue_id        VARCHAR(50),
    sender_domain   VARCHAR(255),
    recipient_domain VARCHAR(255),
    ip              VARCHAR(45),
    pool_id         VARCHAR(50),
    status          VARCHAR(20) NOT NULL,
    dsn_code        VARCHAR(10),
    dsn_class       VARCHAR(20),
    response_text   TEXT,
    delay_total     FLOAT,
    delay_queue     FLOAT,
    delay_connect   FLOAT,
    delay_transfer  FLOAT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

-- Create partitions for 3 months ahead
-- In production, a cron job creates these automatically.
CREATE TABLE IF NOT EXISTS delivery_events_2026_02 PARTITION OF delivery_events
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');
CREATE TABLE IF NOT EXISTS delivery_events_2026_03 PARTITION OF delivery_events
    FOR VALUES FROM ('2026-03-01') TO ('2026-04-01');
CREATE TABLE IF NOT EXISTS delivery_events_2026_04 PARTITION OF delivery_events
    FOR VALUES FROM ('2026-04-01') TO ('2026-05-01');
CREATE TABLE IF NOT EXISTS delivery_events_2026_05 PARTITION OF delivery_events
    FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');

CREATE TABLE IF NOT EXISTS complaint_events (
    id              BIGSERIAL,
    tenant_id       VARCHAR(50) NOT NULL,
    timestamp       TIMESTAMPTZ NOT NULL,
    domain          VARCHAR(255),
    ip              VARCHAR(45),
    source_isp      VARCHAR(50),
    feedback_type   VARCHAR(20),
    campaign_id     VARCHAR(100),
    message_id      VARCHAR(255),
    recipient       VARCHAR(255),
    raw_data        JSONB,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

CREATE TABLE IF NOT EXISTS complaint_events_2026_02 PARTITION OF complaint_events
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');
CREATE TABLE IF NOT EXISTS complaint_events_2026_03 PARTITION OF complaint_events
    FOR VALUES FROM ('2026-03-01') TO ('2026-04-01');
CREATE TABLE IF NOT EXISTS complaint_events_2026_04 PARTITION OF complaint_events
    FOR VALUES FROM ('2026-04-01') TO ('2026-05-01');

CREATE TABLE IF NOT EXISTS dmarc_records (
    id              BIGSERIAL,
    tenant_id       VARCHAR(50) NOT NULL,
    report_id       VARCHAR(255),
    reporter_org    VARCHAR(255),
    report_begin    TIMESTAMPTZ,
    report_end      TIMESTAMPTZ,
    source_ip       VARCHAR(45),
    message_count   INT,
    disposition     VARCHAR(20),
    dkim_result     VARCHAR(20),
    spf_result      VARCHAR(20),
    dkim_selector   VARCHAR(63),
    header_from     VARCHAR(255),
    envelope_from   VARCHAR(255),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (report_begin);

CREATE TABLE IF NOT EXISTS dmarc_records_2026_02 PARTITION OF dmarc_records
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');
CREATE TABLE IF NOT EXISTS dmarc_records_2026_03 PARTITION OF dmarc_records
    FOR VALUES FROM ('2026-03-01') TO ('2026-04-01');

CREATE TABLE IF NOT EXISTS reputation_snapshots (
    id              BIGSERIAL,
    tenant_id       VARCHAR(50) NOT NULL,
    timestamp       TIMESTAMPTZ NOT NULL,
    domain          VARCHAR(255),
    ip              VARCHAR(45),
    isp             VARCHAR(50),
    score           FLOAT,
    bounce_rate     FLOAT,
    deferral_rate   FLOAT,
    complaint_rate  FLOAT,
    dkim_pass_rate  FLOAT,
    spf_pass_rate   FLOAT,
    blocklist_count INT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

CREATE TABLE IF NOT EXISTS reputation_snapshots_2026_02 PARTITION OF reputation_snapshots
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');

CREATE TABLE IF NOT EXISTS policy_decisions (
    id              BIGSERIAL,
    tenant_id       VARCHAR(50) NOT NULL,
    timestamp       TIMESTAMPTZ NOT NULL,
    policy_id       VARCHAR(50),
    policy_name     VARCHAR(255),
    trigger_signal  VARCHAR(100),
    action_taken    VARCHAR(50),
    affected_entity VARCHAR(255),
    context         JSONB,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

CREATE TABLE IF NOT EXISTS policy_decisions_2026_02 PARTITION OF policy_decisions
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');

-- Indexes on partitioned tables
CREATE INDEX IF NOT EXISTS idx_del_evt_domain_ts ON delivery_events(sender_domain, timestamp);
CREATE INDEX IF NOT EXISTS idx_del_evt_ip_ts ON delivery_events(ip, timestamp);
CREATE INDEX IF NOT EXISTS idx_del_evt_status ON delivery_events(status, timestamp);
CREATE INDEX IF NOT EXISTS idx_complaint_domain_ts ON complaint_events(domain, timestamp);
CREATE INDEX IF NOT EXISTS idx_dmarc_domain_ts ON dmarc_records(header_from, report_begin);
CREATE INDEX IF NOT EXISTS idx_rep_domain_ts ON reputation_snapshots(domain, timestamp);
CREATE INDEX IF NOT EXISTS idx_rep_ip_ts ON reputation_snapshots(ip, timestamp);

-- DNS provider credentials table
CREATE TABLE IF NOT EXISTS dns_providers (
    id          VARCHAR(50) PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version     INT DEFAULT 0,
    tenant_id   VARCHAR(50),
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    type        VARCHAR(20) NOT NULL,
    name        VARCHAR(255) NOT NULL,
    credentials JSONB NOT NULL,
    zones       JSONB DEFAULT '[]',
    state       VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
);

-- Domain-to-pool assignment (many-to-many)
CREATE TABLE IF NOT EXISTS domain_pool_assignments (
    id          VARCHAR(50) PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    modified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version     INT DEFAULT 0,
    tenant_id   VARCHAR(50),
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    domain_id   VARCHAR(50) NOT NULL REFERENCES sending_domains(id),
    pool_id     VARCHAR(50) NOT NULL REFERENCES ip_pools(id),
    priority    INT DEFAULT 0
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_domain_pool
    ON domain_pool_assignments(domain_id, pool_id) WHERE deleted_at IS NULL;
```

---

## 5. Service Initialization & Lifecycle

### 5.1 Control Plane main.go

This is the entry point. It follows the exact same pattern as the notification service.

```go
// apps/control-plane/cmd/main.go
package main

import (
    "context"

    aconfig "github.com/antinvestor/stawi-email/apps/control-plane/config"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/business"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/handlers"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    cpevents "github.com/antinvestor/stawi-email/apps/control-plane/service/events"
    "github.com/antinvestor/stawi-email/adapters/dns/cloudflare"
    ievents "github.com/antinvestor/stawi-email/internal/events"
    "github.com/pitabwire/frame"
    "github.com/pitabwire/frame/config"
    "github.com/pitabwire/util"
)

func main() {
    ctx := context.Background()

    // Step 1: Load configuration from environment variables.
    // LoadWithOIDC also sets up OAuth2 client credentials if configured.
    cfg, err := config.LoadWithOIDC[aconfig.ControlPlaneConfig](ctx)
    if err != nil {
        util.Log(ctx).With("err", err).Error("failed to load config")
        return
    }

    if cfg.Name() == "" {
        cfg.ServiceName = "stawi-email-control-plane"
    }

    // Step 2: Create the Frame service.
    // This sets up signal handling (SIGTERM/SIGINT), logging, and the
    // context that will be cancelled on shutdown.
    ctx, svc := frame.NewServiceWithContext(ctx,
        frame.WithConfig(&cfg),
        frame.WithDatastore(),       // Enables PostgreSQL via DATABASE_URL
        frame.WithCacheManager(),    // Enables Valkey via CACHE_URL
        frame.WithRegisterServerOauth2Client(), // Enables OAuth2 for inter-service auth
    )
    defer svc.Stop(ctx)

    logger := svc.Log(ctx)

    // Step 3: Get managers from the service.
    // These are the Frame abstractions — NEVER access PG/NATS/Valkey directly.
    eventsMan := svc.EventsManager()
    dsManager := svc.DatastoreManager()
    pool := dsManager.GetPool(ctx, "") // "" = default pool
    wm := svc.WorkManager()

    // Step 4: Run database migrations.
    // In production, set DO_MIGRATION=false and run migrations separately.
    if cfg.DoMigration() {
        err := dsManager.Migrate(ctx, pool, "migrations",
            // Pass all model types for auto-migration
            &models.Tenant{},
            &models.SendingDomain{},
            &models.DKIMKey{},
            &models.IPPool{},
            &models.IPAddress{},
            &models.MTANode{},
            &models.Policy{},
            &models.WarmupPlan{},
        )
        if err != nil {
            logger.With("err", err).Error("migration failed")
            return
        }
    }

    // Step 5: Create repositories.
    domainRepo := repository.NewDomainRepository(pool, wm)
    dkimRepo := repository.NewDKIMKeyRepository(pool, wm)
    ipPoolRepo := repository.NewIPPoolRepository(pool, wm)
    policyRepo := repository.NewPolicyRepository(pool, wm)
    warmupRepo := repository.NewWarmupPlanRepository(pool, wm)
    nodeRepo := repository.NewMTANodeRepository(pool, wm)
    telemetryRepo := repository.NewTelemetryRepository(pool)

    // Step 6: Create adapters.
    dnsAdapter := cloudflare.NewAdapter(cfg.CloudflareAPIToken)

    // Step 7: Create business layer.
    domainManager := business.NewDomainManager(domainRepo, dkimRepo, dnsAdapter, eventsMan)
    warmupManager := business.NewWarmupManager(warmupRepo, ipPoolRepo, telemetryRepo, eventsMan)
    policyManager := business.NewPolicyManager(policyRepo, telemetryRepo, eventsMan)
    reputationAgg := business.NewReputationAggregator(telemetryRepo, eventsMan)

    // Step 8: Create handlers.
    server := handlers.NewServer(domainManager, warmupManager, policyManager)

    // Step 9: Create queue workers.
    deliveryIngester := cpevents.NewDeliveryEventIngester(telemetryRepo)
    complaintIngester := cpevents.NewComplaintEventIngester(telemetryRepo)

    // Step 10: Wire everything together and start.
    serviceOptions := []frame.Option{
        // HTTP handlers (REST + Connect RPC)
        frame.WithHTTPHandler(server.NewRouterV1()),

        // Event handlers (processed via internal events queue)
        frame.WithRegisterEvents(
            ievents.NewReputationUpdatedEvent(policyManager),
        ),

        // Queue subscribers (direct NATS subscriptions)
        frame.WithRegisterSubscriber(
            cfg.QueueDeliveryEventsName,
            cfg.QueueDeliveryEventsURI,
            deliveryIngester,
        ),
        frame.WithRegisterSubscriber(
            cfg.QueueComplaintSignalsName,
            cfg.QueueComplaintSignalsURI,
            complaintIngester,
        ),

        // Publishers (for emitting events to other subscribers)
        frame.WithRegisterPublisher(
            cfg.QueuePolicyDecisionsName,
            cfg.QueuePolicyDecisionsURI,
        ),
    }

    svc.Init(ctx, serviceOptions...)

    logger.Info("starting stawi-email control plane")
    err = svc.Run(ctx, "")
    if err != nil {
        logger.With("err", err).Error("service stopped with error")
    }
}
```

### 5.2 Startup Order (Important)

Frame starts components in this order:
1. **Publishers** are created first (so events can be emitted)
2. **Subscribers** start listening
3. **HTTP/gRPC server** begins accepting connections
4. **Pre-start methods** run (custom initialization)

This means: you can safely emit events from subscriber handlers (publishers exist). But you cannot make HTTP calls to yourself during startup.

---

## 6. DNS Adapter Implementation

### 6.1 Interface

```go
// adapters/dns/interface.go
package dns

import "context"

// Record represents a DNS record to be managed.
type Record struct {
    Name  string // FQDN, e.g., "s20260217._domainkey.example.com"
    Type  string // TXT, A, AAAA, MX, CNAME
    Value string // Record value
    TTL   int    // Seconds (0 = provider default)
}

// Zone represents a DNS zone.
type Zone struct {
    ID   string
    Name string // e.g., "example.com"
}

// Adapter is the interface every DNS provider must implement.
// To add a new provider (e.g., Route53):
//   1. Create a new package: adapters/dns/route53/
//   2. Implement this interface
//   3. Register in the adapter factory
type Adapter interface {
    // CreateRecord creates a new DNS record in the zone.
    // Returns ErrConflict if the record already exists.
    CreateRecord(ctx context.Context, zone string, record Record) error

    // UpdateRecord updates an existing DNS record.
    // Returns ErrNotFound if the record doesn't exist.
    UpdateRecord(ctx context.Context, zone string, record Record) error

    // DeleteRecord removes a DNS record.
    DeleteRecord(ctx context.Context, zone string, name string, recordType string) error

    // GetRecord retrieves a DNS record.
    // Returns nil, nil if not found.
    GetRecord(ctx context.Context, zone string, name string, recordType string) (*Record, error)

    // UpsertRecord creates or updates a record (idempotent).
    // This is the preferred method for most operations.
    UpsertRecord(ctx context.Context, zone string, record Record) error

    // SetTTL changes the TTL of an existing record.
    // Used during DKIM rotation to lower TTL before key switch.
    SetTTL(ctx context.Context, zone string, name string, recordType string, ttl int) error

    // ListZones returns all zones accessible with the current credentials.
    ListZones(ctx context.Context) ([]Zone, error)
}
```

### 6.2 Cloudflare Implementation

```go
// adapters/dns/cloudflare/cloudflare.go
package cloudflare

import (
    "context"
    "fmt"

    cf "github.com/cloudflare/cloudflare-go"
    "github.com/antinvestor/stawi-email/adapters/dns"
    "github.com/antinvestor/stawi-email/internal/apperrors"
)

type Adapter struct {
    api *cf.API
}

// NewAdapter creates a Cloudflare DNS adapter.
// apiToken is a Cloudflare API token with DNS edit permissions.
//
// To create the token:
//   1. Go to Cloudflare dashboard → My Profile → API Tokens
//   2. Create Token → "Edit zone DNS" template
//   3. Select the zones this token should manage
func NewAdapter(apiToken string) *Adapter {
    api, _ := cf.NewWithAPIToken(apiToken)
    return &Adapter{api: api}
}

func (a *Adapter) CreateRecord(ctx context.Context, zone string, record dns.Record) error {
    zoneID, err := a.resolveZoneID(ctx, zone)
    if err != nil {
        return err
    }

    params := cf.CreateDNSRecordParams{
        Type:    record.Type,
        Name:    record.Name,
        Content: record.Value,
        TTL:     record.TTL,
    }

    _, err = a.api.CreateDNSRecord(ctx, cf.ZoneIdentifier(zoneID), params)
    if err != nil {
        return fmt.Errorf("cloudflare create record: %w", err)
    }
    return nil
}

func (a *Adapter) UpsertRecord(ctx context.Context, zone string, record dns.Record) error {
    // Try to find existing record
    existing, err := a.GetRecord(ctx, zone, record.Name, record.Type)
    if err != nil {
        return err
    }

    if existing != nil {
        return a.UpdateRecord(ctx, zone, record)
    }
    return a.CreateRecord(ctx, zone, record)
}

func (a *Adapter) GetRecord(ctx context.Context, zone string, name string, recordType string) (*dns.Record, error) {
    zoneID, err := a.resolveZoneID(ctx, zone)
    if err != nil {
        return nil, err
    }

    records, _, err := a.api.ListDNSRecords(ctx, cf.ZoneIdentifier(zoneID), cf.ListDNSRecordsParams{
        Type: recordType,
        Name: name,
    })
    if err != nil {
        return nil, fmt.Errorf("cloudflare list records: %w", err)
    }

    if len(records) == 0 {
        return nil, nil
    }

    return &dns.Record{
        Name:  records[0].Name,
        Type:  records[0].Type,
        Value: records[0].Content,
        TTL:   records[0].TTL,
    }, nil
}

func (a *Adapter) UpdateRecord(ctx context.Context, zone string, record dns.Record) error {
    zoneID, err := a.resolveZoneID(ctx, zone)
    if err != nil {
        return err
    }

    // Find the record ID first
    records, _, err := a.api.ListDNSRecords(ctx, cf.ZoneIdentifier(zoneID), cf.ListDNSRecordsParams{
        Type: record.Type,
        Name: record.Name,
    })
    if err != nil {
        return fmt.Errorf("cloudflare find record for update: %w", err)
    }
    if len(records) == 0 {
        return apperrors.ErrNotFound.Extend(fmt.Sprintf("DNS record %s %s not found", record.Type, record.Name))
    }

    _, err = a.api.UpdateDNSRecord(ctx, cf.ZoneIdentifier(zoneID), cf.UpdateDNSRecordParams{
        ID:      records[0].ID,
        Type:    record.Type,
        Name:    record.Name,
        Content: record.Value,
        TTL:     record.TTL,
    })
    if err != nil {
        return fmt.Errorf("cloudflare update record: %w", err)
    }
    return nil
}

func (a *Adapter) DeleteRecord(ctx context.Context, zone string, name string, recordType string) error {
    zoneID, err := a.resolveZoneID(ctx, zone)
    if err != nil {
        return err
    }

    records, _, err := a.api.ListDNSRecords(ctx, cf.ZoneIdentifier(zoneID), cf.ListDNSRecordsParams{
        Type: recordType,
        Name: name,
    })
    if err != nil {
        return fmt.Errorf("cloudflare find record for delete: %w", err)
    }
    if len(records) == 0 {
        return nil // Already deleted — idempotent
    }

    return a.api.DeleteDNSRecord(ctx, cf.ZoneIdentifier(zoneID), records[0].ID)
}

func (a *Adapter) SetTTL(ctx context.Context, zone string, name string, recordType string, ttl int) error {
    existing, err := a.GetRecord(ctx, zone, name, recordType)
    if err != nil {
        return err
    }
    if existing == nil {
        return apperrors.ErrNotFound.Extend("record not found for TTL update")
    }

    existing.TTL = ttl
    return a.UpdateRecord(ctx, zone, *existing)
}

func (a *Adapter) ListZones(ctx context.Context) ([]dns.Zone, error) {
    zones, err := a.api.ListZones(ctx)
    if err != nil {
        return nil, fmt.Errorf("cloudflare list zones: %w", err)
    }

    result := make([]dns.Zone, len(zones))
    for i, z := range zones {
        result[i] = dns.Zone{ID: z.ID, Name: z.Name}
    }
    return result, nil
}

// resolveZoneID converts a domain name to a Cloudflare zone ID.
// It handles both "example.com" (the zone itself) and "sub.example.com"
// (a record within the zone).
func (a *Adapter) resolveZoneID(ctx context.Context, zone string) (string, error) {
    id, err := a.api.ZoneIDByName(zone)
    if err != nil {
        return "", fmt.Errorf("cloudflare zone lookup for %s: %w", zone, err)
    }
    return id, nil
}
```

---

## 7. Identity Manager (DKIM/SPF/DMARC)

### 7.1 DKIM Key Generation

```go
// pkg/dkim/generate.go
package dkim

import (
    "crypto/rand"
    "crypto/rsa"
    "crypto/x509"
    "encoding/base64"
    "fmt"
    "time"
)

// KeyPair holds a generated DKIM key pair.
type KeyPair struct {
    Selector        string
    PrivateKey      *rsa.PrivateKey
    PublicKeyBase64 string // For DNS TXT record
    PrivateKeyPEM   []byte // For storage in secret manager
}

// GenerateRSA2048 creates a new RSA-2048 DKIM key pair.
//
// Why RSA-2048 and not Ed25519:
//   - RSA-2048 has universal receiver support
//   - Ed25519 is not yet supported by all mail servers
//   - RSA-2048 fits in a single DNS TXT string (< 255 bytes)
//   - RSA-4096 requires multi-string TXT records (some resolvers fail)
func GenerateRSA2048() (*KeyPair, error) {
    privateKey, err := rsa.GenerateKey(rand.Reader, 2048)
    if err != nil {
        return nil, fmt.Errorf("generating RSA key: %w", err)
    }

    // Extract public key in PKIX DER format, then base64 encode
    pubKeyDER, err := x509.MarshalPKIXPublicKey(&privateKey.PublicKey)
    if err != nil {
        return nil, fmt.Errorf("marshaling public key: %w", err)
    }
    pubKeyB64 := base64.StdEncoding.EncodeToString(pubKeyDER)

    // Serialize private key as PKCS#8 PEM for secret storage
    privKeyDER, err := x509.MarshalPKCS8PrivateKey(privateKey)
    if err != nil {
        return nil, fmt.Errorf("marshaling private key: %w", err)
    }

    return &KeyPair{
        Selector:        GenerateSelector(),
        PrivateKey:      privateKey,
        PublicKeyBase64: pubKeyB64,
        PrivateKeyPEM:   privKeyDER,
    }, nil
}

// GenerateSelector creates a time-based DKIM selector name.
// Format: s{YYYYMMDD}
// Example: s20260217
//
// This convention makes it obvious when a key was created
// and simplifies cleanup of old selectors.
func GenerateSelector() string {
    return fmt.Sprintf("s%s", time.Now().UTC().Format("20060102"))
}

// FormatDNSValue creates the TXT record value for a DKIM public key.
// Example output: "v=DKIM1; k=rsa; p=MIIBIjAN..."
func FormatDNSValue(algorithm string, publicKeyBase64 string) string {
    return fmt.Sprintf("v=DKIM1; k=%s; p=%s", algorithm, publicKeyBase64)
}

// FormatDNSName creates the FQDN for a DKIM TXT record.
// Example output: "s20260217._domainkey.example.com"
func FormatDNSName(selector string, domain string) string {
    return fmt.Sprintf("%s._domainkey.%s", selector, domain)
}

// FormatRevocationValue returns the TXT value that revokes a DKIM key.
// Publishing this tells receivers to reject messages signed with this selector.
func FormatRevocationValue() string {
    return "v=DKIM1; p="
}
```

### 7.2 SPF Builder & Validator

```go
// pkg/spf/builder.go
package spf

import (
    "fmt"
    "strings"
)

// ComposerInput defines what goes into an SPF record.
type ComposerInput struct {
    Domain   string
    IPs      []string   // Direct ip4:/ip6: entries
    Includes []string   // include:domain entries
    MXHosts  []string   // mx: entries
}

// Compose builds an SPF TXT record value.
//
// Example output: "v=spf1 ip4:203.0.113.10 include:_spf.google.com ~all"
//
// Rules applied:
//   - Always starts with "v=spf1"
//   - ip4/ip6 entries first (they don't count toward lookup limit)
//   - include entries next (each counts as 1+ lookups)
//   - Always ends with "~all" (softfail) or "-all" (fail)
func Compose(input ComposerInput) string {
    parts := []string{"v=spf1"}

    // IPs first (zero lookup cost)
    for _, ip := range input.IPs {
        if strings.Contains(ip, ":") {
            parts = append(parts, fmt.Sprintf("ip6:%s", ip))
        } else {
            parts = append(parts, fmt.Sprintf("ip4:%s", ip))
        }
    }

    // MX records (1 lookup each)
    for _, mx := range input.MXHosts {
        parts = append(parts, fmt.Sprintf("mx:%s", mx))
    }

    // Includes (1+ lookups each — they chain recursively)
    for _, inc := range input.Includes {
        parts = append(parts, fmt.Sprintf("include:%s", inc))
    }

    parts = append(parts, "~all")
    return strings.Join(parts, " ")
}

// CountLookups counts DNS-lookup-generating mechanisms in an SPF record.
//
// These mechanisms COUNT (1 each):
//   include, a, mx, ptr (deprecated), exists, redirect
//
// These DO NOT count:
//   ip4, ip6, all, exp
//
// The total MUST NOT exceed 10 (RFC 7208 Section 4.6.4).
//
// IMPORTANT: This does NOT recurse into includes. A full recursive
// check requires DNS resolution. Use ValidateRecursive() for that.
func CountLookups(record string) int {
    count := 0
    parts := strings.Fields(record)

    for _, part := range parts {
        lower := strings.ToLower(part)
        switch {
        case strings.HasPrefix(lower, "include:"):
            count++
        case strings.HasPrefix(lower, "a:") || lower == "a":
            count++
        case strings.HasPrefix(lower, "mx:") || lower == "mx":
            count++
        case strings.HasPrefix(lower, "ptr:") || lower == "ptr":
            count++
        case strings.HasPrefix(lower, "exists:"):
            count++
        case strings.HasPrefix(lower, "redirect="):
            count++
        }
    }

    return count
}

// ValidateResult holds the result of SPF validation.
type ValidateResult struct {
    Valid        bool
    LookupCount int
    Errors       []string
    Warnings     []string
}

// Validate checks an SPF record for common problems.
func Validate(record string) ValidateResult {
    result := ValidateResult{Valid: true}

    if !strings.HasPrefix(record, "v=spf1") {
        result.Errors = append(result.Errors, "SPF record must start with 'v=spf1'")
        result.Valid = false
    }

    result.LookupCount = CountLookups(record)

    if result.LookupCount > 10 {
        result.Errors = append(result.Errors,
            fmt.Sprintf("SPF record has %d DNS lookups (max 10)", result.LookupCount))
        result.Valid = false
    } else if result.LookupCount > 8 {
        result.Warnings = append(result.Warnings,
            fmt.Sprintf("SPF record has %d DNS lookups (max 10) — consider subdomain strategy", result.LookupCount))
    }

    if !strings.HasSuffix(record, "~all") && !strings.HasSuffix(record, "-all") {
        result.Warnings = append(result.Warnings, "SPF record should end with ~all or -all")
    }

    if strings.Contains(strings.ToLower(record), "ptr:") {
        result.Warnings = append(result.Warnings, "ptr: mechanism is deprecated (RFC 7208)")
    }

    // Check total record length
    if len(record) > 450 {
        result.Warnings = append(result.Warnings,
            fmt.Sprintf("SPF record is %d bytes — may exceed DNS TXT limit (512 bytes UDP)", len(record)))
    }

    return result
}
```

### 7.3 DMARC Report Parser

```go
// pkg/dmarc/parser.go
package dmarc

import (
    "bytes"
    "compress/gzip"
    "encoding/xml"
    "fmt"
    "io"
    "time"
)

// --- XML Schema (RFC 7489 Appendix C) ---

// Feedback is the root element of a DMARC aggregate report.
type Feedback struct {
    XMLName        xml.Name        `xml:"feedback"`
    Version        string          `xml:"version"`
    ReportMetadata ReportMetadata  `xml:"report_metadata"`
    PolicyPub      PolicyPublished `xml:"policy_published"`
    Records        []Record        `xml:"record"`
}

type ReportMetadata struct {
    OrgName   string    `xml:"org_name"`
    Email     string    `xml:"email"`
    ReportID  string    `xml:"report_id"`
    DateRange DateRange `xml:"date_range"`
}

type DateRange struct {
    Begin int64 `xml:"begin"` // Unix timestamp
    End   int64 `xml:"end"`
}

type PolicyPublished struct {
    Domain string `xml:"domain"`
    ADKIM  string `xml:"adkim"` // r (relaxed) or s (strict)
    ASPF   string `xml:"aspf"`
    P      string `xml:"p"`  // none, quarantine, reject
    SP     string `xml:"sp"` // subdomain policy
    Pct    int    `xml:"pct"`
}

type Record struct {
    Row         Row         `xml:"row"`
    Identifiers Identifiers `xml:"identifiers"`
    AuthResults AuthResults `xml:"auth_results"`
}

type Row struct {
    SourceIP        string          `xml:"source_ip"`
    Count           int             `xml:"count"`
    PolicyEvaluated PolicyEvaluated `xml:"policy_evaluated"`
}

type PolicyEvaluated struct {
    Disposition string   `xml:"disposition"` // none, quarantine, reject
    DKIM        string   `xml:"dkim"`        // pass or fail
    SPF         string   `xml:"spf"`
    Reasons     []Reason `xml:"reason"`
}

type Reason struct {
    Type    string `xml:"type"`
    Comment string `xml:"comment"`
}

type Identifiers struct {
    EnvelopeTo   string `xml:"envelope_to"`
    EnvelopeFrom string `xml:"envelope_from"`
    HeaderFrom   string `xml:"header_from"`
}

type AuthResults struct {
    DKIM []DKIMResult `xml:"dkim"`
    SPF  []SPFResult  `xml:"spf"`
}

type DKIMResult struct {
    Domain   string `xml:"domain"`
    Selector string `xml:"selector"`
    Result   string `xml:"result"` // none, pass, fail, policy, neutral, temperror, permerror
}

type SPFResult struct {
    Domain string `xml:"domain"`
    Scope  string `xml:"scope"` // mfrom or helo
    Result string `xml:"result"`
}

// ParsedRecord is the flattened, normalized output of a DMARC record.
// This is what gets stored in the database.
type ParsedRecord struct {
    ReportID     string
    ReporterOrg  string
    ReportBegin  time.Time
    ReportEnd    time.Time
    SourceIP     string
    MessageCount int
    Disposition  string
    DKIMResult   string
    SPFResult    string
    DKIMSelector string
    HeaderFrom   string
    EnvelopeFrom string
}

// Parse reads a DMARC aggregate report XML (possibly gzipped) and returns
// normalized records ready for database storage.
//
// Input can be:
//   - Raw XML bytes
//   - Gzipped XML bytes (automatically detected by magic bytes)
//
// Returns partial results on parse errors — malformed individual records
// are skipped, not fatal.
func Parse(data []byte) ([]ParsedRecord, error) {
    // Detect and decompress gzip
    xmlData, err := maybeDecompress(data)
    if err != nil {
        return nil, fmt.Errorf("decompressing DMARC report: %w", err)
    }

    var feedback Feedback
    if err := xml.Unmarshal(xmlData, &feedback); err != nil {
        return nil, fmt.Errorf("parsing DMARC XML: %w", err)
    }

    reportBegin := time.Unix(feedback.ReportMetadata.DateRange.Begin, 0).UTC()
    reportEnd := time.Unix(feedback.ReportMetadata.DateRange.End, 0).UTC()

    var records []ParsedRecord
    for _, rec := range feedback.Records {
        pr := ParsedRecord{
            ReportID:     feedback.ReportMetadata.ReportID,
            ReporterOrg:  feedback.ReportMetadata.OrgName,
            ReportBegin:  reportBegin,
            ReportEnd:    reportEnd,
            SourceIP:     rec.Row.SourceIP,
            MessageCount: rec.Row.Count,
            Disposition:  rec.Row.PolicyEvaluated.Disposition,
            DKIMResult:   rec.Row.PolicyEvaluated.DKIM,
            SPFResult:    rec.Row.PolicyEvaluated.SPF,
            HeaderFrom:   rec.Identifiers.HeaderFrom,
            EnvelopeFrom: rec.Identifiers.EnvelopeFrom,
        }

        // Extract DKIM selector from auth_results (if present)
        if len(rec.AuthResults.DKIM) > 0 {
            pr.DKIMSelector = rec.AuthResults.DKIM[0].Selector
            // Use the more specific auth_results DKIM result if available
            pr.DKIMResult = rec.AuthResults.DKIM[0].Result
        }

        records = append(records, pr)
    }

    return records, nil
}

// maybeDecompress checks for gzip magic bytes and decompresses if needed.
func maybeDecompress(data []byte) ([]byte, error) {
    // Gzip magic bytes: 0x1f 0x8b
    if len(data) >= 2 && data[0] == 0x1f && data[1] == 0x8b {
        reader, err := gzip.NewReader(bytes.NewReader(data))
        if err != nil {
            return nil, err
        }
        defer reader.Close()
        return io.ReadAll(reader)
    }
    return data, nil
}
```

---

## 8. MTA Agent — Postfix

### 8.1 Agent Architecture

The Postfix agent is a standalone Go binary that runs alongside each Postfix instance. It provides two TCP servers that Postfix connects to, plus a log tailer and queue inspector.

```go
// apps/agent/cmd/main.go
package main

import (
    "context"

    agentconfig "github.com/antinvestor/stawi-email/apps/agent/config"
    "github.com/antinvestor/stawi-email/apps/agent/service/logtail"
    "github.com/antinvestor/stawi-email/apps/agent/service/postfix"
    "github.com/antinvestor/stawi-email/apps/agent/service/upstream"
    "github.com/pitabwire/frame"
    "github.com/pitabwire/frame/config"
    "github.com/pitabwire/util"
)

func main() {
    ctx := context.Background()

    cfg, err := config.LoadWithOIDC[agentconfig.AgentConfig](ctx)
    if err != nil {
        util.Log(ctx).With("err", err).Error("failed to load config")
        return
    }

    if cfg.Name() == "" {
        cfg.ServiceName = "stawi-email-agent"
    }

    ctx, svc := frame.NewServiceWithContext(ctx, frame.WithConfig(&cfg))
    defer svc.Stop(ctx)

    logger := svc.Log(ctx)

    // Create upstream client to control plane
    upstreamClient := upstream.NewClient(cfg.ControlPlaneURI)

    // Create policy server (Postfix policy delegation protocol)
    policySrv := postfix.NewPolicyServer(upstreamClient, cfg.PolicyServerPort)

    // Create transport map server (Postfix TCP table protocol)
    transportSrv := postfix.NewTransportMapServer(upstreamClient, cfg.TransportMapPort)

    // Create log tailer
    tailer := logtail.NewPostfixTailer(cfg.MailLogPath, upstreamClient)

    // Start all components
    svc.AddPreStartMethod(func(ctx context.Context, s *frame.Service) {
        go policySrv.Start(ctx)
        go transportSrv.Start(ctx)
        go tailer.Start(ctx)
    })

    logger.Info("starting stawi-email agent")
    err = svc.Run(ctx, "")
    if err != nil {
        logger.With("err", err).Error("agent stopped with error")
    }
}
```

### 8.2 Postfix Policy Delegation Server

This is the most critical component. Postfix calls this for every message to decide allow/defer/reject.

```go
// apps/agent/service/postfix/policy_server.go
package postfix

import (
    "bufio"
    "context"
    "fmt"
    "net"
    "strings"
    "time"

    "github.com/antinvestor/stawi-email/apps/agent/service/upstream"
    "github.com/pitabwire/util"
)

// PolicyServer implements the Postfix SMTPD policy delegation protocol.
//
// Protocol spec: http://www.postfix.org/SMTPD_POLICY_README.html
//
// Postfix sends key=value pairs terminated by an empty line.
// We respond with "action=DECISION\n\n".
//
// CRITICAL SAFETY RULE:
//   If the control plane is unreachable, we MUST return "action=DUNNO"
//   (pass-through). We NEVER block mail because the control plane is down.
type PolicyServer struct {
    upstream *upstream.Client
    port     int
}

func NewPolicyServer(upstream *upstream.Client, port int) *PolicyServer {
    return &PolicyServer{upstream: upstream, port: port}
}

// Start begins listening for Postfix policy connections.
// Postfix reuses connections — each connection handles multiple requests.
func (ps *PolicyServer) Start(ctx context.Context) {
    addr := fmt.Sprintf("127.0.0.1:%d", ps.port)
    listener, err := net.Listen("tcp", addr)
    if err != nil {
        util.Log(ctx).With("err", err).Error("policy server: failed to listen")
        return
    }
    defer listener.Close()

    util.Log(ctx).With("addr", addr).Info("policy server: listening")

    for {
        select {
        case <-ctx.Done():
            return
        default:
        }

        conn, err := listener.Accept()
        if err != nil {
            continue
        }
        go ps.handleConnection(ctx, conn)
    }
}

func (ps *PolicyServer) handleConnection(ctx context.Context, conn net.Conn) {
    defer conn.Close()

    scanner := bufio.NewScanner(conn)
    attrs := make(map[string]string)

    for scanner.Scan() {
        line := scanner.Text()

        // Empty line = end of request
        if line == "" {
            action := ps.evaluate(ctx, attrs)
            fmt.Fprintf(conn, "action=%s\n\n", action)
            attrs = make(map[string]string) // Reset for next request
            continue
        }

        // Parse key=value
        parts := strings.SplitN(line, "=", 2)
        if len(parts) == 2 {
            attrs[parts[0]] = parts[1]
        }
    }
}

// evaluate makes the policy decision for a single request.
//
// Available attributes from Postfix:
//   request          = "smtpd_access_policy"
//   protocol_state   = RCPT, DATA, END-OF-MESSAGE, etc.
//   client_address   = sender IP
//   sender           = MAIL FROM address
//   recipient        = RCPT TO address
//   sasl_username    = authenticated user (if any)
//   queue_id         = Postfix queue ID
//
// We check:
//   1. Is the sender domain active? (not suspended)
//   2. Is the IP pool within warmup quota?
//   3. Is the per-ISP rate limit within bounds?
//
// TIMEOUT: This function must complete within 10 seconds.
// Postfix blocks delivery during the policy check.
func (ps *PolicyServer) evaluate(ctx context.Context, attrs map[string]string) string {
    // Set a strict timeout — Postfix will timeout at 100s but we should be fast
    ctx, cancel := context.WithTimeout(ctx, 5*time.Second)
    defer cancel()

    sender := attrs["sender"]
    recipient := attrs["recipient"]

    // Extract sender domain
    senderDomain := ""
    if idx := strings.LastIndex(sender, "@"); idx >= 0 {
        senderDomain = sender[idx+1:]
    }

    // Extract recipient domain (for ISP classification)
    recipientDomain := ""
    if idx := strings.LastIndex(recipient, "@"); idx >= 0 {
        recipientDomain = recipient[idx+1:]
    }

    if senderDomain == "" {
        return "DUNNO" // No sender domain — let Postfix handle it
    }

    // Ask control plane for decision
    decision, err := ps.upstream.GetPolicyDecision(ctx, upstream.PolicyRequest{
        SenderDomain:    senderDomain,
        RecipientDomain: recipientDomain,
        ClientAddress:   attrs["client_address"],
        SASLUsername:     attrs["sasl_username"],
    })

    if err != nil {
        // CRITICAL: Control plane unreachable — PASS THROUGH.
        // Log the error but DO NOT block mail.
        util.Log(ctx).With("err", err, "sender", sender).
            Warn("policy server: control plane unreachable, passing through")
        return "DUNNO"
    }

    switch decision.Action {
    case "allow":
        return "DUNNO" // DUNNO = "no opinion, continue" (safest allow)
    case "defer":
        // Temporary rejection — message stays in sender's queue
        msg := "4.7.1 Try again later - delivery rate limit exceeded"
        if decision.Message != "" {
            msg = decision.Message
        }
        return fmt.Sprintf("DEFER_IF_PERMIT %s", msg)
    case "reject":
        msg := "5.7.1 Sending from this domain is currently suspended"
        if decision.Message != "" {
            msg = decision.Message
        }
        return fmt.Sprintf("REJECT %s", msg)
    default:
        return "DUNNO"
    }
}
```

### 8.3 Postfix Transport Map Server

```go
// apps/agent/service/postfix/transport_map.go
package postfix

import (
    "bufio"
    "context"
    "fmt"
    "net"
    "strings"
    "time"

    "github.com/antinvestor/stawi-email/apps/agent/service/upstream"
    "github.com/pitabwire/util"
)

// TransportMapServer implements the Postfix TCP table lookup protocol.
//
// Protocol:
//   Request:  "get <key>\n"  where key is the recipient domain
//   Response: "200 <value>\n"  on success (value is the transport:nexthop)
//             "500 <text>\n"   on not found
//             "400 <text>\n"   on temporary error
//
// This allows dynamic routing of mail to specific IP pools.
type TransportMapServer struct {
    upstream *upstream.Client
    port     int
    cache    map[string]cachedRoute // Local cache for graceful degradation
}

type cachedRoute struct {
    value   string
    expires time.Time
}

func NewTransportMapServer(upstream *upstream.Client, port int) *TransportMapServer {
    return &TransportMapServer{
        upstream: upstream,
        port:     port,
        cache:    make(map[string]cachedRoute),
    }
}

func (ts *TransportMapServer) Start(ctx context.Context) {
    addr := fmt.Sprintf("127.0.0.1:%d", ts.port)
    listener, err := net.Listen("tcp", addr)
    if err != nil {
        util.Log(ctx).With("err", err).Error("transport map server: failed to listen")
        return
    }
    defer listener.Close()

    util.Log(ctx).With("addr", addr).Info("transport map server: listening")

    for {
        select {
        case <-ctx.Done():
            return
        default:
        }

        conn, err := listener.Accept()
        if err != nil {
            continue
        }
        go ts.handleConnection(ctx, conn)
    }
}

func (ts *TransportMapServer) handleConnection(ctx context.Context, conn net.Conn) {
    defer conn.Close()

    scanner := bufio.NewScanner(conn)
    for scanner.Scan() {
        line := scanner.Text()

        if strings.HasPrefix(line, "get ") {
            key := strings.TrimPrefix(line, "get ")
            key = strings.TrimSpace(key)

            response := ts.lookup(ctx, key)
            fmt.Fprintf(conn, "%s\n", response)
        }
    }
}

func (ts *TransportMapServer) lookup(ctx context.Context, recipientDomain string) string {
    ctx, cancel := context.WithTimeout(ctx, 3*time.Second)
    defer cancel()

    route, err := ts.upstream.GetTransportRoute(ctx, recipientDomain)
    if err != nil {
        // Try local cache
        if cached, ok := ts.cache[recipientDomain]; ok && time.Now().Before(cached.expires) {
            return cached.value
        }
        // No cache, temporary error — Postfix will use default transport
        return "400 temporary lookup failure"
    }

    if route == "" {
        return "500 no route configured"
    }

    // Cache the route for 5 minutes (graceful degradation)
    result := fmt.Sprintf("200 %s", route)
    ts.cache[recipientDomain] = cachedRoute{
        value:   result,
        expires: time.Now().Add(5 * time.Minute),
    }

    return result
}
```

### 8.4 Postfix Configuration

The operator must add these lines to their Postfix `main.cf`:

```ini
# /etc/postfix/main.cf — additions for Stawi Email integration

# Policy delegation — checks with Stawi agent before accepting mail
smtpd_recipient_restrictions =
    permit_mynetworks,
    check_policy_service { inet:127.0.0.1:9998,
        timeout=10s,
        default_action=DUNNO,
        policy_context=stawi }

# Dynamic transport routing — routes outbound mail via Stawi agent
transport_maps = tcp:127.0.0.1:3000
```

---

## 9. MTA Plugin — Haraka

### 9.1 Plugin Structure

```
plugins/haraka/
├── package.json
├── stawi.js          # Main plugin file
└── config/
    └── stawi.ini     # Plugin configuration
```

### 9.2 Plugin Implementation

```javascript
// plugins/haraka/stawi.js
//
// Stawi Email Deliverability Plugin for Haraka
//
// This plugin connects Haraka to the Stawi Email control plane.
// It handles:
//   1. Outbound routing (hook_get_mx) — picks the right IP pool
//   2. Delivery reporting (hook_delivered/deferred/bounce)
//   3. Rate limiting (hook_mail) — enforces warmup quotas
//
// Configuration (config/stawi.ini):
//   [main]
//   control_plane_url = http://localhost:7000
//   cache_ttl_seconds = 300
//   timeout_ms = 5000

'use strict';

const http = require('http');
const https = require('https');

exports.register = function () {
    this.cfg = this.config.get('stawi.ini');
    this.controlPlaneUrl = this.cfg.main?.control_plane_url || 'http://localhost:7000';
    this.cacheTTL = parseInt(this.cfg.main?.cache_ttl_seconds || '300') * 1000;
    this.timeout = parseInt(this.cfg.main?.timeout_ms || '5000');

    // Route cache for graceful degradation
    this.routeCache = new Map();

    this.register_hook('get_mx', 'get_mx');
    this.register_hook('delivered', 'on_delivered');
    this.register_hook('deferred', 'on_deferred');
    this.register_hook('bounce', 'on_bounce');
    this.register_hook('mail', 'check_sender');
};

// hook_get_mx: Called to determine where to deliver mail.
// We return a custom route based on the recipient domain and
// the sending domain's IP pool assignment.
exports.get_mx = function (next, hmail, domain) {
    const plugin = this;
    const txn = hmail?.todo?.notes || {};
    const senderDomain = txn.sender_domain || '';

    plugin.apiCall('GET', `/api/v1/route/${domain}?sender=${senderDomain}`, null, (err, route) => {
        if (err || !route) {
            // Control plane unreachable — use cached route or default
            const cached = plugin.routeCache.get(domain);
            if (cached && cached.expires > Date.now()) {
                plugin.loginfo(`Using cached route for ${domain}`);
                return next(OK, cached.route);
            }
            // No cache — let Haraka resolve MX normally
            plugin.logwarn(`No route for ${domain}, using default MX`);
            return next();
        }

        // Cache the route
        plugin.routeCache.set(domain, {
            route: route,
            expires: Date.now() + plugin.cacheTTL
        });

        // Return routing instruction to Haraka
        // route format: { exchange: "ip", port: 25, bind: "outbound_ip", bind_helo: "hostname" }
        return next(OK, route);
    });
};

// hook_delivered: Called when a message is successfully delivered.
exports.on_delivered = function (next, hmail, params) {
    const plugin = this;
    const recipientDomain = params[0]?.split('@')[1] || '';

    plugin.reportEvent('sent', hmail, recipientDomain, params);
    return next();
};

// hook_deferred: Called when delivery is temporarily deferred (4xx).
exports.on_deferred = function (next, hmail, params) {
    const plugin = this;
    const recipientDomain = params.rcpt?.host || '';
    const response = params.response || '';

    // Check if this is an ISP throttle signal (421/450)
    if (response.match(/^4[25][01]/)) {
        plugin.logwarn(`ISP throttle detected for ${recipientDomain}: ${response}`);
    }

    plugin.reportEvent('deferred', hmail, recipientDomain, {
        dsn_code: params.dsn || '',
        response: response
    });
    return next();
};

// hook_bounce: Called when delivery permanently fails (5xx).
exports.on_bounce = function (next, hmail, error) {
    const plugin = this;
    const recipientDomain = error?.rcpt?.host || '';

    plugin.reportEvent('bounced', hmail, recipientDomain, {
        dsn_code: error?.dsn || '',
        response: error?.response || ''
    });
    return next();
};

// hook_mail: Called on MAIL FROM — used for sender validation and warmup checks.
exports.check_sender = function (next, connection, params) {
    const plugin = this;
    const sender = params[0]?.address() || '';
    const senderDomain = sender.split('@')[1] || '';

    if (!senderDomain) {
        return next(); // No sender domain — skip check
    }

    // Store sender domain in transaction notes for later hooks
    if (connection.transaction) {
        connection.transaction.notes.sender_domain = senderDomain;
    }

    // Check if sender domain is active
    plugin.apiCall('POST', '/api/v1/policy/check', {
        sender_domain: senderDomain,
        type: 'mail_from_check'
    }, (err, result) => {
        if (err) {
            // Control plane unreachable — allow through
            return next();
        }

        if (result?.action === 'reject') {
            return next(DENY, result.message || 'Sending from this domain is suspended');
        }
        if (result?.action === 'defer') {
            return next(DENYSOFT, result.message || 'Try again later');
        }
        return next();
    });
};

// --- Helper methods ---

exports.reportEvent = function (status, hmail, recipientDomain, extra) {
    const plugin = this;
    const event = {
        queue_id: hmail?.todo?.uuid || '',
        sender_domain: hmail?.todo?.notes?.sender_domain || '',
        recipient_domain: recipientDomain,
        status: status,
        timestamp: new Date().toISOString(),
        ...extra
    };

    // Fire and forget — don't block delivery on reporting
    plugin.apiCall('POST', '/api/v1/events/delivery', event, (err) => {
        if (err) {
            plugin.logwarn(`Failed to report ${status} event: ${err.message}`);
        }
    });
};

exports.apiCall = function (method, path, body, callback) {
    const plugin = this;
    const url = new URL(path, plugin.controlPlaneUrl);
    const isHTTPS = url.protocol === 'https:';
    const lib = isHTTPS ? https : http;

    const options = {
        hostname: url.hostname,
        port: url.port,
        path: url.pathname + url.search,
        method: method,
        timeout: plugin.timeout,
        headers: { 'Content-Type': 'application/json' }
    };

    const req = lib.request(options, (res) => {
        let data = '';
        res.on('data', chunk => data += chunk);
        res.on('end', () => {
            try {
                callback(null, JSON.parse(data));
            } catch (e) {
                callback(null, data);
            }
        });
    });

    req.on('error', (err) => callback(err));
    req.on('timeout', () => {
        req.destroy();
        callback(new Error('request timeout'));
    });

    if (body) {
        req.write(JSON.stringify(body));
    }
    req.end();
};
```

### 9.3 Haraka Configuration

```ini
; plugins/haraka/config/stawi.ini
[main]
control_plane_url = http://localhost:7000
cache_ttl_seconds = 300
timeout_ms = 5000
```

The operator adds to their Haraka `config/plugins`:
```
stawi
```

And in `config/outbound.ini`:
```ini
; Required for per-recipient routing via get_mx
always_split = true
; Disable connection pooling when using dynamic get_mx
pool_timeout = 0
```

---

*Continued in ADR-part3.md — covers sections 10-17 (Feedback Ingestion, Reputation, Policy Engine, Warmup, Testing, Deployment, Common Mistakes, Glossary)*
