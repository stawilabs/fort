package repository

import (
	"context"
	"time"

	"github.com/pitabwire/frame/datastore"
	"github.com/pitabwire/frame/datastore/pool"
	"github.com/pitabwire/frame/workerpool"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
)

// MTANodeRepository handles database operations for MTANode.
type MTANodeRepository interface {
	datastore.BaseRepository[*models.MTANode]
	GetByHostname(ctx context.Context, hostname string) (*models.MTANode, error)
	UpdateLastSeen(ctx context.Context, nodeID string) error
}

type mtaNodeRepository struct {
	datastore.BaseRepository[*models.MTANode]
}

func NewMTANodeRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) MTANodeRepository {
	return &mtaNodeRepository{
		BaseRepository: datastore.NewBaseRepository[*models.MTANode](
			ctx, dbPool, wm, func() *models.MTANode { return &models.MTANode{} },
		),
	}
}

func (r *mtaNodeRepository) GetByHostname(ctx context.Context, hostname string) (*models.MTANode, error) {
	return r.GetLastestBy(ctx, map[string]any{"hostname": hostname})
}

func (r *mtaNodeRepository) UpdateLastSeen(ctx context.Context, nodeID string) error {
	now := time.Now()
	_, err := r.BulkUpdate(ctx, []string{nodeID}, map[string]any{"last_seen": now})
	return err
}
