package handlers_test

import (
	"testing"

	"connectrpc.com/connect"
	"github.com/pitabwire/frame/frametests/definition"
	"github.com/stretchr/testify/require"
	"github.com/stretchr/testify/suite"

	deliverabilityv1 "github.com/antinvestor/stawi-email/gen/go/deliverability/v1"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/handlers"
	apptests "github.com/antinvestor/stawi-email/apps/control-plane/tests"
)

type HandlersTestSuite struct {
	apptests.BaseTestSuite
}

func TestHandlers(t *testing.T) {
	suite.Run(t, new(HandlersTestSuite))
}

func (s *HandlersTestSuite) TestCreateAndGetDomain() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		server := handlers.NewDeliverabilityServer(
			res.DomainManager, res.DKIMManager, res.SPFManager, res.DMARCManager,
			res.RepAggregator, res.WarmupManager,
			res.DomainRepo, res.DKIMRepo, res.PoolRepo, res.IPRepo,
			res.NodeRepo, res.PolicyRepo, res.WarmupRepo, res.SuppressionRepo, res.ReputationSnapshotRepo,
		)

		// Create domain
		createResp, err := server.CreateDomain(ctx,
			connect.NewRequest(&deliverabilityv1.CreateDomainRequest{
				Domain: "handler-test.example.com",
			}),
		)
		require.NoError(t, err)
		require.NotNil(t, createResp.Msg.GetData())
		require.Equal(t, "handler-test.example.com", createResp.Msg.GetData().GetDomain())

		domainID := createResp.Msg.GetData().GetId()

		// Get domain
		getResp, err := server.GetDomain(ctx,
			connect.NewRequest(&deliverabilityv1.GetDomainRequest{
				Id: domainID,
			}),
		)
		require.NoError(t, err)
		require.Equal(t, domainID, getResp.Msg.GetData().GetId())
	})
}

func (s *HandlersTestSuite) TestCheckSuppression() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		server := handlers.NewDeliverabilityServer(
			res.DomainManager, res.DKIMManager, res.SPFManager, res.DMARCManager,
			res.RepAggregator, res.WarmupManager,
			res.DomainRepo, res.DKIMRepo, res.PoolRepo, res.IPRepo,
			res.NodeRepo, res.PolicyRepo, res.WarmupRepo, res.SuppressionRepo, res.ReputationSnapshotRepo,
		)

		// Check non-suppressed email
		resp, err := server.CheckSuppression(ctx,
			connect.NewRequest(&deliverabilityv1.CheckSuppressionRequest{
				Email: "user@example.com",
			}),
		)
		require.NoError(t, err)
		require.False(t, resp.Msg.GetSuppressed())
	})
}

func (s *HandlersTestSuite) TestGetSystemHealth() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		server := handlers.NewDeliverabilityServer(
			res.DomainManager, res.DKIMManager, res.SPFManager, res.DMARCManager,
			res.RepAggregator, res.WarmupManager,
			res.DomainRepo, res.DKIMRepo, res.PoolRepo, res.IPRepo,
			res.NodeRepo, res.PolicyRepo, res.WarmupRepo, res.SuppressionRepo, res.ReputationSnapshotRepo,
		)

		resp, err := server.GetSystemHealth(ctx,
			connect.NewRequest(&deliverabilityv1.GetSystemHealthRequest{}),
		)
		require.NoError(t, err)
		require.NotNil(t, resp.Msg)
		require.Equal(t, int32(0), resp.Msg.GetTotalDomains())
	})
}
