package cloudflare

import (
	"context"
	"fmt"

	cf "github.com/cloudflare/cloudflare-go"

	"github.com/antinvestor/stawi-email/adapters/dns"
)

// Adapter implements dns.Adapter using the Cloudflare API.
type Adapter struct {
	client *cf.API
}

// NewAdapter creates a Cloudflare DNS adapter with an API token.
func NewAdapter(apiToken string) (*Adapter, error) {
	client, err := cf.NewWithAPIToken(apiToken)
	if err != nil {
		return nil, fmt.Errorf("creating cloudflare client: %w", err)
	}
	return &Adapter{client: client}, nil
}

func (a *Adapter) CreateRecord(ctx context.Context, zone string, record dns.Record) error {
	zoneID, err := a.client.ZoneIDByName(zone)
	if err != nil {
		return fmt.Errorf("looking up zone %s: %w", zone, err)
	}

	rc := cf.ZoneIdentifier(zoneID)
	_, err = a.client.CreateDNSRecord(ctx, rc, cf.CreateDNSRecordParams{
		Type:    record.Type,
		Name:    record.Name,
		Content: record.Value,
		TTL:     record.TTL,
	})
	if err != nil {
		return fmt.Errorf("creating DNS record %s: %w", record.Name, err)
	}
	return nil
}

func (a *Adapter) UpdateRecord(ctx context.Context, zone string, record dns.Record) error {
	zoneID, err := a.client.ZoneIDByName(zone)
	if err != nil {
		return fmt.Errorf("looking up zone %s: %w", zone, err)
	}

	rc := cf.ZoneIdentifier(zoneID)
	_, err = a.client.UpdateDNSRecord(ctx, rc, cf.UpdateDNSRecordParams{
		ID:      record.ID,
		Type:    record.Type,
		Name:    record.Name,
		Content: record.Value,
		TTL:     record.TTL,
	})
	if err != nil {
		return fmt.Errorf("updating DNS record %s: %w", record.Name, err)
	}
	return nil
}

func (a *Adapter) DeleteRecord(ctx context.Context, zone string, recordID string) error {
	zoneID, err := a.client.ZoneIDByName(zone)
	if err != nil {
		return fmt.Errorf("looking up zone %s: %w", zone, err)
	}

	rc := cf.ZoneIdentifier(zoneID)
	err = a.client.DeleteDNSRecord(ctx, rc, recordID)
	if err != nil {
		return fmt.Errorf("deleting DNS record %s: %w", recordID, err)
	}
	return nil
}

func (a *Adapter) GetRecord(ctx context.Context, zone, name, recordType string) (*dns.Record, error) {
	zoneID, err := a.client.ZoneIDByName(zone)
	if err != nil {
		return nil, fmt.Errorf("looking up zone %s: %w", zone, err)
	}

	rc := cf.ZoneIdentifier(zoneID)
	records, _, err := a.client.ListDNSRecords(ctx, rc, cf.ListDNSRecordsParams{
		Name: name,
		Type: recordType,
	})
	if err != nil {
		return nil, fmt.Errorf("listing DNS records for %s: %w", name, err)
	}

	if len(records) == 0 {
		//nolint:nilnil // Missing DNS records are represented as a nil record with no error.
		return nil, nil
	}

	r := records[0]
	return &dns.Record{
		ID:    r.ID,
		Name:  r.Name,
		Type:  r.Type,
		Value: r.Content,
		TTL:   r.TTL,
	}, nil
}

func (a *Adapter) ListZones(ctx context.Context) ([]string, error) {
	zones, err := a.client.ListZones(ctx)
	if err != nil {
		return nil, fmt.Errorf("listing zones: %w", err)
	}

	var names []string
	for _, z := range zones {
		names = append(names, z.Name)
	}
	return names, nil
}

var _ dns.Adapter = (*Adapter)(nil)
