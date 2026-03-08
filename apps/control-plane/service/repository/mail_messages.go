package repository

import (
	"context"

	"github.com/pitabwire/frame/datastore"
	"github.com/pitabwire/frame/datastore/pool"
	"github.com/pitabwire/frame/workerpool"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
)

type MailMessageRepository interface {
	datastore.BaseRepository[*models.MailMessage]
	GetByContentHash(ctx context.Context, tenantID, direction, contentHash string) (*models.MailMessage, error)
}

type mailMessageRepository struct {
	datastore.BaseRepository[*models.MailMessage]
}

func NewMailMessageRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) MailMessageRepository {
	return &mailMessageRepository{
		BaseRepository: datastore.NewBaseRepository[*models.MailMessage](
			ctx, dbPool, wm, func() *models.MailMessage { return &models.MailMessage{} },
		),
	}
}

func (r *mailMessageRepository) GetByContentHash(
	ctx context.Context,
	tenantID, direction, contentHash string,
) (*models.MailMessage, error) {
	return r.GetLastestBy(ctx, map[string]any{
		"tenant_id":    tenantID,
		"direction":    direction,
		"content_hash": contentHash,
	})
}
