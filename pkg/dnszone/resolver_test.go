//nolint:testpackage,nilnil // The fake adapter models the DNS adapter contract and keeps tests colocated with helpers.
package dnszone

import (
	"context"
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/antinvestor/stawi-email/adapters/dns"
)

type fakeAdapter struct {
	zones []string
}

func (f fakeAdapter) CreateRecord(context.Context, string, dns.Record) error { return nil }
func (f fakeAdapter) UpdateRecord(context.Context, string, dns.Record) error { return nil }
func (f fakeAdapter) DeleteRecord(context.Context, string, string) error     { return nil }
func (f fakeAdapter) GetRecord(context.Context, string, string, string) (*dns.Record, error) {
	return nil, nil
}
func (f fakeAdapter) ListZones(context.Context) ([]string, error) { return f.zones, nil }

func TestResolve(t *testing.T) {
	t.Run("prefers longest matching zone", func(t *testing.T) {
		zone, err := Resolve(
			context.Background(),
			fakeAdapter{zones: []string{"example.com", "mail.example.com"}},
			"",
			"tenant.mail.example.com",
		)
		require.NoError(t, err)
		require.Equal(t, "mail.example.com", zone)
	})

	t.Run("falls back to configured zone when adapter cannot enumerate", func(t *testing.T) {
		zone, err := Resolve(context.Background(), fakeAdapter{}, "example.com", "tenant.other.example.net")
		require.NoError(t, err)
		require.Equal(t, "example.com", zone)
	})
}
