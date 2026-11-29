package repository_test

import (
	"testing"
	"time"

	"github.com/pitabwire/frame/v3/frametests/definition"
	"github.com/stretchr/testify/require"
	"github.com/stretchr/testify/suite"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
	apptests "github.com/stawilabs/fort/apps/control-plane/tests"
)

// IsolationTestSuite verifies Postgres RLS actually segregates tenants.
// The base suite runs application queries under an unprivileged role
// (frametests/rlstest), so these tests fail if the tenancy policies are
// missing or broken.
type IsolationTestSuite struct {
	apptests.BaseTestSuite
}

func TestTenantIsolation(t *testing.T) {
	suite.Run(t, new(IsolationTestSuite))
}

// TestSendingDomainCrossTenantIsolation covers an AutoMigrate-managed table:
// frame installs the RLS policy during migration; tenant B must not be able
// to read or mutate tenant A's rows.
func (s *IsolationTestSuite) TestSendingDomainCrossTenantIsolation() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		ctxA := s.WithAuthClaims(ctx, "tenant-a", "partition-a", "user-a")
		ctxB := s.WithAuthClaims(ctx, "tenant-b", "partition-b", "user-b")

		domain := &models.SendingDomain{Domain: "isolated.example.com", State: "ACTIVE"}
		require.NoError(t, res.DomainRepo.Create(ctxA, domain))
		require.NotEmpty(t, domain.GetID())

		// Tenant A sees its own row.
		got, err := res.DomainRepo.GetByID(ctxA, domain.GetID())
		require.NoError(t, err)
		require.Equal(t, "tenant-a", got.TenantID)

		// Tenant B cannot read it by ID or by natural key.
		_, err = res.DomainRepo.GetByID(ctxB, domain.GetID())
		require.Error(t, err, "tenant B must not see tenant A's domain by ID")
		_, err = res.DomainRepo.GetByDomain(ctxB, "isolated.example.com")
		require.Error(t, err, "tenant B must not see tenant A's domain by name")

		// Tenant B cannot list it, even when filtering by tenant A's ID
		// explicitly — RLS is enforced below the query layer.
		domains, err := res.DomainRepo.GetActiveByTenant(ctxB, "tenant-a")
		require.NoError(t, err)
		require.Empty(t, domains, "tenant B must not list tenant A's domains")

		// Tenant B cannot update tenant A's row.
		got.State = "SUSPENDED"
		rows, err := res.DomainRepo.Update(ctxB, got, "state")
		if err == nil {
			require.Zero(t, rows, "tenant B must not update tenant A's domain")
		}
		unchanged, err := res.DomainRepo.GetByID(ctxA, domain.GetID())
		require.NoError(t, err)
		require.Equal(t, "ACTIVE", unchanged.State, "tenant A's domain must be unchanged")
	})
}

// TestDeliveryEventCrossTenantIsolation covers a partitioned telemetry table:
// 0001 creates it partitioned, and AutoMigrating its model lets frame install
// the tenancy policy. Without it any tenant could read every tenant's telemetry.
func (s *IsolationTestSuite) TestDeliveryEventCrossTenantIsolation() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		ctxA := s.WithAuthClaims(ctx, "tenant-a", "partition-a", "user-a")
		ctxB := s.WithAuthClaims(ctx, "tenant-b", "partition-b", "user-b")

		now := time.Now()
		evt := &models.DeliveryEvent{
			MTANodeID:       "node-1",
			QueueID:         "iso-q1",
			SenderDomain:    "isolated.example.com",
			RecipientDomain: "gmail.com",
			Status:          "bounced",
			DSNCode:         "5.1.1",
			Timestamp:       now,
		}
		require.NoError(t, res.DeliveryEventRepo.Create(ctxA, evt))

		// Tenant A sees its own telemetry.
		mine, err := res.DeliveryEventRepo.GetAllBy(
			ctxA, map[string]any{"sender_domain": "isolated.example.com"}, 0, 10)
		require.NoError(t, err)
		require.Len(t, mine, 1)

		// Tenant B sees nothing — neither raw rows nor derived rates.
		theirs, err := res.DeliveryEventRepo.GetAllBy(
			ctxB, map[string]any{"sender_domain": "isolated.example.com"}, 0, 10)
		require.NoError(t, err)
		require.Empty(t, theirs, "tenant B must not see tenant A's delivery events")

		count, err := res.DeliveryEventRepo.CountBy(
			ctxB, map[string]any{"sender_domain": "isolated.example.com"})
		require.NoError(t, err)
		require.Zero(t, count)

		bounceRate, err := res.DeliveryEventRepo.GetBounceRate(
			ctxB, "isolated.example.com", now.Add(-time.Hour))
		require.NoError(t, err)
		require.Zero(t, bounceRate, "tenant B must not derive rates from tenant A's telemetry")
	})
}

