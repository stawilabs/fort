package spf

import (
	"fmt"
	"strings"
)

const maxLookups = 10

// ComposerInput holds the parameters for building an SPF record.
type ComposerInput struct {
	Domain   string
	IPPools  []string // IP addresses or CIDR ranges
	Includes []string // include:domain.com entries
}

// Compose builds an SPF TXT record value.
func Compose(input ComposerInput) string {
	var parts []string
	parts = append(parts, "v=spf1")

	for _, ip := range input.IPPools {
		if strings.Contains(ip, ":") {
			parts = append(parts, fmt.Sprintf("ip6:%s", ip))
		} else {
			parts = append(parts, fmt.Sprintf("ip4:%s", ip))
		}
	}

	for _, inc := range input.Includes {
		parts = append(parts, fmt.Sprintf("include:%s", inc))
	}

	parts = append(parts, "~all")
	return strings.Join(parts, " ")
}

// CountLookups counts the DNS lookups in an SPF record.
// Each include, a, mx, redirect, and exists counts as one lookup.
// ip4/ip6 do NOT count.
func CountLookups(record string) int {
	count := 0
	parts := strings.Fields(record)
	for _, part := range parts {
		lower := strings.ToLower(part)
		switch {
		case strings.HasPrefix(lower, "include:"):
			count++
		case strings.HasPrefix(lower, "a:"), lower == "a":
			count++
		case strings.HasPrefix(lower, "mx:"), lower == "mx":
			count++
		case strings.HasPrefix(lower, "redirect="):
			count++
		case strings.HasPrefix(lower, "exists:"):
			count++
		case strings.HasPrefix(lower, "ptr"):
			count++
		}
	}
	return count
}

// Validate checks if an SPF record exceeds the 10-lookup limit.
func Validate(record string) error {
	lookups := CountLookups(record)
	if lookups > maxLookups {
		return fmt.Errorf("SPF record has %d lookups, exceeds maximum of %d", lookups, maxLookups)
	}
	return nil
}
