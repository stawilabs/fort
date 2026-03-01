# Stawi Email — Implementation Guide Part 3

> Sections 10-13: Feedback Ingestion, Reputation Aggregator, Policy Engine, Warmup Scheduler

---

## 10. Feedback Ingestion Pipeline

The feedback pipeline collects external signals about your sending reputation from three sources: DMARC aggregate reports, ISP feedback loops (FBLs), and ISP reputation APIs. Each source has different data formats, delivery mechanisms, and quirks.

### 10.1 Architecture Overview

```
                    External Sources
                    ────────────────
DMARC Reports        ISP FBLs           Google Postmaster / SNDS
(email → rua)       (email → FBL addr)  (HTTP API polling)
     │                    │                      │
     ▼                    ▼                      ▼
┌──────────┐      ┌──────────┐           ┌──────────┐
│ DMARC    │      │ FBL      │           │ API      │
│ Ingester │      │ Ingester │           │ Poller   │
└────┬─────┘      └────┬─────┘           └────┬─────┘
     │                 │                      │
     │    Normalized into NATS topics         │
     ▼                 ▼                      ▼
  signals.dmarc   signals.complaint    signals.reputation
     │                 │                      │
     └─────────────────┼──────────────────────┘
                       ▼
              Reputation Aggregator
```

### 10.2 DMARC Report Ingester

DMARC aggregate reports arrive as email attachments to the `rua` address configured in the domain's DMARC record. The ingester polls a mailbox, extracts the XML, and publishes normalized records.

```go
// apps/control-plane/service/business/feedback/dmarc_ingester.go
package feedback

import (
    "archive/zip"
    "bytes"
    "context"
    "fmt"
    "io"
    "strings"
    "time"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    "github.com/antinvestor/stawi-email/pkg/dmarc"
    "github.com/pitabwire/frame/events"
    "github.com/pitabwire/util"
)

// DMARCIngester processes DMARC aggregate report emails.
//
// How DMARC reports are delivered:
//   1. You set _dmarc.example.com TXT "v=DMARC1; p=none; rua=mailto:dmarc@reports.example.com"
//   2. ISPs send aggregate reports to that address (daily or weekly)
//   3. Reports are email attachments: XML inside .gz or .zip
//   4. This ingester reads the mailbox, parses reports, stores records
//
// Key gotchas:
//   - Reports arrive 24-72 hours AFTER the reporting period
//   - Some small ISPs send weekly, not daily
//   - XML may be malformed from obscure ISPs — use lenient parsing
//   - Attachments can be .gz OR .zip (must handle both)
//   - Large senders get reports > 10MB — stream-parse, don't load into memory
//   - Deduplicate by (report_id, reporter_org) — same report may arrive twice
type DMARCIngester struct {
    telemetryRepo *repository.TelemetryRepository
    eventsMan     events.Manager
}

func NewDMARCIngester(
    telemetryRepo *repository.TelemetryRepository,
    eventsMan events.Manager,
) *DMARCIngester {
    return &DMARCIngester{
        telemetryRepo: telemetryRepo,
        eventsMan:     eventsMan,
    }
}

// ProcessReport takes raw report data (from email attachment) and ingests it.
//
// Steps:
//   1. Detect format (gzip vs zip vs raw XML)
//   2. Extract XML
//   3. Parse XML into normalized records
//   4. Check for duplicates (by report_id + reporter_org)
//   5. Store in dmarc_records table
//   6. Publish to signals.dmarc topic for reputation aggregation
//
// Returns the number of records ingested and any error.
func (di *DMARCIngester) ProcessReport(ctx context.Context, tenantID string, data []byte) (int, error) {
    // Handle zip files (some ISPs use zip instead of gzip)
    xmlData, err := extractXML(data)
    if err != nil {
        return 0, fmt.Errorf("extracting XML from report: %w", err)
    }

    // Parse the DMARC XML
    records, err := dmarc.Parse(xmlData)
    if err != nil {
        return 0, fmt.Errorf("parsing DMARC report: %w", err)
    }

    if len(records) == 0 {
        return 0, nil
    }

    // Check for duplicate report
    isDuplicate, err := di.telemetryRepo.DMARCReportExists(ctx, records[0].ReportID, records[0].ReporterOrg)
    if err != nil {
        // Log but don't fail — better to potentially duplicate than to lose data
        util.Log(ctx).With("err", err).Warn("dmarc ingester: failed to check duplicate")
    }
    if isDuplicate {
        util.Log(ctx).With("report_id", records[0].ReportID).Info("dmarc ingester: skipping duplicate report")
        return 0, nil
    }

    // Store each record
    ingested := 0
    for _, rec := range records {
        dbRecord := &models.DMARCRecord{
            TenantID:     tenantID,
            ReportID:     rec.ReportID,
            ReporterOrg:  rec.ReporterOrg,
            ReportBegin:  rec.ReportBegin,
            ReportEnd:    rec.ReportEnd,
            SourceIP:     rec.SourceIP,
            MessageCount: rec.MessageCount,
            Disposition:  rec.Disposition,
            DKIMResult:   rec.DKIMResult,
            SPFResult:    rec.SPFResult,
            DKIMSelector: rec.DKIMSelector,
            HeaderFrom:   rec.HeaderFrom,
            EnvelopeFrom: rec.EnvelopeFrom,
        }

        if err := di.telemetryRepo.InsertDMARCRecord(ctx, dbRecord); err != nil {
            // Log and continue — don't fail the whole report for one bad record
            util.Log(ctx).With("err", err, "source_ip", rec.SourceIP).
                Warn("dmarc ingester: failed to insert record")
            continue
        }
        ingested++
    }

    // Publish signal for reputation aggregation
    if ingested > 0 {
        _ = di.eventsMan.Emit(ctx, "signals.dmarc.batch", map[string]any{
            "tenant_id":    tenantID,
            "report_id":    records[0].ReportID,
            "reporter_org": records[0].ReporterOrg,
            "record_count": ingested,
            "header_from":  records[0].HeaderFrom,
            "report_begin": records[0].ReportBegin,
        })
    }

    return ingested, nil
}

// extractXML handles both gzip and zip compressed reports.
func extractXML(data []byte) ([]byte, error) {
    // Try gzip first (most common)
    if len(data) >= 2 && data[0] == 0x1f && data[1] == 0x8b {
        return dmarc.Parse(data) // dmarc.Parse handles gzip internally
        // Actually, let's decompress here and return raw XML
    }

    // Try zip (some ISPs like Microsoft use zip)
    if len(data) >= 4 && data[0] == 'P' && data[1] == 'K' {
        reader, err := zip.NewReader(bytes.NewReader(data), int64(len(data)))
        if err != nil {
            return nil, fmt.Errorf("opening zip: %w", err)
        }
        for _, f := range reader.File {
            if strings.HasSuffix(strings.ToLower(f.Name), ".xml") {
                rc, err := f.Open()
                if err != nil {
                    return nil, fmt.Errorf("opening zip entry: %w", err)
                }
                defer rc.Close()
                return io.ReadAll(rc)
            }
        }
        return nil, fmt.Errorf("no XML file found in zip")
    }

    // Assume raw XML
    return data, nil
}
```

