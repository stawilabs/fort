package repository

import (
	"context"
	"fmt"
	"time"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/pitabwire/frame/datastore"
	"github.com/pitabwire/frame/datastore/pool"
	"github.com/pitabwire/frame/workerpool"
)

// ComplaintEventRepository handles database operations for ComplaintEvent.
type ComplaintEventRepository interface {
	datastore.BaseRepository[*models.ComplaintEvent]
	GetComplaintRate(ctx context.Context, domain string, since time.Time) (float64, error)
}

type complaintEventRepository struct {
	datastore.BaseRepository[*models.ComplaintEvent]
}

func NewComplaintEventRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) ComplaintEventRepository {
	return &complaintEventRepository{
		BaseRepository: datastore.NewBaseRepository[*models.ComplaintEvent](
			ctx, dbPool, wm, func() *models.ComplaintEvent { return &models.ComplaintEvent{} },
		),
	}
}

// GetComplaintRate computes the complaint rate as complaints / sent deliveries.
// This is a cross-table query: complaint_events vs delivery_events.
func (r *complaintEventRepository) GetComplaintRate(ctx context.Context, domain string, since time.Time) (float64, error) {
	var complaints int64
	err := r.Pool().DB(ctx, true).Raw(`
		SELECT COUNT(*) FROM complaint_events
		WHERE sender_domain = ? AND timestamp >= ?`,
		domain, since,
	).Scan(&complaints).Error
	if err != nil {
		return 0, fmt.Errorf("get complaint count: %w", err)
	}

	var sent int64
	err = r.Pool().DB(ctx, true).Raw(`
		SELECT COUNT(*) FROM delivery_events
		WHERE sender_domain = ? AND status = 'sent' AND timestamp >= ?`,
		domain, since,
	).Scan(&sent).Error
	if err != nil {
		return 0, fmt.Errorf("get sent count: %w", err)
	}

	if sent == 0 {
		return 0, nil
	}
	return float64(complaints) / float64(sent), nil
}
