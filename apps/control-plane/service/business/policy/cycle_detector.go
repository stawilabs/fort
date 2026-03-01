package policy

import (
	"sync"
	"time"
)

// CycleDetector detects when a policy fires too frequently,
// indicating a potential feedback loop (e.g., policy fires → state change → triggers same policy).
type CycleDetector struct {
	mu        sync.Mutex
	firings   map[string][]time.Time
	maxHits   int
	window    time.Duration
}

// NewCycleDetector creates a detector that flags >maxHits firings within window.
func NewCycleDetector(maxHits int, window time.Duration) *CycleDetector {
	return &CycleDetector{
		firings: make(map[string][]time.Time),
		maxHits: maxHits,
		window:  window,
	}
}

// Record records a policy firing and returns true if a cycle is detected.
func (d *CycleDetector) Record(policyID string) bool {
	d.mu.Lock()
	defer d.mu.Unlock()

	now := time.Now()
	cutoff := now.Add(-d.window)

	// Clean old entries
	var recent []time.Time
	for _, t := range d.firings[policyID] {
		if t.After(cutoff) {
			recent = append(recent, t)
		}
	}

	recent = append(recent, now)
	d.firings[policyID] = recent

	return len(recent) > d.maxHits
}

// Reset clears all recorded firings.
func (d *CycleDetector) Reset() {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.firings = make(map[string][]time.Time)
}
