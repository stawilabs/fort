-- Stawi Email Control Plane: DDL that GORM cannot express
-- Every table is described by a model and AutoMigrated by repository.Migrate,
-- which also lets frame install its tenancy RLS policy on each. This file
-- holds only what GORM cannot do: creating the telemetry tables partitioned
-- by range (AutoMigrate then adds any further model columns and installs the
-- policy), indexes on those partitioned tables, and indexes over BaseModel
-- columns.

-- ============================================================
-- Indexes on core entity tables that GORM tags cannot express: they span
-- data.BaseModel's tenant_id, whose tags this module cannot change. Every
-- other core index is declared on its model.
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_sending_domains_tenant ON sending_domains(tenant_id, state) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_policies_tenant ON policies(tenant_id, enabled, priority) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS idx_mail_messages_content_hash ON mail_messages(tenant_id, direction, content_hash) WHERE deleted_at IS NULL;

-- ============================================================
-- Telemetry tables (time-partitioned, BaseModel columns for code consistency)
-- GORM cannot create a table PARTITION BY RANGE, so they are created here;
-- repository.Migrate AutoMigrates their models afterwards.
-- No primary key: append-only telemetry; PG requires partition key in PK
-- which conflicts with BaseModel's id-only PK.
-- ============================================================

CREATE TABLE IF NOT EXISTS delivery_events (
    id               VARCHAR(50)  NOT NULL DEFAULT '',
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_at      TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version          BIGINT          DEFAULT 0,
    tenant_id        VARCHAR(50),
    partition_id     VARCHAR(50),
    access_id        VARCHAR(50),
    deleted_at       TIMESTAMPTZ,
    mta_node_id      VARCHAR(50)  NOT NULL,
    queue_id         VARCHAR(100) NOT NULL,
    sender_domain    VARCHAR(255) NOT NULL,
    recipient_domain VARCHAR(255) NOT NULL,
    ip               VARCHAR(45)  NOT NULL DEFAULT '',
    pool_id          VARCHAR(50)  NOT NULL DEFAULT '',
    status           VARCHAR(20)  NOT NULL,
    dsn_code         VARCHAR(20)  NOT NULL DEFAULT '',
    dsn_class        VARCHAR(20)  NOT NULL DEFAULT '',
    response_text    TEXT         NOT NULL DEFAULT '',
    timestamp        TIMESTAMPTZ  NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

CREATE INDEX IF NOT EXISTS idx_delivery_events_id ON delivery_events(id);
CREATE INDEX IF NOT EXISTS idx_delivery_events_domain_ts ON delivery_events(sender_domain, timestamp);
CREATE INDEX IF NOT EXISTS idx_delivery_events_status ON delivery_events(status, timestamp);
CREATE INDEX IF NOT EXISTS idx_delivery_events_tenant ON delivery_events(tenant_id, timestamp);
CREATE UNIQUE INDEX IF NOT EXISTS idx_delivery_events_dedup ON delivery_events(mta_node_id, queue_id, timestamp);

CREATE TABLE IF NOT EXISTS delivery_events_default PARTITION OF delivery_events DEFAULT;

-- ============================================================

CREATE TABLE IF NOT EXISTS complaint_events (
    id            VARCHAR(50)  NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_at   TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version       BIGINT          DEFAULT 0,
    tenant_id     VARCHAR(50),
    partition_id  VARCHAR(50),
    access_id     VARCHAR(50),
    deleted_at    TIMESTAMPTZ,
    sender_domain VARCHAR(255) NOT NULL,
    recipient_ip  VARCHAR(45)  NOT NULL DEFAULT '',
    isp           VARCHAR(100) NOT NULL DEFAULT '',
    feedback_type VARCHAR(50)  NOT NULL DEFAULT 'abuse',
    source_ip     VARCHAR(45)  NOT NULL DEFAULT '',
    timestamp     TIMESTAMPTZ  NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (timestamp);

CREATE INDEX IF NOT EXISTS idx_complaint_events_id ON complaint_events(id);
CREATE INDEX IF NOT EXISTS idx_complaint_events_domain_ts ON complaint_events(sender_domain, timestamp);
CREATE INDEX IF NOT EXISTS idx_complaint_events_tenant ON complaint_events(tenant_id, timestamp);

CREATE TABLE IF NOT EXISTS complaint_events_default PARTITION OF complaint_events DEFAULT;

-- ============================================================

CREATE TABLE IF NOT EXISTS dmarc_records (
    id            VARCHAR(50)  NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_at   TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version       BIGINT          DEFAULT 0,
    tenant_id     VARCHAR(50),
    partition_id  VARCHAR(50),
    access_id     VARCHAR(50),
    deleted_at    TIMESTAMPTZ,
    report_id     VARCHAR(255) NOT NULL,
    org_name      VARCHAR(255) NOT NULL DEFAULT '',
    domain        VARCHAR(255) NOT NULL,
    source_ip     VARCHAR(45)  NOT NULL,
    count         INT          NOT NULL DEFAULT 0,
    disposition   VARCHAR(50)  NOT NULL DEFAULT '',
    dkim_result   VARCHAR(20)  NOT NULL DEFAULT '',
    spf_result    VARCHAR(20)  NOT NULL DEFAULT '',
    dkim_domain   VARCHAR(255) NOT NULL DEFAULT '',
    dkim_selector VARCHAR(100) NOT NULL DEFAULT '',
    spf_domain    VARCHAR(255) NOT NULL DEFAULT '',
    report_start  TIMESTAMPTZ  NOT NULL,
    report_end    TIMESTAMPTZ  NOT NULL,
    received_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (received_at);

CREATE INDEX IF NOT EXISTS idx_dmarc_records_id ON dmarc_records(id);
CREATE INDEX IF NOT EXISTS idx_dmarc_records_domain ON dmarc_records(domain, received_at);
CREATE INDEX IF NOT EXISTS idx_dmarc_records_report ON dmarc_records(report_id);
-- Unique index must include partition key (received_at) for partitioned tables
CREATE UNIQUE INDEX IF NOT EXISTS idx_dmarc_records_dedup ON dmarc_records(report_id, source_ip, dkim_domain, spf_domain, received_at);

CREATE TABLE IF NOT EXISTS dmarc_records_default PARTITION OF dmarc_records DEFAULT;

-- ============================================================

CREATE TABLE IF NOT EXISTS reputation_snapshots (
    id             VARCHAR(50)  NOT NULL DEFAULT '',
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version        BIGINT          DEFAULT 0,
    tenant_id      VARCHAR(50),
    partition_id   VARCHAR(50),
    access_id      VARCHAR(50),
    deleted_at     TIMESTAMPTZ,
    domain         VARCHAR(255) NOT NULL,
    ip             VARCHAR(45)  NOT NULL DEFAULT '',
    isp            VARCHAR(100) NOT NULL DEFAULT '',
    score          FLOAT        NOT NULL DEFAULT 0,
    band           VARCHAR(20)  NOT NULL DEFAULT 'unknown',
    bounce_rate    FLOAT        NOT NULL DEFAULT 0,
    deferral_rate  FLOAT        NOT NULL DEFAULT 0,
    complaint_rate FLOAT        NOT NULL DEFAULT 0,
    dkim_pass_rate FLOAT        NOT NULL DEFAULT 0,
    spf_pass_rate  FLOAT        NOT NULL DEFAULT 0,
    blocklist_hits INT          NOT NULL DEFAULT 0,
    computed_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (computed_at);

CREATE INDEX IF NOT EXISTS idx_reputation_snapshots_id ON reputation_snapshots(id);
CREATE INDEX IF NOT EXISTS idx_reputation_snapshots_domain ON reputation_snapshots(domain, computed_at);

CREATE TABLE IF NOT EXISTS reputation_snapshots_default PARTITION OF reputation_snapshots DEFAULT;

-- ============================================================

CREATE TABLE IF NOT EXISTS policy_decisions (
    id          VARCHAR(50)  NOT NULL DEFAULT '',
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_at TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version     BIGINT          DEFAULT 0,
    tenant_id   VARCHAR(50),
    partition_id VARCHAR(50),
    access_id   VARCHAR(50),
    deleted_at  TIMESTAMPTZ,
    policy_id   VARCHAR(50)  NOT NULL,
    policy_name VARCHAR(255) NOT NULL DEFAULT '',
    domain      VARCHAR(255) NOT NULL,
    action      VARCHAR(100) NOT NULL,
    signals     TEXT         NOT NULL DEFAULT '{}',
    fired_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
) PARTITION BY RANGE (fired_at);

CREATE INDEX IF NOT EXISTS idx_policy_decisions_id ON policy_decisions(id);
CREATE INDEX IF NOT EXISTS idx_policy_decisions_domain ON policy_decisions(domain, fired_at);
CREATE INDEX IF NOT EXISTS idx_policy_decisions_policy ON policy_decisions(policy_id, fired_at);

CREATE TABLE IF NOT EXISTS policy_decisions_default PARTITION OF policy_decisions DEFAULT;
