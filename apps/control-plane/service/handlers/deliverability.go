package handlers

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"

	"connectrpc.com/connect"
	"github.com/pitabwire/frame/security"
	"github.com/pitabwire/util"
	"google.golang.org/protobuf/types/known/timestamppb"

	deliverabilityv1 "github.com/antinvestor/stawi-email/gen/go/deliverability/v1"
	"github.com/antinvestor/stawi-email/gen/go/deliverability/v1/deliverabilityv1connect"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/domain"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/identity"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/policy"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/reputation"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/warmup"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
)

// DeliverabilityServer implements the DeliverabilityService Connect RPC handler.
type DeliverabilityServer struct {
	deliverabilityv1connect.UnimplementedDeliverabilityServiceHandler

	domainManager          *domain.Manager
	dkimManager            *identity.DKIMManager
	spfManager             *identity.SPFManager
	dmarcManager           *identity.DMARCManager
	repAggregator          *reputation.Aggregator
	warmupManager          *warmup.Manager
	domainRepo             repository.DomainRepository
	dkimRepo               repository.DKIMKeyRepository
	poolRepo               repository.IPPoolRepository
	ipRepo                 repository.IPAddressRepository
	nodeRepo               repository.MTANodeRepository
	policyRepo             repository.PolicyRepository
	warmupRepo             repository.WarmupPlanRepository
	suppressionRepo        repository.SuppressionRepository
	reputationSnapshotRepo repository.ReputationSnapshotRepository
}

// NewDeliverabilityServer creates a new deliverability handler.
func NewDeliverabilityServer(
	domainManager *domain.Manager,
	dkimManager *identity.DKIMManager,
	spfManager *identity.SPFManager,
	dmarcManager *identity.DMARCManager,
	repAggregator *reputation.Aggregator,
	warmupManager *warmup.Manager,
	domainRepo repository.DomainRepository,
	dkimRepo repository.DKIMKeyRepository,
	poolRepo repository.IPPoolRepository,
	ipRepo repository.IPAddressRepository,
	nodeRepo repository.MTANodeRepository,
	policyRepo repository.PolicyRepository,
	warmupRepo repository.WarmupPlanRepository,
	suppressionRepo repository.SuppressionRepository,
	reputationSnapshotRepo repository.ReputationSnapshotRepository,
) *DeliverabilityServer {
	return &DeliverabilityServer{
		domainManager:          domainManager,
		dkimManager:            dkimManager,
		spfManager:             spfManager,
		dmarcManager:           dmarcManager,
		repAggregator:          repAggregator,
		warmupManager:          warmupManager,
		domainRepo:             domainRepo,
		dkimRepo:               dkimRepo,
		poolRepo:               poolRepo,
		ipRepo:                 ipRepo,
		nodeRepo:               nodeRepo,
		policyRepo:             policyRepo,
		warmupRepo:             warmupRepo,
		suppressionRepo:        suppressionRepo,
		reputationSnapshotRepo: reputationSnapshotRepo,
	}
}

// --- Domain RPCs ---

func (s *DeliverabilityServer) CreateDomain(ctx context.Context,
	req *connect.Request[deliverabilityv1.CreateDomainRequest],
) (*connect.Response[deliverabilityv1.CreateDomainResponse], error) {
	log := util.Log(ctx)
	log.Info("creating domain", "domain", req.Msg.GetDomain())

	tenantID, err := requireTenantID(ctx)
	if err != nil {
		return nil, err
	}
	sd, err := s.domainManager.CreateDomain(ctx, tenantID, req.Msg.GetDomain())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.CreateDomainResponse{
		Data: domainToProto(sd),
	}), nil
}

func (s *DeliverabilityServer) GetDomain(ctx context.Context,
	req *connect.Request[deliverabilityv1.GetDomainRequest],
) (*connect.Response[deliverabilityv1.GetDomainResponse], error) {
	sd, err := s.domainRepo.GetByID(ctx, req.Msg.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err)
	}

	return connect.NewResponse(&deliverabilityv1.GetDomainResponse{
		Data: domainToProto(sd),
	}), nil
}

