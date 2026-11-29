package repository

import (
	"context"

	"github.com/pitabwire/frame/v3/datastore"
	"github.com/pitabwire/frame/v3/datastore/pool"
	"github.com/pitabwire/frame/v3/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// IPAddressRepository handles database operations for IPAddress.
type IPAddressRepository interface {
	datastore.BaseRepository[*models.IPAddress]
	GetByPoolID(ctx context.Context, poolID string) ([]*models.IPAddress, error)
	GetByIP(ctx context.Context, ip string) (*models.IPAddress, error)
}

type ipAddressRepository struct {
	datastore.BaseRepository[*models.IPAddress]
}

func NewIPAddressRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) IPAddressRepository {
	return &ipAddressRepository{
		BaseRepository: datastore.NewBaseRepository[*models.IPAddress](
			ctx, dbPool, wm, func() *models.IPAddress { return &models.IPAddress{} },
		),
	}
}

func (r *ipAddressRepository) GetByPoolID(ctx context.Context, poolID string) ([]*models.IPAddress, error) {
	return r.GetAllBy(ctx, map[string]any{"pool_id": poolID}, 0, 0)
}

func (r *ipAddressRepository) GetByIP(ctx context.Context, ip string) (*models.IPAddress, error) {
	return r.GetLastestBy(ctx, map[string]any{"ip": ip})
}
