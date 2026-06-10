-- 0003: row-level security for SQL-managed telemetry tables
--
-- frame (>= v1.95) installs RLS + the app_tenancy_isolation policy during
-- AutoMigrate for every tenancy-enrolled model, but the telemetry tables are
-- created by raw SQL (PARTITION BY RANGE is not expressible via GORM), so
-- they never got policies: any tenant-scoped connection could read every
-- other tenant's telemetry. Install the same policy frame's postgres
-- tenancy provider emits, on the partitioned parents (policies on the
-- parent apply to queries routed through it, which is how all repository
-- access works).
--
-- app_tenancy_matches() is created by the tenancy provider during the
-- AutoMigrate phase, which always runs before these SQL migrations.

ALTER TABLE delivery_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE delivery_events FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS app_tenancy_isolation ON delivery_events;
CREATE POLICY app_tenancy_isolation ON delivery_events FOR ALL
    USING (app_tenancy_matches(tenant_id, partition_id))
    WITH CHECK (app_tenancy_matches(tenant_id, partition_id));

ALTER TABLE complaint_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE complaint_events FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS app_tenancy_isolation ON complaint_events;
CREATE POLICY app_tenancy_isolation ON complaint_events FOR ALL
    USING (app_tenancy_matches(tenant_id, partition_id))
    WITH CHECK (app_tenancy_matches(tenant_id, partition_id));

ALTER TABLE dmarc_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE dmarc_records FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS app_tenancy_isolation ON dmarc_records;
CREATE POLICY app_tenancy_isolation ON dmarc_records FOR ALL
    USING (app_tenancy_matches(tenant_id, partition_id))
    WITH CHECK (app_tenancy_matches(tenant_id, partition_id));

ALTER TABLE reputation_snapshots ENABLE ROW LEVEL SECURITY;
ALTER TABLE reputation_snapshots FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS app_tenancy_isolation ON reputation_snapshots;
CREATE POLICY app_tenancy_isolation ON reputation_snapshots FOR ALL
    USING (app_tenancy_matches(tenant_id, partition_id))
    WITH CHECK (app_tenancy_matches(tenant_id, partition_id));

ALTER TABLE policy_decisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE policy_decisions FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS app_tenancy_isolation ON policy_decisions;
CREATE POLICY app_tenancy_isolation ON policy_decisions FOR ALL
    USING (app_tenancy_matches(tenant_id, partition_id))
    WITH CHECK (app_tenancy_matches(tenant_id, partition_id));