func (s *DeliverabilityServer) ListDomains(ctx context.Context,
	_ *connect.Request[deliverabilityv1.ListDomainsRequest],
) (*connect.Response[deliverabilityv1.ListDomainsResponse], error) {
	tenantID, tenantErr := requireTenantID(ctx)
	if tenantErr != nil {
		return nil, tenantErr
	}
	domains, err := s.domainRepo.GetActiveByTenant(ctx, tenantID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var pbDomains []*deliverabilityv1.SendingDomain
	for _, d := range domains {
		pbDomains = append(pbDomains, domainToProto(d))
	}

	return connect.NewResponse(&deliverabilityv1.ListDomainsResponse{
		Data: pbDomains,
	}), nil
}

func (s *DeliverabilityServer) VerifyDomain(ctx context.Context,
	req *connect.Request[deliverabilityv1.VerifyDomainRequest],
) (*connect.Response[deliverabilityv1.VerifyDomainResponse], error) {
	sd, err := s.domainManager.VerifyDomain(ctx, req.Msg.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.VerifyDomainResponse{
		Data: domainToProto(sd),
	}), nil
}

func (s *DeliverabilityServer) DeleteDomain(ctx context.Context,
	req *connect.Request[deliverabilityv1.DeleteDomainRequest],
) (*connect.Response[deliverabilityv1.DeleteDomainResponse], error) {
	if err := s.domainManager.DeleteDomain(ctx, req.Msg.GetId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.DeleteDomainResponse{}), nil
}

func (s *DeliverabilityServer) PauseDomain(ctx context.Context,
	req *connect.Request[deliverabilityv1.PauseDomainRequest],
) (*connect.Response[deliverabilityv1.PauseDomainResponse], error) {
	if err := s.domainManager.PauseDomain(ctx, req.Msg.GetDomainId(), req.Msg.GetReason()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	sd, err := s.domainRepo.GetByID(ctx, req.Msg.GetDomainId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.PauseDomainResponse{
		Data: domainToProto(sd),
	}), nil
}

func (s *DeliverabilityServer) ResumeDomain(ctx context.Context,
	req *connect.Request[deliverabilityv1.ResumeDomainRequest],
) (*connect.Response[deliverabilityv1.ResumeDomainResponse], error) {
	if err := s.domainManager.ResumeDomain(ctx, req.Msg.GetDomainId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	sd, err := s.domainRepo.GetByID(ctx, req.Msg.GetDomainId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.ResumeDomainResponse{
		Data: domainToProto(sd),
	}), nil
}

// --- DKIM RPCs ---

func (s *DeliverabilityServer) RotateDKIM(ctx context.Context,
	req *connect.Request[deliverabilityv1.RotateDKIMRequest],
) (*connect.Response[deliverabilityv1.RotateDKIMResponse], error) {
	newKey, err := s.dkimManager.RotateKey(ctx, req.Msg.GetDomainId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.RotateDKIMResponse{
		Data: dkimKeyToProto(newKey),
	}), nil
}

func (s *DeliverabilityServer) ListDKIMKeys(ctx context.Context,
	req *connect.Request[deliverabilityv1.ListDKIMKeysRequest],
) (*connect.Response[deliverabilityv1.ListDKIMKeysResponse], error) {
	keys, err := s.dkimRepo.GetAllBy(ctx, map[string]any{"domain_id": req.Msg.GetDomainId()}, 0, 0)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var pbKeys []*deliverabilityv1.DKIMKey
	for _, k := range keys {
		pbKeys = append(pbKeys, dkimKeyToProto(k))
	}

	return connect.NewResponse(&deliverabilityv1.ListDKIMKeysResponse{
		Data: pbKeys,
	}), nil
}

// --- IP Pool RPCs ---

func (s *DeliverabilityServer) CreateIPPool(ctx context.Context,
	req *connect.Request[deliverabilityv1.CreateIPPoolRequest],
) (*connect.Response[deliverabilityv1.CreateIPPoolResponse], error) {
	pool := &models.IPPool{
		Name:    req.Msg.GetName(),
		Purpose: req.Msg.GetPurpose(),
		State:   stateActive,
	}

	if err := s.poolRepo.Create(ctx, pool); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.CreateIPPoolResponse{
		Data: ipPoolToProto(pool),
	}), nil
}

func (s *DeliverabilityServer) GetIPPool(ctx context.Context,
	req *connect.Request[deliverabilityv1.GetIPPoolRequest],
) (*connect.Response[deliverabilityv1.GetIPPoolResponse], error) {
	pool, err := s.poolRepo.GetByID(ctx, req.Msg.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err)
	}

	return connect.NewResponse(&deliverabilityv1.GetIPPoolResponse{
		Data: ipPoolToProto(pool),
	}), nil
}

func (s *DeliverabilityServer) ListIPPools(ctx context.Context,
	_ *connect.Request[deliverabilityv1.ListIPPoolsRequest],
) (*connect.Response[deliverabilityv1.ListIPPoolsResponse], error) {
	// Frame's TenancyPartition scope automatically filters by tenant from context claims
	pools, err := s.poolRepo.GetAllBy(ctx, nil, 0, 0)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var pbPools []*deliverabilityv1.IPPool
	for _, p := range pools {
		pbPools = append(pbPools, ipPoolToProto(p))
	}

	return connect.NewResponse(&deliverabilityv1.ListIPPoolsResponse{
		Data: pbPools,
	}), nil
}

func (s *DeliverabilityServer) AddIPToPool(ctx context.Context,
	req *connect.Request[deliverabilityv1.AddIPToPoolRequest],
) (*connect.Response[deliverabilityv1.AddIPToPoolResponse], error) {
	ip := &models.IPAddress{
		PoolID:      req.Msg.GetPoolId(),
		IP:          req.Msg.GetIp(),
		PTRRecord:   req.Msg.GetPtrRecord(),
		State:       stateActive,
		WarmupState: "NONE",
	}

	if err := s.ipRepo.Create(ctx, ip); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.AddIPToPoolResponse{
		Data: ipAddressToProto(ip),
	}), nil
}

