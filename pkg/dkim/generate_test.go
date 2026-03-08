package dkim_test

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/antinvestor/stawi-email/pkg/dkim"
)

func TestGenerateRSA2048(t *testing.T) {
	t.Parallel()
	kp, err := dkim.GenerateRSA2048()
	require.NoError(t, err)
	assert.NotEmpty(t, kp.Selector)
	assert.NotEmpty(t, kp.PublicKeyBase64)
	assert.NotEmpty(t, kp.PrivateKeyDER)
	assert.Contains(t, kp.Selector, "s20")
}

func TestGenerateSelector(t *testing.T) {
	t.Parallel()
	s := dkim.GenerateSelector()
	assert.Len(t, s, 9) // s + 8 digits
	assert.Equal(t, "s", s[:1])
}

func TestFormatDNSName(t *testing.T) {
	t.Parallel()
	name := dkim.FormatDNSName("s20260218", "example.com")
	assert.Equal(t, "s20260218._domainkey.example.com", name)
}

func TestFormatDNSValue(t *testing.T) {
	t.Parallel()
	value := dkim.FormatDNSValue("rsa", "ABC123")
	assert.Equal(t, "v=DKIM1; k=rsa; p=ABC123", value)
}
