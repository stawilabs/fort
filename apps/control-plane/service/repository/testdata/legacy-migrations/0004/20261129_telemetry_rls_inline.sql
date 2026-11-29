-- 0004: telemetry RLS policies in frame's inline form
--
-- 0003 installed policies that call app_tenancy_matches(tenant_id,
-- partition_id), a plpgsql function evaluated once per row. Frame v3's own
-- policy (tenancy/postgres policyExpr) inlines the same fail-closed rules and
-- reads every setting in a scalar subquery, which Postgres evaluates once per
-- query, so only the column comparisons run per row. Replace the five
-- telemetry policies with that form. The expression must match frame's
-- policyExpr; DROP + CREATE is idempotent.

DO $$
DECLARE
    tbl text;
    expr text := '(SELECT app_tenancy_bound()) AND ('
        || '(SELECT current_setting(''app.tenancy_global'', true) = ''1'') OR ('
        || 'tenant_id = (SELECT nullif(current_setting(''app.tenant_id'', true), '''')) AND ('
        || '(SELECT coalesce(current_setting(''app.partition_id'', true), '''') = '''') OR '
        || 'partition_id = ANY ((SELECT string_to_array(current_setting(''app.partition_id'', true), '',''))::text[]))))';
BEGIN
    FOREACH tbl IN ARRAY ARRAY['delivery_events', 'complaint_events', 'dmarc_records',
                               'reputation_snapshots', 'policy_decisions']
    LOOP
        EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', tbl);
        EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', tbl);
        EXECUTE format('DROP POLICY IF EXISTS app_tenancy_isolation ON %I', tbl);
        EXECUTE format('CREATE POLICY app_tenancy_isolation ON %I FOR ALL USING (%s) WITH CHECK (%s)',
                       tbl, expr, expr);
    END LOOP;
END $$;
