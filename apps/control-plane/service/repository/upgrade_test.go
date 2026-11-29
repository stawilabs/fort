package repository_test

import (
	"path/filepath"
	"runtime"
	"testing"

	"github.com/pitabwire/frame/v3"
	"github.com/pitabwire/frame/v3/config"
	"github.com/pitabwire/frame/v3/frametests"
	"github.com/pitabwire/frame/v3/frametests/definition"
	"github.com/stretchr/testify/require"

	appconfig "github.com/stawilabs/fort/apps/control-plane/config"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
)

// TestMigrate_UpgradesALegacyDatabase covers the upgrade path. A database
// migrated by the previous code (core AutoMigrate, then SQL 0001-0005,
// including 0003/0004's custom telemetry policies) must migrate with the
// new code, and re-run cleanly. Postgres refuses to alter the type of a
// column a policy uses, so the old policies must be dropped before the
// telemetry AutoMigrate and recreated by frame. testdata/legacy-migrations is
// a copy of the previous migrations directory.
func (s *IsolationTestSuite) TestMigrate_UpgradesALegacyDatabase() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		ctx := t.Context()
		cfg, err := config.FromEnv[appconfig.Config]()
		require.NoError(t, err)
		cfg.DatabaseMigrate = true
		cfg.ServerPort = ""
		ds, cleanup, err := dep.ByIsDatabase(ctx).GetRandomisedDS(ctx, dep.Prefix())
		require.NoError(t, err)
		t.Cleanup(func() { cleanup(ctx) })
		cfg.DatabasePrimaryURL = []string{ds.String()}
		cfg.DatabaseReplicaURL = []string{ds.String()}
		ctx, svc := frame.NewServiceWithContext(ctx, frame.WithConfig(&cfg),
			frame.WithSystemPrincipalAllowGlobal(repository.SystemPrincipalService),
			frame.WithDatastore(), frametests.WithNoopDriver())
		dm := svc.DatastoreManager()
		dbPool := dm.GetPool(ctx, "")

		_, thisFile, _, _ := runtime.Caller(0)
		here := filepath.Dir(thisFile)
		legacy := filepath.Join(here, "testdata", "legacy-migrations")
		core := []any{
			&models.SendingDomain{}, &models.DKIMKey{}, &models.IPPool{}, &models.IPAddress{},
			&models.MTANode{}, &models.Policy{}, &models.WarmupPlan{}, &models.DNSProvider{},
			&models.Suppression{}, &models.Tenant{}, &models.MailMessage{}, &models.MessageAttachment{},
		}
		for i, dir := range []string{"0001", "0002", "0003", "0004", "0005"} {
			var entities []any
			if i == 0 {
				entities = core
			}
			require.NoError(t, dm.Migrate(ctx, dbPool, filepath.Join(legacy, dir), entities...), "legacy %s", dir)
		}

		db := dbPool.DB(repository.SystemScope(ctx, "test: legacy data"), false)
		require.NoError(t, db.Exec(`CREATE TABLE delivery_events_y2026m11 PARTITION OF delivery_events
			FOR VALUES FROM ('2026-11-01') TO ('2026-12-01')`).Error)
		require.NoError(t, db.Exec(`INSERT INTO delivery_events
			(id, tenant_id, partition_id, mta_node_id, queue_id, sender_domain, recipient_domain, status, timestamp)
			VALUES ('e1', 'tA', 'pA', 'n', 'q1', 'a.example', 'g', 'bounced', '2026-11-05')`).Error)

		migrations := filepath.Join(here, "..", "..", "migrations")
		require.NoError(t, repository.Migrate(ctx, dm, migrations), "new Migrate on a legacy database")
		require.NoError(t, repository.Migrate(ctx, dm, migrations), "new Migrate re-run")

		var rows int64
		require.NoError(t, db.Raw(`SELECT count(*) FROM delivery_events`).Scan(&rows).Error)
		require.EqualValues(t, 1, rows, "legacy telemetry survives the upgrade")

		var versionType string
		require.NoError(t, db.Raw(`SELECT data_type FROM information_schema.columns
			WHERE table_name = 'delivery_events' AND column_name = 'version'`).Scan(&versionType).Error)
		require.Equal(t, "bigint", versionType)

		for _, table := range []string{"delivery_events", "complaint_events", "dmarc_records", "reputation_snapshots", "policy_decisions"} {
			var qual string
			require.NoError(
				t,
				db.Raw(`SELECT qual FROM pg_policies WHERE tablename = ? AND policyname = 'app_tenancy_isolation'`, table).
					Scan(&qual).
					Error,
			)
			require.Contains(t, qual, "app_tenancy_bound()", "%s carries frame's policy after the upgrade", table)
			require.NotContains(t, qual, "app_tenancy_matches", table)
		}
	})
}
