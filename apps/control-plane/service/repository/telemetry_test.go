package repository_test

import (
	"testing"
	"time"

	"github.com/pitabwire/frame/frametests/definition"
	"github.com/stretchr/testify/require"
	"github.com/stretchr/testify/suite"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	apptests "github.com/antinvestor/stawi-email/apps/control-plane/tests"
)

type TelemetryTestSuite struct {
	apptests.BaseTestSuite
}

func TestTelemetry(t *testing.T) {
	suite.Run(t, new(TelemetryTestSuite))
}

func (s *TelemetryTestSuite) TestInsertAndQueryDeliveryEvents() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		now := time.Now()

		// Insert delivery events
		events := []*models.DeliveryEvent{
			{
				MTANodeID:       "node-1",
				QueueID:         "q1",
				SenderDomain:    "test.com",
				RecipientDomain: "gmail.com",
				Status:          "sent",
				Timestamp:       now,
			},
			{
				MTANodeID:       "node-1",
				QueueID:         "q2",
				SenderDomain:    "test.com",
				RecipientDomain: "gmail.com",
				Status:          "sent",
				Timestamp:       now,
			},
			{
				MTANodeID:       "node-1",
				QueueID:         "q3",
				SenderDomain:    "test.com",
				RecipientDomain: "gmail.com",
				Status:          "bounced",
				DSNCode:         "5.1.1",
				Timestamp:       now,
			},
		}

		for _, evt := range events {
			err := res.DeliveryEventRepo.Create(ctx, evt)
			require.NoError(t, err)
		}

		// Query bounce rate
		bounceRate, err := res.DeliveryEventRepo.GetBounceRate(ctx, "test.com", now.Add(-24*time.Hour))
		require.NoError(t, err)
		require.InDelta(t, 1.0/3.0, bounceRate, 0.01)
	})
}

func (s *TelemetryTestSuite) TestReputationSnapshot() {
	s.WithTestDependencies(s.T(), func(t *testing.T, dep *definition.DependencyOption) {
		_, ctx, res := s.CreateService(t, dep)

		snapshot := &models.ReputationSnapshot{
			Domain:        "test.com",
			Score:         85.0,
			Band:          "good",
			BounceRate:    0.02,
			ComplaintRate: 0.001,
			DKIMPassRate:  0.98,
			SPFPassRate:   0.95,
			ComputedAt:    time.Now(),
		}

		err := res.ReputationSnapshotRepo.Create(ctx, snapshot)
		require.NoError(t, err)

		latest, err := res.ReputationSnapshotRepo.GetLatestByDomain(ctx, "test.com")
		require.NoError(t, err)
		require.InDelta(t, 85.0, latest.Score, 0.01)
		require.Equal(t, "good", latest.Band)
	})
}
