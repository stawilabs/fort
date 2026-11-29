package reputation

import (
	"context"
	"fmt"
	"time"

	"github.com/pitabwire/frame/v3/events"
	"github.com/pitabwire/util"
	"go.opentelemetry.io/otel/attribute"

	"github.com/stawilabs/fort/adapters/external/blocklist"
	"github.com/stawilabs/fort/apps/control-plane/service/business/metrics"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
	internalevents "github.com/stawilabs/fort/internal/events"
)

const aggregatorLookback = 24 * time.Hour

// Aggregator computes and stores reputation snapshots.
type Aggregator struct {
	deliveryEventRepo      repository.DeliveryEventRepository
	complaintEventRepo     repository.ComplaintEventRepository
	dmarcRecordRepo        repository.DMARCRecordRepository
	reputationSnapshotRepo repository.ReputationSnapshotRepository
	domainRepo             repository.DomainRepository
	eventsMan              events.Manager
	lookback               time.Duration
}

// NewAggregator creates a new reputation aggregator.
func NewAggregator(
	deliveryEventRepo repository.DeliveryEventRepository,
	complaintEventRepo repository.ComplaintEventRepository,
	dmarcRecordRepo repository.DMARCRecordRepository,
	reputationSnapshotRepo repository.ReputationSnapshotRepository,
	domainRepo repository.DomainRepository,
	eventsMan events.Manager,
) *Aggregator {
	return &Aggregator{
		deliveryEventRepo:      deliveryEventRepo,
		complaintEventRepo:     complaintEventRepo,
		dmarcRecordRepo:        dmarcRecordRepo,
		reputationSnapshotRepo: reputationSnapshotRepo,
		domainRepo:             domainRepo,
		eventsMan:              eventsMan,
		lookback:               aggregatorLookback,
	}
}

// ComputeAndStore computes a reputation snapshot for a domain and stores it.
func (a *Aggregator) ComputeAndStore(ctx context.Context, domain string) (*models.ReputationSnapshot, error) {
	// Read the domain's telemetry and store the snapshot as its owner.
	ctx, owner := repository.DomainScope(ctx, a.domainRepo, domain)
	log := util.Log(ctx)
	since := time.Now().Add(-a.lookback)

	bounceRate, err := a.deliveryEventRepo.GetBounceRate(ctx, domain, since)
	if err != nil {
		return nil, fmt.Errorf("get bounce rate: %w", err)
	}

	deferralRate, err := a.deliveryEventRepo.GetDeferralRate(ctx, domain, since)
	if err != nil {
		return nil, fmt.Errorf("get deferral rate: %w", err)
	}

	complaintRate, err := a.complaintEventRepo.GetComplaintRate(ctx, domain, since)
	if err != nil {
		return nil, fmt.Errorf("get complaint rate: %w", err)
	}

	dkimPassRate, err := a.dmarcRecordRepo.GetDKIMPassRate(ctx, domain, since)
	if err != nil {
		return nil, fmt.Errorf("get dkim pass rate: %w", err)
	}

	spfPassRate, err := a.dmarcRecordRepo.GetSPFPassRate(ctx, domain, since)
	if err != nil {
		log.WithError(err).Debug("SPF pass rate unavailable, defaulting to 1.0", "domain", domain)
		spfPassRate = 1.0
	}
	if spfPassRate == 0 && dkimPassRate == 0 {
		// No DMARC data at all — default to 1.0 to avoid penalizing new domains
		spfPassRate = 1.0
	}

	// Check blocklist status for IPs used by this domain
	blocklistHits := a.checkBlocklists(ctx, domain, since)

	signals := Signals{
		BounceRate:    bounceRate,
		DeferralRate:  deferralRate,
		ComplaintRate: complaintRate,
		DKIMPassRate:  dkimPassRate,
		SPFPassRate:   spfPassRate,
		BlocklistHits: blocklistHits,
	}

	score := ComputeScore(signals)
	band := ScoreToBand(score)

	snapshot := &models.ReputationSnapshot{
		Domain:        domain,
		Score:         score,
		Band:          band,
		BounceRate:    bounceRate,
		DeferralRate:  deferralRate,
		ComplaintRate: complaintRate,
		DKIMPassRate:  dkimPassRate,
		SPFPassRate:   spfPassRate,
		BlocklistHits: blocklistHits,
		ComputedAt:    time.Now(),
	}
	if owner != nil {
		repository.StampOwner(&snapshot.BaseModel, &owner.BaseModel)
	}

	// Fetch previous snapshot BEFORE inserting new one to get accurate oldScore
	oldSnapshot, _ := a.reputationSnapshotRepo.GetLatestByDomain(ctx, domain)
	var oldScore float64
	if oldSnapshot != nil {
		oldScore = oldSnapshot.Score
	}

	if createErr := a.reputationSnapshotRepo.Create(ctx, snapshot); createErr != nil {
		return nil, fmt.Errorf("insert reputation snapshot: %w", createErr)
	}

	// Sending domains are explicitly registered, so the domain label is bounded.
	metrics.ReputationScore.Record(ctx, score, attribute.String("domain", domain))

	if emitErr := a.eventsMan.Emit(ctx, internalevents.ReputationUpdated, &internalevents.ReputationUpdatedPayload{
		TenantID: snapshot.TenantID,
		Domain:   domain,
		OldScore: oldScore,
		NewScore: score,
		Band:     band,
	}); emitErr != nil {
		log.WithError(emitErr).Error("failed to emit reputation updated event", "domain", domain)
	}

	log.Info("reputation snapshot computed",
		"domain", domain, "score", score, "band", band,
		"bounce_rate", bounceRate, "complaint_rate", complaintRate,
	)

	return snapshot, nil
}

