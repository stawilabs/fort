package repository

import (
	"context"

	"github.com/pitabwire/frame/v2/datastore"
	"github.com/pitabwire/frame/v2/datastore/pool"
	"github.com/pitabwire/frame/v2/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// PolicyRepository handles database operations for Policy.
type PolicyRepository interface {
	datastore.BaseRepository[*models.Policy]
	GetEnabledByTenant(ctx context.Context, tenantID string) ([]*models.Policy, error)
}

type policyRepository struct {
	datastore.BaseRepository[*models.Policy]
}

func NewPolicyRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) PolicyRepository {
	return &policyRepository{
		BaseRepository: datastore.NewBaseRepository[*models.Policy](
			ctx, dbPool, wm, func() *models.Policy { return &models.Policy{} },
		),
	}
}

func (r *policyRepository) GetEnabledByTenant(ctx context.Context, tenantID string) ([]*models.Policy, error) {
	var policies []*models.Policy
	err := r.Pool().DB(ctx, true).
		Where("tenant_id = ? AND enabled = ?", tenantID, true).
		Order("priority ASC").
		Find(&policies).Error
	return policies, err
}
