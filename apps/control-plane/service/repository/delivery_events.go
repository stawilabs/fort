package repository

import (
	"context"
	"fmt"
	"time"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/pitabwire/frame/datastore"
	"github.com/pitabwire/frame/datastore/pool"
	"github.com/pitabwire/frame/workerpool"
	"gorm.io/gorm/clause"
)

// DeliveryEventRepository handles database operations for DeliveryEvent.
type DeliveryEventRepository interface {
	datastore.BaseRepository[*models.DeliveryEvent]
	CreateOrIgnore(ctx context.Context, event *models.DeliveryEvent) error
	GetBounceRate(ctx context.Context, domain string, since time.Time) (float64, error)
	GetDeferralRate(ctx context.Context, domain string, since time.Time) (float64, error)
	GetSendCountByISP(ctx context.Context, domain string, since time.Time) (map[string]int64, error)
	GetDistinctIPsByDomain(ctx context.Context, domain string, since time.Time) ([]string, error)
}

type deliveryEventRepository struct {
	datastore.BaseRepository[*models.DeliveryEvent]
}

func NewDeliveryEventRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) DeliveryEventRepository {
	return &deliveryEventRepository{
		BaseRepository: datastore.NewBaseRepository[*models.DeliveryEvent](
			ctx, dbPool, wm, func() *models.DeliveryEvent { return &models.DeliveryEvent{} },
		),
	}
}

// CreateOrIgnore inserts a delivery event, ignoring duplicates.
// Uses ON CONFLICT (mta_node_id, queue_id, timestamp) DO NOTHING to prevent
// NATS at-least-once redelivery from inflating rate calculations.
func (r *deliveryEventRepository) CreateOrIgnore(ctx context.Context, event *models.DeliveryEvent) error {
	return r.Pool().DB(ctx, false).
		Clauses(clause.OnConflict{
			Columns:   []clause.Column{{Name: "mta_node_id"}, {Name: "queue_id"}, {Name: "timestamp"}},
			DoNothing: true,
		}).
		Create(event).Error
}

func (r *deliveryEventRepository) GetBounceRate(ctx context.Context, domain string, since time.Time) (float64, error) {
	return r.getRate(ctx, domain, since, "bounced")
}

func (r *deliveryEventRepository) GetDeferralRate(ctx context.Context, domain string, since time.Time) (float64, error) {
	return r.getRate(ctx, domain, since, "deferred")
}

func (r *deliveryEventRepository) getRate(ctx context.Context, domain string, since time.Time, status string) (float64, error) {
	var result struct {
		Total   int64
		Matched int64
	}

	err := r.Pool().DB(ctx, true).Raw(`
		SELECT
			COUNT(*) AS total,
			COUNT(*) FILTER (WHERE status = ?) AS matched
		FROM delivery_events
		WHERE sender_domain = ? AND timestamp >= ?`,
		status, domain, since,
	).Scan(&result).Error
	if err != nil {
		return 0, fmt.Errorf("get rate for %s: %w", status, err)
	}

	if result.Total == 0 {
		return 0, nil
	}
	return float64(result.Matched) / float64(result.Total), nil
}

func (r *deliveryEventRepository) GetDistinctIPsByDomain(ctx context.Context, domain string, since time.Time) ([]string, error) {
	var ips []string
	err := r.Pool().DB(ctx, true).Raw(`
		SELECT DISTINCT ip FROM delivery_events
		WHERE sender_domain = ? AND timestamp >= ? AND ip != ''
		LIMIT 50`,
		domain, since,
	).Scan(&ips).Error
	if err != nil {
		return nil, fmt.Errorf("get distinct IPs: %w", err)
	}
	return ips, nil
}

func (r *deliveryEventRepository) GetSendCountByISP(ctx context.Context, domain string, since time.Time) (map[string]int64, error) {
	type row struct {
		RecipientDomain string
		Count           int64
	}

	var rows []row
	err := r.Pool().DB(ctx, true).Raw(`
		SELECT recipient_domain, COUNT(*) AS count
		FROM delivery_events
		WHERE sender_domain = ? AND timestamp >= ?
		GROUP BY recipient_domain
		ORDER BY count DESC`,
		domain, since,
	).Scan(&rows).Error
	if err != nil {
		return nil, fmt.Errorf("get send count by ISP: %w", err)
	}

	result := make(map[string]int64, len(rows))
	for _, r := range rows {
		result[r.RecipientDomain] = r.Count
	}
	return result, nil
}
