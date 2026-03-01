package domain_test

import (
	"testing"

	"github.com/pitabwire/frame/frametests/definition"
	"github.com/stretchr/testify/require"
	"github.com/stretchr/testify/suite"

	apptests "github.com/antinvestor/stawi-email/apps/control-plane/tests"
)

type DomainManagerTestSuite struct {
	apptests.BaseTestSuite
}

func TestDomainManager(t *testing.T) {
	suite.Run(t, new(DomainManagerTestSuite))
}

func (s *DomainManagerTestSuite) TestCreateDomain() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		sd, err := res.DomainManager.CreateDomain(ctx, "tenant-1", "newdomain.example.com")
		require.NoError(t, err)
		require.NotNil(t, sd)
		require.Equal(t, "newdomain.example.com", sd.Domain)
		require.Equal(t, "PENDING_VERIFICATION", sd.State)

		// Verify DKIM key was generated
		keys, err := res.DKIMRepo.GetAllBy(ctx, map[string]any{"domain_id": sd.GetID()}, 0, 0)
		require.NoError(t, err)
		require.Len(t, keys, 1)
		require.Equal(t, "PROPAGATING", keys[0].State)
	})
}

func (s *DomainManagerTestSuite) TestPauseResumeDomain() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		sd, err := res.DomainManager.CreateDomain(ctx, "tenant-1", "pausetest.example.com")
		require.NoError(t, err)

		// Manually set to ACTIVE for pause test
		sd.State = "ACTIVE"
		_, err = res.DomainRepo.Update(ctx, sd)
		require.NoError(t, err)

		// Pause
		err = res.DomainManager.PauseDomain(ctx, sd.GetID(), "test reason")
		require.NoError(t, err)

		paused, err := res.DomainRepo.GetByID(ctx, sd.GetID())
		require.NoError(t, err)
		require.Equal(t, "SUSPENDED", paused.State)

		// Resume
		err = res.DomainManager.ResumeDomain(ctx, sd.GetID())
		require.NoError(t, err)

		resumed, err := res.DomainRepo.GetByID(ctx, sd.GetID())
		require.NoError(t, err)
		require.Equal(t, "ACTIVE", resumed.State)
	})
}
