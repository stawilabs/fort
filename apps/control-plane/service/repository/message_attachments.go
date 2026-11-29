package repository

import (
	"context"

	"github.com/pitabwire/frame/v3/datastore"
	"github.com/pitabwire/frame/v3/datastore/pool"
	"github.com/pitabwire/frame/v3/workerpool"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

type MessageAttachmentRepository interface {
	datastore.BaseRepository[*models.MessageAttachment]
	ListByMessageID(ctx context.Context, messageID string) ([]*models.MessageAttachment, error)
}

type messageAttachmentRepository struct {
	datastore.BaseRepository[*models.MessageAttachment]
}

func NewMessageAttachmentRepository(
	ctx context.Context,
	dbPool pool.Pool,
	wm workerpool.Manager,
) MessageAttachmentRepository {
	return &messageAttachmentRepository{
		BaseRepository: datastore.NewBaseRepository[*models.MessageAttachment](
			ctx, dbPool, wm, func() *models.MessageAttachment { return &models.MessageAttachment{} },
		),
	}
}

func (r *messageAttachmentRepository) ListByMessageID(
	ctx context.Context,
	messageID string,
) ([]*models.MessageAttachment, error) {
	return r.GetAllBy(ctx, map[string]any{"message_id": messageID}, 0, 0)
}
