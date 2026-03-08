package isp_test

import (
	"testing"

	"github.com/stretchr/testify/assert"

	"github.com/antinvestor/stawi-email/pkg/isp"
)

func TestClassify(t *testing.T) {
	t.Parallel()
	tests := []struct {
		domain   string
		expected string
	}{
		{"gmail.com", isp.Gmail},
		{"GMAIL.COM", isp.Gmail},
		{"googlemail.com", isp.Gmail},
		{"outlook.com", isp.Outlook},
		{"hotmail.com", isp.Outlook},
		{"live.com", isp.Outlook},
		{"yahoo.com", isp.Yahoo},
		{"aol.com", isp.Yahoo},
		{"company.com", isp.Other},
		{"", isp.Other},
		{"  gmail.com  ", isp.Gmail},
	}
	for _, tt := range tests {
		assert.Equal(t, tt.expected, isp.Classify(tt.domain), "domain: %s", tt.domain)
	}
}

func TestAll(t *testing.T) {
	t.Parallel()
	all := isp.All()
	assert.Len(t, all, 4)
	assert.Contains(t, all, isp.Gmail)
	assert.Contains(t, all, isp.Other)
}