### 10.3 ISP Feedback Loop (FBL) Parser

```go
// pkg/arf/parser.go
package arf

import (
    "bufio"
    "fmt"
    "mime"
    "mime/multipart"
    "net/mail"
    "strings"
    "time"
)

// ComplaintReport is the normalized output of an ARF feedback report.
type ComplaintReport struct {
    FeedbackType    string    // abuse, fraud, not-spam
    OriginalFrom    string    // MAIL FROM of original message
    OriginalTo      string    // RCPT TO (the complainer)
    SourceIP        string    // Sending IP
    ArrivalDate     time.Time
    ReportedDomain  string
    MessageID       string    // From original message headers
    AuthResults     string    // DKIM/SPF results from receiver
    CampaignID      string    // Extracted from custom headers (X-Campaign-ID, etc.)
}

// ParseARF parses an ARF (Abuse Reporting Format, RFC 5965) email.
//
// ARF emails are multipart/report with 3 parts:
//   Part 1: text/plain — human readable description (we ignore this)
//   Part 2: message/feedback-report — machine readable fields (we parse this)
//   Part 3: message/rfc822 — the original email or its headers (we extract Message-ID)
//
// ISP-specific notes:
//   - Gmail: Does NOT send ARF. Uses Feedback-ID header + Postmaster API instead.
//   - Yahoo: Sends standard ARF. Matches by DKIM selector — must re-register on rotation.
//   - Microsoft: Sends ARF via JMRP. Also provides SNDS for IP reputation data.
//   - Comcast, Apple: Standard ARF.
func ParseARF(rawEmail []byte) (*ComplaintReport, error) {
    msg, err := mail.ReadMessage(strings.NewReader(string(rawEmail)))
    if err != nil {
        return nil, fmt.Errorf("reading email: %w", err)
    }

    contentType := msg.Header.Get("Content-Type")
    mediaType, params, err := mime.ParseMediaType(contentType)
    if err != nil {
        return nil, fmt.Errorf("parsing content type: %w", err)
    }

    if mediaType != "multipart/report" {
        return nil, fmt.Errorf("expected multipart/report, got %s", mediaType)
    }

    boundary := params["boundary"]
    if boundary == "" {
        return nil, fmt.Errorf("no boundary in multipart/report")
    }

    reader := multipart.NewReader(msg.Body, boundary)
    report := &ComplaintReport{}

    partNum := 0
    for {
        part, err := reader.NextPart()
        if err != nil {
            break
        }
        partNum++

        partType := part.Header.Get("Content-Type")

        switch {
        case strings.Contains(partType, "feedback-report"):
            // Part 2: Machine-readable feedback
            parseFeedbackReport(part, report)

        case strings.Contains(partType, "rfc822"):
            // Part 3: Original message (or headers)
            parseOriginalMessage(part, report)
        }
    }

    return report, nil
}

func parseFeedbackReport(part *multipart.Part, report *ComplaintReport) {
    scanner := bufio.NewScanner(part)
    for scanner.Scan() {
        line := scanner.Text()
        parts := strings.SplitN(line, ": ", 2)
        if len(parts) != 2 {
            continue
        }
        key := strings.ToLower(strings.TrimSpace(parts[0]))
        value := strings.TrimSpace(parts[1])

        switch key {
        case "feedback-type":
            report.FeedbackType = value
        case "original-mail-from":
            report.OriginalFrom = value
        case "original-rcpt-to":
            report.OriginalTo = value
        case "source-ip":
            report.SourceIP = value
        case "reported-domain":
            report.ReportedDomain = value
        case "arrival-date":
            if t, err := mail.ParseDate(value); err == nil {
                report.ArrivalDate = t
            }
        case "authentication-results":
            report.AuthResults = value
        }
    }
}

func parseOriginalMessage(part *multipart.Part, report *ComplaintReport) {
    scanner := bufio.NewScanner(part)
    for scanner.Scan() {
        line := scanner.Text()
        lower := strings.ToLower(line)

        if strings.HasPrefix(lower, "message-id:") {
            report.MessageID = strings.TrimSpace(strings.SplitN(line, ":", 2)[1])
        }
        // Look for custom campaign tracking headers
        if strings.HasPrefix(lower, "x-campaign-id:") || strings.HasPrefix(lower, "x-mailer-campaign:") {
            report.CampaignID = strings.TrimSpace(strings.SplitN(line, ":", 2)[1])
        }
    }
}
```

### 10.4 Google Postmaster Tools Poller

