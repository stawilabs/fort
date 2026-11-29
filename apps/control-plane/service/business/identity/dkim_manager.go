package identity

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
)

// MinGracePeriod is the minimum time both old and new keys must coexist during rotation.
const (
	MinGracePeriod      = 7 * 24 * time.Hour
	dkimKeySizeBits     = 2048
	dnsRecordTTLSeconds = 3600
	dkimRotationMaxAge  = 90 * 24 * time.Hour
)

// DKIMManager handles DKIM key lifecycle operations.
type DKIMManager struct {
	dkimRepo   repository.DKIMKeyRepository
	domainRepo repository.DomainRepository
	dnsAdapter dns.Adapter
	eventsMan  events.Manager
	dnsZone    string
	resolvers  []string
}

// NewDKIMManager creates a new DKIM manager.
// dnsRecordTypeTXT is the DNS record type used for DKIM/SPF/DMARC
// verification records published by this package.
const dnsRecordTypeTXT = "TXT"

func NewDKIMManager(
	dkimRepo repository.DKIMKeyRepository,
	domainRepo repository.DomainRepository,
	dnsAdapter dns.Adapter,
	eventsMan events.Manager,
	dnsZone string,
) *DKIMManager {
	return &DKIMManager{
		dkimRepo:   dkimRepo,
		domainRepo: domainRepo,
		dnsAdapter: dnsAdapter,
		eventsMan:  eventsMan,
		dnsZone:    dnsZone,
		resolvers:  []string{"8.8.8.8:53", "1.1.1.1:53"},
	}
}

// RotateKey generates a new DKIM key and begins dual-signing transition.
// The old key remains active during the grace period (minimum 7 days).
func (m *DKIMManager) RotateKey(ctx context.Context, domainID string) (*models.DKIMKey, error) {
	log := util.Log(ctx)

	domain, err := m.domainRepo.GetByID(ctx, domainID)
	if err != nil {
		return nil, fmt.Errorf("get domain: %w", err)
	}

	// Generate new key pair
	keyPair, err := dkim.GenerateRSA2048()
	if err != nil {
		return nil, fmt.Errorf("generate dkim key: %w", err)
	}

	selector := keyPair.Selector
	newKey := &models.DKIMKey{
		DomainID:      domainID,
		Selector:      selector,
		Algorithm:     "rsa",
		KeySize:       dkimKeySizeBits,
		PublicKey:     keyPair.PublicKeyBase64,
		PrivateKeyRef: fmt.Sprintf("local:%s", selector),
		State:         "GENERATED",
	}
	newKey.TenantID = domain.TenantID

	if createErr := m.dkimRepo.Create(ctx, newKey); createErr != nil {
		return nil, fmt.Errorf("create dkim key: %w", createErr)
	}

	// Publish new DKIM DNS record
	dkimDNSName := dkim.FormatDNSName(selector, domain.Domain)
	dkimDNSValue := dkim.FormatDNSValue("rsa", keyPair.PublicKeyBase64)
	zone, err := dnszone.Resolve(ctx, m.dnsAdapter, m.dnsZone, domain.Domain)
	if err != nil {
		return nil, fmt.Errorf("resolve DNS zone: %w", err)
	}

	if createErr := m.dnsAdapter.CreateRecord(ctx, zone, dns.Record{
		Name:  dkimDNSName,
		Type:  dnsRecordTypeTXT,
		Value: dkimDNSValue,
		TTL:   dnsRecordTTLSeconds,
	}); createErr != nil {
		return nil, fmt.Errorf("publish dkim dns record: %w", createErr)
	}

	now := time.Now()
	newKey.DNSPublishedAt = &now
	newKey.State = "PROPAGATING"
	if _, updateErr := m.dkimRepo.Update(ctx, newKey); updateErr != nil {
		return nil, fmt.Errorf("update new key state: %w", updateErr)
	}

	metrics.DKIMRotations.Add(ctx, 1)

	log.Info("dkim rotation started",
		"domain", domain.Domain,
		"new_selector", selector,
		"domain_id", domainID,
	)

	return newKey, nil
}

// ActivateKey marks a propagating key as active after DNS verification.
func (m *DKIMManager) ActivateKey(ctx context.Context, keyID string) error {
	log := util.Log(ctx)

	key, err := m.dkimRepo.GetByID(ctx, keyID)
	if err != nil {
		return fmt.Errorf("get key: %w", err)
	}

	if key.State != "PROPAGATING" {
		return fmt.Errorf("key %s is in state %s, expected PROPAGATING", keyID, key.State)
	}

	domain, err := m.domainRepo.GetByID(ctx, key.DomainID)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	// Verify DNS propagation
	dkimDNSName := dkim.FormatDNSName(key.Selector, domain.Domain)
	expectedValue := dkim.FormatDNSValue(key.Algorithm, key.PublicKey)
	results, err := dnsutil.CheckPropagation(ctx, dkimDNSName, expectedValue, m.resolvers)
	if err != nil {
		return fmt.Errorf("check propagation: %w", err)
	}
	if !dnsutil.AllPropagated(results) {
		return fmt.Errorf("DKIM record not yet propagated for selector %s", key.Selector)
	}

	now := time.Now()
	key.DNSVerifiedAt = &now
	key.State = "ACTIVE"
	key.ActivatedAt = &now
	if _, updateErr := m.dkimRepo.Update(ctx, key); updateErr != nil {
		return fmt.Errorf("update key: %w", updateErr)
	}

	log.Info("dkim key activated", "selector", key.Selector, "domain", domain.Domain)
	return nil
}

