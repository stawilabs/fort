package reputation_test

import (
	"testing"

	"github.com/stretchr/testify/assert"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/reputation"
)

func TestEMA_Update(t *testing.T) {
	ema := reputation.NewEMA(0.3)

	// First value becomes the initial EMA
	assert.InDelta(t, 100.0, ema.Update(100), 0.01)

	// Subsequent values are smoothed
	v := ema.Update(110)
	assert.InDelta(t, 103.0, v, 0.01) // 0.3*110 + 0.7*100 = 103

	v = ema.Update(105)
	assert.InDelta(t, 103.6, v, 0.01) // 0.3*105 + 0.7*103 = 103.6
}

func TestDetectTrend(t *testing.T) {
	tests := []struct {
		name      string
		shortTerm float64
		longTerm  float64
		threshold float64
		want      string
	}{
		{"improving", 0.95, 0.90, 0.01, "improving"},
		{"degrading", 0.85, 0.90, 0.01, "degrading"},
		{"stable", 0.905, 0.90, 0.01, "stable"},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := reputation.DetectTrend(tt.shortTerm, tt.longTerm, tt.threshold)
			assert.Equal(t, tt.want, got)
		})
	}
}