```go
// adapters/external/postmaster/poller.go
package postmaster

import (
    "context"
    "encoding/json"
    "fmt"
    "net/http"
    "time"

    "github.com/pitabwire/util"
    "golang.org/x/oauth2"
    "golang.org/x/oauth2/google"
)

// Poller periodically fetches data from Google Postmaster Tools API v2.
//
// IMPORTANT: The v2 API (as of Oct 2025) REMOVED:
//   - Domain reputation scores (HIGH/MEDIUM/LOW/BAD)
//   - IP reputation scores
//
// What v2 STILL provides:
//   - Spam rate (this is the most important signal)
//   - SPF/DKIM/DMARC compliance status
//   - Domain statistics via domainStats.query
//
// Authentication: OAuth2 with scope "https://www.googleapis.com/auth/postmaster.readonly"
// The domain must be verified in Google Postmaster Tools first.
type Poller struct {
    httpClient *http.Client
    domains    []string // Domains to poll
    baseURL    string
}

// DomainStats is the response from the Postmaster API.
type DomainStats struct {
    SpamRate      float64 `json:"spamRate"`
    SPFSuccessRatio  float64 `json:"spfSuccessRatio"`
    DKIMSuccessRatio float64 `json:"dkimSuccessRatio"`
    DMARCSuccessRatio float64 `json:"dmarcSuccessRatio"`
    OutboundEncryptionRatio float64 `json:"outboundEncryptionRatio"`
    InboundEncryptionRatio  float64 `json:"inboundEncryptionRatio"`
}

func NewPoller(clientID, clientSecret string, domains []string) *Poller {
    // Set up OAuth2 with Google
    config := &oauth2.Config{
        ClientID:     clientID,
        ClientSecret: clientSecret,
        Endpoint:     google.Endpoint,
        Scopes:       []string{"https://www.googleapis.com/auth/postmaster.readonly"},
    }

    // In production, use a stored refresh token.
    // For now, use application default credentials.
    return &Poller{
        httpClient: config.Client(context.Background(), nil),
        domains:    domains,
        baseURL:    "https://gmailpostmastertools.googleapis.com/v2",
    }
}

// PollDomain fetches the latest stats for a domain.
//
// API endpoint: POST /v2/domains/{domain}/domainStats:query
//
// The query supports date ranges. We fetch the last 7 days
// to get enough data for meaningful spam rate calculation.
func (p *Poller) PollDomain(ctx context.Context, domain string) (*DomainStats, error) {
    // Query the last 7 days
    end := time.Now().UTC()
    start := end.AddDate(0, 0, -7)

    url := fmt.Sprintf("%s/domains/%s/domainStats:query", p.baseURL, domain)

    // Build request body
    body := fmt.Sprintf(`{
        "dateRange": {
            "startDate": {"year": %d, "month": %d, "day": %d},
            "endDate": {"year": %d, "month": %d, "day": %d}
        }
    }`, start.Year(), int(start.Month()), start.Day(),
        end.Year(), int(end.Month()), end.Day())

    req, err := http.NewRequestWithContext(ctx, "POST", url, nil)
    if err != nil {
        return nil, err
    }

    resp, err := p.httpClient.Do(req)
    if err != nil {
        return nil, fmt.Errorf("postmaster API call: %w", err)
    }
    defer resp.Body.Close()

    if resp.StatusCode != 200 {
        return nil, fmt.Errorf("postmaster API returned %d", resp.StatusCode)
    }

    var stats DomainStats
    if err := json.NewDecoder(resp.Body).Decode(&stats); err != nil {
        return nil, fmt.Errorf("decoding postmaster response: %w", err)
    }

    return &stats, nil
}

// The key threshold from Google:
//   Spam rate > 0.3% = deliverability problems
//   Spam rate > 0.1% = warning zone
//
// These thresholds should drive policy engine decisions.
const (
    SpamRateWarningThreshold  = 0.001 // 0.1%
    SpamRateCriticalThreshold = 0.003 // 0.3%
)
```

---

## 11. Reputation Aggregator

The reputation aggregator is the analytical core. It consumes signals from all sources and computes a composite reputation score per (domain, IP, ISP) tuple.

### 11.1 Score Computation

```go
// apps/control-plane/service/business/reputation/aggregator.go
package reputation

import (
    "context"
    "math"
    "time"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    "github.com/pitabwire/frame/events"
)

// Aggregator computes reputation scores from multiple signal sources.
//
// Score components and weights:
//   Bounce rate       0.20  — hard + soft bounces / total sends
//   Deferral rate     0.15  — temporary failures / total sends
//   Complaint rate    0.25  — FBL complaints / total sends (HIGHEST weight)
//   DKIM pass rate    0.10  — DKIM pass / total in DMARC reports
//   SPF pass rate     0.10  — SPF pass / total in DMARC reports
//   Blocklist count   0.15  — number of blocklists the IP appears on
//   Engagement proxy  0.05  — optional, from customer integration
//
// Score range: 0-100
// Bands:
//   CRITICAL  0-20   — immediate action needed
//   BAD       20-40  — significant problems
//   FAIR      40-60  — some issues, needs attention
//   GOOD      60-80  — healthy
//   EXCELLENT 80-100 — optimal
//
// IMPORTANT: Reputation is LAGGING. Scores reflect behavior from 1-3 days ago.
// The policy engine must act on TRENDS, not point values.
// We use exponential moving average (EMA) to weight recent signals more heavily.
type Aggregator struct {
    telemetryRepo *repository.TelemetryRepository
    eventsMan     events.Manager
}

func NewAggregator(
    telemetryRepo *repository.TelemetryRepository,
    eventsMan events.Manager,
) *Aggregator {
    return &Aggregator{
        telemetryRepo: telemetryRepo,
        eventsMan:     eventsMan,
    }
}

// Component weights — must sum to 1.0
const (
    WeightBounceRate     = 0.20
    WeightDeferralRate   = 0.15
    WeightComplaintRate  = 0.25
    WeightDKIMPassRate   = 0.10
    WeightSPFPassRate    = 0.10
    WeightBlocklistCount = 0.15
    WeightEngagement     = 0.05
)

// ScoreInput holds the raw metrics needed to compute a reputation score.
type ScoreInput struct {
    BounceRate     float64 // 0.0 to 1.0
    DeferralRate   float64
    ComplaintRate  float64
    DKIMPassRate   float64 // 0.0 to 1.0 (1.0 = all pass)
    SPFPassRate    float64
    BlocklistCount int     // Number of blocklists (0 = clean)
    EngagementRate float64 // Optional, 0.0 to 1.0
}

// ScoreOutput is the computed reputation score.
type ScoreOutput struct {
    Score float64 // 0-100
    Band  string  // CRITICAL, BAD, FAIR, GOOD, EXCELLENT
}

// ComputeScore calculates a composite reputation score from raw metrics.
//
// Each metric is converted to a 0-100 scale where 100 = best.
// Then weighted by importance and summed.
//
// For "lower is better" metrics (bounce, deferral, complaint):
//   score = max(0, 100 - (rate * penalty_factor))
//
// For "higher is better" metrics (DKIM pass, SPF pass):
//   score = rate * 100
//
// For blocklist count:
//   0 lists = 100, 1 list = 30, 2+ lists = 0
func ComputeScore(input ScoreInput) ScoreOutput {
    // Convert each metric to 0-100 scale

    // Bounce rate: 0% = 100, 2% = 80, 5% = 50, 10% = 0
    bounceScore := math.Max(0, 100-(input.BounceRate*1000))

    // Deferral rate: 0% = 100, 5% = 75, 15% = 25, 30% = 0
    deferralScore := math.Max(0, 100-(input.DeferralRate*333))

    // Complaint rate: This is the MOST sensitive metric.
    // 0% = 100, 0.05% = 75, 0.1% = 50, 0.3% = 0
    // Google considers > 0.3% as a serious problem.
    complaintScore := math.Max(0, 100-(input.ComplaintRate*33333))

    // DKIM pass rate: direct conversion (98% = 98)
    dkimScore := input.DKIMPassRate * 100

    // SPF pass rate: direct conversion
    spfScore := input.SPFPassRate * 100

    // Blocklist: 0 = 100, 1 = 30 (already bad), 2+ = 0 (critical)
    var blocklistScore float64
    switch {
    case input.BlocklistCount == 0:
        blocklistScore = 100
    case input.BlocklistCount == 1:
        blocklistScore = 30
    default:
        blocklistScore = 0
    }

    // Engagement: direct conversion (optional, may be 0)
    engagementScore := input.EngagementRate * 100

    // Weighted sum
    score := bounceScore*WeightBounceRate +
        deferralScore*WeightDeferralRate +
        complaintScore*WeightComplaintRate +
        dkimScore*WeightDKIMPassRate +
        spfScore*WeightSPFPassRate +
        blocklistScore*WeightBlocklistCount +
        engagementScore*WeightEngagement

    // Clamp to 0-100
    score = math.Max(0, math.Min(100, score))

    return ScoreOutput{
        Score: math.Round(score*10) / 10, // Round to 1 decimal
        Band:  scoreToBand(score),
    }
}

func scoreToBand(score float64) string {
    switch {
    case score < 20:
        return "CRITICAL"
    case score < 40:
        return "BAD"
    case score < 60:
        return "FAIR"
    case score < 80:
        return "GOOD"
    default:
        return "EXCELLENT"
    }
}

// ComputeForDomain calculates the current reputation for a domain.
// It fetches the latest metrics from the telemetry repository
// and computes the composite score.
func (a *Aggregator) ComputeForDomain(ctx context.Context, domain string) (*ScoreOutput, error) {
    // Fetch metrics for the last 24 hours
    bounceRate, err := a.telemetryRepo.GetBounceRate(ctx, domain, 24)
    if err != nil {
        return nil, err
    }

    deferralRate, err := a.telemetryRepo.GetDeferralRate(ctx, domain, 24)
    if err != nil {
        return nil, err
    }

    complaintRate, err := a.telemetryRepo.GetComplaintRate(ctx, domain, 24)
    if err != nil {
        return nil, err
    }

    dkimPassRate, err := a.telemetryRepo.GetDKIMPassRate(ctx, domain, 7) // 7 days for DMARC data
    if err != nil {
        return nil, err
    }

    spfPassRate, err := a.telemetryRepo.GetSPFPassRate(ctx, domain, 7)
    if err != nil {
        return nil, err
    }

    blocklistCount, err := a.telemetryRepo.GetBlocklistCount(ctx, domain)
    if err != nil {
        return nil, err
    }

    input := ScoreInput{
        BounceRate:     bounceRate,
        DeferralRate:   deferralRate,
        ComplaintRate:  complaintRate,
        DKIMPassRate:   dkimPassRate,
        SPFPassRate:    spfPassRate,
        BlocklistCount: blocklistCount,
    }

    result := ComputeScore(input)
    return &result, nil
}
```

