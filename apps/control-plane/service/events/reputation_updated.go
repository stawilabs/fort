package events

import (
	"context"
	"errors"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/policy"
	internalevents "github.com/antinvestor/stawi-email/internal/events"
)

// ReputationUpdated triggers policy evaluation when a reputation score changes.
type ReputationUpdated struct {
	policyManager *policy.Manager
}

func NewReputationUpdated(policyManager *policy.Manager) *ReputationUpdated {
	return &ReputationUpdated{policyManager: policyManager}
}

func (e *ReputationUpdated) Name() string {
	return internalevents.ReputationUpdated
}

func (e *ReputationUpdated) PayloadType() any {
	return &internalevents.ReputationUpdatedPayload{}
}

func (e *ReputationUpdated) Validate(_ context.Context, payload any) error {
	p, ok := payload.(*internalevents.ReputationUpdatedPayload)
	if !ok {
		return errors.New("invalid payload type: expected *ReputationUpdatedPayload")
	}
	if p.Domain == "" {
		return errors.New("domain is required")
	}
	return nil
}

func (e *ReputationUpdated) Execute(ctx context.Context, payload any) error {
	p, ok := payload.(*internalevents.ReputationUpdatedPayload)
	if !ok {
		return errors.New("invalid payload type: expected *ReputationUpdatedPayload")
	}
	log := util.Log(ctx)

	log.Info("reputation updated, evaluating policies",
		"domain", p.Domain, "old_score", p.OldScore, "new_score", p.NewScore, "band", p.Band)

	if err := e.policyManager.EvaluateForDomain(ctx, p.TenantID, p.Domain); err != nil {
		log.WithError(err).Error("policy evaluation failed after reputation update", "domain", p.Domain)
		return err
	}

	return nil
}
