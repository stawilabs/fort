package arf_test

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/antinvestor/stawi-email/pkg/arf"
)

func TestParseARF(t *testing.T) {
	t.Parallel()
	raw := `From: abuse@example.com
To: abuse@sender.com
Subject: FBL Report
Date: Tue, 18 Feb 2026 10:00:00 +0000
Content-Type: multipart/report; report-type=feedback-report; boundary="boundary"

--boundary
Content-Type: text/plain

This is a complaint.

--boundary
Content-Type: message/feedback-report

Feedback-Type: abuse
User-Agent: Yahoo/1.0
Version: 1
Source-IP: 203.0.113.10
Reported-Domain: sender.com

--boundary--
`
	report, err := arf.ParseARF([]byte(raw))
	require.NoError(t, err)
	assert.Equal(t, "abuse", report.FeedbackType)
	assert.Equal(t, "203.0.113.10", report.SourceIP)
	assert.Equal(t, "sender.com", report.ReportedDomain)
}

func TestParseARFNotReport(t *testing.T) {
	t.Parallel()
	raw := `From: user@example.com
Content-Type: text/plain

Hello world
`
	_, err := arf.ParseARF([]byte(raw))
	require.Error(t, err)
	assert.Contains(t, err.Error(), "not an ARF report")
}