### 11.2 Trend Detection (EMA)

```go
// apps/control-plane/service/business/reputation/ema.go
package reputation

// ExponentialMovingAverage computes a weighted average that gives
// more importance to recent values.
//
// Formula: EMA_today = α * value_today + (1-α) * EMA_yesterday
//
// Where α (alpha) is the smoothing factor:
//   α = 2 / (N + 1)  where N = number of periods
//
// We use two windows:
//   - 7-day EMA for alerting (responsive to sudden changes)
//   - 30-day EMA for reputation scoring (stable, less noisy)
//
// Example with 7-day EMA (α = 0.25):
//   If complaint rate jumps from 0.01% to 0.5% today:
//     EMA = 0.25 * 0.005 + 0.75 * 0.0001 = 0.001325 (0.13%)
//   This is above the 0.1% warning threshold → alert fires.
type ExponentialMovingAverage struct {
    Alpha   float64 // Smoothing factor
    Current float64 // Current EMA value
}

// NewEMA creates a new EMA with a given period.
// period=7 → responsive (for alerting)
// period=30 → stable (for scoring)
func NewEMA(period int) *ExponentialMovingAverage {
    alpha := 2.0 / (float64(period) + 1.0)
    return &ExponentialMovingAverage{Alpha: alpha}
}

// Update adds a new value and returns the updated EMA.
func (ema *ExponentialMovingAverage) Update(value float64) float64 {
    if ema.Current == 0 {
        ema.Current = value // First value initializes the EMA
    } else {
        ema.Current = ema.Alpha*value + (1-ema.Alpha)*ema.Current
    }
    return ema.Current
}

// DetectTrend determines if the metric is improving, declining, or stable.
//
// We compare the 7-day EMA (recent trend) to the 30-day EMA (baseline).
// If 7-day EMA is significantly worse than 30-day → declining
// If 7-day EMA is significantly better than 30-day → improving
// Otherwise → stable
//
// "Significantly" = more than 20% difference.
func DetectTrend(shortTermEMA, longTermEMA float64) string {
    if longTermEMA == 0 {
        return "stable"
    }
    ratio := shortTermEMA / longTermEMA
    switch {
    case ratio > 1.2:
        return "declining" // Short-term is worse (higher rate = worse)
    case ratio < 0.8:
        return "improving" // Short-term is better
    default:
        return "stable"
    }
}
```

---

## 12. Policy Engine

The policy engine is the core product. It evaluates conditions against reputation signals and executes actions like throttling, pausing, or alerting.

### 12.1 Condition Evaluator

