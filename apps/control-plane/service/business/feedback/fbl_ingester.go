package feedback

import (
	"context"
	"fmt"
	"time"

	"github.com/pitabwire/util"

	"github.com/stawilabs/fort/apps/control-plane/service/business/metrics"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
	"github.com/stawilabs/fort/pkg/arf"
	"github.com/stawilabs/fort/pkg/isp"
)

// FBLIngester processes Abuse Reporting Format (ARF) feedback loop reports.
type FBLIngester struct {
	complaintEventRepo repository.ComplaintEventRepository
	suppressionRepo    repository.SuppressionRepository
	domainRepo         repository.DomainRepository
}

// NewFBLIngester creates a new FBL report ingester.
func NewFBLIngester(
	complaintEventRepo repository.ComplaintEventRepository,
	suppressionRepo repository.SuppressionRepository,
	domainRepo repository.DomainRepository,
) *FBLIngester {
	return &FBLIngester{
		complaintEventRepo: complaintEventRepo,
		suppressionRepo:    suppressionRepo,
		domainRepo:         domainRepo,
	}
}

// ProcessARF parses an ARF complaint report, stores the complaint event,
// and adds the recipient to the suppression list.
func (i *FBLIngester) ProcessARF(ctx context.Context, data []byte) error {
	log := util.Log(ctx)

	report, err := arf.ParseARF(data)
	if err != nil {
		return fmt.Errorf("parse ARF report: %w", err)
	}

	// Classify the ISP from the reported domain
	ispName := isp.Classify(report.ReportedDomain)

	// Extract sender domain from OriginalFrom
	senderDomain := extractDomain(report.OriginalFrom)

	// The complaint and the suppression belong to the sending domain's tenant
	// and partition; the webhook carries no tenancy of its own.
	ctx, owner := repository.DomainScope(ctx, i.domainRepo, senderDomain)

	// Store complaint event
	complaint := &models.ComplaintEvent{
		SenderDomain: senderDomain,
		RecipientIP:  report.SourceIP,
		ISP:          ispName,
		FeedbackType: report.FeedbackType,
		SourceIP:     report.SourceIP,
		Timestamp:    time.Now(),
	}
	if owner != nil {
		repository.StampOwner(&complaint.BaseModel, &owner.BaseModel)
	}

	if createErr := i.complaintEventRepo.Create(ctx, complaint); createErr != nil {
		return fmt.Errorf("insert complaint event: %w", createErr)
	}

	metrics.Complaints.Add(ctx, 1)

	// Add original recipient to suppression list
	if report.OriginalTo != "" {
		suppression := &models.Suppression{
			Email:    report.OriginalTo,
			Reason:   "complaint",
			Source:   fmt.Sprintf("fbl:%s", ispName),
			SourceID: report.FeedbackType,
		}
		if owner != nil {
			repository.StampOwner(&suppression.BaseModel, &owner.BaseModel)
		}

		if suppressErr := i.suppressionRepo.AddSuppression(ctx, suppression); suppressErr != nil {
			log.WithError(suppressErr).Error("failed to add suppression",
				"email", report.OriginalTo)
		}
	}

	log.Info("FBL complaint processed",
		"isp", ispName,
		"sender_domain", senderDomain,
		"feedback_type", report.FeedbackType,
	)

	return nil
}

// extractDomain extracts domain from an email address or returns the input as-is.
func extractDomain(email string) string {
	for i := len(email) - 1; i >= 0; i-- {
		if email[i] == '@' {
			return email[i+1:]
		}
	}
	return email
}