// ProcessDeliveryBatch processes a batch of delivery events for reputation.
// Called by the delivery ingester queue worker.
func (a *Aggregator) ProcessDeliveryBatch(ctx context.Context, evts []*models.DeliveryEvent) error {
	for _, evt := range evts {
		writeCtx := repository.OwnedByDomain(ctx, a.domainRepo, evt.SenderDomain, &evt.BaseModel)
		if err := a.deliveryEventRepo.CreateOrIgnore(writeCtx, evt); err != nil {
			return fmt.Errorf("insert delivery event: %w", err)
		}
	}
	return nil
}

// ProcessComplaint processes a single complaint event.
func (a *Aggregator) ProcessComplaint(ctx context.Context, complaint *models.ComplaintEvent) error {
	writeCtx := repository.OwnedByDomain(ctx, a.domainRepo, complaint.SenderDomain, &complaint.BaseModel)
	return a.complaintEventRepo.Create(writeCtx, complaint)
}

// checkBlocklists looks up IPs recently used by this domain and checks them against DNSBLs.
// Best-effort: errors are logged but do not fail reputation computation.
func (a *Aggregator) checkBlocklists(ctx context.Context, domain string, since time.Time) int {
	log := util.Log(ctx)

	ips, err := a.deliveryEventRepo.GetDistinctIPsByDomain(ctx, domain, since)
	if err != nil {
		log.WithError(err).Debug("failed to get IPs for blocklist check", "domain", domain)
		return 0
	}

	if len(ips) == 0 {
		return 0
	}

	totalHits := 0
	for _, ip := range ips {
		results, checkErr := blocklist.CheckIP(ctx, ip, nil)
		if checkErr != nil {
			log.WithError(checkErr).Debug("blocklist check failed", "ip", ip)
			continue
		}
		if blocklist.IsListed(results) {
			totalHits++
			log.Warn("IP listed on blocklist",
				"ip", ip, "domain", domain,
				"lists", blocklist.ListedOn(results))
		}
	}

	return totalHits
}
