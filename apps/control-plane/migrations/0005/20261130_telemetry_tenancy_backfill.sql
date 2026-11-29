-- 0005: one-off telemetry tenancy backfill
--
-- Telemetry rows used to take their partition (and, with no claims, their
-- tenant) from whoever reported them: the MTA agent's service account, a
-- queue consumer or a webhook. Once RLS applies to these tables, such rows
-- are invisible to the sending domain's owner. The application now stamps new
-- rows from the sending domain; this migration fixes existing rows, once.
--
-- Only two kinds of row are touched:
--   * rows already of the domain's tenant: they get the domain's partition;
--   * rows with no tenant are adopted by the domain's current owner only if
--     the domain is verified (ACTIVE or SUSPENDED), the row was created at or
--     after the current owner registered the domain (sending_domains
--     created_at), and no other tenant has ever held a row for that domain
--     name. Older tenantless rows may date from a previous owner and stay
--     unassigned.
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
                    AND (
                        (t.tenant_id = d.tenant_id AND t.partition_id IS DISTINCT FROM d.partition_id)
                        OR (coalesce(t.tenant_id, '''') = ''''
                            AND d.state IN (''ACTIVE'', ''SUSPENDED'')
                            AND t.created_at >= d.created_at
                            AND NOT EXISTS (SELECT 1 FROM sending_domains AS o
                                             WHERE o.domain = d.domain AND o.tenant_id <> d.tenant_id))
                    )',
                part, spec.col);
            GET DIAGNOSTICS fixed = ROW_COUNT;
            IF fixed > 0 THEN
                RAISE NOTICE 'telemetry tenancy backfill: % rows in %', fixed, part;
            END IF;
        END LOOP;
    END LOOP;
END $$;