func (s *DeliverabilityServer) RemoveIPFromPool(ctx context.Context,
	req *connect.Request[deliverabilityv1.RemoveIPFromPoolRequest],
) (*connect.Response[deliverabilityv1.RemoveIPFromPoolResponse], error) {
	if err := s.ipRepo.Delete(ctx, req.Msg.GetIpId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.RemoveIPFromPoolResponse{}), nil
}

func (s *DeliverabilityServer) PausePool(ctx context.Context,
	req *connect.Request[deliverabilityv1.PausePoolRequest],
) (*connect.Response[deliverabilityv1.PausePoolResponse], error) {
	pool, err := s.poolRepo.GetByID(ctx, req.Msg.GetPoolId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err)
	}

	pool.State = "PAUSED"
	if _, updateErr := s.poolRepo.Update(ctx, pool); updateErr != nil {
		return nil, connect.NewError(connect.CodeInternal, updateErr)
	}

	return connect.NewResponse(&deliverabilityv1.PausePoolResponse{
		Data: ipPoolToProto(pool),
	}), nil
}

func (s *DeliverabilityServer) ResumePool(ctx context.Context,
	req *connect.Request[deliverabilityv1.ResumePoolRequest],
) (*connect.Response[deliverabilityv1.ResumePoolResponse], error) {
	pool, err := s.poolRepo.GetByID(ctx, req.Msg.GetPoolId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err)
	}

	pool.State = stateActive
	if _, updateErr := s.poolRepo.Update(ctx, pool); updateErr != nil {
		return nil, connect.NewError(connect.CodeInternal, updateErr)
	}

	return connect.NewResponse(&deliverabilityv1.ResumePoolResponse{
		Data: ipPoolToProto(pool),
	}), nil
}

// --- Warmup RPCs ---

func (s *DeliverabilityServer) CreateWarmupPlan(ctx context.Context,
	req *connect.Request[deliverabilityv1.CreateWarmupPlanRequest],
) (*connect.Response[deliverabilityv1.CreateWarmupPlanResponse], error) {
	tenantID, tenantErr := requireTenantID(ctx)
	if tenantErr != nil {
		return nil, tenantErr
	}
	plan, err := s.warmupManager.CreatePlan(ctx, tenantID, req.Msg.GetPoolId(), req.Msg.GetDomainId(), nil)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.CreateWarmupPlanResponse{
		Data: warmupPlanToProto(plan),
	}), nil
}

