package events

import (
	"context"
	"errors"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/identity"
	internalevents "github.com/antinvestor/stawi-email/internal/events"
)

// DKIMRotationNeeded triggers DKIM key rotation when needed.
type DKIMRotationNeeded struct {
	dkimManager *identity.DKIMManager
}

func NewDKIMRotationNeeded(dkimManager *identity.DKIMManager) *DKIMRotationNeeded {
	return &DKIMRotationNeeded{dkimManager: dkimManager}
}

func (e *DKIMRotationNeeded) Name() string {
	return internalevents.DKIMRotationNeeded
}

func (e *DKIMRotationNeeded) PayloadType() any {
	return &internalevents.DKIMRotationNeededPayload{}
}

func (e *DKIMRotationNeeded) Validate(_ context.Context, payload any) error {
	p, ok := payload.(*internalevents.DKIMRotationNeededPayload)
	if !ok {
		return errors.New("invalid payload type: expected *DKIMRotationNeededPayload")
	}
	if p.DomainID == "" {
		return errors.New("domain_id is required")
	}
	return nil
}

func (e *DKIMRotationNeeded) Execute(ctx context.Context, payload any) error {
	p, ok := payload.(*internalevents.DKIMRotationNeededPayload)
	if !ok {
		return errors.New("invalid payload type: expected *DKIMRotationNeededPayload")
	}
	log := util.Log(ctx)

	log.Info("initiating DKIM key rotation",
		"domain_id", p.DomainID, "domain", p.Domain,
		"selector", p.Selector, "reason", p.Reason)

	newKey, err := e.dkimManager.RotateKey(ctx, p.DomainID)
	if err != nil {
		log.WithError(err).Error("DKIM rotation failed", "domain_id", p.DomainID)
		return err
	}

	log.Info("DKIM rotation initiated",
		"domain_id", p.DomainID, "new_selector", newKey.Selector)

	return nil
}
