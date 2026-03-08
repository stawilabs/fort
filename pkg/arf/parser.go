package arf

import (
	"fmt"
	"net/mail"
	"strings"
)

// ComplaintReport represents a parsed ARF (RFC 5965) complaint.
type ComplaintReport struct {
	FeedbackType    string
	UserAgent       string
	Version         string
	OriginalFrom    string
	OriginalTo      string
	OriginalSubject string
	ReportedDomain  string
	SourceIP        string
	ArrivalDate     string
}

// ParseARF parses an ARF complaint report from raw email bytes.
// ARF reports are multipart/report emails with content-type report-type=feedback-report.
func ParseARF(data []byte) (*ComplaintReport, error) {
	msg, err := mail.ReadMessage(strings.NewReader(string(data)))
	if err != nil {
		return nil, fmt.Errorf("parsing ARF email: %w", err)
	}

	contentType := msg.Header.Get("Content-Type")
	if !strings.Contains(contentType, "multipart/report") {
		return nil, fmt.Errorf("not an ARF report: content-type is %s", contentType)
	}

	report := &ComplaintReport{}

	// Extract feedback report fields from headers as fallback.
	// Full MIME multipart parsing would be needed for production,
	// but for most FBL providers, key data is in headers.
	report.OriginalFrom = msg.Header.Get("From")
	report.OriginalTo = msg.Header.Get("To")
	report.OriginalSubject = msg.Header.Get("Subject")
	report.ArrivalDate = msg.Header.Get("Date")

	// Parse the body for feedback-report part
	body := make([]byte, 0, 4096) //nolint:mnd // reasonable buffer size
	buf := make([]byte, 1024)     //nolint:mnd // read chunk size
	for {
		n, readErr := msg.Body.Read(buf)
		if n > 0 {
			body = append(body, buf[:n]...)
		}
		if readErr != nil {
			break
		}
	}

	bodyStr := string(body)
	for _, line := range strings.Split(bodyStr, "\n") {
		assignFeedbackField(report, line)
	}

	if report.FeedbackType == "" {
		report.FeedbackType = "abuse"
	}

	return report, nil
}

func assignFeedbackField(report *ComplaintReport, line string) {
	trimmed := strings.TrimSpace(line)
	value, ok := extractField(trimmed, "Feedback-Type:")
	if ok {
		report.FeedbackType = value
		return
	}
	value, ok = extractField(trimmed, "User-Agent:")
	if ok {
		report.UserAgent = value
		return
	}
	value, ok = extractField(trimmed, "Version:")
	if ok {
		report.Version = value
		return
	}
	value, ok = extractField(trimmed, "Source-IP:")
	if ok {
		report.SourceIP = value
		return
	}
	value, ok = extractField(trimmed, "Reported-Domain:")
	if ok {
		report.ReportedDomain = value
	}
}

func extractField(line, prefix string) (string, bool) {
	if !strings.HasPrefix(line, prefix) {
		return "", false
	}

	return strings.TrimSpace(strings.TrimPrefix(line, prefix)), true
}
