package repository

import (
	"context"
	"fmt"

	"github.com/pitabwire/frame/v3/data"
	"github.com/pitabwire/frame/v3/datastore/pool"
	"github.com/pitabwire/frame/v3/tenancy"
	"github.com/pitabwire/util"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// Telemetry about a sending domain (delivery and complaint events, DMARC
// records, reputation snapshots, policy decisions) belongs to the domain's
// tenant and partition. It is reported by callers with their own tenancy, or
// none: the MTA agent's service account, queue consumers, webhooks. These
// helpers resolve the domain's owner as the system principal and bind the
// work to the owner, so RLS shows the rows to the domain's tenant.

// DomainScope looks up domain and returns ctx bound to its owner's tenant and
// partition, with the owner. An unknown domain returns ctx unchanged and nil.
func DomainScope(
	ctx context.Context,
	domains DomainRepository,
	domain string,
) (context.Context, *models.SendingDomain) {
	if domain == "" {
		return ctx, nil
	}
	sd, err := domains.GetByDomain(SystemScope(ctx, "resolve sending domain owner"), domain)
	if err != nil || sd == nil || sd.GetID() == "" || sd.TenantID == "" {
		return ctx, nil
	}
	return OwnerScope(ctx, &sd.BaseModel, "sending domain telemetry"), sd
}

// OwnedByDomain stamps row with the tenancy of domain's owner and returns ctx
// bound to that owner, for writing row. An unknown domain leaves row and ctx
// unchanged.
func OwnedByDomain(ctx context.Context, domains DomainRepository, domain string, row *data.BaseModel) context.Context {
	ownerCtx, sd := DomainScope(ctx, domains, domain)
	if sd != nil {
		StampOwner(row, &sd.BaseModel)
	}
	return ownerCtx
}

// StampOwner copies owner's tenancy onto row, replacing whatever the
// reporting caller's claims would have put there.
func StampOwner(row, owner *data.BaseModel) {
	row.TenantID = owner.TenantID
	row.PartitionID = owner.PartitionID
	row.AccessID = owner.AccessID
}

// OwnerScope binds ctx to owner's tenant and partition through a scoped
// system principal (no match-all access).
func OwnerScope(ctx context.Context, owner *data.BaseModel, reason string) context.Context {
	var partitions []string
	if owner.PartitionID != "" {
		partitions = []string{owner.PartitionID}
	}
	return tenancy.WithSystemPrincipal(ctx, tenancy.SystemPrincipal{
		ServiceName:  SystemPrincipalService,
		Reason:       reason,
		TenantID:     owner.TenantID,
		PartitionIDs: partitions,
	})
}

// telemetryBackfill re-stamps telemetry rows whose tenancy differs from their
// sending domain's (rows written before tenancy was taken from the domain).
//
//nolint:gochecknoglobals // immutable DML list
var telemetryBackfill = []struct{ table, column string }{
	{"delivery_events", "sender_domain"},
	{"complaint_events", "sender_domain"},
	{"dmarc_records", fieldDomain},
	{"reputation_snapshots", fieldDomain},
	{"policy_decisions", fieldDomain},
}

// BackfillTelemetryTenancy stamps every telemetry row with the tenant and
// partition of its sending domain. It is idempotent.
func BackfillTelemetryTenancy(ctx context.Context, dbPool pool.Pool) error {
	db := dbPool.DB(SystemScope(ctx, "backfill telemetry tenancy"), false)
	for _, t := range telemetryBackfill {
		stmt := fmt.Sprintf(`UPDATE %[1]s AS t
			   SET tenant_id = d.tenant_id, partition_id = d.partition_id
			  FROM sending_domains AS d
			 WHERE t.%[2]s = d.domain AND d.deleted_at IS NULL AND d.tenant_id <> ''
			   AND (t.tenant_id IS DISTINCT FROM d.tenant_id OR t.partition_id IS DISTINCT FROM d.partition_id)`,
			t.table, t.column)
		res := db.Exec(stmt)
		if res.Error != nil {
			return fmt.Errorf("backfill %s tenancy: %w", t.table, res.Error)
		}
		if res.RowsAffected > 0 {
			util.Log(ctx).Info("backfilled telemetry tenancy from sending domain",
				"table", t.table, "rows", res.RowsAffected)
		}
	}
	return nil
}
