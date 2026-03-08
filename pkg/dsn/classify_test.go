package dsn_test

import (
	"testing"

	"github.com/stretchr/testify/assert"

	"github.com/antinvestor/stawi-email/pkg/dsn"
)

func TestClassify(t *testing.T) {
	t.Parallel()
	tests := []struct {
		code      string
		class     string
		retriable bool
	}{
		{"5.1.1", dsn.HardBounce, false},
		{"5.2.2", dsn.Quota, false},
		{"5.7.1", dsn.Policy, false},
		{"4.2.1", dsn.Quota, true},
		{"4.4.1", dsn.SoftBounce, true},
		{"4.7.1", dsn.Policy, true},
		{"2.0.0", "delivered", false},
		{"", dsn.Unknown, false},
	}
	for _, tt := range tests {
		c := dsn.Classify(tt.code)
		assert.Equal(t, tt.class, c.Class, "code: %s", tt.code)
		assert.Equal(t, tt.retriable, c.Retriable, "code: %s retriable", tt.code)
	}
}
