package identity

import (
	"context"
	"fmt"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/adapters/dns"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	"github.com/antinvestor/stawi-email/pkg/dnszone"
	"github.com/antinvestor/stawi-email/pkg/spf"
)

const (
	spfMaxLookups   = 10
	spfDNSRecordTTL = 3600
)

// SPFManager handles SPF record management.
type SPFManager struct {
	domainRepo repository.DomainRepository
	dnsAdapter dns.Adapter
	dnsZone    string
}

// NewSPFManager creates a new SPF manager.
func NewSPFManager(
	domainRepo repository.DomainRepository,
	dnsAdapter dns.Adapter,
	dnsZone string,
) *SPFManager {
	return &SPFManager{
		domainRepo: domainRepo,
		dnsAdapter: dnsAdapter,
		dnsZone:    dnsZone,
	}
}

// UpdateSPFRecord builds and publishes a new SPF record for the domain.
func (m *SPFManager) UpdateSPFRecord(ctx context.Context, domainID string, input spf.ComposerInput) error {
	log := util.Log(ctx)

	domain, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	record := spf.Compose(input)
	zone, err := dnszone.Resolve(ctx, m.dnsAdapter, m.dnsZone, domain.Domain)
	if err != nil {
		return fmt.Errorf("resolve DNS zone: %w", err)
	}

	// Validate lookup count
	lookups := spf.CountLookups(record)
	if lookups > spfMaxLookups {
		return fmt.Errorf("SPF record has %d lookups, maximum is 10", lookups)
	}

	// Validate syntax
	if validateErr := spf.Validate(record); validateErr != nil {
		return fmt.Errorf("invalid SPF record: %w", validateErr)
	}

	// Update DNS
	existing, _ := m.dnsAdapter.GetRecord(ctx, zone, domain.Domain, "TXT")
	if existing != nil {
		existing.Value = record
		if updateErr := m.dnsAdapter.UpdateRecord(ctx, zone, *existing); updateErr != nil {
			return fmt.Errorf("update SPF DNS record: %w", updateErr)
		}
	} else {
		if createErr := m.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
			Name:  domain.Domain,
			Type:  "TXT",
			Value: record,
			TTL:   spfDNSRecordTTL,
		}); createErr != nil {
			return fmt.Errorf("create SPF DNS record: %w", createErr)
		}
	}

	// Update domain record
	domain.SPFRecord = record
	domain.SPFLookupCount = lookups
	if _, updateErr := m.domainRepo.Update(ctx, domain); updateErr != nil {
		return fmt.Errorf("update domain: %w", updateErr)
	}

	log.Info("SPF record updated", "domain", domain.Domain, "lookups", lookups)
	return nil
}

// ValidateSPFRecord checks an SPF record for correctness.
func (m *SPFManager) ValidateSPFRecord(_ context.Context, record string) (int, error) {
	if err := spf.Validate(record); err != nil {
		return 0, err
	}
	return spf.CountLookups(record), nil
}
