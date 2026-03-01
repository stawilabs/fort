package repository_test

import (
	"testing"

	"github.com/pitabwire/frame/frametests/definition"
	"github.com/stretchr/testify/require"
	"github.com/stretchr/testify/suite"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	apptests "github.com/antinvestor/stawi-email/apps/control-plane/tests"
)

type DomainTestSuite struct {
	apptests.BaseTestSuite
}

func TestDomains(t *testing.T) {
	suite.Run(t, new(DomainTestSuite))
}

func (s *DomainTestSuite) TestDomainCRUD() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		// Create
		domain := &models.SendingDomain{
			Domain: "test.example.com",
			State:  "CREATED",
		}
		err := res.DomainRepo.Create(ctx, domain)
		require.NoError(t, err)
		require.NotEmpty(t, domain.GetID())

		// Read
		fetched, err := res.DomainRepo.GetByID(ctx, domain.GetID())
		require.NoError(t, err)
		require.Equal(t, "test.example.com", fetched.Domain)
		require.Equal(t, "CREATED", fetched.State)

		// GetByDomain
		byDomain, err := res.DomainRepo.GetByDomain(ctx, "test.example.com")
		require.NoError(t, err)
		require.Equal(t, domain.GetID(), byDomain.GetID())

		// Update
		fetched.State = "ACTIVE"
		_, err = res.DomainRepo.Update(ctx, fetched)
		require.NoError(t, err)

		updated, err := res.DomainRepo.GetByID(ctx, domain.GetID())
		require.NoError(t, err)
		require.Equal(t, "ACTIVE", updated.State)

		// Delete
		err = res.DomainRepo.Delete(ctx, domain.GetID())
		require.NoError(t, err)
	})
}

func (s *DomainTestSuite) TestGetActiveByTenant() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		// Create multiple domains
		for _, d := range []struct {
			domain string
			state  string
		}{
			{"active1.com", "ACTIVE"},
			{"active2.com", "ACTIVE"},
			{"suspended.com", "SUSPENDED"},
		} {
			err := res.DomainRepo.Create(ctx, &models.SendingDomain{
				Domain: d.domain,
				State:  d.state,
			})
			require.NoError(t, err)
		}

		active, err := res.DomainRepo.GetActiveByTenant(ctx, "")
		require.NoError(t, err)
		require.Len(t, active, 2)
	})
}
