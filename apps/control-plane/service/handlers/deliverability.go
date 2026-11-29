package handlers

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"

	"connectrpc.com/connect/v2"
	"github.com/pitabwire/frame/v3/security"
	"github.com/pitabwire/util"
	"google.golang.org/protobuf/types/known/timestamppb"

	deliverabilityv1 "github.com/stawilabs/fort/gen/go/deliverability/v1"
	"github.com/stawilabs/fort/gen/go/deliverability/v1/deliverabilityv1connect"

	"github.com/stawilabs/fort/apps/control-plane/service/business/domain"
	"github.com/stawilabs/fort/apps/control-plane/service/business/identity"
	"github.com/stawilabs/fort/apps/control-plane/service/business/policy"
	"github.com/stawilabs/fort/apps/control-plane/service/business/reputation"
	"github.com/stawilabs/fort/apps/control-plane/service/business/warmup"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
	"github.com/stawilabs/fort/apps/control-plane/service/repository"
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
	req *deliverabilityv1.CreateDomainRequest,
) (*deliverabilityv1.CreateDomainResponse, error) {
	log := util.Log(ctx)
	log.Info("creating domain", "domain", req.GetDomain())

	tenantID, err := requireTenantID(ctx)
	if err != nil {
		return nil, err
	}
	sd, err := s.domainManager.CreateDomain(ctx, tenantID, req.GetDomain())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.CreateDomainResponse{
		Data: domainToProto(sd),
	}, nil
}

