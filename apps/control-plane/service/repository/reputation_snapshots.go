package repository

import (
	"context"
	"errors"
	"fmt"

	"github.com/pitabwire/frame/v2/datastore"
	"github.com/pitabwire/frame/v2/datastore/pool"
	"github.com/pitabwire/frame/v2/workerpool"
	"gorm.io/gorm"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// ReputationSnapshotRepository handles database operations for ReputationSnapshot.
type ReputationSnapshotRepository interface {
	datastore.BaseRepository[*models.ReputationSnapshot]
	GetLatestByDomain(ctx context.Context, domain string) (*models.ReputationSnapshot, error)
}

type reputationSnapshotRepository struct {
	datastore.BaseRepository[*models.ReputationSnapshot]
}

func NewReputationSnapshotRepository(
	ctx context.Context,
	dbPool pool.Pool,
	wm workerpool.Manager,
) ReputationSnapshotRepository {
	return &reputationSnapshotRepository{
		BaseRepository: datastore.NewBaseRepository[*models.ReputationSnapshot](
			ctx, dbPool, wm, func() *models.ReputationSnapshot { return &models.ReputationSnapshot{} },
		),
	}
}

func (r *reputationSnapshotRepository) GetLatestByDomain(
	ctx context.Context,
	domain string,
) (*models.ReputationSnapshot, error) {
	var snapshot models.ReputationSnapshot
	err := r.Pool().DB(ctx, true).
		Model(&models.ReputationSnapshot{}).
		Where("domain = ?", domain).
		Order("computed_at DESC").
		Limit(1).
		Take(&snapshot).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, err
		}
		return nil, fmt.Errorf("get latest reputation snapshot: %w", err)
	}
	return &snapshot, nil
}
