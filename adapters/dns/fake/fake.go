package fake

import (
	"context"
	"fmt"
	"sync"

	"github.com/antinvestor/stawi-email/adapters/dns"
)

// Adapter is an in-memory DNS adapter for testing.
type Adapter struct {
	mu      sync.RWMutex
	records map[string]map[string]dns.Record // zone -> name+type -> record
	calls   []Call
	zones   []string
}

// Call records a method invocation for test assertions.
type Call struct {
	Method string
	Zone   string
	Record dns.Record
}

// NewAdapter creates a test DNS adapter.
func NewAdapter(zones ...string) *Adapter {
	return &Adapter{
		records: make(map[string]map[string]dns.Record),
		zones:   zones,
	}
}

func (a *Adapter) recordKey(name, recordType string) string {
	return name + ":" + recordType
}

func (a *Adapter) CreateRecord(_ context.Context, zone string, record dns.Record) error {
	a.mu.Lock()
	defer a.mu.Unlock()

	a.calls = append(a.calls, Call{Method: "CreateRecord", Zone: zone, Record: record})

	if a.records[zone] == nil {
		a.records[zone] = make(map[string]dns.Record)
	}
	key := a.recordKey(record.Name, record.Type)
	a.records[zone][key] = record
	return nil
}

func (a *Adapter) UpdateRecord(_ context.Context, zone string, record dns.Record) error {
	a.mu.Lock()
	defer a.mu.Unlock()

	a.calls = append(a.calls, Call{Method: "UpdateRecord", Zone: zone, Record: record})

	if a.records[zone] == nil {
		return fmt.Errorf("zone %s not found", zone)
	}
	key := a.recordKey(record.Name, record.Type)
	a.records[zone][key] = record
	return nil
}

func (a *Adapter) DeleteRecord(_ context.Context, zone string, recordID string) error {
	a.mu.Lock()
	defer a.mu.Unlock()

	a.calls = append(a.calls, Call{Method: "DeleteRecord", Zone: zone})

	if a.records[zone] != nil {
		delete(a.records[zone], recordID)
	}
	return nil
}

func (a *Adapter) GetRecord(_ context.Context, zone, name, recordType string) (*dns.Record, error) {
	a.mu.RLock()
	defer a.mu.RUnlock()

	if zoneRecords, ok := a.records[zone]; ok {
		key := a.recordKey(name, recordType)
		if record, exists := zoneRecords[key]; exists {
			return &record, nil
		}
	}
	//nolint:nilnil // Missing DNS records are represented as a nil record with no error.
	return nil, nil
}

func (a *Adapter) ListZones(_ context.Context) ([]string, error) {
	return a.zones, nil
}

// Calls returns all recorded calls for test assertions.
func (a *Adapter) Calls() []Call {
	a.mu.RLock()
	defer a.mu.RUnlock()
	result := make([]Call, len(a.calls))
	copy(result, a.calls)
	return result
}

// Reset clears all records and calls.
func (a *Adapter) Reset() {
	a.mu.Lock()
	defer a.mu.Unlock()
	a.records = make(map[string]map[string]dns.Record)
	a.calls = nil
}

// Verify the fake implements the interface.
var _ dns.Adapter = (*Adapter)(nil)
