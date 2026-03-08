package feedback

import (
	"context"
	"fmt"
	"time"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
	"github.com/antinvestor/stawi-email/pkg/dmarc"
)

// DMARCIngester processes DMARC aggregate report XML.
type DMARCIngester struct {
	dmarcRecordRepo repository.DMARCRecordRepository
	domainRepo      repository.DomainRepository
}

// NewDMARCIngester creates a new DMARC report ingester.
func NewDMARCIngester(
	dmarcRecordRepo repository.DMARCRecordRepository,
	domainRepo repository.DomainRepository,
) *DMARCIngester {
	return &DMARCIngester{
		dmarcRecordRepo: dmarcRecordRepo,
		domainRepo:      domainRepo,
	}
}

// ProcessReport parses and stores a DMARC aggregate report.
// Handles gzip-compressed XML. Deduplicates by report_id.
func (i *DMARCIngester) ProcessReport(ctx context.Context, data []byte) (int, error) {
	log := util.Log(ctx)

	report, err := dmarc.Parse(data)
	if err != nil {
		return 0, fmt.Errorf("parse DMARC report: %w", err)
	}

	reportID := report.ReportMetadata.ReportID
	orgName := report.ReportMetadata.OrgName

	// Check for duplicate
	exists, err := i.dmarcRecordRepo.DMARCReportExists(ctx, reportID)
	if err != nil {
		return 0, fmt.Errorf("check report exists: %w", err)
	}
	if exists {
		log.Debug("DMARC report already exists, skipping", "report_id", reportID)
		return 0, nil
	}

	var reportStart, reportEnd time.Time
	if report.ReportMetadata.DateRange.Begin > 0 {
		reportStart = time.Unix(report.ReportMetadata.DateRange.Begin, 0)
	}
	if report.ReportMetadata.DateRange.End > 0 {
		reportEnd = time.Unix(report.ReportMetadata.DateRange.End, 0)
	}

	var count int
	for _, record := range report.Records {
		for _, dkimAuth := range record.AuthResults.DKIM {
			for _, spfAuth := range record.AuthResults.SPF {
				dmarcRecord := &models.DMARCRecord{
					ReportID:     reportID,
					OrgName:      orgName,
					Domain:       record.Identifiers.HeaderFrom,
					SourceIP:     record.Row.SourceIP,
					Count:        record.Row.Count,
					Disposition:  record.Row.PolicyEvaluated.Disposition,
					DKIMResult:   dkimAuth.Result,
					SPFResult:    spfAuth.Result,
					DKIMDomain:   dkimAuth.Domain,
					DKIMSelector: dkimAuth.Selector,
					SPFDomain:    spfAuth.Domain,
					ReportStart:  reportStart,
					ReportEnd:    reportEnd,
					ReceivedAt:   time.Now(),
				}
				if sd, lookupErr := i.domainRepo.GetByDomain(
					ctx,
					dmarcRecord.Domain,
				); lookupErr == nil &&
					sd.GetID() != "" {
					dmarcRecord.TenantID = sd.TenantID
				}

				if insertErr := i.dmarcRecordRepo.CreateOrIgnore(ctx, dmarcRecord); insertErr != nil {
					log.WithError(insertErr).Error("failed to insert DMARC record",
						"report_id", reportID, "source_ip", record.Row.SourceIP)
					continue
				}
				count++
			}
		}
	}

	log.Info("DMARC report processed",
		"report_id", reportID, "org", orgName, "records", count)

	return count, nil
}