// TestSuppressionCrossTenantIsolation: suppression lists are tenant-scoped;
// one tenant's suppressions must not leak into another tenant's sends.
func (s *IsolationTestSuite) TestSuppressionCrossTenantIsolation() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		ctxA := s.WithAuthClaims(ctx, "tenant-a", "partition-a", "user-a")
		ctxB := s.WithAuthClaims(ctx, "tenant-b", "partition-b", "user-b")

		require.NoError(t, res.SuppressionRepo.AddSuppression(ctxA, &models.Suppression{
			Email:  "complainer@example.com",
			Reason: "complaint",
			Source: "fbl",
		}))

		suppressedA, err := res.SuppressionRepo.IsSuppressed(ctxA, "complainer@example.com")
		require.NoError(t, err)
		require.True(t, suppressedA, "tenant A must see its own suppression")

		suppressedB, err := res.SuppressionRepo.IsSuppressed(ctxB, "complainer@example.com")
		require.NoError(t, err)
		require.False(t, suppressedB, "tenant B must not inherit tenant A's suppressions")
	})
}

// TestSystemScopeSeesEveryTenant covers the scheduler's elevation: under
// frame v3 a row is visible only to a bound tenant or a match-all context,
// so cross-tenant background work runs as the allow-listed system principal.
func (s *IsolationTestSuite) TestSystemScopeSeesEveryTenant() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		ctxA := s.WithAuthClaims(ctx, "tenant-a", "partition-a", "user-a")
		ctxB := s.WithAuthClaims(ctx, "tenant-b", "partition-b", "user-b")

		domainA := &models.SendingDomain{Domain: "system-a.example.com", State: "ACTIVE"}
		require.NoError(t, res.DomainRepo.Create(ctxA, domainA))
		domainB := &models.SendingDomain{Domain: "system-b.example.com", State: "ACTIVE"}
		require.NoError(t, res.DomainRepo.Create(ctxB, domainB))

		mine, err := res.DomainRepo.GetAllBy(ctxA, map[string]any{"state": "ACTIVE"}, 0, 0)
		require.NoError(t, err)
		require.Len(t, mine, 1, "a tenant sees only its own domains")

		sysCtx := repository.SystemScope(ctx, "isolation test")
		all, err := res.DomainRepo.GetAllBy(sysCtx, map[string]any{"state": "ACTIVE"}, 0, 0)
		require.NoError(t, err)
		names := make([]string, 0, len(all))
		for _, d := range all {
			names = append(names, d.Domain)
		}
		require.ElementsMatch(t, []string{"system-a.example.com", "system-b.example.com"}, names,
			"the system principal sees every tenant's domains")
	})
}

// TestTelemetryPoliciesUseInlineForm: every partitioned telemetry table gets
// frame's own tenancy policy (installed when its model is AutoMigrated), in
// frame's inline form whose settings are read once per query, with FORCE RLS.
func (s *IsolationTestSuite) TestTelemetryPoliciesUseInlineForm() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		type policyRow struct {
			Tablename string
			Qual      string
			Check     string `gorm:"column:with_check"`
			Forced    bool
		}
		var rows []policyRow
		err := res.DBPool.DB(repository.SystemScope(ctx, "inspect policies"), true).Raw(`
			SELECT p.tablename, p.qual, p.with_check, c.relforcerowsecurity AS forced
			  FROM pg_policies p JOIN pg_class c ON c.relname = p.tablename
			 WHERE p.policyname = 'app_tenancy_isolation'
			   AND p.tablename IN ('delivery_events', 'complaint_events', 'dmarc_records',
			                       'reputation_snapshots', 'policy_decisions')`).Scan(&rows).Error
		require.NoError(t, err)
		require.Len(t, rows, 5, "every telemetry table has the tenancy policy")
		for _, r := range rows {
			require.True(t, r.Forced, "%s: FORCE ROW LEVEL SECURITY", r.Tablename)
			for _, expr := range []string{r.Qual, r.Check} {
				require.Contains(t, expr, "app_tenancy_bound()", "%s: inline policy form", r.Tablename)
				require.NotContains(t, expr, "app_tenancy_matches", "%s: per-row function form replaced", r.Tablename)
			}
		}
	})
}
