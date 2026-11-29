package repository

import (
	"context"

	"github.com/pitabwire/frame/v3/datastore"
	"github.com/pitabwire/frame/v3/datastore/pool"
	"github.com/pitabwire/frame/v3/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

// PolicyDecisionRepository handles database operations for PolicyDecision.
type PolicyDecisionRepository interface {
	datastore.BaseRepository[*models.PolicyDecision]
}

type policyDecisionRepository struct {
	datastore.BaseRepository[*models.PolicyDecision]
}

func NewPolicyDecisionRepository(
	ctx context.Context,
	dbPool pool.Pool,
	wm workerpool.Manager,
) PolicyDecisionRepository {
	return &policyDecisionRepository{
		BaseRepository: datastore.NewBaseRepository[*models.PolicyDecision](
			ctx, dbPool, wm, func() *models.PolicyDecision { return &models.PolicyDecision{} },
		),
	}
}
