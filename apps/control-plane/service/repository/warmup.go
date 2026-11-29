package repository

import (
	"context"

	"github.com/pitabwire/frame/v3/datastore"
	"github.com/pitabwire/frame/v3/datastore/pool"
	"github.com/pitabwire/frame/v3/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// WarmupPlanRepository handles database operations for WarmupPlan.
type WarmupPlanRepository interface {
	datastore.BaseRepository[*models.WarmupPlan]
	GetActiveByPool(ctx context.Context, poolID string) (*models.WarmupPlan, error)
	GetRoutableByDomain(ctx context.Context, domainID string) (*models.WarmupPlan, error)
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
	return r.GetLastestBy(ctx, map[string]any{"pool_id": poolID, fieldState: "WARMING"})
}

func (r *warmupPlanRepository) GetRoutableByDomain(ctx context.Context, domainID string) (*models.WarmupPlan, error) {
	db := r.Pool().DB(ctx, true).Model(&models.WarmupPlan{}).
		Where("domain_id = ? AND state IN ?", domainID, []string{"NEW", "WARMING", "WARM"}).
		Order("created_at DESC")
	plan := &models.WarmupPlan{}
	if err := db.First(plan).Error; err != nil {
		return nil, err
	}
	return plan, nil
}
