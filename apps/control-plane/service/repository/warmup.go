package repository

import (
	"context"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/pitabwire/frame/datastore"
	"github.com/pitabwire/frame/datastore/pool"
	"github.com/pitabwire/frame/workerpool"
)

// WarmupPlanRepository handles database operations for WarmupPlan.
type WarmupPlanRepository interface {
	datastore.BaseRepository[*models.WarmupPlan]
	GetActiveByPool(ctx context.Context, poolID string) (*models.WarmupPlan, error)
}

type warmupPlanRepository struct {
	datastore.BaseRepository[*models.WarmupPlan]
}

func NewWarmupPlanRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) WarmupPlanRepository {
	return &warmupPlanRepository{
		BaseRepository: datastore.NewBaseRepository[*models.WarmupPlan](
			ctx, dbPool, wm, func() *models.WarmupPlan { return &models.WarmupPlan{} },
		),
	}
}

func (r *warmupPlanRepository) GetActiveByPool(ctx context.Context, poolID string) (*models.WarmupPlan, error) {
	return r.GetLastestBy(ctx, map[string]any{"pool_id": poolID, "state": "ACTIVE"})
}
