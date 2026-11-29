package repository_test

import (
	"testing"

	"github.com/pitabwire/frame/v3/frametests/definition"
	"github.com/stretchr/testify/require"
	"github.com/stretchr/testify/suite"

	"github.com/stawilabs/fort/apps/control-plane/service/repository"
	apptests "github.com/stawilabs/fort/apps/control-plane/tests"
)

// SchemaTestSuite pins the schema a fresh database gets from
// repository.Migrate, so moving DDL between SQL migrations and model tags
// cannot silently drop an index, a column, a partitioning or a policy.
type SchemaTestSuite struct {
	apptests.BaseTestSuite
}

func TestSchema(t *testing.T) {
	suite.Run(t, new(SchemaTestSuite))
}

var telemetryTables = []string{
	"delivery_events", "complaint_events", "dmarc_records", "reputation_snapshots", "policy_decisions",
}

// TestFreshDatabaseSchema: a fresh database gets its schema from the models
// (AutoMigrate) plus 0001, which holds only what GORM cannot express.
func (s *SchemaTestSuite) TestFreshDatabaseSchema() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)
		db := res.DBPool.DB(repository.SystemScope(ctx, "inspect schema"), true)

		var partitioned []string
		require.NoError(
			t,
			db.Raw(`SELECT c.relname FROM pg_partitioned_table p JOIN pg_class c ON c.oid = p.partrelid`).
				Scan(&partitioned).Error,
		)
		require.ElementsMatch(t, telemetryTables, partitioned, "telemetry tables are range-partitioned")

		for _, table := range telemetryTables {
			var cols []string
			require.NoError(t, db.Raw(`SELECT column_name FROM information_schema.columns WHERE table_name = ?`, table).
				Scan(&cols).Error)
			require.Subset(
				t,
				cols,
				[]string{"id", "tenant_id", "partition_id", "access_id", "created_by", "modified_by", "deleted_at"},
				"%s has every BaseModel column",
				table,
			)

			var defaults int
			require.NoError(t, db.Raw(`SELECT count(*) FROM pg_inherits i JOIN pg_class c ON c.oid = i.inhrelid
				WHERE i.inhparent = ?::regclass AND c.relname = ?`, table, table+"_default").Scan(&defaults).Error)
			require.Equal(t, 1, defaults, "%s has a default partition", table)
		}

		type index struct {
			Name string `gorm:"column:indexname"`
			Def  string `gorm:"column:indexdef"`
		}
		var indexes []index
		require.NoError(t, db.Raw(`SELECT indexname, indexdef FROM pg_indexes WHERE schemaname = 'public'`).
			Scan(&indexes).Error)
		defs := map[string]string{}
		for _, ix := range indexes {
			defs[ix.Name] = ix.Def
		}
		for name, mustContain := range map[string][]string{
			"idx_dkim_keys_domain":            {"(domain_id, state)", "deleted_at IS NULL"},
			"idx_dkim_keys_selector":          {"UNIQUE", "(selector)", "deleted_at IS NULL"},
			"idx_ip_pools_name":               {"UNIQUE", "(name)", "deleted_at IS NULL"},
			"idx_ip_addresses_ip":             {"UNIQUE", "(ip)"},
			"idx_ip_addresses_pool":           {"(pool_id)", "deleted_at IS NULL"},
			"idx_mta_nodes_hostname":          {"UNIQUE", "(hostname)"},
			"idx_sending_domains_domain":      {"UNIQUE", "(domain)", "deleted_at IS NULL"},
			"idx_warmup_plans_pool":           {"(pool_id, state)", "deleted_at IS NULL"},
			"idx_suppressions_email":          {"(email)", "deleted_at IS NULL"},
			"idx_message_attachments_message": {"(message_id)", "deleted_at IS NULL"},
			"idx_sending_domains_tenant":      {"(tenant_id, state)", "deleted_at IS NULL"},
			"idx_policies_tenant":             {"(tenant_id, enabled, priority)", "deleted_at IS NULL"},
			"idx_mail_messages_content_hash":  {"UNIQUE", "(tenant_id, direction, content_hash)", "deleted_at IS NULL"},
			"idx_mail_messages_status":        {"(status)"},
			"idx_delivery_events_dedup":       {"UNIQUE", "(mta_node_id, queue_id, \"timestamp\")"},
			"idx_delivery_events_domain_ts":   {"(sender_domain, \"timestamp\")"},
			"idx_dmarc_records_dedup":         {"UNIQUE", "(report_id, source_ip, dkim_domain, spf_domain, received_at)"},
			"idx_reputation_snapshots_domain": {"(domain, computed_at)"},
			"idx_policy_decisions_policy":     {"(policy_id, fired_at)"},
		} {
			def, ok := defs[name]
			require.True(t, ok, "index %s exists", name)
			for _, part := range mustContain {
				require.Contains(t, def, part, "index %s", name)
			}
		}
	})
}
