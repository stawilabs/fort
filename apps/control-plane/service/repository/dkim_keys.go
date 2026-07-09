package repository

import (
	"context"

	"github.com/pitabwire/frame/v2/datastore"
	"github.com/pitabwire/frame/v2/datastore/pool"
	"github.com/pitabwire/frame/v2/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// DKIMKeyRepository handles database operations for DKIMKey.
type DKIMKeyRepository interface {
	datastore.BaseRepository[*models.DKIMKey]
	GetActiveByDomain(ctx context.Context, domainID string) (*models.DKIMKey, error)
	GetBySelector(ctx context.Context, selector string) (*models.DKIMKey, error)
}

type dkimKeyRepository struct {
	datastore.BaseRepository[*models.DKIMKey]
}

func NewDKIMKeyRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) DKIMKeyRepository {
	return &dkimKeyRepository{
		BaseRepository: datastore.NewBaseRepository[*models.DKIMKey](
			ctx, dbPool, wm, func() *models.DKIMKey { return &models.DKIMKey{} },
		),
	}
}

func (r *dkimKeyRepository) GetActiveByDomain(ctx context.Context, domainID string) (*models.DKIMKey, error) {
	return r.GetLastestBy(ctx, map[string]any{"domain_id": domainID, fieldState: "ACTIVE"})
}

func (r *dkimKeyRepository) GetBySelector(ctx context.Context, selector string) (*models.DKIMKey, error) {
	return r.GetLastestBy(ctx, map[string]any{"selector": selector})
}