// RetireKey begins retirement of an old key (sets state to RETIRING).
// The key should remain in DNS for at least MinGracePeriod.
func (m *DKIMManager) RetireKey(ctx context.Context, keyID string) error {
	key, err := m.dkimRepo.GetByID(ctx, keyID)
	if err != nil {
		return fmt.Errorf("get key: %w", err)
	}

	if key.State != "ACTIVE" {
		return fmt.Errorf("key %s is in state %s, expected ACTIVE", keyID, key.State)
	}

	// Ensure grace period
	if key.ActivatedAt != nil && time.Since(*key.ActivatedAt) < MinGracePeriod {
		return fmt.Errorf("key %s activated less than 7 days ago, cannot retire yet", keyID)
	}

	now := time.Now()
	key.State = "RETIRING"
	key.RetirementStarted = &now
	if _, updateErr := m.dkimRepo.Update(ctx, key); updateErr != nil {
		return fmt.Errorf("update key: %w", updateErr)
	}

	return nil
}

// CompleteRetirement finalizes key retirement by removing the DNS record.
func (m *DKIMManager) CompleteRetirement(ctx context.Context, keyID string) error {
	log := util.Log(ctx)

	key, err := m.dkimRepo.GetByID(ctx, keyID)
	if err != nil {
		return fmt.Errorf("get key: %w", err)
	}

	if key.State != "RETIRING" {
		return fmt.Errorf("key %s is in state %s, expected RETIRING", keyID, key.State)
	}

	domain, err := m.domainRepo.GetByID(ctx, key.DomainID)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	// Remove DNS record
	dkimDNSName := dkim.FormatDNSName(key.Selector, domain.Domain)
	zone, zoneErr := dnszone.Resolve(ctx, m.dnsAdapter, m.dnsZone, domain.Domain)
	if zoneErr != nil {
		return fmt.Errorf("resolve DNS zone: %w", zoneErr)
	}
	if deleteErr := m.dnsAdapter.DeleteRecord(ctx, zone, dkimDNSName); deleteErr != nil {
		log.WithError(deleteErr).Warn("failed to delete DKIM DNS record", "selector", key.Selector)
	}

	now := time.Now()
	key.State = "RETIRED"
	key.RetiredAt = &now
	if _, updateErr := m.dkimRepo.Update(ctx, key); updateErr != nil {
		return fmt.Errorf("update key: %w", updateErr)
	}

	log.Info("dkim key retired", "selector", key.Selector, "domain", domain.Domain)
	return nil
}

// RevokeKey immediately revokes a key (emergency use).
func (m *DKIMManager) RevokeKey(ctx context.Context, keyID string) error {
	log := util.Log(ctx)

	key, err := m.dkimRepo.GetByID(ctx, keyID)
	if err != nil {
		return fmt.Errorf("get key: %w", err)
	}

	domain, err := m.domainRepo.GetByID(ctx, key.DomainID)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	// Remove DNS record immediately
	dkimDNSName := dkim.FormatDNSName(key.Selector, domain.Domain)
	zone, zoneErr := dnszone.Resolve(ctx, m.dnsAdapter, m.dnsZone, domain.Domain)
	if zoneErr != nil {
		return fmt.Errorf("resolve DNS zone: %w", zoneErr)
	}
	if deleteErr := m.dnsAdapter.DeleteRecord(ctx, zone, dkimDNSName); deleteErr != nil {
		log.WithError(deleteErr).Warn("failed to delete DKIM DNS record on revoke", "selector", key.Selector)
	}

	key.State = "REVOKED"
	if _, updateErr := m.dkimRepo.Update(ctx, key); updateErr != nil {
		return fmt.Errorf("update key: %w", updateErr)
	}

	log.Warn("dkim key revoked", "selector", key.Selector, "domain", domain.Domain)
	return nil
}

// CheckRotationNeeded determines if a domain's active DKIM key needs rotation.
func (m *DKIMManager) CheckRotationNeeded(ctx context.Context, domainID string) (bool, string, error) {
	activeKey, err := m.dkimRepo.GetActiveByDomain(ctx, domainID)
	if err != nil {
		return false, "", fmt.Errorf("get active key: %w", err)
	}

	// Rotate if key is older than 90 days
	if activeKey.ActivatedAt != nil && time.Since(*activeKey.ActivatedAt) > dkimRotationMaxAge {
		return true, "key_age_exceeded", nil
	}

	return false, "", nil
}

// EmitRotationNeeded fires the DKIMRotationNeeded event.
func (m *DKIMManager) EmitRotationNeeded(ctx context.Context, domainID, domain, selector, reason string) error {
	return m.eventsMan.Emit(ctx, internalevents.DKIMRotationNeeded, &internalevents.DKIMRotationNeededPayload{
		DomainID: domainID,
		Domain:   domain,
		Selector: selector,
		Reason:   reason,
	})
}