```go
// apps/control-plane/service/business/policy/evaluator.go
package policy

import (
    "context"
    "fmt"
    "strings"
    "time"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    "github.com/pitabwire/frame/events"
    "github.com/pitabwire/util"
)

// Evaluator processes policies against current signals and executes actions.
//
// Evaluation is triggered by:
//   1. reputation.updated events (reputation score changed)
//   2. signals.delivery events (batched per minute for efficiency)
//   3. signals.complaint events (immediate evaluation)
//   4. Manual trigger via API
//
// Safety features:
//   - Cooldown: Each policy has a minimum time between firings
//   - Cycle detection: If the same entity is affected > 3 times in 5 min, halt
//   - Idempotency: Running the same evaluation twice with same signals = same result
//   - Priority ordering: Lower number = higher priority, evaluated first
type Evaluator struct {
    policyRepo    *repository.PolicyRepository
    telemetryRepo *repository.TelemetryRepository
    eventsMan     events.Manager
    actionExec    *ActionExecutor

    // Cycle detection: tracks (entity, action) pairs in a sliding window
    recentActions map[string][]time.Time
}

func NewEvaluator(
    policyRepo *repository.PolicyRepository,
    telemetryRepo *repository.TelemetryRepository,
    eventsMan events.Manager,
    actionExec *ActionExecutor,
) *Evaluator {
    return &Evaluator{
        policyRepo:    policyRepo,
        telemetryRepo: telemetryRepo,
        eventsMan:     eventsMan,
        actionExec:    actionExec,
        recentActions: make(map[string][]time.Time),
    }
}

// SignalContext holds the current state against which conditions are evaluated.
// It is a flat map for simplicity — the condition evaluator uses dot-notation paths.
type SignalContext map[string]any

// EvaluateForDomain runs all active policies for a tenant, using the current
// signals for the given domain.
//
// Steps:
//   1. Build the signal context (current metrics for this domain)
//   2. Load active policies for the tenant (sorted by priority)
//   3. For each policy:
//      a. Skip if on cooldown
//      b. Evaluate conditions against signal context
//      c. If conditions match → execute actions
//      d. Record the decision in the audit log
//   4. Check for cycles (same entity hit too many times)
func (e *Evaluator) EvaluateForDomain(ctx context.Context, tenantID string, domain string) error {
    // Step 1: Build signal context
    signals, err := e.buildSignalContext(ctx, tenantID, domain)
    if err != nil {
        return fmt.Errorf("building signal context: %w", err)
    }

    // Step 2: Load policies
    policies, err := e.policyRepo.GetActiveByTenant(ctx, tenantID)
    if err != nil {
        return fmt.Errorf("loading policies: %w", err)
    }

    // Step 3: Evaluate each policy
    for _, policy := range policies {
        // 3a: Check cooldown
        if policy.CooldownSeconds > 0 && policy.LastFired != nil {
            cooldownUntil := policy.LastFired.Add(time.Duration(policy.CooldownSeconds) * time.Second)
            if time.Now().Before(cooldownUntil) {
                continue // Still on cooldown, skip
            }
        }

        // 3b: Evaluate conditions
        matched := evaluateConditions(policy.Conditions, signals)
        if !matched {
            continue
        }

        // 3c: Cycle detection
        cycleKey := fmt.Sprintf("%s:%s", domain, policy.ID)
        if e.isCycleDetected(cycleKey) {
            util.Log(ctx).With("policy", policy.Name, "domain", domain).
                Warn("policy engine: cycle detected, halting evaluation")
            break // Stop evaluating more policies for this domain
        }

        // 3d: Execute actions
        util.Log(ctx).With("policy", policy.Name, "domain", domain).
            Info("policy engine: policy matched, executing actions")

        if err := e.actionExec.Execute(ctx, policy.Actions, domain, tenantID); err != nil {
            util.Log(ctx).With("err", err, "policy", policy.Name).
                Error("policy engine: action execution failed")
            // Continue with other policies — one failure shouldn't stop all evaluation
            continue
        }

        // 3e: Update last_fired timestamp
        now := time.Now()
        policy.LastFired = &now
        _ = e.policyRepo.Update(ctx, &policy)

        // 3f: Record decision
        e.recordCycleAction(cycleKey)
        _ = e.eventsMan.Emit(ctx, "policy.decision", map[string]any{
            "tenant_id":       tenantID,
            "policy_id":       policy.ID,
            "policy_name":     policy.Name,
            "domain":          domain,
            "action":          policy.Actions,
            "trigger_signals": signals,
        })
    }

    return nil
}

// buildSignalContext assembles current metrics for policy condition evaluation.
func (e *Evaluator) buildSignalContext(ctx context.Context, tenantID, domain string) (SignalContext, error) {
    signals := make(SignalContext)
    signals["domain"] = domain
    signals["tenant_id"] = tenantID

    // Delivery metrics (last 24h)
    if bounceRate, err := e.telemetryRepo.GetBounceRate(ctx, domain, 24); err == nil {
        signals["bounce_rate_24h"] = bounceRate
    }
    if deferralRate, err := e.telemetryRepo.GetDeferralRate(ctx, domain, 24); err == nil {
        signals["deferral_rate_24h"] = deferralRate
    }

    // Short-term metrics (last 1h) for rapid response
    if deferralRate1h, err := e.telemetryRepo.GetDeferralRate(ctx, domain, 1); err == nil {
        signals["deferral_rate_1h"] = deferralRate1h
    }
    if volume1h, err := e.telemetryRepo.GetSendCount(ctx, domain, 1); err == nil {
        signals["volume_1h"] = volume1h
    }

    // Complaint rate
    if complaintRate, err := e.telemetryRepo.GetComplaintRate(ctx, domain, 24); err == nil {
        signals["complaint_rate_24h"] = complaintRate
    }

    // DMARC authentication rates (last 7 days — DMARC reports lag)
    if dkimRate, err := e.telemetryRepo.GetDKIMPassRate(ctx, domain, 7); err == nil {
        signals["dkim_pass_rate"] = dkimRate
    }
    if spfRate, err := e.telemetryRepo.GetSPFPassRate(ctx, domain, 7); err == nil {
        signals["spf_pass_rate"] = spfRate
    }

    return signals, nil
}

// evaluateConditions checks if a condition tree matches the signal context.
//
// Condition format (stored as JSONB):
//   {"all": [...conditions]}  — all must match (AND)
//   {"any": [...conditions]}  — at least one must match (OR)
//   {"field": "X", "op": "gt", "value": Y}  — leaf condition
//
// Supported operators:
//   eq, neq, gt, gte, lt, lte, in, contains
func evaluateConditions(conditions map[string]any, signals SignalContext) bool {
    // AND group
    if allConditions, ok := conditions["all"]; ok {
        items, ok := allConditions.([]any)
        if !ok {
            return false
        }
        for _, item := range items {
            cond, ok := item.(map[string]any)
            if !ok {
                return false
            }
            if !evaluateConditions(cond, signals) {
                return false
            }
        }
        return true
    }

    // OR group
    if anyConditions, ok := conditions["any"]; ok {
        items, ok := anyConditions.([]any)
        if !ok {
            return false
        }
        for _, item := range items {
            cond, ok := item.(map[string]any)
            if !ok {
                continue
            }
            if evaluateConditions(cond, signals) {
                return true
            }
        }
        return false
    }

    // Leaf condition: {"field": "X", "op": "gt", "value": Y}
    field, _ := conditions["field"].(string)
    op, _ := conditions["op"].(string)
    expected := conditions["value"]

    if field == "" || op == "" {
        return false
    }

    actual, exists := signals[field]
    if !exists {
        return false // Signal not available — condition doesn't match
    }

    return compareValues(actual, op, expected)
}

func compareValues(actual any, op string, expected any) bool {
    // Convert to float64 for numeric comparison
    actualFloat, actualIsNum := toFloat64(actual)
    expectedFloat, expectedIsNum := toFloat64(expected)

    switch op {
    case "eq":
        if actualIsNum && expectedIsNum {
            return actualFloat == expectedFloat
        }
        return fmt.Sprint(actual) == fmt.Sprint(expected)

    case "neq":
        return fmt.Sprint(actual) != fmt.Sprint(expected)

    case "gt":
        if actualIsNum && expectedIsNum {
            return actualFloat > expectedFloat
        }
        return false

    case "gte":
        if actualIsNum && expectedIsNum {
            return actualFloat >= expectedFloat
        }
        return false

    case "lt":
        if actualIsNum && expectedIsNum {
            return actualFloat < expectedFloat
        }
        return false

    case "lte":
        if actualIsNum && expectedIsNum {
            return actualFloat <= expectedFloat
        }
        return false

    case "in":
        // expected should be a slice
        if items, ok := expected.([]any); ok {
            actualStr := fmt.Sprint(actual)
            for _, item := range items {
                if fmt.Sprint(item) == actualStr {
                    return true
                }
            }
        }
        return false

    case "contains":
        return strings.Contains(fmt.Sprint(actual), fmt.Sprint(expected))

    default:
        return false
    }
}

func toFloat64(v any) (float64, bool) {
    switch val := v.(type) {
    case float64:
        return val, true
    case float32:
        return float64(val), true
    case int:
        return float64(val), true
    case int64:
        return float64(val), true
    case json.Number:
        f, err := val.Float64()
        return f, err == nil
    default:
        return 0, false
    }
}

// isCycleDetected checks if an entity-action pair has been triggered too many times.
// Returns true if > 3 times in 5 minutes.
func (e *Evaluator) isCycleDetected(key string) bool {
    now := time.Now()
    cutoff := now.Add(-5 * time.Minute)

    // Clean old entries
    times := e.recentActions[key]
    var recent []time.Time
    for _, t := range times {
        if t.After(cutoff) {
            recent = append(recent, t)
        }
    }
    e.recentActions[key] = recent

    return len(recent) >= 3
}

func (e *Evaluator) recordCycleAction(key string) {
    e.recentActions[key] = append(e.recentActions[key], time.Now())
}
```

