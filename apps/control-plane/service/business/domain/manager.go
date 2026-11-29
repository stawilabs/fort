package domain

import (
	"context"
	"fmt"
	"time"

	"github.com/pitabwire/frame/v3/events"
	"github.com/pitabwire/util"

	"github.com/stawilabs/fort/adapters/dns"
	"github.com/stawilabs/fort/apps/control-plane/service/business/metrics"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
	internalevents "github.com/stawilabs/fort/internal/events"
	"github.com/stawilabs/fort/pkg/dkim"
	"github.com/stawilabs/fort/pkg/dnsutil"
	"github.com/stawilabs/fort/pkg/dnszone"
	"github.com/stawilabs/fort/pkg/spf"
)

const (
	domainStateCreated             = "CREATED"
	domainStatePendingVerification = "PENDING_VERIFICATION"
	domainStateDNSError            = "DNS_ERROR"
	domainStateActive              = "ACTIVE"
	domainStateSuspended           = "SUSPENDED"
	domainDefaultDMARCPolicy       = "none"
	domainDefaultDMARCPct          = 100
	domainDKIMKeySizeBits          = 2048
	domainSPFLookupSoftLimit       = 10
	domainDNSRecordTTLSeconds      = 3600
)

// Manager handles sending domain lifecycle operations.
type Manager struct {
	domainRepo repository.DomainRepository
	dkimRepo   repository.DKIMKeyRepository
	dnsAdapter dns.Adapter
	eventsMan  events.Manager
	dnsZone    string
	resolvers  []string
}

// NewManager creates a new domain manager.
// dnsRecordTypeTXT is the DNS record type for domain verification records.
const dnsRecordTypeTXT = "TXT"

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
//
//nolint:funlen // This keeps the provisioning workflow in one place for auditability and rollback reasoning.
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
		State:       domainStateCreated,
		DMARCPolicy: domainDefaultDMARCPolicy,
		DMARCPct:    domainDefaultDMARCPct,
	}
	sd.TenantID = tenantID

	if createErr := m.domainRepo.Create(ctx, sd); createErr != nil {
		return nil, fmt.Errorf("create domain record: %w", createErr)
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
		KeySize:       domainDKIMKeySizeBits,
		PublicKey:     keyPair.PublicKeyBase64,
		PrivateKeyRef: fmt.Sprintf("local:%s", selector), // reference to secret storage
		State:         "GENERATED",
	}
	dk.TenantID = tenantID

	if createErr := m.dkimRepo.Create(ctx, dk); createErr != nil {
		return nil, fmt.Errorf("create dkim key: %w", createErr)
	}

	log.Info("dkim key generated", "selector", selector, "domain", domain)

	// Build and publish SPF record
	spfRecord := spf.Compose(spf.ComposerInput{
		Domain:   domain,
		Includes: []string{fmt.Sprintf("_spf.%s", domain)},
	})

	lookups := spf.CountLookups(spfRecord)
	if lookups > domainSPFLookupSoftLimit {
		log.Warn("SPF record exceeds 10 lookups", "lookups", lookups, "domain", domain)
	}

	var dnsFailures []string
	zone, err := dnszone.Resolve(ctx, m.dnsAdapter, m.dnsZone, domain)
	if err != nil {
		return nil, fmt.Errorf("resolve DNS zone: %w", err)
	}

	if createErr := m.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
		Name:  domain,
		Type:  dnsRecordTypeTXT,
		Value: spfRecord,
		TTL:   domainDNSRecordTTLSeconds,
	}); createErr != nil {
		log.WithError(createErr).Error("failed to publish SPF record", "domain", domain)
		dnsFailures = append(dnsFailures, "SPF")
	} else {
		sd.SPFRecord = spfRecord
		sd.SPFLookupCount = lookups
	}

	// Publish DKIM DNS record
	dkimDNSName := dkim.FormatDNSName(selector, domain)
	dkimDNSValue := dkim.FormatDNSValue("rsa", keyPair.PublicKeyBase64)

	if createErr := m.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
		Name:  dkimDNSName,
		Type:  dnsRecordTypeTXT,
		Value: dkimDNSValue,
		TTL:   domainDNSRecordTTLSeconds,
	}); createErr != nil {
		log.WithError(createErr).Error("failed to publish DKIM record", "domain", domain, "selector", selector)
		dnsFailures = append(dnsFailures, "DKIM")
	} else {
		now := time.Now()
		dk.DNSPublishedAt = &now
		dk.State = "PROPAGATING"
	}

	// Publish DMARC record
	dmarcRecord := fmt.Sprintf("v=DMARC1; p=none; pct=100; rua=mailto:dmarc@%s", domain)
	if createErr := m.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
		Name:  fmt.Sprintf("_dmarc.%s", domain),
		Type:  dnsRecordTypeTXT,
		Value: dmarcRecord,
		TTL:   domainDNSRecordTTLSeconds,
	}); createErr != nil {
		log.WithError(createErr).Error("failed to publish DMARC record", "domain", domain)
		dnsFailures = append(dnsFailures, "DMARC")
	}

	// Update domain state based on DNS publish results
	if len(dnsFailures) > 0 {
		sd.State = domainStateDNSError
		log.Error("domain created with DNS failures", "domain", domain, "failures", dnsFailures)
	} else {
		sd.State = domainStatePendingVerification
	}
	if _, updateErr := m.domainRepo.Update(ctx, sd); updateErr != nil {
		return nil, fmt.Errorf("update domain state: %w", updateErr)
	}

	// Update DKIM key state
	if _, updateErr := m.dkimRepo.Update(ctx, dk); updateErr != nil {
		log.WithError(updateErr).Error("failed to update dkim key state")
	}

	return sd, nil
}

