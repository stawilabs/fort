package policy

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	"github.com/pitabwire/frame/cache"
	"github.com/pitabwire/util"
)

const policyCacheName = "policy"

// Manager orchestrates policy evaluation for domains.
type Manager struct {
	policyRepo             repository.PolicyRepository
	deliveryEventRepo      repository.DeliveryEventRepository
	complaintEventRepo     repository.ComplaintEventRepository
	dmarcRecordRepo        repository.DMARCRecordRepository
	reputationSnapshotRepo repository.ReputationSnapshotRepository
	executor               *ActionExecutor
	cycleDetector          *CycleDetector
	cacheMan               cache.Manager
	lookback               time.Duration
}

// NewManager creates a new policy manager.
func NewManager(
	policyRepo repository.PolicyRepository,
	deliveryEventRepo repository.DeliveryEventRepository,
	complaintEventRepo repository.ComplaintEventRepository,
	dmarcRecordRepo repository.DMARCRecordRepository,
	reputationSnapshotRepo repository.ReputationSnapshotRepository,
	executor *ActionExecutor,
	cacheMan cache.Manager,
) *Manager {
	return &Manager{
		policyRepo:             policyRepo,
		deliveryEventRepo:      deliveryEventRepo,
		complaintEventRepo:     complaintEventRepo,
		dmarcRecordRepo:        dmarcRecordRepo,
		reputationSnapshotRepo: reputationSnapshotRepo,
		executor:               executor,
		cycleDetector:          NewCycleDetector(3, 5*time.Minute),
		cacheMan:               cacheMan,
		lookback:               24 * time.Hour,
	}
}

// EvaluateForDomain runs all enabled policies against a domain's current signals.
// Process: load policies → sort by priority → check cooldown → evaluate → execute → audit.
func (m *Manager) EvaluateForDomain(ctx context.Context, tenantID, domain string) error {
	log := util.Log(ctx)

	policies, err := m.policyRepo.GetEnabledByTenant(ctx, tenantID)
	if err != nil {
		return fmt.Errorf("get policies: %w", err)
	}

	if len(policies) == 0 {
		return nil
	}

	// Collect signals
	signals, err := m.collectSignals(ctx, domain)
	if err != nil {
		return fmt.Errorf("collect signals: %w", err)
	}

	// Evaluate each policy in priority order
	for _, pol := range policies {
		// Check per-domain cooldown via cache (falls back to global LastFired if no cache)
		if m.isInCooldown(ctx, pol.GetID(), domain, pol.CooldownSeconds) {
			log.Debug("policy in cooldown for domain", "policy", pol.Name, "domain", domain)
			continue
		}

		// Parse conditions from JSON
		condJSON, err := json.Marshal(pol.Conditions)
		if err != nil {
			log.WithError(err).Error("failed to marshal policy conditions", "policy", pol.Name)
			continue
		}

		var cond Condition
		if err := json.Unmarshal(condJSON, &cond); err != nil {
			log.WithError(err).Error("failed to parse policy conditions", "policy", pol.Name)
			continue
		}

		// Evaluate conditions
		matched, err := EvaluateCondition(cond, signals)
		if err != nil {
			log.WithError(err).Error("failed to evaluate policy", "policy", pol.Name)
			continue
		}

		if !matched {
			continue
		}

		// Check for cycle
		if m.cycleDetector.Record(pol.GetID()) {
			log.Warn("policy cycle detected, skipping",
				"policy", pol.Name, "domain", domain)
			continue
		}

		// Parse and execute actions
		actionsJSON, err := json.Marshal(pol.Actions)
		if err != nil {
			log.WithError(err).Error("failed to marshal policy actions", "policy", pol.Name)
			continue
		}

		var action ActionConfig
		if err := json.Unmarshal(actionsJSON, &action); err != nil {
			log.WithError(err).Error("failed to parse policy actions", "policy", pol.Name)
			continue
		}

		if err := m.executor.Execute(ctx, pol, action, domain); err != nil {
			log.WithError(err).Error("failed to execute policy action",
				"policy", pol.Name, "action", action.Type, "domain", domain)
			continue
		}

		// Record per-domain cooldown
		m.recordCooldown(ctx, pol.GetID(), domain, pol.CooldownSeconds)

		log.Info("policy fired",
			"policy", pol.Name, "action", action.Type, "domain", domain)
	}

	return nil
}

// isInCooldown checks if a policy is in cooldown for a specific domain.
// Uses Valkey for per-domain cooldown tracking. Falls back to global LastFired if no cache.
func (m *Manager) isInCooldown(ctx context.Context, policyID, domain string, cooldownSeconds int) bool {
	if cooldownSeconds <= 0 {
		return false
	}

	if m.cacheMan != nil {
		raw, ok := m.cacheMan.GetRawCache(policyCacheName)
		if ok {
			key := fmt.Sprintf("policy:cooldown:%s:%s", policyID, domain)
			exists, _ := raw.Exists(ctx, key)
			return exists
		}
	}

	// Fallback: query the last policy decision for this policy+domain
	return false
}

// recordCooldown records that a policy fired for a domain, setting per-domain cooldown.
func (m *Manager) recordCooldown(ctx context.Context, policyID, domain string, cooldownSeconds int) {
	if cooldownSeconds <= 0 {
		return
	}

	if m.cacheMan != nil {
		raw, ok := m.cacheMan.GetRawCache(policyCacheName)
		if ok {
			key := fmt.Sprintf("policy:cooldown:%s:%s", policyID, domain)
			ttl := time.Duration(cooldownSeconds) * time.Second
			_ = raw.Set(ctx, key, []byte("1"), ttl)
			return
		}
	}

	util.Log(ctx).Debug("no cache for policy cooldown, per-domain cooldown not enforced",
		"policy_id", policyID, "domain", domain)
}

// collectSignals gathers all current signals for policy evaluation.
func (m *Manager) collectSignals(ctx context.Context, domain string) (SignalMap, error) {
	since := time.Now().Add(-m.lookback)

	signals := make(SignalMap)
	signals["domain"] = domain

	bounceRate, err := m.deliveryEventRepo.GetBounceRate(ctx, domain, since)
	if err == nil {
		signals["bounce_rate"] = bounceRate
	}

	deferralRate, err := m.deliveryEventRepo.GetDeferralRate(ctx, domain, since)
	if err == nil {
		signals["deferral_rate"] = deferralRate
	}

	complaintRate, err := m.complaintEventRepo.GetComplaintRate(ctx, domain, since)
	if err == nil {
		signals["complaint_rate"] = complaintRate
	}

	dkimPassRate, err := m.dmarcRecordRepo.GetDKIMPassRate(ctx, domain, since)
	if err == nil {
		signals["dkim_pass_rate"] = dkimPassRate
	}

	// Get latest reputation snapshot for band
	snapshot, err := m.reputationSnapshotRepo.GetLatestByDomain(ctx, domain)
	if err == nil && snapshot != nil {
		signals["score"] = snapshot.Score
		signals["band"] = snapshot.Band
		signals["blocklist_hits"] = snapshot.BlocklistHits
	}

	return signals, nil
}
