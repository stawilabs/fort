package blocklist

import (
	"context"
	"fmt"
	"net"
	"strings"
)

// DefaultBlocklists is the list of commonly checked DNSBLs.
var DefaultBlocklists = []string{
	"zen.spamhaus.org",
	"b.barracudacentral.org",
	"bl.spamcop.net",
	"dnsbl.sorbs.net",
}

// CheckResult holds the result of checking an IP against a blocklist.
type CheckResult struct {
	IP        string
	Blocklist string
	Listed    bool
}

// CheckIP checks an IP address against the given blocklists.
// Uses DNS-based blocklist (DNSBL) lookup: reverse the IP, append the list domain, query A record.
func CheckIP(ctx context.Context, ip string, lists []string) ([]CheckResult, error) {
	if len(lists) == 0 {
		lists = DefaultBlocklists
	}

	reversed, err := reverseIP(ip)
	if err != nil {
		return nil, fmt.Errorf("reversing IP %s: %w", ip, err)
	}

	var results []CheckResult
	for _, list := range lists {
		result := CheckResult{IP: ip, Blocklist: list}
		query := fmt.Sprintf("%s.%s", reversed, list)

		r := &net.Resolver{}
		addrs, lookupErr := r.LookupHost(ctx, query)
		if lookupErr != nil {
			// DNS lookup failure = not listed
			result.Listed = false
		} else {
			result.Listed = len(addrs) > 0
		}
		results = append(results, result)
	}

	return results, nil
}

// IsListed returns true if any blocklist check shows the IP as listed.
func IsListed(results []CheckResult) bool {
	for _, r := range results {
		if r.Listed {
			return true
		}
	}
	return false
}

// ListedOn returns the names of blocklists where the IP is listed.
func ListedOn(results []CheckResult) []string {
	var listed []string
	for _, r := range results {
		if r.Listed {
			listed = append(listed, r.Blocklist)
		}
	}
	return listed
}

// reverseIP reverses an IPv4 address for DNSBL queries.
// e.g., "203.0.113.10" -> "10.113.0.203".
func reverseIP(ip string) (string, error) {
	parts := strings.Split(ip, ".")
	if len(parts) != 4 { //nolint:mnd // IPv4 has 4 octets
		return "", fmt.Errorf("invalid IPv4 address: %s", ip)
	}
	// Reverse the octets
	for i, j := 0, len(parts)-1; i < j; i, j = i+1, j-1 {
		parts[i], parts[j] = parts[j], parts[i]
	}
	return strings.Join(parts, "."), nil
}
