package repository

import (
	"context"
	"fmt"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/pitabwire/frame/datastore"
	"github.com/pitabwire/frame/datastore/pool"
	"github.com/pitabwire/frame/workerpool"
)

// ReputationSnapshotRepository handles database operations for ReputationSnapshot.
type ReputationSnapshotRepository interface {
	datastore.BaseRepository[*models.ReputationSnapshot]
	GetLatestByDomain(ctx context.Context, domain string) (*models.ReputationSnapshot, error)
}

type reputationSnapshotRepository struct {
	datastore.BaseRepository[*models.ReputationSnapshot]
}

func NewReputationSnapshotRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) ReputationSnapshotRepository {
	return &reputationSnapshotRepository{
		BaseRepository: datastore.NewBaseRepository[*models.ReputationSnapshot](
			ctx, dbPool, wm, func() *models.ReputationSnapshot { return &models.ReputationSnapshot{} },
		),
	}
}

func (r *reputationSnapshotRepository) GetLatestByDomain(ctx context.Context, domain string) (*models.ReputationSnapshot, error) {
	var snapshot models.ReputationSnapshot
	err := r.Pool().DB(ctx, true).Raw(`
		SELECT * FROM reputation_snapshots
		WHERE domain = ?
		ORDER BY computed_at DESC
		LIMIT 1`,
		domain,
	).Scan(&snapshot).Error
	if err != nil {
		return nil, fmt.Errorf("get latest reputation snapshot: %w", err)
	}
	return &snapshot, nil
}
