package spf_test

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/antinvestor/stawi-email/pkg/spf"
)

func TestCompose(t *testing.T) {
	t.Parallel()
	result := spf.Compose(spf.ComposerInput{
		Domain:   "example.com",
		IPPools:  []string{"203.0.113.0/24", "2001:db8::/32"},
		Includes: []string{"_spf.google.com"},
	})
	assert.Equal(t, "v=spf1 ip4:203.0.113.0/24 ip6:2001:db8::/32 include:_spf.google.com ~all", result)
}

func TestComposeEmpty(t *testing.T) {
	t.Parallel()
	result := spf.Compose(spf.ComposerInput{Domain: "example.com"})
	assert.Equal(t, "v=spf1 ~all", result)
}

func TestCountLookups(t *testing.T) {
	t.Parallel()
	tests := []struct {
		record   string
		expected int
	}{
		{"v=spf1 ip4:1.2.3.4 ~all", 0},
		{"v=spf1 include:_spf.google.com ~all", 1},
		{"v=spf1 include:a.com include:b.com include:c.com mx a ~all", 5},
		{"v=spf1 redirect=_spf.example.com", 1},
	}
	for _, tt := range tests {
		assert.Equal(t, tt.expected, spf.CountLookups(tt.record), "record: %s", tt.record)
	}
}

func TestValidate(t *testing.T) {
	t.Parallel()
	err := spf.Validate("v=spf1 ip4:1.2.3.4 include:a.com ~all")
	require.NoError(t, err)

	// Build a record with 11 includes
	record := "v=spf1 include:a include:b include:c include:d include:e include:f include:g include:h include:i include:j include:k ~all"
	err = spf.Validate(record)
	require.Error(t, err)
	assert.Contains(t, err.Error(), "exceeds maximum")
}
