package dnszone

import (
	"context"
	"errors"
	"fmt"
	"strings"

	"github.com/antinvestor/stawi-email/adapters/dns"
)

// Resolve returns the DNS zone that should own records for the given fqdn.
// If configuredZone is set and matches the fqdn, it is preferred.
// Otherwise the adapter's zones are searched and the longest suffix match wins.
func Resolve(ctx context.Context, adapter dns.Adapter, configuredZone, fqdn string) (string, error) {
	trimmedFQDN := strings.TrimSuffix(strings.ToLower(strings.TrimSpace(fqdn)), ".")
	trimmedZone := strings.TrimSuffix(strings.ToLower(strings.TrimSpace(configuredZone)), ".")

	if trimmedZone != "" && zoneMatches(trimmedFQDN, trimmedZone) {
		return trimmedZone, nil
	}

	if adapter == nil {
		return "", errors.New("dns adapter not configured")
	}

	zones, err := adapter.ListZones(ctx)
	if err != nil {
		return "", fmt.Errorf("list zones: %w", err)
	}
	if len(zones) == 0 && trimmedZone != "" {
		return trimmedZone, nil
	}

	best := ""
	for _, zone := range zones {
		candidate := strings.TrimSuffix(strings.ToLower(strings.TrimSpace(zone)), ".")
		if !zoneMatches(trimmedFQDN, candidate) {
			continue
		}
		if len(candidate) > len(best) {
			best = candidate
		}
	}

	if best == "" {
		return "", fmt.Errorf("no DNS zone found for %s", fqdn)
	}

	return best, nil
}

func zoneMatches(fqdn, zone string) bool {
	if fqdn == zone {
		return true
	}
	return strings.HasSuffix(fqdn, "."+zone)
}