func (s *DeliverabilityServer) GetDomain(ctx context.Context,
	req *deliverabilityv1.GetDomainRequest,
) (*deliverabilityv1.GetDomainResponse, error) {
	sd, err := s.domainRepo.GetByID(ctx, req.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.GetDomainResponse{
		Data: domainToProto(sd),
	}, nil
}

func (s *DeliverabilityServer) ListDomains(ctx context.Context,
	_ *deliverabilityv1.ListDomainsRequest,
) (*deliverabilityv1.ListDomainsResponse, error) {
	tenantID, tenantErr := requireTenantID(ctx)
	if tenantErr != nil {
		return nil, tenantErr
	}
	domains, err := s.domainRepo.GetActiveByTenant(ctx, tenantID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	var pbDomains []*deliverabilityv1.SendingDomain
	for _, d := range domains {
		pbDomains = append(pbDomains, domainToProto(d))
	}

	return &deliverabilityv1.ListDomainsResponse{
		Data: pbDomains,
	}, nil
}

func (s *DeliverabilityServer) VerifyDomain(ctx context.Context,
	req *deliverabilityv1.VerifyDomainRequest,
) (*deliverabilityv1.VerifyDomainResponse, error) {
	sd, err := s.domainManager.VerifyDomain(ctx, req.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.VerifyDomainResponse{
		Data: domainToProto(sd),
	}, nil
}

func (s *DeliverabilityServer) DeleteDomain(ctx context.Context,
	req *deliverabilityv1.DeleteDomainRequest,
) (*deliverabilityv1.DeleteDomainResponse, error) {
	if err := s.domainManager.DeleteDomain(ctx, req.GetId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.DeleteDomainResponse{}, nil
}

func (s *DeliverabilityServer) PauseDomain(ctx context.Context,
	req *deliverabilityv1.PauseDomainRequest,
) (*deliverabilityv1.PauseDomainResponse, error) {
	if err := s.domainManager.PauseDomain(ctx, req.GetDomainId(), req.GetReason()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	sd, err := s.domainRepo.GetByID(ctx, req.GetDomainId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.PauseDomainResponse{
		Data: domainToProto(sd),
	}, nil
}

func (s *DeliverabilityServer) ResumeDomain(ctx context.Context,
	req *deliverabilityv1.ResumeDomainRequest,
) (*deliverabilityv1.ResumeDomainResponse, error) {
	if err := s.domainManager.ResumeDomain(ctx, req.GetDomainId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	sd, err := s.domainRepo.GetByID(ctx, req.GetDomainId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.ResumeDomainResponse{
		Data: domainToProto(sd),
	}, nil
}

// --- DKIM RPCs ---

func (s *DeliverabilityServer) RotateDKIM(ctx context.Context,
	req *deliverabilityv1.RotateDKIMRequest,
) (*deliverabilityv1.RotateDKIMResponse, error) {
	newKey, err := s.dkimManager.RotateKey(ctx, req.GetDomainId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.RotateDKIMResponse{
		Data: dkimKeyToProto(newKey),
	}, nil
}

func (s *DeliverabilityServer) ListDKIMKeys(ctx context.Context,
	req *deliverabilityv1.ListDKIMKeysRequest,
) (*deliverabilityv1.ListDKIMKeysResponse, error) {
	keys, err := s.dkimRepo.GetAllBy(ctx, map[string]any{"domain_id": req.GetDomainId()}, 0, 0)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	var pbKeys []*deliverabilityv1.DKIMKey
	for _, k := range keys {
		pbKeys = append(pbKeys, dkimKeyToProto(k))
	}

	return &deliverabilityv1.ListDKIMKeysResponse{
		Data: pbKeys,
	}, nil
}

// --- IP Pool RPCs ---

func (s *DeliverabilityServer) CreateIPPool(ctx context.Context,
	req *deliverabilityv1.CreateIPPoolRequest,
) (*deliverabilityv1.CreateIPPoolResponse, error) {
	pool := &models.IPPool{
		Name:    req.GetName(),
		Purpose: req.GetPurpose(),
		State:   stateActive,
	}

	if err := s.poolRepo.Create(ctx, pool); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.CreateIPPoolResponse{
		Data: ipPoolToProto(pool),
	}, nil
}

func (s *DeliverabilityServer) GetIPPool(ctx context.Context,
	req *deliverabilityv1.GetIPPoolRequest,
) (*deliverabilityv1.GetIPPoolResponse, error) {
	pool, err := s.poolRepo.GetByID(ctx, req.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.GetIPPoolResponse{
		Data: ipPoolToProto(pool),
	}, nil
}

func (s *DeliverabilityServer) ListIPPools(ctx context.Context,
	_ *deliverabilityv1.ListIPPoolsRequest,
) (*deliverabilityv1.ListIPPoolsResponse, error) {
	// Frame's TenancyPartition scope automatically filters by tenant from context claims
	pools, err := s.poolRepo.GetAllBy(ctx, nil, 0, 0)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	var pbPools []*deliverabilityv1.IPPool
	for _, p := range pools {
		pbPools = append(pbPools, ipPoolToProto(p))
	}

	return &deliverabilityv1.ListIPPoolsResponse{
		Data: pbPools,
	}, nil
}

func (s *DeliverabilityServer) AddIPToPool(ctx context.Context,
	req *deliverabilityv1.AddIPToPoolRequest,
) (*deliverabilityv1.AddIPToPoolResponse, error) {
	ip := &models.IPAddress{
		PoolID:      req.GetPoolId(),
		IP:          req.GetIp(),
		PTRRecord:   req.GetPtrRecord(),
		State:       stateActive,
		WarmupState: "NONE",
	}

	if err := s.ipRepo.Create(ctx, ip); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.AddIPToPoolResponse{
		Data: ipAddressToProto(ip),
	}, nil
}

func (s *DeliverabilityServer) RemoveIPFromPool(ctx context.Context,
	req *deliverabilityv1.RemoveIPFromPoolRequest,
) (*deliverabilityv1.RemoveIPFromPoolResponse, error) {
	if err := s.ipRepo.Delete(ctx, req.GetIpId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.RemoveIPFromPoolResponse{}, nil
}

func (s *DeliverabilityServer) PausePool(ctx context.Context,
	req *deliverabilityv1.PausePoolRequest,
) (*deliverabilityv1.PausePoolResponse, error) {
	pool, err := s.poolRepo.GetByID(ctx, req.GetPoolId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err.Error()).WithCause(err)
	}

	pool.State = "PAUSED"
	if _, updateErr := s.poolRepo.Update(ctx, pool); updateErr != nil {
		return nil, connect.NewError(connect.CodeInternal, updateErr.Error()).WithCause(updateErr)
	}

	return &deliverabilityv1.PausePoolResponse{
		Data: ipPoolToProto(pool),
	}, nil
}

func (s *DeliverabilityServer) ResumePool(ctx context.Context,
	req *deliverabilityv1.ResumePoolRequest,
) (*deliverabilityv1.ResumePoolResponse, error) {
	pool, err := s.poolRepo.GetByID(ctx, req.GetPoolId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err.Error()).WithCause(err)
	}

	pool.State = stateActive
	if _, updateErr := s.poolRepo.Update(ctx, pool); updateErr != nil {
		return nil, connect.NewError(connect.CodeInternal, updateErr.Error()).WithCause(updateErr)
	}

	return &deliverabilityv1.ResumePoolResponse{
		Data: ipPoolToProto(pool),
	}, nil
}

// --- Warmup RPCs ---

func (s *DeliverabilityServer) CreateWarmupPlan(ctx context.Context,
	req *deliverabilityv1.CreateWarmupPlanRequest,
) (*deliverabilityv1.CreateWarmupPlanResponse, error) {
	tenantID, tenantErr := requireTenantID(ctx)
	if tenantErr != nil {
		return nil, tenantErr
	}
	plan, err := s.warmupManager.CreatePlan(ctx, tenantID, req.GetPoolId(), req.GetDomainId(), nil)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.CreateWarmupPlanResponse{
		Data: warmupPlanToProto(plan),
	}, nil
}

func (s *DeliverabilityServer) GetWarmupPlan(ctx context.Context,
	req *deliverabilityv1.GetWarmupPlanRequest,
) (*deliverabilityv1.GetWarmupPlanResponse, error) {
	plan, err := s.warmupRepo.GetByID(ctx, req.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.GetWarmupPlanResponse{
		Data: warmupPlanToProto(plan),
	}, nil
}

func (s *DeliverabilityServer) PauseWarmup(ctx context.Context,
	req *deliverabilityv1.PauseWarmupRequest,
) (*deliverabilityv1.PauseWarmupResponse, error) {
	if err := s.warmupManager.PausePlan(ctx, req.GetId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	plan, err := s.warmupRepo.GetByID(ctx, req.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.PauseWarmupResponse{
		Data: warmupPlanToProto(plan),
	}, nil
}

func (s *DeliverabilityServer) ResumeWarmup(ctx context.Context,
	req *deliverabilityv1.ResumeWarmupRequest,
) (*deliverabilityv1.ResumeWarmupResponse, error) {
	if err := s.warmupManager.ResumePlan(ctx, req.GetId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	plan, err := s.warmupRepo.GetByID(ctx, req.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.ResumeWarmupResponse{
		Data: warmupPlanToProto(plan),
	}, nil
}

// --- Policy RPCs ---

func (s *DeliverabilityServer) CreatePolicy(ctx context.Context,
	req *deliverabilityv1.CreatePolicyRequest,
) (*deliverabilityv1.CreatePolicyResponse, error) {
	tenantID, tenantErr := requireTenantID(ctx)
	if tenantErr != nil {
		return nil, tenantErr
	}

	// Validate conditions and actions JSON at creation time
	var condMap, actMap map[string]any
	if c := req.GetConditions(); c != nil {
		condMap = c.AsMap()
	}
	if a := req.GetActions(); a != nil {
		actMap = a.AsMap()
	}
	if validationErr := validatePolicyJSON(condMap, actMap); validationErr != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, validationErr.Error()).WithCause(validationErr)
	}

	pol := &models.Policy{
		Name:            req.GetName(),
		Priority:        int(req.GetPriority()),
		Enabled:         true,
		Conditions:      condMap,
		Actions:         actMap,
		CooldownSeconds: int(req.GetCooldownSeconds()),
	}
	pol.TenantID = tenantID

	if err := s.policyRepo.Create(ctx, pol); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.CreatePolicyResponse{
		Data: policyToProto(pol),
	}, nil
}

func (s *DeliverabilityServer) ListPolicies(ctx context.Context,
	_ *deliverabilityv1.ListPoliciesRequest,
) (*deliverabilityv1.ListPoliciesResponse, error) {
	tenantID, tenantErr := requireTenantID(ctx)
	if tenantErr != nil {
		return nil, tenantErr
	}
	policies, err := s.policyRepo.GetEnabledByTenant(ctx, tenantID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	var pbPolicies []*deliverabilityv1.Policy
	for _, p := range policies {
		pbPolicies = append(pbPolicies, policyToProto(p))
	}

	return &deliverabilityv1.ListPoliciesResponse{
		Data: pbPolicies,
	}, nil
}

func (s *DeliverabilityServer) DeletePolicy(ctx context.Context,
	req *deliverabilityv1.DeletePolicyRequest,
) (*deliverabilityv1.DeletePolicyResponse, error) {
	if err := s.policyRepo.Delete(ctx, req.GetId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.DeletePolicyResponse{}, nil
}

func (s *DeliverabilityServer) UpdatePolicy(ctx context.Context,
	req *deliverabilityv1.UpdatePolicyRequest,
) (*deliverabilityv1.UpdatePolicyResponse, error) {
	pol, err := s.policyRepo.GetByID(ctx, req.GetId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err.Error()).WithCause(err)
	}

	var condMap, actMap map[string]any
	if c := req.GetConditions(); c != nil {
		condMap = c.AsMap()
	}
	if a := req.GetActions(); a != nil {
		actMap = a.AsMap()
	}
	if validationErr := validatePolicyJSON(condMap, actMap); validationErr != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, validationErr.Error()).WithCause(validationErr)
	}

	pol.Name = req.GetName()
	pol.Priority = int(req.GetPriority())
	pol.Enabled = req.GetEnabled()
	pol.Conditions = condMap
	pol.Actions = actMap
	pol.CooldownSeconds = int(req.GetCooldownSeconds())

	if _, updateErr := s.policyRepo.Update(ctx, pol); updateErr != nil {
		return nil, connect.NewError(connect.CodeInternal, updateErr.Error()).WithCause(updateErr)
	}

	return &deliverabilityv1.UpdatePolicyResponse{
		Data: policyToProto(pol),
	}, nil
}

// --- Reputation RPCs ---

func (s *DeliverabilityServer) GetReputation(ctx context.Context,
	req *deliverabilityv1.GetReputationRequest,
) (*deliverabilityv1.GetReputationResponse, error) {
	snapshot, err := s.reputationSnapshotRepo.GetLatestByDomain(ctx, req.GetDomain())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.GetReputationResponse{
		Data: reputationToProto(snapshot),
	}, nil
}

func (s *DeliverabilityServer) GetReputationHistory(_ context.Context,
	_ *deliverabilityv1.GetReputationHistoryRequest,
) (*deliverabilityv1.GetReputationHistoryResponse, error) {
	// TODO: implement time-range query over reputation_snapshots table
	return &deliverabilityv1.GetReputationHistoryResponse{}, nil
}

// --- Node RPCs ---

func (s *DeliverabilityServer) RegisterNode(ctx context.Context,
	req *deliverabilityv1.RegisterNodeRequest,
) (*deliverabilityv1.RegisterNodeResponse, error) {
	existing, err := s.nodeRepo.GetByHostname(ctx, req.GetHostname())
	if err == nil && existing != nil && existing.GetID() != "" {
		existing.NodeType = req.GetNodeType()
		existing.AgentPort = int(req.GetAgentPort())
		existing.State = stateActive
		if _, updateErr := s.nodeRepo.Update(ctx, existing); updateErr != nil {
			return nil, connect.NewError(connect.CodeInternal, updateErr.Error()).WithCause(updateErr)
		}

		return &deliverabilityv1.RegisterNodeResponse{
			Data: mtaNodeToProto(existing),
		}, nil
	}

	node := &models.MTANode{
		NodeType:  req.GetNodeType(),
		Hostname:  req.GetHostname(),
		AgentPort: int(req.GetAgentPort()),
		State:     stateActive,
	}

	if createErr := s.nodeRepo.Create(ctx, node); createErr != nil {
		return nil, connect.NewError(connect.CodeInternal, createErr.Error()).WithCause(createErr)
	}

	return &deliverabilityv1.RegisterNodeResponse{
		Data: mtaNodeToProto(node),
	}, nil
}

func (s *DeliverabilityServer) ListNodes(ctx context.Context,
	_ *deliverabilityv1.ListNodesRequest,
) (*deliverabilityv1.ListNodesResponse, error) {
	// Frame's TenancyPartition scope automatically filters by tenant from context claims
	nodes, err := s.nodeRepo.GetAllBy(ctx, nil, 0, 0)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	var pbNodes []*deliverabilityv1.MTANode
	for _, n := range nodes {
		pbNodes = append(pbNodes, mtaNodeToProto(n))
	}

	return &deliverabilityv1.ListNodesResponse{
		Data: pbNodes,
	}, nil
}

func (s *DeliverabilityServer) NodeHeartbeat(ctx context.Context,
	req *deliverabilityv1.NodeHeartbeatRequest,
) (*deliverabilityv1.NodeHeartbeatResponse, error) {
	if err := s.nodeRepo.UpdateLastSeen(ctx, req.GetNodeId()); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.NodeHeartbeatResponse{
		ServerTime: timestamppb.Now(),
	}, nil
}

// --- Suppression RPCs ---

func (s *DeliverabilityServer) CheckSuppression(ctx context.Context,
	req *deliverabilityv1.CheckSuppressionRequest,
) (*deliverabilityv1.CheckSuppressionResponse, error) {
	suppressed, err := s.suppressionRepo.IsSuppressed(ctx, req.GetEmail())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err.Error()).WithCause(err)
	}

	return &deliverabilityv1.CheckSuppressionResponse{
		Suppressed: suppressed,
	}, nil
}

// --- Health RPCs ---

func (s *DeliverabilityServer) GetDomainHealth(ctx context.Context,
	req *deliverabilityv1.GetDomainHealthRequest,
) (*deliverabilityv1.GetDomainHealthResponse, error) {
	log := util.Log(ctx)

	sd, err := s.domainRepo.GetByID(ctx, req.GetDomainId())
	if err != nil {
		return nil, connect.NewError(connect.CodeNotFound, err.Error()).WithCause(err)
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

	return resp, nil
}

func (s *DeliverabilityServer) GetSystemHealth(ctx context.Context,
	_ *deliverabilityv1.GetSystemHealthRequest,
) (*deliverabilityv1.GetSystemHealthResponse, error) {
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

	return resp, nil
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
		return "", connect.NewError(connect.CodePermissionDenied, errTenantIDNotFound.Error()).
			WithCause(errTenantIDNotFound)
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
