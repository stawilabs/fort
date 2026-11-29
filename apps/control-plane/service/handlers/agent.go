package handlers

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"time"

	"connectrpc.com/connect/v2"
	"github.com/pitabwire/frame/v3/security"
	"github.com/pitabwire/util"
	"google.golang.org/protobuf/types/known/timestamppb"

	deliverabilityv1 "github.com/stawilabs/fort/gen/go/deliverability/v1"
	"github.com/stawilabs/fort/gen/go/deliverability/v1/deliverabilityv1connect"

	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
)

// AgentIdentity says which callers are MTA agents.
type AgentIdentity struct {
	// ServiceNames are the accepted service_name claims (AGENT_SERVICE_NAMES).
	ServiceNames []string
	// ProfileIDs, when set, also pin the caller's profile to these agent
	// service accounts (AGENT_PROFILE_IDS), so a tenant-created client that
	// reuses the agent's service name is refused.
	ProfileIDs []string
	// Insecure disables the check when the control plane runs without
	// authentication (ALLOW_INSECURE, development only).
	Insecure bool
}

// AgentServer implements the AgentService Connect RPC handler.
// This is the API used by MTA agents (Postfix, Haraka) to interact with the control plane.
//
// Only agent identities may call it: ReportDelivery writes telemetry as the
// owner of whatever sending domain it names, and PolicyCheck / GetRouting
// reveal other tenants' domain state.
type AgentServer struct {
	deliverabilityv1connect.UnimplementedAgentServiceHandler

	identity     AgentIdentity
	serviceNames map[string]struct{}
	profileIDs   map[string]struct{}

	nodeRepo          repository.MTANodeRepository
	domainRepo        repository.DomainRepository
	suppressRepo      repository.SuppressionRepository
	deliveryEventRepo repository.DeliveryEventRepository
	ipRepo            repository.IPAddressRepository
	warmupRepo        repository.WarmupPlanRepository
}

// NewAgentServer creates a new agent handler.
// transportSMTP is the delivery transport label reported to agents.
const transportSMTP = "smtp"

func NewAgentServer(
	nodeRepo repository.MTANodeRepository,
	domainRepo repository.DomainRepository,
	suppressRepo repository.SuppressionRepository,
	deliveryEventRepo repository.DeliveryEventRepository,
	ipRepo repository.IPAddressRepository,
	warmupRepo repository.WarmupPlanRepository,
	identity AgentIdentity,
) *AgentServer {
	return &AgentServer{
		identity:          identity,
		serviceNames:      toSet(identity.ServiceNames),
		profileIDs:        toSet(identity.ProfileIDs),
		nodeRepo:          nodeRepo,
		domainRepo:        domainRepo,
		suppressRepo:      suppressRepo,
		deliveryEventRepo: deliveryEventRepo,
		ipRepo:            ipRepo,
		warmupRepo:        warmupRepo,
	}
}

func toSet(values []string) map[string]struct{} {
	set := make(map[string]struct{}, len(values))
	for _, v := range values {
		if v = strings.TrimSpace(v); v != "" {
			set[v] = struct{}{}
		}
	}
	return set
}

// authoriseAgent admits only agent identities.
func (s *AgentServer) authoriseAgent(ctx context.Context) error {
	if s.identity.Insecure {
		return nil
	}
	claims := security.ClaimsFromContext(ctx)
	if claims == nil {
		return connect.NewError(connect.CodeUnauthenticated, "authentication required")
	}
	_, nameOK := s.serviceNames[claims.GetServiceName()]
	profileOK := true
	if len(s.profileIDs) > 0 {
		_, profileOK = s.profileIDs[claims.GetProfileID()]
	}
	if !nameOK || !profileOK {
		util.Log(ctx).Warn("AgentService call from a non-agent identity",
			"service_name", claims.GetServiceName(), "profile_id", claims.GetProfileID())
		return connect.NewError(connect.CodePermissionDenied, "caller is not an MTA agent")
	}
	return nil
}

// PolicyCheck performs a real-time policy check for message sending.
// Called by the Postfix policy server before accepting a message.
// CRITICAL: Returns "DUNNO" on any error (graceful degradation — mail must not stop).
func (s *AgentServer) PolicyCheck(ctx context.Context,
	req *deliverabilityv1.PolicyCheckRequest,
) (*deliverabilityv1.PolicyCheckResponse, error) {
	if err := s.authoriseAgent(ctx); err != nil {
		return nil, err
	}
	log := util.Log(ctx)

	sender := req.GetSender()
	recipient := req.GetRecipient()

	// Check suppression
	suppressed, err := s.suppressRepo.IsSuppressed(ctx, recipient)
	if err != nil {
		log.WithError(err).Warn("suppression check failed, allowing", "recipient", recipient)
		return permitResponse("suppression_check_error"), nil
	}
	if suppressed {
		return &deliverabilityv1.PolicyCheckResponse{
			Action: "REJECT",
			Reason: "recipient is suppressed",
		}, nil
	}

	// Check domain state
	senderDomain := extractDomainFromEmail(sender)
	if senderDomain != "" {
		domain, domainErr := s.domainRepo.GetByDomain(ctx, senderDomain)
		if domainErr == nil && domain != nil && domain.IsSuspended() {
			return &deliverabilityv1.PolicyCheckResponse{
				Action: "DEFER",
				Reason: "sending domain is suspended",
			}, nil
		}
	}

	return permitResponse("ok"), nil
}

