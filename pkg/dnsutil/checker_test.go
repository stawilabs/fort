package dnsutil_test

import (
	"testing"

	"github.com/stretchr/testify/assert"

	"github.com/antinvestor/stawi-email/pkg/dnsutil"
)

func TestAllPropagated(t *testing.T) {
	t.Parallel()
	assert.False(t, dnsutil.AllPropagated(nil))
	assert.False(t, dnsutil.AllPropagated([]dnsutil.PropagationResult{}))
	assert.True(t, dnsutil.AllPropagated([]dnsutil.PropagationResult{
		{Propagated: true},
		{Propagated: true},
	}))
	assert.False(t, dnsutil.AllPropagated([]dnsutil.PropagationResult{
		{Propagated: true},
		{Propagated: false},
	}))
}

func TestFormatCheckReport(t *testing.T) {
	t.Parallel()
	results := []dnsutil.PropagationResult{
		{FQDN: "test.example.com", Resolver: "8.8.8.8:53", Propagated: true, Actual: []string{"v=spf1 ~all"}},
		{FQDN: "test.example.com", Resolver: "1.1.1.1:53", Propagated: false, Actual: nil},
	}
	report := dnsutil.FormatCheckReport(results)
	assert.Contains(t, report, "[OK]")
	assert.Contains(t, report, "[FAIL]")
}
