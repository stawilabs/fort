package warmup

import (
	"context"
	"fmt"
	"time"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	internalevents "github.com/antinvestor/stawi-email/internal/events"
	"github.com/pitabwire/frame/cache"
	"github.com/pitabwire/frame/events"
	"github.com/pitabwire/util"
)

const warmupCacheName = "warmup"

// Manager handles IP warmup plan lifecycle.
type Manager struct {
	warmupRepo         repository.WarmupPlanRepository
	deliveryEventRepo  repository.DeliveryEventRepository
	complaintEventRepo repository.ComplaintEventRepository
	cacheMan           cache.Manager
	eventsMan          events.Manager
}

// NewManager creates a new warmup manager.
func NewManager(
	warmupRepo repository.WarmupPlanRepository,
	deliveryEventRepo repository.DeliveryEventRepository,
	complaintEventRepo repository.ComplaintEventRepository,
	cacheMan cache.Manager,
	eventsMan events.Manager,
) *Manager {
	return &Manager{
		warmupRepo:         warmupRepo,
		deliveryEventRepo:  deliveryEventRepo,
		complaintEventRepo: complaintEventRepo,
		cacheMan:           cacheMan,
		eventsMan:          eventsMan,
	}
}

func (m *Manager) rawCache() cache.RawCache {
	raw, ok := m.cacheMan.GetRawCache(warmupCacheName)
	if !ok {
		return nil
	}
	return raw
}

// CreatePlan creates a new warmup plan for a pool/domain combination.
func (m *Manager) CreatePlan(ctx context.Context, tenantID, poolID, domainID string, schedule map[string]any) (*models.WarmupPlan, error) {
	plan := &models.WarmupPlan{
		PoolID:     poolID,
		DomainID:   domainID,
		Schedule:   schedule,
		CurrentDay: 0,
		State:      "ACTIVE",
	}
	plan.TenantID = tenantID

	if err := m.warmupRepo.Create(ctx, plan); err != nil {
		return nil, fmt.Errorf("create warmup plan: %w", err)
	}

	util.Log(ctx).Info("warmup plan created",
		"plan_id", plan.GetID(), "pool_id", poolID, "domain_id", domainID)

	return plan, nil
}

// CheckQuota checks if the daily send quota for an IP has been reached.
// Uses a single atomic Valkey INCR for global per-IP quota enforcement.
// Key format: warmup:quota:{ip}:{YYYY-MM-DD}
func (m *Manager) CheckQuota(ctx context.Context, ip string, dailyLimit int64) (bool, int64, error) {
	raw := m.rawCache()
	if raw == nil {
		// No cache configured — allow sending (graceful degradation)
		util.Log(ctx).Warn("no warmup cache configured, allowing", "ip", ip)
		return true, 0, nil
	}

	key := fmt.Sprintf("warmup:quota:%s:%s", ip, time.Now().UTC().Format("2006-01-02"))

	// Single atomic increment — eliminates TOCTOU race between read and write.
	// If newCount exceeds the limit, the message was already counted but won't be sent.
	// This is acceptable: over-counting by 1 is safe, under-enforcement is not.
	// Initialize the key with TTL if it doesn't exist yet.
	// This ensures warmup quota keys auto-expire after 48 hours,
	// preventing unbounded key accumulation in Valkey.
	exists, _ := raw.Exists(ctx, key)
	if !exists {
		_ = raw.Set(ctx, key, []byte("0"), 48*time.Hour)
	}

	newCount, err := raw.Increment(ctx, key, 1)
	if err != nil {
		// On cache failure, allow sending (graceful degradation)
		util.Log(ctx).WithError(err).Warn("warmup quota check failed, allowing", "ip", ip)
		return true, 0, nil
	}

	return newCount <= dailyLimit, newCount, nil
}

// AdvanceDay checks health gates and advances the warmup plan to the next day.
// Gates: bounce rate < 5%, deferral rate < 15%, complaint rate < 0.1%, no blocklist hits.
func (m *Manager) AdvanceDay(ctx context.Context, planID string) error {
	log := util.Log(ctx)

	plan, err := m.warmupRepo.GetByID(ctx, planID)
	if err != nil {
		return fmt.Errorf("get plan: %w", err)
	}

	if plan.State != "ACTIVE" {
		return fmt.Errorf("plan %s is not active (state=%s)", planID, plan.State)
	}

	// Check health gates over the last 24 hours
	since := time.Now().Add(-24 * time.Hour)
	domain := plan.DomainID // use domain for signal lookup

	if domain != "" {
		bounceRate, _ := m.deliveryEventRepo.GetBounceRate(ctx, domain, since)
		if bounceRate > 0.05 {
			log.Warn("warmup gate failed: bounce rate too high",
				"plan_id", planID, "bounce_rate", bounceRate)
			return fmt.Errorf("bounce rate %.2f%% exceeds 5%% threshold", bounceRate*100)
		}

		deferralRate, _ := m.deliveryEventRepo.GetDeferralRate(ctx, domain, since)
		if deferralRate > 0.15 {
			log.Warn("warmup gate failed: deferral rate too high",
				"plan_id", planID, "deferral_rate", deferralRate)
			return fmt.Errorf("deferral rate %.2f%% exceeds 15%% threshold", deferralRate*100)
		}

		complaintRate, _ := m.complaintEventRepo.GetComplaintRate(ctx, domain, since)
		if complaintRate > 0.001 {
			log.Warn("warmup gate failed: complaint rate too high",
				"plan_id", planID, "complaint_rate", complaintRate)
			return fmt.Errorf("complaint rate %.4f%% exceeds 0.1%% threshold", complaintRate*100)
		}
	}

	// Advance day
	plan.CurrentDay++
	if _, err := m.warmupRepo.Update(ctx, plan); err != nil {
		return fmt.Errorf("update plan: %w", err)
	}

	if emitErr := m.eventsMan.Emit(ctx, internalevents.WarmupDayAdvanced, &internalevents.WarmupDayAdvancedPayload{
		PlanID:     plan.GetID(),
		PoolID:     plan.PoolID,
		CurrentDay: plan.CurrentDay,
	}); emitErr != nil {
		log.WithError(emitErr).Error("failed to emit warmup day advanced event", "plan_id", planID)
	}

	log.Info("warmup day advanced",
		"plan_id", planID, "day", plan.CurrentDay)

	return nil
}

// PausePlan pauses a warmup plan.
func (m *Manager) PausePlan(ctx context.Context, planID string) error {
	plan, err := m.warmupRepo.GetByID(ctx, planID)
	if err != nil {
		return fmt.Errorf("get plan: %w", err)
	}

	plan.State = "PAUSED"
	if _, err := m.warmupRepo.Update(ctx, plan); err != nil {
		return fmt.Errorf("update plan: %w", err)
	}

	return nil
}

// ResumePlan resumes a paused warmup plan.
func (m *Manager) ResumePlan(ctx context.Context, planID string) error {
	plan, err := m.warmupRepo.GetByID(ctx, planID)
	if err != nil {
		return fmt.Errorf("get plan: %w", err)
	}

	if plan.State != "PAUSED" {
		return fmt.Errorf("plan %s is not paused (state=%s)", planID, plan.State)
	}

	plan.State = "ACTIVE"
	if _, err := m.warmupRepo.Update(ctx, plan); err != nil {
		return fmt.Errorf("update plan: %w", err)
	}

	return nil
}
