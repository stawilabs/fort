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

// DMARCRecordRepository handles database operations for DMARCRecord.
type DMARCRecordRepository interface {
	datastore.BaseRepository[*models.DMARCRecord]
	CreateOrIgnore(ctx context.Context, record *models.DMARCRecord) error
	GetDKIMPassRate(ctx context.Context, domain string, since time.Time) (float64, error)
	GetSPFPassRate(ctx context.Context, domain string, since time.Time) (float64, error)
	DMARCReportExists(ctx context.Context, reportID string) (bool, error)
}

type dmarcRecordRepository struct {
	datastore.BaseRepository[*models.DMARCRecord]
}

func NewDMARCRecordRepository(ctx context.Context, dbPool pool.Pool, wm workerpool.Manager) DMARCRecordRepository {
	return &dmarcRecordRepository{
		BaseRepository: datastore.NewBaseRepository[*models.DMARCRecord](
			ctx, dbPool, wm, func() *models.DMARCRecord { return &models.DMARCRecord{} },
		),
	}
}

// CreateOrIgnore inserts a DMARC record, ignoring duplicates via ON CONFLICT.
// Uses GORM's clause system so BeforeCreate hook populates ID and tenancy fields from context.
func (r *dmarcRecordRepository) CreateOrIgnore(ctx context.Context, record *models.DMARCRecord) error {
	return r.Pool().DB(ctx, false).
		Clauses(clause.OnConflict{
			Columns:   []clause.Column{{Name: "report_id"}, {Name: "source_ip"}, {Name: "dkim_domain"}, {Name: "spf_domain"}, {Name: "received_at"}},
			DoNothing: true,
		}).
		Create(record).Error
}

func (r *dmarcRecordRepository) GetDKIMPassRate(ctx context.Context, domain string, since time.Time) (float64, error) {
	var result struct {
		Total  int64
		Passed int64
	}

	err := r.Pool().DB(ctx, true).Raw(`
		SELECT
			COALESCE(SUM(count), 0) AS total,
			COALESCE(SUM(count) FILTER (WHERE dkim_result = 'pass'), 0) AS passed
		FROM dmarc_records
		WHERE domain = ? AND received_at >= ?`,
		domain, since,
	).Scan(&result).Error
	if err != nil {
		return 0, fmt.Errorf("get dkim pass rate: %w", err)
	}

	if result.Total == 0 {
		return 0, nil
	}
	return float64(result.Passed) / float64(result.Total), nil
}

func (r *dmarcRecordRepository) GetSPFPassRate(ctx context.Context, domain string, since time.Time) (float64, error) {
	var result struct {
		Total  int64
		Passed int64
	}

	err := r.Pool().DB(ctx, true).Raw(`
		SELECT
			COALESCE(SUM(count), 0) AS total,
			COALESCE(SUM(count) FILTER (WHERE spf_result = 'pass'), 0) AS passed
		FROM dmarc_records
		WHERE domain = ? AND received_at >= ?`,
		domain, since,
	).Scan(&result).Error
	if err != nil {
		return 0, fmt.Errorf("get spf pass rate: %w", err)
	}

	if result.Total == 0 {
		return 0, nil
	}
	return float64(result.Passed) / float64(result.Total), nil
}

func (r *dmarcRecordRepository) DMARCReportExists(ctx context.Context, reportID string) (bool, error) {
	var count int64
	err := r.Pool().DB(ctx, true).Raw(`
		SELECT COUNT(*) FROM dmarc_records WHERE report_id = ? LIMIT 1`,
		reportID,
	).Scan(&count).Error
	if err != nil {
		return false, fmt.Errorf("check dmarc report exists: %w", err)
	}
	return count > 0, nil
}
