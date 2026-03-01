package dnsutil

import (
	"context"
	"fmt"
	"net"
	"strings"
	"time"
)

const (
	defaultTimeout = 5 * time.Second
	defaultRetries = 3
)

// PropagationResult holds the result of a DNS propagation check.
type PropagationResult struct {
	FQDN       string
	Expected   string
	Propagated bool
	Actual     []string
	Resolver   string
}

// CheckPropagation verifies that a DNS record has propagated to the given resolvers.
// It checks TXT records at the FQDN and looks for the expected value.
func CheckPropagation(ctx context.Context, fqdn, expected string, resolvers []string) ([]PropagationResult, error) {
	if len(resolvers) == 0 {
		resolvers = []string{"8.8.8.8:53", "1.1.1.1:53"}
	}

	var results []PropagationResult

	for _, resolver := range resolvers {
		result := PropagationResult{
			FQDN:     fqdn,
			Expected: expected,
			Resolver: resolver,
		}

		r := &net.Resolver{
			PreferGo: true,
			Dial: func(ctx context.Context, network, _ string) (net.Conn, error) {
				d := net.Dialer{Timeout: defaultTimeout}
				return d.DialContext(ctx, network, resolver)
			},
		}

		var records []string
		var err error
		for range defaultRetries {
			records, err = r.LookupTXT(ctx, fqdn)
			if err == nil {
				break
			}
			select {
			case <-ctx.Done():
				return nil, ctx.Err()
			case <-time.After(time.Second):
			}
		}

		if err != nil {
			result.Actual = nil
			result.Propagated = false
			results = append(results, result)
			continue
		}

		result.Actual = records
		for _, record := range records {
			if strings.Contains(record, expected) {
				result.Propagated = true
				break
			}
		}
		results = append(results, result)
	}

	return results, nil
}

// AllPropagated returns true if all results show the record has propagated.
func AllPropagated(results []PropagationResult) bool {
	if len(results) == 0 {
		return false
	}
	for _, r := range results {
		if !r.Propagated {
			return false
		}
	}
	return true
}

// FormatCheckReport produces a human-readable propagation check report.
func FormatCheckReport(results []PropagationResult) string {
	var sb strings.Builder
	for _, r := range results {
		status := "FAIL"
		if r.Propagated {
			status = "OK"
		}
		fmt.Fprintf(&sb, "[%s] %s via %s (found: %v)\n", status, r.FQDN, r.Resolver, r.Actual)
	}
	return sb.String()
}
