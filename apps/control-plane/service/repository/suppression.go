package repository

import (
	"context"

	"github.com/pitabwire/frame/v2/datastore"
	"github.com/pitabwire/frame/v2/datastore/pool"
	"github.com/pitabwire/frame/v2/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// SuppressionRepository handles database operations for Suppression.
type SuppressionRepository interface {
	datastore.BaseRepository[*models.Suppression]
	IsSuppressed(ctx context.Context, email string) (bool, error)
	AddSuppression(ctx context.Context, suppression *models.Suppression) error
}

type suppressionRepository struct {
	datastore.BaseRepository[*models.Suppression]
}

func NewSuppressionRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) SuppressionRepository {
	return &suppressionRepository{
		BaseRepository: datastore.NewBaseRepository[*models.Suppression](
			ctx, dbPool, wm, func() *models.Suppression { return &models.Suppression{} },
		),
	}
}

func (r *suppressionRepository) IsSuppressed(ctx context.Context, email string) (bool, error) {
	count, err := r.CountBy(ctx, map[string]any{"email": email})
	if err != nil {
		return false, err
	}
	return count > 0, nil
}

func (r *suppressionRepository) AddSuppression(ctx context.Context, suppression *models.Suppression) error {
	return r.Create(ctx, suppression)
}
