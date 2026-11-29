package repository

import (
	"context"

	"github.com/pitabwire/frame/v3/datastore"
	"github.com/pitabwire/frame/v3/datastore/pool"
	"github.com/pitabwire/frame/v3/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// fieldDomain is the domain-name column of sending domains and domain telemetry.
const fieldDomain = "domain"

// fieldState is the state column name shared by state-filtered lookups.
const fieldState = "state"

// DomainRepository handles database operations for SendingDomain.
type DomainRepository interface {
	datastore.BaseRepository[*models.SendingDomain]
	GetByDomain(ctx context.Context, domain string) (*models.SendingDomain, error)
	GetActiveByTenant(ctx context.Context, tenantID string) ([]*models.SendingDomain, error)
}

type domainRepository struct {
	datastore.BaseRepository[*models.SendingDomain]
}

func NewDomainRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) DomainRepository {
	return &domainRepository{
		BaseRepository: datastore.NewBaseRepository[*models.SendingDomain](
			ctx, dbPool, wm, func() *models.SendingDomain { return &models.SendingDomain{} },
		),
	}
}

func (r *domainRepository) GetByDomain(ctx context.Context, domain string) (*models.SendingDomain, error) {
	return r.GetLastestBy(ctx, map[string]any{fieldDomain: domain})
}

func (r *domainRepository) GetActiveByTenant(ctx context.Context, tenantID string) ([]*models.SendingDomain, error) {
	return r.GetAllBy(ctx, map[string]any{"tenant_id": tenantID, fieldState: "ACTIVE"}, 0, 0)
}
