package reputation

import "math"

// EMA computes an Exponential Moving Average.
type EMA struct {
	Alpha   float64 // smoothing factor (0-1), higher = more reactive
	Current float64
	count   int
}

// NewEMA creates an EMA with the given smoothing factor.
func NewEMA(alpha float64) *EMA {
	return &EMA{Alpha: alpha}
}

// Update adds a new value and returns the updated EMA.
func (e *EMA) Update(value float64) float64 {
	if e.count == 0 {
		e.Current = value
	} else {
		e.Current = e.Alpha*value + (1-e.Alpha)*e.Current
	}
	e.count++
	return e.Current
}

// Value returns the current EMA value.
func (e *EMA) Value() float64 {
	return e.Current
}

// DetectTrend compares a short-term and long-term EMA.
// Returns: "improving" if short > long, "degrading" if short < long, "stable" if within threshold.
func DetectTrend(shortTerm, longTerm float64, threshold float64) string {
	diff := shortTerm - longTerm
	if math.Abs(diff) < threshold {
		return "stable"
	}
	if diff > 0 {
		return "improving"
	}
	return "degrading"
}