// VerifyDomain checks DNS propagation and activates the domain.
//
//nolint:gocognit // The verification flow is a linear readiness checklist over SPF, DKIM, and DMARC state.
func (m *Manager) VerifyDomain(ctx context.Context, domainID string) (*models.SendingDomain, error) {
	log := util.Log(ctx)

	sd, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return nil, fmt.Errorf("get domain: %w", err)
	}

	if sd.State != domainStatePendingVerification && sd.State != domainStateCreated {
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
			log.WithError(checkErr).
				Warn("DKIM propagation check failed", "domain", sd.Domain, "selector", activeKey.Selector)
		}
		if dnsutil.AllPropagated(results) {
			now := time.Now()
			activeKey.DNSVerifiedAt = &now
			activeKey.State = domainStateActive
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
		allVerified = allVerified && activeKey.State == domainStateActive
	}

	oldState := sd.State
	if allVerified {
		sd.State = domainStateActive
	}

	if _, updateErr := m.domainRepo.Update(ctx, sd); updateErr != nil {
		return nil, fmt.Errorf("update domain: %w", updateErr)
	}

	if sd.State != oldState {
		metrics.DomainsVerified.Add(ctx, 1)

		if emitErr := m.eventsMan.Emit(
			ctx,
			internalevents.DomainStateChanged,
			&internalevents.DomainStateChangedPayload{
				TenantID: sd.TenantID,
				DomainID: sd.GetID(),
				Domain:   sd.Domain,
				OldState: oldState,
				NewState: sd.State,
				Reason:   "verification_complete",
			},
		); emitErr != nil {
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
	sd.State = domainStateSuspended
	if _, updateErr := m.domainRepo.Update(ctx, sd); updateErr != nil {
		return fmt.Errorf("update domain: %w", updateErr)
	}

	if emitErr := m.eventsMan.Emit(ctx, internalevents.DomainStateChanged, &internalevents.DomainStateChangedPayload{
		TenantID: sd.TenantID,
		DomainID: sd.GetID(),
		Domain:   sd.Domain,
		OldState: oldState,
		NewState: domainStateSuspended,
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

	if sd.State != domainStateSuspended {
		return fmt.Errorf("domain %s is not suspended (state=%s)", sd.Domain, sd.State)
	}

	oldState := sd.State
	sd.State = domainStateActive
	if _, updateErr := m.domainRepo.Update(ctx, sd); updateErr != nil {
		return fmt.Errorf("update domain: %w", updateErr)
	}

	if emitErr := m.eventsMan.Emit(ctx, internalevents.DomainStateChanged, &internalevents.DomainStateChangedPayload{
		TenantID: sd.TenantID,
		DomainID: sd.GetID(),
		Domain:   sd.Domain,
		OldState: oldState,
		NewState: domainStateActive,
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
	if deleteErr := m.dnsAdapter.DeleteRecord(ctx, m.dnsZone, sd.Domain); deleteErr != nil {
		log.WithError(deleteErr).Warn("failed to delete SPF record", "domain", sd.Domain)
	}
	if deleteErr := m.dnsAdapter.DeleteRecord(ctx, m.dnsZone, fmt.Sprintf("_dmarc.%s", sd.Domain)); deleteErr != nil {
		log.WithError(deleteErr).Warn("failed to delete DMARC record", "domain", sd.Domain)
	}

	// Delete all DKIM keys for this domain
	keys, _ := m.dkimRepo.GetAllBy(ctx, map[string]any{"domain_id": domainID}, 0, 0)
	for _, key := range keys {
		dkimDNSName := dkim.FormatDNSName(key.Selector, sd.Domain)
		if deleteErr := m.dnsAdapter.DeleteRecord(ctx, m.dnsZone, dkimDNSName); deleteErr != nil {
			log.WithError(deleteErr).Warn("failed to delete DKIM record", "selector", key.Selector)
		}
		if deleteErr := m.dkimRepo.Delete(ctx, key.GetID()); deleteErr != nil {
			log.WithError(deleteErr).Error("failed to delete DKIM key", "key_id", key.GetID())
		}
	}

	// Soft-delete domain
	return m.domainRepo.Delete(ctx, domainID)
}