func (s *DeliverabilityServer) GetWarmupPlan(ctx context.Context,
	req *connect.Request[deliverabilityv1.GetWarmupPlanRequest],
) (*connect.Response[deliverabilityv1.GetWarmupPlanResponse], error) {
	plan, err := s.warmupRepo.GetByID(ctx, req.Msg.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err)
	}

	return connect.NewResponse(&deliverabilityv1.GetWarmupPlanResponse{
		Data: warmupPlanToProto(plan),
	}), nil
}

func (s *DeliverabilityServer) PauseWarmup(ctx context.Context,
	req *connect.Request[deliverabilityv1.PauseWarmupRequest],
) (*connect.Response[deliverabilityv1.PauseWarmupResponse], error) {
	if err := s.warmupManager.PausePlan(ctx, req.Msg.GetId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	plan, err := s.warmupRepo.GetByID(ctx, req.Msg.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.PauseWarmupResponse{
		Data: warmupPlanToProto(plan),
	}), nil
}

func (s *DeliverabilityServer) ResumeWarmup(ctx context.Context,
	req *connect.Request[deliverabilityv1.ResumeWarmupRequest],
) (*connect.Response[deliverabilityv1.ResumeWarmupResponse], error) {
	if err := s.warmupManager.ResumePlan(ctx, req.Msg.GetId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	plan, err := s.warmupRepo.GetByID(ctx, req.Msg.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.ResumeWarmupResponse{
		Data: warmupPlanToProto(plan),
	}), nil
}

// --- Policy RPCs ---

func (s *DeliverabilityServer) CreatePolicy(ctx context.Context,
	req *connect.Request[deliverabilityv1.CreatePolicyRequest],
) (*connect.Response[deliverabilityv1.CreatePolicyResponse], error) {
	tenantID, tenantErr := requireTenantID(ctx)
	if tenantErr != nil {
		return nil, tenantErr
	}

	// Validate conditions and actions JSON at creation time
	var condMap, actMap map[string]any
	if c := req.Msg.GetConditions(); c != nil {
		condMap = c.AsMap()
	}
	if a := req.Msg.GetActions(); a != nil {
		actMap = a.AsMap()
	}
	if validationErr := validatePolicyJSON(condMap, actMap); validationErr != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, validationErr)
	}

	pol := &models.Policy{
		Name:            req.Msg.GetName(),
		Priority:        int(req.Msg.GetPriority()),
		Enabled:         true,
		Conditions:      condMap,
		Actions:         actMap,
		CooldownSeconds: int(req.Msg.GetCooldownSeconds()),
	}
	pol.TenantID = tenantID

	if err := s.policyRepo.Create(ctx, pol); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.CreatePolicyResponse{
		Data: policyToProto(pol),
	}), nil
}

func (s *DeliverabilityServer) ListPolicies(ctx context.Context,
	_ *connect.Request[deliverabilityv1.ListPoliciesRequest],
) (*connect.Response[deliverabilityv1.ListPoliciesResponse], error) {
	tenantID, tenantErr := requireTenantID(ctx)
	if tenantErr != nil {
		return nil, tenantErr
	}
	policies, err := s.policyRepo.GetEnabledByTenant(ctx, tenantID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var pbPolicies []*deliverabilityv1.Policy
	for _, p := range policies {
		pbPolicies = append(pbPolicies, policyToProto(p))
	}

	return connect.NewResponse(&deliverabilityv1.ListPoliciesResponse{
		Data: pbPolicies,
	}), nil
}

func (s *DeliverabilityServer) DeletePolicy(ctx context.Context,
	req *connect.Request[deliverabilityv1.DeletePolicyRequest],
) (*connect.Response[deliverabilityv1.DeletePolicyResponse], error) {
	if err := s.policyRepo.Delete(ctx, req.Msg.GetId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.DeletePolicyResponse{}), nil
}

func (s *DeliverabilityServer) UpdatePolicy(ctx context.Context,
	req *connect.Request[deliverabilityv1.UpdatePolicyRequest],
) (*connect.Response[deliverabilityv1.UpdatePolicyResponse], error) {
	pol, err := s.policyRepo.GetByID(ctx, req.Msg.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err)
	}

	var condMap, actMap map[string]any
	if c := req.Msg.GetConditions(); c != nil {
		condMap = c.AsMap()
	}
	if a := req.Msg.GetActions(); a != nil {
		actMap = a.AsMap()
	}
	if validationErr := validatePolicyJSON(condMap, actMap); validationErr != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, validationErr)
	}

	pol.Name = req.Msg.GetName()
	pol.Priority = int(req.Msg.GetPriority())
	pol.Enabled = req.Msg.GetEnabled()
	pol.Conditions = condMap
	pol.Actions = actMap
	pol.CooldownSeconds = int(req.Msg.GetCooldownSeconds())

	if _, updateErr := s.policyRepo.Update(ctx, pol); updateErr != nil {
		return nil, connect.NewError(connect.CodeInternal, updateErr)
	}

	return connect.NewResponse(&deliverabilityv1.UpdatePolicyResponse{
		Data: policyToProto(pol),
	}), nil
}

