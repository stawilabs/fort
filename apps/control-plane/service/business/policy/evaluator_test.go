package policy

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestEvaluateCondition_Leaf(t *testing.T) {
	signals := SignalMap{
		"bounce_rate":    0.05,
		"complaint_rate": 0.002,
		"band":           "poor",
	}

	tests := []struct {
		name    string
		cond    Condition
		want    bool
		wantErr bool
	}{
		{
			name: "gt true",
			cond: Condition{Type: "leaf", Field: "bounce_rate", Operator: "gt", Value: 0.03},
			want: true,
		},
		{
			name: "gt false",
			cond: Condition{Type: "leaf", Field: "bounce_rate", Operator: "gt", Value: 0.10},
			want: false,
		},
		{
			name: "lt true",
			cond: Condition{Type: "leaf", Field: "complaint_rate", Operator: "lt", Value: 0.01},
			want: true,
		},
		{
			name: "eq string",
			cond: Condition{Type: "leaf", Field: "band", Operator: "eq", Value: "poor"},
			want: true,
		},
		{
			name: "neq string",
			cond: Condition{Type: "leaf", Field: "band", Operator: "neq", Value: "good"},
			want: true,
		},
		{
			name: "missing field",
			cond: Condition{Type: "leaf", Field: "nonexistent", Operator: "gt", Value: 0.0},
			want: false,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := EvaluateCondition(tt.cond, signals)
			if tt.wantErr {
				require.Error(t, err)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tt.want, got)
		})
	}
}

func TestEvaluateCondition_Composite(t *testing.T) {
	signals := SignalMap{
		"bounce_rate":    0.05,
		"complaint_rate": 0.002,
	}

	// AND: both conditions must be true
	andCond := Condition{
		Type: "and",
		Children: []Condition{
			{Type: "leaf", Field: "bounce_rate", Operator: "gt", Value: 0.03},
			{Type: "leaf", Field: "complaint_rate", Operator: "lt", Value: 0.01},
		},
	}
	result, err := EvaluateCondition(andCond, signals)
	require.NoError(t, err)
	assert.True(t, result)

	// AND: one condition fails
	andFailCond := Condition{
		Type: "and",
		Children: []Condition{
			{Type: "leaf", Field: "bounce_rate", Operator: "gt", Value: 0.03},
			{Type: "leaf", Field: "complaint_rate", Operator: "gt", Value: 0.01},
		},
	}
	result, err = EvaluateCondition(andFailCond, signals)
	require.NoError(t, err)
	assert.False(t, result)

	// OR: one condition true is enough
	orCond := Condition{
		Type: "or",
		Children: []Condition{
			{Type: "leaf", Field: "bounce_rate", Operator: "gt", Value: 0.10},
			{Type: "leaf", Field: "complaint_rate", Operator: "lt", Value: 0.01},
		},
	}
	result, err = EvaluateCondition(orCond, signals)
	require.NoError(t, err)
	assert.True(t, result)
}