// ReportDelivery records delivery events from an MTA agent.
func (s *AgentServer) ReportDelivery(ctx context.Context,
	req *deliverabilityv1.ReportDeliveryRequest,
) (*deliverabilityv1.ReportDeliveryResponse, error) {
	if err := s.authoriseAgent(ctx); err != nil {
		return nil, err
	}
	log := util.Log(ctx)

	var accepted int32
	for _, evt := range req.GetEvents() {
		ts := time.Now()
		if evt.GetTimestamp() != nil {
			ts = evt.GetTimestamp().AsTime()
		}

		event := &models.DeliveryEvent{
			MTANodeID:       evt.GetMtaNodeId(),
			QueueID:         evt.GetQueueId(),
			SenderDomain:    evt.GetSenderDomain(),
			RecipientDomain: evt.GetRecipientDomain(),
			IP:              evt.GetIp(),
			PoolID:          evt.GetPoolId(),
			Status:          evt.GetStatus(),
			DSNCode:         evt.GetDsnCode(),
			DSNClass:        evt.GetDsnClass(),
			ResponseText:    evt.GetResponseText(),
			Timestamp:       ts,
		}
		// The event belongs to the sending domain's tenant and partition, not
		// to the agent's service account.
		writeCtx := repository.OwnedByDomain(ctx, s.domainRepo, event.SenderDomain, &event.BaseModel)

		if err := s.deliveryEventRepo.CreateOrIgnore(writeCtx, event); err != nil {
			log.WithError(err).Error("failed to insert delivery event", "queue_id", evt.GetQueueId())
			continue
		}
		accepted++
	}

	return &deliverabilityv1.ReportDeliveryResponse{
		Accepted: accepted,
	}, nil
}

// GetRouting returns routing configuration for an MTA agent.
func (s *AgentServer) GetRouting(ctx context.Context,
	req *deliverabilityv1.GetRoutingRequest,
) (*deliverabilityv1.GetRoutingResponse, error) {
	if err := s.authoriseAgent(ctx); err != nil {
		return nil, err
	}
	log := util.Log(ctx)

	senderDomain := req.GetSenderDomain()

	// Check domain state and resolve pool
	sd, lookupErr := s.domainRepo.GetByDomain(ctx, senderDomain)
	if lookupErr != nil {
		log.WithError(lookupErr).Debug("domain not found for routing", "domain", senderDomain)
		return &deliverabilityv1.GetRoutingResponse{
			Transport: transportSMTP,
		}, nil
	}

	plan, planErr := s.warmupRepo.GetRoutableByDomain(ctx, sd.GetID())
	if planErr != nil {
		log.WithError(planErr).Debug("warmup plan not found for routing", "domain", senderDomain)
		plan = nil
	}
	if plan == nil || plan.PoolID == "" {
		return &deliverabilityv1.GetRoutingResponse{
			Transport: transportSMTP,
		}, nil
	}

	ips, ipErr := s.ipRepo.GetByPoolID(ctx, plan.PoolID)
	if ipErr != nil {
		log.WithError(ipErr).Debug("IP pool lookup failed for routing", "pool_id", plan.PoolID)
		ips = nil
	}
	if len(ips) == 0 {
		return &deliverabilityv1.GetRoutingResponse{
			Transport: transportSMTP,
			PoolId:    plan.PoolID,
		}, nil
	}

	for _, ip := range ips {
		if strings.EqualFold(ip.State, stateActive) {
			return &deliverabilityv1.GetRoutingResponse{
				Transport: fmt.Sprintf("smtp:[%s]:25", ip.IP),
				PoolId:    plan.PoolID,
			}, nil
		}
	}

	return &deliverabilityv1.GetRoutingResponse{
		Transport: transportSMTP,
		PoolId:    plan.PoolID,
	}, nil
}

// Heartbeat updates the last-seen timestamp for an MTA node.
// Uses NodeHeartbeatRequest/NodeHeartbeatResponse (shared with DeliverabilityService).
func (s *AgentServer) Heartbeat(ctx context.Context,
	req *deliverabilityv1.NodeHeartbeatRequest,
) (*deliverabilityv1.NodeHeartbeatResponse, error) {
	if err := s.authoriseAgent(ctx); err != nil {
		return nil, err
	}
	if err := s.nodeRepo.UpdateLastSeen(ctx, req.GetNodeId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.NodeHeartbeatResponse{
		ServerTime: timestamppb.Now(),
	}, nil
}

func permitResponse(reason string) *deliverabilityv1.PolicyCheckResponse {
	return &deliverabilityv1.PolicyCheckResponse{
		Action: "DUNNO",
		Reason: reason,
	}
}

func extractDomainFromEmail(email string) string {
	for i := len(email) - 1; i >= 0; i-- {
		if email[i] == '@' {
			return email[i+1:]
		}
	}
	return ""
}

var errTenantIDNotFound = errors.New("tenant ID not found in claims")
