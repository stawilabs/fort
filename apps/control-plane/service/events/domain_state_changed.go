package events

import (
	"context"
	"errors"

	"github.com/pitabwire/util"

	internalevents "github.com/antinvestor/stawi-email/internal/events"
)

// DomainStateChanged notifies agents when a domain state changes.
type DomainStateChanged struct{}

func NewDomainStateChanged() *DomainStateChanged {
	return &DomainStateChanged{}
}

func (e *DomainStateChanged) Name() string {
	return internalevents.DomainStateChanged
}

func (e *DomainStateChanged) PayloadType() any {
	return &internalevents.DomainStateChangedPayload{}
}

func (e *DomainStateChanged) Validate(_ context.Context, payload any) error {
	p, ok := payload.(*internalevents.DomainStateChangedPayload)
	if !ok {
		return errors.New("invalid payload type: expected *DomainStateChangedPayload")
	}
	if p.DomainID == "" || p.Domain == "" {
		return errors.New("domain_id and domain are required")
	}
	return nil
}

func (e *DomainStateChanged) Execute(ctx context.Context, payload any) error {
	p, ok := payload.(*internalevents.DomainStateChangedPayload)
	if !ok {
		return errors.New("invalid payload type: expected *DomainStateChangedPayload")
	}
	log := util.Log(ctx)

	log.Info("domain state changed",
		"domain", p.Domain,
		"old_state", p.OldState,
		"new_state", p.NewState,
		"reason", p.Reason,
	)

	// MTA agents will be notified via NATS pub/sub when they subscribe
	// to domain state change events. The event emission itself handles distribution.
	return nil
}
