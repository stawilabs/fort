package identity

import (
	"context"
	"fmt"

	"github.com/antinvestor/stawi-email/adapters/dns"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	"github.com/antinvestor/stawi-email/pkg/spf"
	"github.com/pitabwire/util"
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

	// Validate lookup count
	lookups := spf.CountLookups(record)
	if lookups > 10 {
		return fmt.Errorf("SPF record has %d lookups, maximum is 10", lookups)
	}

	// Validate syntax
	if err := spf.Validate(record); err != nil {
		return fmt.Errorf("invalid SPF record: %w", err)
	}

	// Update DNS
	existing, _ := m.dnsAdapter.GetRecord(ctx, m.dnsZone, domain.Domain, "TXT")
	if existing != nil {
		existing.Value = record
		if err := m.dnsAdapter.UpdateRecord(ctx, m.dnsZone, *existing); err != nil {
			return fmt.Errorf("update SPF DNS record: %w", err)
		}
	} else {
		if err := m.dnsAdapter.CreateRecord(ctx, m.dnsZone, dns.Record{
			Name:  domain.Domain,
			Type:  "TXT",
			Value: record,
			TTL:   3600,
		}); err != nil {
			return fmt.Errorf("create SPF DNS record: %w", err)
		}
	}

	// Update domain record
	domain.SPFRecord = record
	domain.SPFLookupCount = lookups
	if _, err := m.domainRepo.Update(ctx, domain); err != nil {
		return fmt.Errorf("update domain: %w", err)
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
