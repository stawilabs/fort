-- 0005: one-off telemetry tenancy backfill
--
-- Telemetry rows used to take their partition (and, with no claims, their
-- tenant) from whoever reported them: the MTA agent's service account, a
-- queue consumer or a webhook. Once RLS applies to these tables, such rows
-- are invisible to the sending domain's owner. The application now stamps new
-- rows from the sending domain; this migration fixes existing rows, once.
--
-- Only two kinds of row are touched:
--   * rows with no tenant: they get the domain's tenant and partition;
--   * rows already of the domain's tenant: they get the domain's partition.
-- A row of another tenant is history from before the domain changed hands
-- and is never moved to the current owner.
--
-- The work is batched per leaf partition, so each UPDATE scans one month.

DO $$
DECLARE
    spec record;
    part regclass;
    fixed bigint;
BEGIN
    FOR spec IN
        SELECT * FROM (VALUES
            ('delivery_events', 'sender_domain'),
            ('complaint_events', 'sender_domain'),
            ('dmarc_records', 'domain'),
            ('reputation_snapshots', 'domain'),
            ('policy_decisions', 'domain')
        ) AS v(tbl, col)
    LOOP
        FOR part IN
            SELECT i.inhrelid::regclass FROM pg_inherits AS i
             WHERE i.inhparent = spec.tbl::regclass
            UNION ALL
            SELECT spec.tbl::regclass
             WHERE NOT EXISTS (SELECT 1 FROM pg_inherits AS i WHERE i.inhparent = spec.tbl::regclass)
        LOOP
            EXECUTE format(
                'UPDATE %s AS t
                    SET tenant_id = d.tenant_id, partition_id = d.partition_id
                   FROM sending_domains AS d
                  WHERE t.%I = d.domain
                    AND d.deleted_at IS NULL
                    AND d.tenant_id <> ''''
                    AND (coalesce(t.tenant_id, '''') = ''''
                         OR (t.tenant_id = d.tenant_id AND t.partition_id IS DISTINCT FROM d.partition_id))',
                part, spec.col);
            GET DIAGNOSTICS fixed = ROW_COUNT;
            IF fixed > 0 THEN
                RAISE NOTICE 'telemetry tenancy backfill: % rows in %', fixed, part;
            END IF;
        END LOOP;
    END LOOP;
END $$;