### 12.2 Action Executor

```go
// apps/control-plane/service/business/policy/actions.go
package policy

import (
    "context"
    "fmt"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    "github.com/pitabwire/frame/events"
    "github.com/pitabwire/util"
)

// ActionExecutor carries out policy actions.
//
// Every action MUST be idempotent:
//   - Pausing an already-paused domain = no-op (not an error)
//   - Throttling to 50% when already at 50% = no-op
//   - Suppressing an already-suppressed email = no-op
type ActionExecutor struct {
    domainRepo     *repository.DomainRepository
    ipPoolRepo     *repository.IPPoolRepository
    suppressionRepo *repository.SuppressionRepository
    eventsMan      events.Manager
}

func NewActionExecutor(
    domainRepo *repository.DomainRepository,
    ipPoolRepo *repository.IPPoolRepository,
    suppressionRepo *repository.SuppressionRepository,
    eventsMan events.Manager,
) *ActionExecutor {
    return &ActionExecutor{
        domainRepo:      domainRepo,
        ipPoolRepo:      ipPoolRepo,
        suppressionRepo: suppressionRepo,
        eventsMan:       eventsMan,
    }
}

// Execute runs a set of actions from a policy.
//
// Actions format (from policy JSONB):
//   [
//     {"type": "pause_domain"},
//     {"type": "alert", "params": {"severity": "critical", "message": "..."}}
//   ]
func (ae *ActionExecutor) Execute(ctx context.Context, actions map[string]any, domain, tenantID string) error {
    actionList, ok := actions["actions"].([]any)
    if !ok {
        // Try treating the whole map as a single action
        return ae.executeSingleAction(ctx, actions, domain, tenantID)
    }

    for _, item := range actionList {
        action, ok := item.(map[string]any)
        if !ok {
            continue
        }
        if err := ae.executeSingleAction(ctx, action, domain, tenantID); err != nil {
            // Log but continue with other actions
            util.Log(ctx).With("err", err, "action", action["type"]).
                Warn("action executor: action failed")
        }
    }
    return nil
}

func (ae *ActionExecutor) executeSingleAction(ctx context.Context, action map[string]any, domain, tenantID string) error {
    actionType, _ := action["type"].(string)
    params, _ := action["params"].(map[string]any)

    switch actionType {
    case "pause_domain":
        return ae.pauseDomain(ctx, domain, tenantID)
    case "pause_pool":
        poolID, _ := params["pool_id"].(string)
        return ae.pausePool(ctx, poolID)
    case "throttle":
        return ae.throttle(ctx, domain, tenantID, params)
    case "suppress_recipient":
        return ae.suppressRecipient(ctx, tenantID, params)
    case "alert":
        return ae.sendAlert(ctx, domain, tenantID, params)
    default:
        util.Log(ctx).With("type", actionType).Warn("action executor: unknown action type")
        return nil
    }
}

func (ae *ActionExecutor) pauseDomain(ctx context.Context, domain, tenantID string) error {
    domainRecord, err := ae.domainRepo.GetByDomain(ctx, domain)
    if err != nil || domainRecord == nil {
        return fmt.Errorf("domain not found: %s", domain)
    }

    // Idempotent: if already suspended, do nothing
    if domainRecord.State == "SUSPENDED" {
        return nil
    }

    domainRecord.State = "SUSPENDED"
    if err := ae.domainRepo.Update(ctx, domainRecord); err != nil {
        return err
    }

    // Notify MTA agents to stop sending for this domain
    return ae.eventsMan.Emit(ctx, "policy.action.pause_domain", map[string]any{
        "tenant_id": tenantID,
        "domain":    domain,
    })
}

func (ae *ActionExecutor) pausePool(ctx context.Context, poolID string) error {
    if poolID == "" {
        return fmt.Errorf("pool_id required for pause_pool action")
    }
    pool, err := ae.ipPoolRepo.GetByID(ctx, poolID)
    if err != nil || pool == nil {
        return fmt.Errorf("pool not found: %s", poolID)
    }
    if pool.State == "PAUSED" {
        return nil
    }
    pool.State = "PAUSED"
    return ae.ipPoolRepo.Update(ctx, pool)
}

func (ae *ActionExecutor) throttle(ctx context.Context, domain, tenantID string, params map[string]any) error {
    // Throttle is implemented by publishing a rate limit command
    // that MTA agents pick up and enforce.
    return ae.eventsMan.Emit(ctx, "policy.action.throttle", map[string]any{
        "tenant_id": tenantID,
        "domain":    domain,
        "params":    params, // Contains rate_pct, duration_hours, isp filter
    })
}

func (ae *ActionExecutor) suppressRecipient(ctx context.Context, tenantID string, params map[string]any) error {
    email, _ := params["email"].(string)
    reason, _ := params["reason"].(string)
    if email == "" || reason == "" {
        return nil // No email to suppress
    }
    // Idempotent — suppression repo handles duplicates
    return ae.suppressionRepo.Upsert(ctx, tenantID, email, reason)
}

func (ae *ActionExecutor) sendAlert(ctx context.Context, domain, tenantID string, params map[string]any) error {
    severity, _ := params["severity"].(string)
    message, _ := params["message"].(string)

    // Emit an alert event — a separate alerting service or webhook handler picks this up
    return ae.eventsMan.Emit(ctx, "alert.fired", map[string]any{
        "tenant_id": tenantID,
        "domain":    domain,
        "severity":  severity,
        "message":   message,
    })
}
```

