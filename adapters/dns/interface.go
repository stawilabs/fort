package dns

import "context"

// Record represents a DNS record to manage.
type Record struct {
	ID    string
	Name  string
	Type  string // TXT, CNAME, A, AAAA, MX
	Value string
	TTL   int
}

// Adapter defines the interface for managing DNS records.
// Implementations exist for Cloudflare, Route53, etc.
type Adapter interface {
	// CreateRecord publishes a new DNS record.
	CreateRecord(ctx context.Context, zone string, record Record) error

	// UpdateRecord modifies an existing DNS record.
	UpdateRecord(ctx context.Context, zone string, record Record) error

	// DeleteRecord removes a DNS record.
	DeleteRecord(ctx context.Context, zone string, recordID string) error

	// GetRecord retrieves a DNS record by name and type.
	GetRecord(ctx context.Context, zone, name, recordType string) (*Record, error)

	// ListZones returns all DNS zones managed by this adapter.
	ListZones(ctx context.Context) ([]string, error)
}
