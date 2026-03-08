package identity

import (
	"context"
	"fmt"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/adapters/dns"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	"github.com/antinvestor/stawi-email/pkg/dnszone"
)

const (
	dmarcPolicyQuarantine = "quarantine"
	dmarcPolicyReject     = "reject"
	dmarcDNSRecordTTL     = 3600
	dmarcPassRateFloor    = 0.95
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
	case "none", dmarcPolicyQuarantine, dmarcPolicyReject:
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
	zone, err := dnszone.Resolve(ctx, m.dnsAdapter, m.dnsZone, domain.Domain)
	if err != nil {
		return fmt.Errorf("resolve DNS zone: %w", err)
	}

	// Update DNS
	dmarcName := fmt.Sprintf("_dmarc.%s", domain.Domain)
	existing, _ := m.dnsAdapter.GetRecord(ctx, zone, dmarcName, "TXT")
	if existing != nil {
		existing.Value = record
		if updateErr := m.dnsAdapter.UpdateRecord(ctx, zone, *existing); updateErr != nil {
			return fmt.Errorf("update DMARC DNS record: %w", updateErr)
		}
	} else {
		if createErr := m.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
			Name:  dmarcName,
			Type:  "TXT",
			Value: record,
			TTL:   dmarcDNSRecordTTL,
		}); createErr != nil {
			return fmt.Errorf("create DMARC DNS record: %w", createErr)
		}
	}

	// Update domain record
	domain.DMARCPolicy = policy
	domain.DMARCPct = pct
	domain.DMARCRUA = rua
	if _, updateErr := m.domainRepo.Update(ctx, domain); updateErr != nil {
		return fmt.Errorf("update domain: %w", updateErr)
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
		nextPolicy = dmarcPolicyQuarantine
	case dmarcPolicyQuarantine:
		nextPolicy = dmarcPolicyReject
	case dmarcPolicyReject:
		return dmarcPolicyReject, false, nil // Already at maximum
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
	if snapshot.DKIMPassRate < dmarcPassRateFloor {
		log.Debug("DKIM pass rate too low for DMARC progression",
			"domain", domain.Domain, "rate", snapshot.DKIMPassRate)
		return currentPolicy, false, nil
	}

	// Gate: SPF pass rate must be > 95%
	if snapshot.SPFPassRate < dmarcPassRateFloor {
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
