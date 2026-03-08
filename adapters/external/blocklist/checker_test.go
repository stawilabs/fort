package blocklist_test

import (
	"testing"

	"github.com/stretchr/testify/assert"

	"github.com/antinvestor/stawi-email/adapters/external/blocklist"
)

func TestIsListed(t *testing.T) {
	t.Parallel()
	assert.False(t, blocklist.IsListed(nil))
	assert.False(t, blocklist.IsListed([]blocklist.CheckResult{
		{Listed: false},
	}))
	assert.True(t, blocklist.IsListed([]blocklist.CheckResult{
		{Listed: false},
		{Listed: true, Blocklist: "zen.spamhaus.org"},
	}))
}

func TestListedOn(t *testing.T) {
	t.Parallel()
	results := []blocklist.CheckResult{
		{Listed: false, Blocklist: "a.com"},
		{Listed: true, Blocklist: "b.com"},
		{Listed: true, Blocklist: "c.com"},
	}
	listed := blocklist.ListedOn(results)
	assert.Equal(t, []string{"b.com", "c.com"}, listed)
}
