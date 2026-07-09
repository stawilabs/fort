package repository

import (
	"context"

	"github.com/pitabwire/frame/v2/datastore"
	"github.com/pitabwire/frame/v2/datastore/pool"
	"github.com/pitabwire/frame/v2/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// IPPoolRepository handles database operations for IPPool.
type IPPoolRepository interface {
	datastore.BaseRepository[*models.IPPool]
	GetByName(ctx context.Context, name string) (*models.IPPool, error)
}

type ipPoolRepository struct {
	datastore.BaseRepository[*models.IPPool]
}

func NewIPPoolRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) IPPoolRepository {
	return &ipPoolRepository{
		BaseRepository: datastore.NewBaseRepository[*models.IPPool](
			ctx, dbPool, wm, func() *models.IPPool { return &models.IPPool{} },
		),
	}
}

func (r *ipPoolRepository) GetByName(ctx context.Context, name string) (*models.IPPool, error) {
	return r.GetLastestBy(ctx, map[string]any{"name": name})
}