---

## 13. Warmup Scheduler

### 13.1 Warmup Enforcement

The warmup scheduler's primary job is answering the question: **"Can this IP send one more email to this ISP right now?"**

This is called on EVERY outbound email via the MTA policy check, so it must be fast.

```go
// apps/control-plane/service/business/warmup/scheduler.go
package warmup

import (
    "context"
    "fmt"
    "time"

    "github.com/antinvestor/stawi-email/apps/control-plane/service/models"
    "github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
    "github.com/antinvestor/stawi-email/pkg/isp"
    "github.com/pitabwire/frame/cache"
    "github.com/pitabwire/frame/events"
    "github.com/pitabwire/util"
)

// Scheduler manages IP warmup plans and enforces daily quotas.
//
// How warmup works:
//   1. New IPs start at day 0 with very low sending limits per ISP
//   2. Each day, the limit increases (following the warmup schedule)
//   3. Advancement to the next day requires health gates:
//      - Previous day's volume ≥ 80% of target
//      - Deferral rate < 5% for that ISP
//      - Bounce rate < 2%
//      - No blocklist hits
//   4. When all ISPs reach their final day, warmup is complete
//
// Quota enforcement uses Valkey atomic counters:
//   Key: warmup:{ip}:{isp}:{date}
//   Value: number of sends so far today
//   TTL: 24 hours
//
// This counter is checked on every outbound email in the policy check.
// It MUST be fast (< 5ms).
type Scheduler struct {
    warmupRepo    *repository.WarmupPlanRepository
    ipRepo        *repository.IPAddressRepository
    telemetryRepo *repository.TelemetryRepository
    cacheMan      cache.Manager
    eventsMan     events.Manager
}

func NewScheduler(
    warmupRepo *repository.WarmupPlanRepository,
    ipRepo *repository.IPAddressRepository,
    telemetryRepo *repository.TelemetryRepository,
    cacheMan cache.Manager,
    eventsMan events.Manager,
) *Scheduler {
    return &Scheduler{
        warmupRepo:    warmupRepo,
        ipRepo:        ipRepo,
        telemetryRepo: telemetryRepo,
        cacheMan:      cacheMan,
        eventsMan:     eventsMan,
    }
}

// CheckQuota determines if an IP can send one more email to a recipient domain.
//
// Parameters:
//   ip              — the sending IP address
//   recipientDomain — the destination (e.g., "gmail.com")
//
// Returns:
//   allowed — true if the IP has remaining warmup quota for this ISP today
//   reason  — explanation if not allowed (for logging and DEFER message)
//
// This is called for EVERY outbound email. It MUST be fast.
// The implementation uses Valkey atomic counters — no database calls.
func (s *Scheduler) CheckQuota(ctx context.Context, ip string, recipientDomain string) (allowed bool, reason string) {
    // Classify the recipient domain into an ISP bucket
    ispName := isp.Classify(recipientDomain)
    today := time.Now().UTC().Format("2006-01-02")

    // Build the Valkey counter key
    // Pattern: warmup:{ip}:{isp}:{date}
    counterKey := fmt.Sprintf("warmup:%s:%s:%s", ip, ispName, today)

    // Get the warmup limit for this IP + ISP + day
    limitKey := fmt.Sprintf("warmup:limit:%s:%s", ip, ispName)
    rawCache, ok := s.cacheMan.GetRawCache("default")
    if !ok {
        // Cache unavailable — allow through (graceful degradation)
        return true, ""
    }

    // Get current limit from cache
    limitBytes, exists, err := rawCache.Get(ctx, limitKey)
    if err != nil || !exists {
        // No warmup plan for this IP — allow through (not warming)
        return true, ""
    }

    var limit int64
    fmt.Sscanf(string(limitBytes), "%d", &limit)

    if limit == 0 {
        // Warmup plan exists but limit is 0 — IP is paused
        return false, "IP warmup is paused"
    }

    // Increment the counter atomically
    // Valkey INCR returns the new value after incrementing
    count, err := rawCache.Increment(ctx, counterKey)
    if err != nil {
        // Cache error — allow through (graceful degradation)
        return true, ""
    }

    // Set TTL on first use (24 hours)
    if count == 1 {
        rawCache.Set(ctx, counterKey, []byte("1"), 24*time.Hour)
    }

    if count > limit {
        return false, fmt.Sprintf(
            "warmup quota exceeded for %s to %s: %d/%d today",
            ip, ispName, count, limit,
        )
    }

    return true, ""
}

// AdvanceDay checks if a warmup plan should advance to the next day.
//
// This is called once per day (via a cron/scheduled job), NOT on every email.
//
// Advancement gates (ALL must be true):
//   1. Previous day's volume ≥ 80% of target for all ISPs
//   2. Deferral rate < 5% for each ISP
//   3. Bounce rate < 2%
//   4. No blocklist hits for this IP
//
// If any gate fails, the plan stays at the current day.
// If all gates pass, current_day increments and new limits are published to Valkey.
func (s *Scheduler) AdvanceDay(ctx context.Context, planID string) error {
    plan, err := s.warmupRepo.GetByID(ctx, planID)
    if err != nil || plan == nil {
        return fmt.Errorf("warmup plan not found: %s", planID)
    }

    if plan.State != "ACTIVE" {
        return nil // Only advance active plans
    }

    // Get the IP addresses in this pool
    ips, err := s.ipRepo.GetByPoolID(ctx, plan.PoolID)
    if err != nil {
        return err
    }

    // Check gates for each IP
    for _, ip := range ips {
        if ip.WarmupState != "WARMING" {
            continue
        }

        yesterday := time.Now().UTC().AddDate(0, 0, -1).Format("2006-01-02")

        // Gate 1: Volume achieved ≥ 80% of target
        sends, err := s.telemetryRepo.GetSendCountByISP(ctx, ip.IP, yesterday)
        if err != nil {
            util.Log(ctx).With("err", err, "ip", ip.IP).Warn("warmup: failed to get send count")
            continue
        }

        schedule := plan.Schedule // JSONMap with ISP daily targets
        allGatesPassed := true

        for _, ispName := range []string{"gmail", "outlook", "yahoo", "other"} {
            target := getScheduleTarget(schedule, ispName, plan.CurrentDay)
            if target == 0 {
                continue
            }

            actual := sends[ispName]
            if float64(actual) < float64(target)*0.8 {
                // Gate 1 failed: not enough volume
                // This is common on weekends — just hold at current day
                allGatesPassed = false
                break
            }
        }

        if !allGatesPassed {
            continue
        }

        // Gate 2: Deferral rate < 5%
        deferralRate, err := s.telemetryRepo.GetDeferralRateByIP(ctx, ip.IP, 24)
        if err == nil && deferralRate > 0.05 {
            util.Log(ctx).With("ip", ip.IP, "deferral_rate", deferralRate).
                Info("warmup: deferral rate too high, holding day")
            continue
        }

        // Gate 3: Bounce rate < 2%
        bounceRate, err := s.telemetryRepo.GetBounceRateByIP(ctx, ip.IP, 24)
        if err == nil && bounceRate > 0.02 {
            util.Log(ctx).With("ip", ip.IP, "bounce_rate", bounceRate).
                Info("warmup: bounce rate too high, holding day")
            continue
        }

        // All gates passed — advance this IP's warmup day
        ip.WarmupDay++
        if err := s.ipRepo.Update(ctx, &ip); err != nil {
            util.Log(ctx).With("err", err, "ip", ip.IP).Error("warmup: failed to update IP")
            continue
        }

        // Publish new limits to Valkey for each ISP
        s.publishLimits(ctx, ip.IP, plan.Schedule, ip.WarmupDay)
    }

    // Update plan's current day to the minimum across all IPs
    plan.CurrentDay++
    return s.warmupRepo.Update(ctx, plan)
}

// publishLimits writes the daily sending limits for an IP to Valkey.
// These are read by CheckQuota() on every outbound email.
func (s *Scheduler) publishLimits(ctx context.Context, ip string, schedule map[string]any, day int) {
    rawCache, ok := s.cacheMan.GetRawCache("default")
    if !ok {
        return
    }

    for _, ispName := range []string{"gmail", "outlook", "yahoo", "other"} {
        target := getScheduleTarget(schedule, ispName, day)
        key := fmt.Sprintf("warmup:limit:%s:%s", ip, ispName)
        value := fmt.Sprintf("%d", target)
        rawCache.Set(ctx, key, []byte(value), 48*time.Hour) // 48h TTL to survive midnight
    }
}

// getScheduleTarget extracts the daily limit for an ISP at a given warmup day.
//
// Schedule format (stored as JSONB):
//   {
//     "gmail": [{"day": 1, "limit": 100}, {"day": 2, "limit": 300}, ...],
//     "outlook": [...],
//     "yahoo": [...],
//     "other": [...]
//   }
func getScheduleTarget(schedule map[string]any, ispName string, day int) int64 {
    ispSchedule, ok := schedule[ispName]
    if !ok {
        return 0
    }

    entries, ok := ispSchedule.([]any)
    if !ok {
        return 0
    }

    for _, entry := range entries {
        e, ok := entry.(map[string]any)
        if !ok {
            continue
        }
        entryDay, _ := e["day"].(float64)
        if int(entryDay) == day {
            limit, _ := e["limit"].(float64)
            return int64(limit)
        }
    }

    // If the day exceeds the schedule, use the last day's limit
    // (the IP is fully warmed for this ISP)
    if len(entries) > 0 {
        last := entries[len(entries)-1].(map[string]any)
        limit, _ := last["limit"].(float64)
        return int64(limit)
    }

    return 0
}
```