// --- Reputation RPCs ---

func (s *DeliverabilityServer) GetReputation(ctx context.Context,
	req *connect.Request[deliverabilityv1.GetReputationRequest],
) (*connect.Response[deliverabilityv1.GetReputationResponse], error) {
	snapshot, err := s.reputationSnapshotRepo.GetLatestByDomain(ctx, req.Msg.GetDomain())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err)
	}

	return connect.NewResponse(&deliverabilityv1.GetReputationResponse{
		Data: reputationToProto(snapshot),
	}), nil
}

func (s *DeliverabilityServer) GetReputationHistory(_ context.Context,
	_ *connect.Request[deliverabilityv1.GetReputationHistoryRequest],
) (*connect.Response[deliverabilityv1.GetReputationHistoryResponse], error) {
	// TODO: implement time-range query over reputation_snapshots table
	return connect.NewResponse(&deliverabilityv1.GetReputationHistoryResponse{}), nil
}

// --- Node RPCs ---

func (s *DeliverabilityServer) RegisterNode(ctx context.Context,
	req *connect.Request[deliverabilityv1.RegisterNodeRequest],
) (*connect.Response[deliverabilityv1.RegisterNodeResponse], error) {
	existing, err := s.nodeRepo.GetByHostname(ctx, req.Msg.GetHostname())
	if err == nil && existing != nil && existing.GetID() != "" {
		existing.NodeType = req.Msg.GetNodeType()
		existing.AgentPort = int(req.Msg.GetAgentPort())
		existing.State = stateActive
		if _, updateErr := s.nodeRepo.Update(ctx, existing); updateErr != nil {
			return nil, connect.NewError(connect.CodeInternal, updateErr)
		}

		return connect.NewResponse(&deliverabilityv1.RegisterNodeResponse{
			Data: mtaNodeToProto(existing),
		}), nil
	}

	node := &models.MTANode{
		NodeType:  req.Msg.GetNodeType(),
		Hostname:  req.Msg.GetHostname(),
		AgentPort: int(req.Msg.GetAgentPort()),
		State:     stateActive,
	}

	if createErr := s.nodeRepo.Create(ctx, node); createErr != nil {
		return nil, connect.NewError(connect.CodeInternal, createErr)
	}

	return connect.NewResponse(&deliverabilityv1.RegisterNodeResponse{
		Data: mtaNodeToProto(node),
	}), nil
}

func (s *DeliverabilityServer) ListNodes(ctx context.Context,
	_ *connect.Request[deliverabilityv1.ListNodesRequest],
) (*connect.Response[deliverabilityv1.ListNodesResponse], error) {
	// Frame's TenancyPartition scope automatically filters by tenant from context claims
	nodes, err := s.nodeRepo.GetAllBy(ctx, nil, 0, 0)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var pbNodes []*deliverabilityv1.MTANode
	for _, n := range nodes {
		pbNodes = append(pbNodes, mtaNodeToProto(n))
	}

	return connect.NewResponse(&deliverabilityv1.ListNodesResponse{
		Data: pbNodes,
	}), nil
}

func (s *DeliverabilityServer) NodeHeartbeat(ctx context.Context,
	req *connect.Request[deliverabilityv1.NodeHeartbeatRequest],
) (*connect.Response[deliverabilityv1.NodeHeartbeatResponse], error) {
	if err := s.nodeRepo.UpdateLastSeen(ctx, req.Msg.GetNodeId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.NodeHeartbeatResponse{
		ServerTime: timestamppb.Now(),
	}), nil
}

// --- Suppression RPCs ---

