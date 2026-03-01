package tests

import (
	"context"
	"testing"
)

// TestContext returns a context suitable for tests.
func TestContext(t *testing.T) context.Context {
	t.Helper()
	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	return ctx
}
