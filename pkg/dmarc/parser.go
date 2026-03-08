package dmarc

import (
	"bytes"
	"compress/gzip"
	"encoding/xml"
	"fmt"
	"io"
)

// Feedback represents a DMARC aggregate report (RFC 7489).
type Feedback struct {
	XMLName        xml.Name       `xml:"feedback"`
	ReportMetadata ReportMetadata `xml:"report_metadata"`
	PolicyPub      PolicyPub      `xml:"policy_published"`
	Records        []Record       `xml:"record"`
}

// ReportMetadata holds report identification data.
type ReportMetadata struct {
	OrgName   string    `xml:"org_name"`
	Email     string    `xml:"email"`
	ReportID  string    `xml:"report_id"`
	DateRange DateRange `xml:"date_range"`
}

// DateRange is the time window covered by the report.
type DateRange struct {
	Begin int64 `xml:"begin"`
	End   int64 `xml:"end"`
}

// PolicyPub is the published DMARC policy for the domain.
type PolicyPub struct {
	Domain string `xml:"domain"`
	ADKIM  string `xml:"adkim"`
	ASPF   string `xml:"aspf"`
	P      string `xml:"p"`
	SP     string `xml:"sp"`
	Pct    int    `xml:"pct"`
}

// Record is a single DMARC result row.
type Record struct {
	Row         Row         `xml:"row"`
	Identifiers Identifiers `xml:"identifiers"`
	AuthResults AuthResults `xml:"auth_results"`
}

// Row holds the source IP, count, and policy evaluation.
type Row struct {
	SourceIP        string          `xml:"source_ip"`
	Count           int             `xml:"count"`
	PolicyEvaluated PolicyEvaluated `xml:"policy_evaluated"`
}

// PolicyEvaluated is the DMARC policy evaluation result.
type PolicyEvaluated struct {
	Disposition string `xml:"disposition"`
	DKIM        string `xml:"dkim"`
	SPF         string `xml:"spf"`
}

// Identifiers holds the header_from and envelope information.
type Identifiers struct {
	HeaderFrom   string `xml:"header_from"`
	EnvelopeFrom string `xml:"envelope_from"`
	EnvelopeTo   string `xml:"envelope_to"`
}

// AuthResults holds DKIM and SPF authentication results.
type AuthResults struct {
	DKIM []DKIMResult `xml:"dkim"`
	SPF  []SPFResult  `xml:"spf"`
}

// DKIMResult is a DKIM authentication check.
type DKIMResult struct {
	Domain   string `xml:"domain"`
	Result   string `xml:"result"`
	Selector string `xml:"selector"`
}

// SPFResult is an SPF authentication check.
type SPFResult struct {
	Domain string `xml:"domain"`
	Result string `xml:"result"`
}

// Parse reads a DMARC aggregate report from XML bytes.
// It auto-detects gzip compression.
func Parse(data []byte) (*Feedback, error) {
	reader, err := maybeDecompress(data)
	if err != nil {
		return nil, fmt.Errorf("decompressing DMARC report: %w", err)
	}

	var feedback Feedback
	if decodeErr := xml.NewDecoder(reader).Decode(&feedback); decodeErr != nil {
		return nil, fmt.Errorf("parsing DMARC XML: %w", decodeErr)
	}

	return &feedback, nil
}

// maybeDecompress detects gzip and decompresses if needed.
func maybeDecompress(data []byte) (io.Reader, error) {
	// Gzip magic bytes: 0x1f 0x8b
	if len(data) >= 2 && data[0] == 0x1f && data[1] == 0x8b {
		gz, err := gzip.NewReader(bytes.NewReader(data))
		if err != nil {
			return nil, err
		}
		return gz, nil
	}
	return bytes.NewReader(data), nil
}