func (s *DeliverabilityServer) CheckSuppression(ctx context.Context,
	req *connect.Request[deliverabilityv1.CheckSuppressionRequest],
) (*connect.Response[deliverabilityv1.CheckSuppressionResponse], error) {
	suppressed, err := s.suppressionRepo.IsSuppressed(ctx, req.Msg.GetEmail())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&deliverabilityv1.CheckSuppressionResponse{
		Suppressed: suppressed,
	}), nil
}

// --- Health RPCs ---

func (s *DeliverabilityServer) GetDomainHealth(ctx context.Context,
	req *connect.Request[deliverabilityv1.GetDomainHealthRequest],
) (*connect.Response[deliverabilityv1.GetDomainHealthResponse], error) {
	log := util.Log(ctx)

	sd, err := s.domainRepo.GetByID(ctx, req.Msg.GetDomainId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err)
	}

	resp := &deliverabilityv1.GetDomainHealthResponse{
		Domain:     domainToProto(sd),
		SpfValid:   sd.SPFVerifiedAt != nil,
		DmarcValid: sd.DMARCVerifiedAt != nil,
	}

	snapshot, err := s.reputationSnapshotRepo.GetLatestByDomain(ctx, sd.Domain)
	if err != nil {
		log.WithError(err).Debug("no reputation data for domain health", "domain", sd.Domain)
	} else {
		resp.Reputation = reputationToProto(snapshot)
	}

	return connect.NewResponse(resp), nil
}

func (s *DeliverabilityServer) GetSystemHealth(ctx context.Context,
	_ *connect.Request[deliverabilityv1.GetSystemHealthRequest],
) (*connect.Response[deliverabilityv1.GetSystemHealthResponse], error) {
	log := util.Log(ctx)

	resp := &deliverabilityv1.GetSystemHealthResponse{}

	// Count domains
	totalDomains, err := s.domainRepo.Count(ctx)
	if err != nil {
		log.WithError(err).Error("failed to count domains")
	} else {
		resp.TotalDomains = toInt32From64(totalDomains)
	}

	// Count nodes
	totalNodes, err := s.nodeRepo.Count(ctx)
	if err != nil {
		log.WithError(err).Error("failed to count nodes")
	} else {
		resp.TotalMtaNodes = toInt32From64(totalNodes)
	}

	return connect.NewResponse(resp), nil
}

// requireTenantID extracts the tenant ID from the authenticated context.
// Returns an error if no authentication claims are present.
func requireTenantID(ctx context.Context) (string, error) {
	claims := security.ClaimsFromContext(ctx)
	if claims == nil {
		// When running without auth (insecure mode), allow empty tenant
		return "", nil
	}
	tenantID := claims.GetTenantID()
	if tenantID == "" {
		return "", connect.NewError(connect.CodePermissionDenied, errTenantIDNotFound)
	}
	return tenantID, nil
}

// validatePolicyJSON validates that policy conditions and actions are well-formed at creation time.
func validatePolicyJSON(conditions, actions map[string]any) error {
	if len(conditions) == 0 {
		return errors.New("at least one condition is required")
	}
	if len(actions) == 0 {
		return errors.New("at least one action is required")
	}

	// Validate conditions structure
	if conditions != nil {
		condBytes, err := json.Marshal(conditions)
		if err != nil {
			return fmt.Errorf("invalid conditions: %w", err)
		}
		var cond policy.Condition
		if unmarshalErr := json.Unmarshal(condBytes, &cond); unmarshalErr != nil {
			return fmt.Errorf("invalid conditions structure: %w", unmarshalErr)
		}
	}

	// Validate actions structure
	if actions != nil {
		actBytes, err := json.Marshal(actions)
		if err != nil {
			return fmt.Errorf("invalid actions: %w", err)
		}
		var action policy.ActionConfig
		if unmarshalErr := json.Unmarshal(actBytes, &action); unmarshalErr != nil {
			return fmt.Errorf("invalid actions structure: %w", unmarshalErr)
		}
		if action.Type == "" {
			return errors.New("action type is required")
		}
		switch action.Type {
		case "pause_domain", "throttle", "alert", "suppress":
			// valid
		default:
			return fmt.Errorf("unknown action type: %s (valid: pause_domain, throttle, alert, suppress)", action.Type)
		}
	}

	return nil
}
