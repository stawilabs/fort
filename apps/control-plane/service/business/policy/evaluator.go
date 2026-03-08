package policy

import (
	"errors"
	"fmt"
	"strings"
)

// Condition represents a policy condition node.
// Conditions can be leaf nodes (field/operator/value) or composite (AND/OR with children).
type Condition struct {
	Type     string      `json:"type"`               // "and", "or", "leaf"
	Field    string      `json:"field,omitempty"`    // for leaf: "bounce_rate", "complaint_rate", etc.
	Operator string      `json:"operator,omitempty"` // for leaf: "gt", "lt", "gte", "lte", "eq", "neq", "in", "contains"
	Value    any         `json:"value,omitempty"`    // for leaf: comparison value
	Children []Condition `json:"children,omitempty"` // for and/or: child conditions
}

// SignalMap holds the current signals for condition evaluation.
type SignalMap map[string]any

// EvaluateCondition evaluates a condition tree against the given signals.
// Returns true if the condition is met.
func EvaluateCondition(cond Condition, signals SignalMap) (bool, error) {
	switch strings.ToLower(cond.Type) {
	case "and":
		return evaluateAND(cond.Children, signals)
	case "or":
		return evaluateOR(cond.Children, signals)
	case "leaf", "":
		return evaluateLeaf(cond, signals)
	default:
		return false, fmt.Errorf("unknown condition type: %s", cond.Type)
	}
}

func evaluateAND(children []Condition, signals SignalMap) (bool, error) {
	if len(children) == 0 {
		return true, nil
	}
	for _, child := range children {
		result, err := EvaluateCondition(child, signals)
		if err != nil {
			return false, err
		}
		if !result {
			return false, nil
		}
	}
	return true, nil
}

func evaluateOR(children []Condition, signals SignalMap) (bool, error) {
	if len(children) == 0 {
		return false, nil
	}
	for _, child := range children {
		result, err := EvaluateCondition(child, signals)
		if err != nil {
			return false, err
		}
		if result {
			return true, nil
		}
	}
	return false, nil
}

func evaluateLeaf(cond Condition, signals SignalMap) (bool, error) {
	if cond.Field == "" || cond.Operator == "" {
		return false, errors.New("leaf condition requires field and operator")
	}

	actual, ok := signals[cond.Field]
	if !ok {
		return false, nil // missing signal = condition not met
	}

	return compareValues(actual, cond.Operator, cond.Value)
}

func compareValues(actual any, operator string, expected any) (bool, error) {
	// Numeric comparison
	actualNum, actualOk := toFloat64(actual)
	expectedNum, expectedOk := toFloat64(expected)

	if actualOk && expectedOk {
		switch operator {
		case "gt":
			return actualNum > expectedNum, nil
		case "lt":
			return actualNum < expectedNum, nil
		case "gte":
			return actualNum >= expectedNum, nil
		case "lte":
			return actualNum <= expectedNum, nil
		case "eq":
			return actualNum == expectedNum, nil
		case "neq":
			return actualNum != expectedNum, nil
		}
	}

	// String comparison
	actualStr := fmt.Sprintf("%v", actual)
	expectedStr := fmt.Sprintf("%v", expected)

	switch operator {
	case "eq":
		return actualStr == expectedStr, nil
	case "neq":
		return actualStr != expectedStr, nil
	case "contains":
		return strings.Contains(actualStr, expectedStr), nil
	case "in":
		if expectedSlice, ok := expected.([]any); ok {
			for _, v := range expectedSlice {
				if fmt.Sprintf("%v", v) == actualStr {
					return true, nil
				}
			}
			return false, nil
		}
		return false, errors.New("'in' operator requires array value")
	default:
		return false, fmt.Errorf("unknown operator: %s", operator)
	}
}

func toFloat64(v any) (float64, bool) {
	switch n := v.(type) {
	case float64:
		return n, true
	case float32:
		return float64(n), true
	case int:
		return float64(n), true
	case int64:
		return float64(n), true
	case int32:
		return float64(n), true
	default:
		return 0, false
	}
}