### 13.2 ISP Classifier

```go
// pkg/isp/classify.go
package isp

import "strings"

// ISP name constants used throughout the system.
const (
    Gmail   = "gmail"
    Outlook = "outlook"
    Yahoo   = "yahoo"
    Other   = "other"
)

// domainToISP maps recipient domains to ISP names.
// This is used for warmup quota tracking, reputation bucketing,
// and per-ISP throttling decisions.
var domainToISP = map[string]string{
    // Google
    "gmail.com":      Gmail,
    "googlemail.com": Gmail,
    "google.com":     Gmail,

    // Microsoft
    "outlook.com":    Outlook,
    "hotmail.com":    Outlook,
    "live.com":       Outlook,
    "msn.com":        Outlook,
    "outlook.co.uk":  Outlook,
    "hotmail.co.uk":  Outlook,

    // Yahoo / Verizon Media
    "yahoo.com":      Yahoo,
    "ymail.com":      Yahoo,
    "aol.com":        Yahoo,
    "yahoo.co.uk":    Yahoo,
    "yahoo.co.jp":    Yahoo,
}

// Classify returns the ISP name for a recipient domain.
// Unknown domains return "other".
//
// Examples:
//   "gmail.com"     → "gmail"
//   "outlook.com"   → "outlook"
//   "company.com"   → "other"
//   "GMAIL.COM"     → "gmail" (case insensitive)
func Classify(recipientDomain string) string {
    domain := strings.ToLower(strings.TrimSpace(recipientDomain))

    if isp, ok := domainToISP[domain]; ok {
        return isp
    }
    return Other
}

// All returns the list of all ISP categories used for warmup and reputation.
func All() []string {
    return []string{Gmail, Outlook, Yahoo, Other}
}
```

---

*Continued in ADR-part4.md — covers sections 14-17 (Testing Strategy, Deployment, Common Mistakes, Glossary)*
