package repository

import (
	"context"

	"github.com/pitabwire/frame/v3/tenancy"
)

// SystemPrincipalService is the control plane's system principal. main.go
// allow-lists it for match-all access (frame.WithSystemPrincipalAllowGlobal)
// so cross-tenant background work keeps working in secure tenancy modes.
const SystemPrincipalService = "fort-control-plane"

// SystemScope elevates ctx to every tenant for process-local work that runs
// on behalf of no caller, such as the scheduler's periodic tasks.
func SystemScope(ctx context.Context, reason string) context.Context {
	return tenancy.WithSystemPrincipal(ctx, tenancy.SystemPrincipal{
		ServiceName: SystemPrincipalService,
		Reason:      reason,
		AllowGlobal: true,
	})
}
