package repository

import (
	"context"
	"fmt"
	"time"

	"github.com/pitabwire/frame/v2/datastore"
	"github.com/pitabwire/frame/v2/datastore/pool"
	"github.com/pitabwire/frame/v2/workerpool"
	"gorm.io/gorm/clause"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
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

const maxDistinctIPResults = 50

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

func (r *deliveryEventRepository) GetDeferralRate(
	ctx context.Context,
	domain string,
	since time.Time,
) (float64, error) {
	return r.getRate(ctx, domain, since, "deferred")
}

func (r *deliveryEventRepository) getRate(
	ctx context.Context,
	domain string,
	since time.Time,
	status string,
) (float64, error) {
	db := r.Pool().DB(ctx, true).
		Model(&models.DeliveryEvent{}).
		Where("sender_domain = ? AND timestamp >= ?", domain, since)

	var total int64
	if err := db.Count(&total).Error; err != nil {
		return 0, fmt.Errorf("get rate for %s: %w", status, err)
	}

	if total == 0 {
		return 0, nil
	}

	var matched int64
	if err := db.Where("status = ?", status).Count(&matched).Error; err != nil {
		return 0, fmt.Errorf("get matched rate for %s: %w", status, err)
	}

	return float64(matched) / float64(total), nil
}

func (r *deliveryEventRepository) GetDistinctIPsByDomain(
	ctx context.Context,
	domain string,
	since time.Time,
) ([]string, error) {
	var ips []string
	err := r.Pool().DB(ctx, true).
		Model(&models.DeliveryEvent{}).
		Distinct("ip").
		Where("sender_domain = ? AND timestamp >= ? AND ip != ''", domain, since).
		Limit(maxDistinctIPResults).
		Pluck("ip", &ips).Error
	if err != nil {
		return nil, fmt.Errorf("get distinct IPs: %w", err)
	}
	return ips, nil
}

func (r *deliveryEventRepository) GetSendCountByISP(
	ctx context.Context,
	domain string,
	since time.Time,
) (map[string]int64, error) {
	type row struct {
		RecipientDomain string
		Count           int64
	}

	var rows []row
	err := r.Pool().DB(ctx, true).
		Model(&models.DeliveryEvent{}).
		Select("recipient_domain, COUNT(*) AS count").
		Where("sender_domain = ? AND timestamp >= ?", domain, since).
		Group("recipient_domain").
		Order("count DESC").
		Scan(&rows).Error
	if err != nil {
		return nil, fmt.Errorf("get send count by ISP: %w", err)
	}

	result := make(map[string]int64, len(rows))
	for _, r := range rows {
		result[r.RecipientDomain] = r.Count
	}
	return result, nil
}
