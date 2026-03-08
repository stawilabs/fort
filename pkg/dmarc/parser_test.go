package dmarc_test

import (
	"bytes"
	"compress/gzip"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/antinvestor/stawi-email/pkg/dmarc"
)

const sampleReport = `<?xml version="1.0" encoding="UTF-8"?>
<feedback>
  <report_metadata>
    <org_name>google.com</org_name>
    <email>noreply-dmarc-support@google.com</email>
    <report_id>12345</report_id>
    <date_range>
      <begin>1708214400</begin>
      <end>1708300800</end>
    </date_range>
  </report_metadata>
  <policy_published>
    <domain>example.com</domain>
    <adkim>r</adkim>
    <aspf>r</aspf>
    <p>none</p>
    <sp>none</sp>
    <pct>100</pct>
  </policy_published>
  <record>
    <row>
      <source_ip>203.0.113.10</source_ip>
      <count>42</count>
      <policy_evaluated>
        <disposition>none</disposition>
        <dkim>pass</dkim>
        <spf>pass</spf>
      </policy_evaluated>
    </row>
    <identifiers>
      <header_from>example.com</header_from>
    </identifiers>
    <auth_results>
      <dkim>
        <domain>example.com</domain>
        <result>pass</result>
        <selector>s20260218</selector>
      </dkim>
      <spf>
        <domain>example.com</domain>
        <result>pass</result>
      </spf>
    </auth_results>
  </record>
</feedback>`

func TestParse(t *testing.T) {
	t.Parallel()
	fb, err := dmarc.Parse([]byte(sampleReport))
	require.NoError(t, err)
	assert.Equal(t, "google.com", fb.ReportMetadata.OrgName)
	assert.Equal(t, "12345", fb.ReportMetadata.ReportID)
	assert.Equal(t, "example.com", fb.PolicyPub.Domain)
	assert.Len(t, fb.Records, 1)
	assert.Equal(t, "203.0.113.10", fb.Records[0].Row.SourceIP)
	assert.Equal(t, 42, fb.Records[0].Row.Count)
	assert.Equal(t, "pass", fb.Records[0].Row.PolicyEvaluated.DKIM)
}

func TestParseGzipped(t *testing.T) {
	t.Parallel()
	var buf bytes.Buffer
	gz := gzip.NewWriter(&buf)
	_, err := gz.Write([]byte(sampleReport))
	require.NoError(t, err)
	require.NoError(t, gz.Close())

	fb, err := dmarc.Parse(buf.Bytes())
	require.NoError(t, err)
	assert.Equal(t, "google.com", fb.ReportMetadata.OrgName)
	assert.Len(t, fb.Records, 1)
}

func TestParseInvalidXML(t *testing.T) {
	t.Parallel()
	_, err := dmarc.Parse([]byte("not xml"))
	require.Error(t, err)
}
