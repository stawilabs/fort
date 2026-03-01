package domain

import (
	"context"
	"fmt"
	"time"

	"github.com/antinvestor/stawi-email/adapters/dns"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	internalevents "github.com/antinvestor/stawi-email/internal/events"
	"github.com/antinvestor/stawi-email/pkg/dkim"
	"github.com/antinvestor/stawi-email/pkg/dnsutil"
	"github.com/antinvestor/stawi-email/pkg/spf"
	"github.com/pitabwire/frame/events"
	"github.com/pitabwire/util"
)

// Manager handles sending domain lifecycle operations.
type Manager struct {
	domainRepo  repository.DomainRepository
	dkimRepo    repository.DKIMKeyRepository
	dnsAdapter  dns.Adapter
	eventsMan   events.Manager
	dnsZone     string
	resolvers   []string
}

// NewManager creates a new domain manager.
func NewManager(
	domainRepo repository.DomainRepository,
	dkimRepo repository.DKIMKeyRepository,
	dnsAdapter dns.Adapter,
	eventsMan events.Manager,
	dnsZone string,
) *Manager {
	return &Manager{
		domainRepo: domainRepo,
		dkimRepo:   dkimRepo,
		dnsAdapter: dnsAdapter,
		eventsMan:  eventsMan,
		dnsZone:    dnsZone,
		resolvers:  []string{"8.8.8.8:53", "1.1.1.1:53"},
	}
}

// CreateDomain provisions a new sending domain with DNS records.
// Steps: validate → create record → generate DKIM key → publish SPF → publish DKIM → publish DMARC → set pending verification.
func (m *Manager) CreateDomain(ctx context.Context, tenantID, domain string) (*models.SendingDomain, error) {
	log := util.Log(ctx)

	// Check for duplicate — GetByDomain returns a non-nil zero-value struct on not-found
	// errors, so we must check err first, then verify the struct has a real ID.
	existing, err := m.domainRepo.GetByDomain(ctx, domain)
	if err == nil && existing.GetID() != "" {
		return nil, fmt.Errorf("domain %s already exists", domain)
	}

	// Create domain record
	sd := &models.SendingDomain{
		Domain:      domain,
		State:       "CREATED",
		DMARCPolicy: "none",
		DMARCPct:    100,
	}
	sd.TenantID = tenantID

	if err := m.domainRepo.Create(ctx, sd); err != nil {
		return nil, fmt.Errorf("create domain record: %w", err)
	}

	log.Info("domain record created", "domain", domain, "id", sd.GetID())

	// Generate initial DKIM key
	keyPair, err := dkim.GenerateRSA2048()
	if err != nil {
		return nil, fmt.Errorf("generate dkim key: %w", err)
	}

	selector := keyPair.Selector
	dk := &models.DKIMKey{
		DomainID:      sd.GetID(),
		Selector:      selector,
		Algorithm:     "rsa",
		KeySize:       2048,
		PublicKey:     keyPair.PublicKeyBase64,
		PrivateKeyRef: fmt.Sprintf("local:%s", selector), // reference to secret storage
		State:         "GENERATED",
	}
	dk.TenantID = tenantID

	if err := m.dkimRepo.Create(ctx, dk); err != nil {
		return nil, fmt.Errorf("create dkim key: %w", err)
	}

	log.Info("dkim key generated", "selector", selector, "domain", domain)

	// Build and publish SPF record
	spfRecord := spf.Compose(spf.ComposerInput{
		Domain:   domain,
		Includes: []string{fmt.Sprintf("_spf.%s", domain)},
	})

	lookups := spf.CountLookups(spfRecord)
	if lookups > 10 {
		log.Warn("SPF record exceeds 10 lookups", "lookups", lookups, "domain", domain)
	}

	var dnsFailures []string

	if err := m.dnsAdapter.CreateRecord(ctx, m.dnsZone, dns.Record{
		Name:  domain,
		Type:  "TXT",
		Value: spfRecord,
		TTL:   3600,
	}); err != nil {
		log.WithError(err).Error("failed to publish SPF record", "domain", domain)
		dnsFailures = append(dnsFailures, "SPF")
	} else {
		sd.SPFRecord = spfRecord
		sd.SPFLookupCount = lookups
	}

	// Publish DKIM DNS record
	dkimDNSName := dkim.FormatDNSName(selector, domain)
	dkimDNSValue := dkim.FormatDNSValue("rsa", keyPair.PublicKeyBase64)

	if err := m.dnsAdapter.CreateRecord(ctx, m.dnsZone, dns.Record{
		Name:  dkimDNSName,
		Type:  "TXT",
		Value: dkimDNSValue,
		TTL:   3600,
	}); err != nil {
		log.WithError(err).Error("failed to publish DKIM record", "domain", domain, "selector", selector)
		dnsFailures = append(dnsFailures, "DKIM")
	} else {
		now := time.Now()
		dk.DNSPublishedAt = &now
		dk.State = "PROPAGATING"
	}

	// Publish DMARC record
	dmarcRecord := fmt.Sprintf("v=DMARC1; p=none; pct=100; rua=mailto:dmarc@%s", domain)
	if err := m.dnsAdapter.CreateRecord(ctx, m.dnsZone, dns.Record{
		Name:  fmt.Sprintf("_dmarc.%s", domain),
		Type:  "TXT",
		Value: dmarcRecord,
		TTL:   3600,
	}); err != nil {
		log.WithError(err).Error("failed to publish DMARC record", "domain", domain)
		dnsFailures = append(dnsFailures, "DMARC")
	}

	// Update domain state based on DNS publish results
	if len(dnsFailures) > 0 {
		sd.State = "DNS_ERROR"
		log.Error("domain created with DNS failures", "domain", domain, "failures", dnsFailures)
	} else {
		sd.State = "PENDING_VERIFICATION"
	}
	if _, err := m.domainRepo.Update(ctx, sd); err != nil {
		return nil, fmt.Errorf("update domain state: %w", err)
	}

	// Update DKIM key state
	if _, err := m.dkimRepo.Update(ctx, dk); err != nil {
		log.WithError(err).Error("failed to update dkim key state")
	}

	return sd, nil
}

