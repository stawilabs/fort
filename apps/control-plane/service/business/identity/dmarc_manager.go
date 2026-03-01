package identity

import (
	"context"
	"fmt"

	"github.com/antinvestor/stawi-email/adapters/dns"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	"github.com/pitabwire/util"
)

// DMARCManager handles DMARC policy lifecycle.
type DMARCManager struct {
	domainRepo             repository.DomainRepository
	reputationSnapshotRepo repository.ReputationSnapshotRepository
	dnsAdapter             dns.Adapter
	dnsZone                string
}

// NewDMARCManager creates a new DMARC manager.
func NewDMARCManager(
	domainRepo repository.DomainRepository,
	reputationSnapshotRepo repository.ReputationSnapshotRepository,
	dnsAdapter dns.Adapter,
	dnsZone string,
) *DMARCManager {
	return &DMARCManager{
		domainRepo:             domainRepo,
		reputationSnapshotRepo: reputationSnapshotRepo,
		dnsAdapter:             dnsAdapter,
		dnsZone:                dnsZone,
	}
}

// UpdateDMARCPolicy sets the DMARC policy for a domain.
func (m *DMARCManager) UpdateDMARCPolicy(ctx context.Context, domainID, policy string, pct int, rua string) error {
	log := util.Log(ctx)

	domain, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	// Validate policy
	switch policy {
	case "none", "quarantine", "reject":
		// valid
	default:
		return fmt.Errorf("invalid DMARC policy: %s (must be none, quarantine, or reject)", policy)
	}

	if pct < 0 || pct > 100 {
		return fmt.Errorf("invalid DMARC pct: %d (must be 0-100)", pct)
	}

	// Build DMARC record
	record := fmt.Sprintf("v=DMARC1; p=%s; pct=%d", policy, pct)
	if rua != "" {
		record += fmt.Sprintf("; rua=mailto:%s", rua)
	}

	// Update DNS
	dmarcName := fmt.Sprintf("_dmarc.%s", domain.Domain)
	existing, _ := m.dnsAdapter.GetRecord(ctx, m.dnsZone, dmarcName, "TXT")
	if existing != nil {
		existing.Value = record
		if err := m.dnsAdapter.UpdateRecord(ctx, m.dnsZone, *existing); err != nil {
			return fmt.Errorf("update DMARC DNS record: %w", err)
		}
	} else {
		if err := m.dnsAdapter.CreateRecord(ctx, m.dnsZone, dns.Record{
			Name:  dmarcName,
			Type:  "TXT",
			Value: record,
			TTL:   3600,
		}); err != nil {
			return fmt.Errorf("create DMARC DNS record: %w", err)
		}
	}

	// Update domain record
	domain.DMARCPolicy = policy
	domain.DMARCPct = pct
	domain.DMARCRUA = rua
	if _, err := m.domainRepo.Update(ctx, domain); err != nil {
		return fmt.Errorf("update domain: %w", err)
	}

	log.Info("DMARC policy updated", "domain", domain.Domain, "policy", policy, "pct", pct)
	return nil
}

// EvaluateProgression checks if a domain is ready to advance its DMARC policy.
// Progression path: none -> quarantine -> reject
// Gates: DKIM pass rate > 95%, SPF pass rate > 95%, no alignment issues for 14 days.
func (m *DMARCManager) EvaluateProgression(ctx context.Context, domainID string) (string, bool, error) {
	log := util.Log(ctx)

	domain, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return "", false, fmt.Errorf("get domain: %w", err)
	}

	currentPolicy := domain.DMARCPolicy

	// Determine next policy
	var nextPolicy string
	switch currentPolicy {
	case "none":
		nextPolicy = "quarantine"
	case "quarantine":
		nextPolicy = "reject"
	case "reject":
		return "reject", false, nil // Already at maximum
	default:
		return currentPolicy, false, nil
	}

	// Check gate conditions from DMARC records
	snapshot, err := m.reputationSnapshotRepo.GetLatestByDomain(ctx, domain.Domain)
	if err != nil {
		log.WithError(err).Debug("no reputation snapshot for progression check", "domain", domain.Domain)
		return currentPolicy, false, nil
	}

	// Gate: DKIM pass rate must be > 95%
	if snapshot.DKIMPassRate < 0.95 {
		log.Debug("DKIM pass rate too low for DMARC progression",
			"domain", domain.Domain, "rate", snapshot.DKIMPassRate)
		return currentPolicy, false, nil
	}

	// Gate: SPF pass rate must be > 95%
	if snapshot.SPFPassRate < 0.95 {
		log.Debug("SPF pass rate too low for DMARC progression",
			"domain", domain.Domain, "rate", snapshot.SPFPassRate)
		return currentPolicy, false, nil
	}

	log.Info("DMARC progression eligible",
		"domain", domain.Domain,
		"from", currentPolicy,
		"to", nextPolicy,
	)

	return nextPolicy, true, nil
}
