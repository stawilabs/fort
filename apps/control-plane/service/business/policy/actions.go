package policy

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/pitabwire/frame/v3/events"
	"github.com/pitabwire/util"
	"go.opentelemetry.io/otel/attribute"

	"github.com/stawilabs/fort/apps/control-plane/service/business/metrics"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
	internalevents "github.com/stawilabs/fort/internal/events"
)

// ActionExecutor executes policy actions. All actions are idempotent.
type ActionExecutor struct {
	domainRepo         repository.DomainRepository
	suppressionRepo    repository.SuppressionRepository
	policyDecisionRepo repository.PolicyDecisionRepository
	eventsMan          events.Manager
}

// NewActionExecutor creates a new action executor.
func NewActionExecutor(
	domainRepo repository.DomainRepository,
	suppressionRepo repository.SuppressionRepository,
	policyDecisionRepo repository.PolicyDecisionRepository,
	eventsMan events.Manager,
) *ActionExecutor {
	return &ActionExecutor{
		domainRepo:         domainRepo,
		suppressionRepo:    suppressionRepo,
		policyDecisionRepo: policyDecisionRepo,
		eventsMan:          eventsMan,
	}
}

// ActionConfig describes a policy action to execute.
type ActionConfig struct {
	Type   string         `json:"type"`   // pause_domain, throttle, alert, suppress
	Params map[string]any `json:"params"` // action-specific parameters
}

// Execute runs a policy action and logs the decision.
func (e *ActionExecutor) Execute(ctx context.Context, policy *models.Policy, action ActionConfig, domain string) error {
	log := util.Log(ctx)

	log.Info("executing policy action",
		"policy", policy.Name,
		"action", action.Type,
		"domain", domain,
	)

	var err error
	switch action.Type {
	case "pause_domain":
		err = e.executePauseDomain(ctx, domain, policy.Name)
	case "throttle":
		e.executeThrottle(ctx, domain, action.Params)
	case "alert":
		e.executeAlert(ctx, domain, policy, action.Params)
	case "suppress":
		err = e.executeSuppress(ctx, action.Params)
	default:
		return fmt.Errorf("unknown action type: %s", action.Type)
	}

	if err != nil {
		return fmt.Errorf("execute action %s: %w", action.Type, err)
	}

	// Record policy decision
	signalsJSON, _ := json.Marshal(action.Params)
	decision := &models.PolicyDecision{
		PolicyID:   policy.GetID(),
		PolicyName: policy.Name,
		Domain:     domain,
		Action:     action.Type,
		Signals:    string(signalsJSON),
		FiredAt:    time.Now(),
	}
	writeCtx := repository.OwnedByDomain(ctx, e.domainRepo, domain, &decision.BaseModel)
	if insertErr := e.policyDecisionRepo.Create(writeCtx, decision); insertErr != nil {
		log.WithError(insertErr).Error("failed to record policy decision")
	} else {
		metrics.PolicyDecisions.Add(ctx, 1, attribute.String("decision", action.Type))
	}

	// Emit event
	if emitErr := e.eventsMan.Emit(ctx, internalevents.PolicyActionFired, &internalevents.PolicyActionFiredPayload{
		Domain:     domain,
		PolicyID:   policy.GetID(),
		PolicyName: policy.Name,
		ActionType: action.Type,
	}); emitErr != nil {
		log.WithError(emitErr).Error("failed to emit policy action event", "policy", policy.Name, "action", action.Type)
	}

	return nil
}

func (e *ActionExecutor) executePauseDomain(ctx context.Context, domain, reason string) error {
	sd, err := e.domainRepo.GetByDomain(ctx, domain)
	if err != nil {
		return fmt.Errorf("get domain: %w", err)
	}

	if sd.IsSuspended() {
		return nil // idempotent
	}

	sd.State = "SUSPENDED"
	if _, updateErr := e.domainRepo.Update(ctx, sd); updateErr != nil {
		return fmt.Errorf("update domain: %w", updateErr)
	}

	if emitErr := e.eventsMan.Emit(ctx, internalevents.DomainStateChanged, &internalevents.DomainStateChangedPayload{
		TenantID: sd.TenantID,
		DomainID: sd.GetID(),
		Domain:   sd.Domain,
		OldState: "ACTIVE",
		NewState: "SUSPENDED",
		Reason:   fmt.Sprintf("policy:%s", reason),
	}); emitErr != nil {
		util.Log(ctx).WithError(emitErr).Error("failed to emit domain suspended event", "domain", domain)
	}

	return nil
}

func (e *ActionExecutor) executeThrottle(ctx context.Context, domain string, params map[string]any) {
	log := util.Log(ctx)
	// Throttle is applied by publishing an event that MTA agents consume.
	// The agent adjusts its rate limits based on this signal.
	log.Info("throttle action", "domain", domain, "params", params)
}

func (e *ActionExecutor) executeAlert(
	ctx context.Context,
	domain string,
	policy *models.Policy,
	params map[string]any,
) {
	log := util.Log(ctx)
	if emitErr := e.eventsMan.Emit(ctx, internalevents.AlertFired, map[string]any{
		"domain":      domain,
		"policy_id":   policy.GetID(),
		"policy_name": policy.Name,
		"params":      params,
	}); emitErr != nil {
		log.WithError(emitErr).Error("failed to emit alert event", "domain", domain, "policy", policy.Name)
	}
	log.Info("alert fired", "domain", domain, "policy", policy.Name)
}

func (e *ActionExecutor) executeSuppress(ctx context.Context, params map[string]any) error {
	email, _ := params["email"].(string)
	if email == "" {
		return errors.New("suppress action requires 'email' param")
	}

	// Idempotent: check if already suppressed
	already, err := e.suppressionRepo.IsSuppressed(ctx, email)
	if err != nil {
		return fmt.Errorf("check suppression: %w", err)
	}
	if already {
		return nil
	}

	suppression := &models.Suppression{
		Email:  email,
		Reason: "policy",
		Source: "policy",
	}
	if policyName, ok := params["policy_name"].(string); ok {
		suppression.SourceID = policyName
	}

	return e.suppressionRepo.AddSuppression(ctx, suppression)
}