// VerifyDomain checks DNS propagation and activates the domain.
func (m *Manager) VerifyDomain(ctx context.Context, domainID string) (*models.SendingDomain, error) {
	log := util.Log(ctx)

	sd, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return nil, fmt.Errorf("get domain: %w", err)
	}

	if sd.State != "PENDING_VERIFICATION" && sd.State != "CREATED" {
		return nil, fmt.Errorf("domain %s is in state %s, cannot verify", sd.Domain, sd.State)
	}

	// Check SPF propagation
	if sd.SPFRecord != "" {
		results, checkErr := dnsutil.CheckPropagation(ctx, sd.Domain, sd.SPFRecord, m.resolvers)
		if checkErr != nil {
			log.WithError(checkErr).Warn("SPF propagation check failed", "domain", sd.Domain)
		}
		if dnsutil.AllPropagated(results) {
			now := time.Now()
			sd.SPFVerifiedAt = &now
		}
	}

	// Check DKIM propagation
	activeKey, err := m.dkimRepo.GetActiveByDomain(ctx, domainID)
	if err != nil {
		// Try propagating keys
		keys, _ := m.dkimRepo.GetAllBy(ctx, map[string]any{"domain_id": domainID, "state": "PROPAGATING"}, 0, 0)
		if len(keys) > 0 {
			activeKey = keys[0]
		}
	}

	if activeKey != nil {
		dkimDNSName := dkim.FormatDNSName(activeKey.Selector, sd.Domain)
		expectedValue := dkim.FormatDNSValue(activeKey.Algorithm, activeKey.PublicKey)
		results, checkErr := dnsutil.CheckPropagation(ctx, dkimDNSName, expectedValue, m.resolvers)
		if checkErr != nil {
			log.WithError(checkErr).Warn("DKIM propagation check failed", "domain", sd.Domain, "selector", activeKey.Selector)
		}
		if dnsutil.AllPropagated(results) {
			now := time.Now()
			activeKey.DNSVerifiedAt = &now
			activeKey.State = "ACTIVE"
			activeKey.ActivatedAt = &now
			if _, updateErr := m.dkimRepo.Update(ctx, activeKey); updateErr != nil {
				log.WithError(updateErr).Error("failed to activate DKIM key")
			}
		}
	}

	// Check DMARC propagation
	dmarcExpected := fmt.Sprintf("v=DMARC1; p=%s", sd.DMARCPolicy)
	dmarcResults, _ := dnsutil.CheckPropagation(ctx, fmt.Sprintf("_dmarc.%s", sd.Domain), dmarcExpected, m.resolvers)
	if dnsutil.AllPropagated(dmarcResults) {
		now := time.Now()
		sd.DMARCVerifiedAt = &now
	}

	// Determine if all verifications passed
	allVerified := sd.SPFVerifiedAt != nil && sd.DMARCVerifiedAt != nil
	if activeKey != nil {
		allVerified = allVerified && activeKey.State == "ACTIVE"
	}

	oldState := sd.State
	if allVerified {
		sd.State = "ACTIVE"
	}

	if _, err := m.domainRepo.Update(ctx, sd); err != nil {
		return nil, fmt.Errorf("update domain: %w", err)
	}

	if sd.State != oldState {
		if emitErr := m.eventsMan.Emit(ctx, internalevents.DomainStateChanged, &internalevents.DomainStateChangedPayload{
			TenantID: sd.TenantID,
			DomainID: sd.GetID(),
			Domain:   sd.Domain,
			OldState: oldState,
			NewState: sd.State,
			Reason:   "verification_complete",
		}); emitErr != nil {
			log.WithError(emitErr).Error("failed to emit domain state changed event", "domain", sd.Domain)
		}
	}

	log.Info("domain verification completed", "domain", sd.Domain, "state", sd.State)
	return sd, nil
}

// PauseDomain suspends a domain.
func (m *Manager) PauseDomain(ctx context.Context, domainID, reason string) error {
	sd, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	oldState := sd.State
	sd.State = "SUSPENDED"
	if _, err := m.domainRepo.Update(ctx, sd); err != nil {
		return fmt.Errorf("update domain: %w", err)
	}

	if emitErr := m.eventsMan.Emit(ctx, internalevents.DomainStateChanged, &internalevents.DomainStateChangedPayload{
		TenantID: sd.TenantID,
		DomainID: sd.GetID(),
		Domain:   sd.Domain,
		OldState: oldState,
		NewState: "SUSPENDED",
		Reason:   reason,
	}); emitErr != nil {
		util.Log(ctx).WithError(emitErr).Error("failed to emit domain suspended event", "domain", sd.Domain)
	}

	return nil
}

// ResumeDomain re-activates a suspended domain.
func (m *Manager) ResumeDomain(ctx context.Context, domainID string) error {
	sd, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	if sd.State != "SUSPENDED" {
		return fmt.Errorf("domain %s is not suspended (state=%s)", sd.Domain, sd.State)
	}

	oldState := sd.State
	sd.State = "ACTIVE"
	if _, err := m.domainRepo.Update(ctx, sd); err != nil {
		return fmt.Errorf("update domain: %w", err)
	}

	if emitErr := m.eventsMan.Emit(ctx, internalevents.DomainStateChanged, &internalevents.DomainStateChangedPayload{
		TenantID: sd.TenantID,
		DomainID: sd.GetID(),
		Domain:   sd.Domain,
		OldState: oldState,
		NewState: "ACTIVE",
		Reason:   "manual_resume",
	}); emitErr != nil {
		util.Log(ctx).WithError(emitErr).Error("failed to emit domain resumed event", "domain", sd.Domain)
	}

	return nil
}

// DeleteDomain removes a domain and its DNS records.
func (m *Manager) DeleteDomain(ctx context.Context, domainID string) error {
	log := util.Log(ctx)

	sd, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	// Clean up DNS records (best-effort)
	if err := m.dnsAdapter.DeleteRecord(ctx, m.dnsZone, sd.Domain); err != nil {
		log.WithError(err).Warn("failed to delete SPF record", "domain", sd.Domain)
	}
	if err := m.dnsAdapter.DeleteRecord(ctx, m.dnsZone, fmt.Sprintf("_dmarc.%s", sd.Domain)); err != nil {
		log.WithError(err).Warn("failed to delete DMARC record", "domain", sd.Domain)
	}

	// Delete all DKIM keys for this domain
	keys, _ := m.dkimRepo.GetAllBy(ctx, map[string]any{"domain_id": domainID}, 0, 0)
	for _, key := range keys {
		dkimDNSName := dkim.FormatDNSName(key.Selector, sd.Domain)
		if err := m.dnsAdapter.DeleteRecord(ctx, m.dnsZone, dkimDNSName); err != nil {
			log.WithError(err).Warn("failed to delete DKIM record", "selector", key.Selector)
		}
		if err := m.dkimRepo.Delete(ctx, key.GetID()); err != nil {
			log.WithError(err).Error("failed to delete DKIM key", "key_id", key.GetID())
		}
	}

	// Soft-delete domain
	return m.domainRepo.Delete(ctx, domainID)
}
