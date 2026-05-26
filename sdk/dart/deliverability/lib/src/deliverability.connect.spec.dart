//
//  Generated code. Do not modify.
//  source: deliverability.proto
//

import "package:connectrpc/connect.dart" as connect;
import "deliverability.pb.dart" as deliverability;

abstract final class DeliverabilityService {
  /// Fully-qualified name of the DeliverabilityService service.
  static const name = 'deliverability.v1.DeliverabilityService';

  /// Domain Management
  static const createDomain = connect.Spec(
    '/$name/CreateDomain',
    connect.StreamType.unary,
    deliverability.CreateDomainRequest.new,
    deliverability.CreateDomainResponse.new,
  );

  static const getDomain = connect.Spec(
    '/$name/GetDomain',
    connect.StreamType.unary,
    deliverability.GetDomainRequest.new,
    deliverability.GetDomainResponse.new,
  );

  static const listDomains = connect.Spec(
    '/$name/ListDomains',
    connect.StreamType.unary,
    deliverability.ListDomainsRequest.new,
    deliverability.ListDomainsResponse.new,
  );

  static const verifyDomain = connect.Spec(
    '/$name/VerifyDomain',
    connect.StreamType.unary,
    deliverability.VerifyDomainRequest.new,
    deliverability.VerifyDomainResponse.new,
  );

  static const deleteDomain = connect.Spec(
    '/$name/DeleteDomain',
    connect.StreamType.unary,
    deliverability.DeleteDomainRequest.new,
    deliverability.DeleteDomainResponse.new,
  );

  /// DKIM
  static const rotateDKIM = connect.Spec(
    '/$name/RotateDKIM',
    connect.StreamType.unary,
    deliverability.RotateDKIMRequest.new,
    deliverability.RotateDKIMResponse.new,
  );

  static const listDKIMKeys = connect.Spec(
    '/$name/ListDKIMKeys',
    connect.StreamType.unary,
    deliverability.ListDKIMKeysRequest.new,
    deliverability.ListDKIMKeysResponse.new,
  );

  /// IP Pools
  static const createIPPool = connect.Spec(
    '/$name/CreateIPPool',
    connect.StreamType.unary,
    deliverability.CreateIPPoolRequest.new,
    deliverability.CreateIPPoolResponse.new,
  );

  static const getIPPool = connect.Spec(
    '/$name/GetIPPool',
    connect.StreamType.unary,
    deliverability.GetIPPoolRequest.new,
    deliverability.GetIPPoolResponse.new,
  );

  static const listIPPools = connect.Spec(
    '/$name/ListIPPools',
    connect.StreamType.unary,
    deliverability.ListIPPoolsRequest.new,
    deliverability.ListIPPoolsResponse.new,
  );

  static const addIPToPool = connect.Spec(
    '/$name/AddIPToPool',
    connect.StreamType.unary,
    deliverability.AddIPToPoolRequest.new,
    deliverability.AddIPToPoolResponse.new,
  );

  static const removeIPFromPool = connect.Spec(
    '/$name/RemoveIPFromPool',
    connect.StreamType.unary,
    deliverability.RemoveIPFromPoolRequest.new,
    deliverability.RemoveIPFromPoolResponse.new,
  );

  /// Warmup
  static const createWarmupPlan = connect.Spec(
    '/$name/CreateWarmupPlan',
    connect.StreamType.unary,
    deliverability.CreateWarmupPlanRequest.new,
    deliverability.CreateWarmupPlanResponse.new,
  );

  static const getWarmupPlan = connect.Spec(
    '/$name/GetWarmupPlan',
    connect.StreamType.unary,
    deliverability.GetWarmupPlanRequest.new,
    deliverability.GetWarmupPlanResponse.new,
  );

  static const pauseWarmup = connect.Spec(
    '/$name/PauseWarmup',
    connect.StreamType.unary,
    deliverability.PauseWarmupRequest.new,
    deliverability.PauseWarmupResponse.new,
  );

  static const resumeWarmup = connect.Spec(
    '/$name/ResumeWarmup',
    connect.StreamType.unary,
    deliverability.ResumeWarmupRequest.new,
    deliverability.ResumeWarmupResponse.new,
  );

  /// Policies
  static const createPolicy = connect.Spec(
    '/$name/CreatePolicy',
    connect.StreamType.unary,
    deliverability.CreatePolicyRequest.new,
    deliverability.CreatePolicyResponse.new,
  );

  static const updatePolicy = connect.Spec(
    '/$name/UpdatePolicy',
    connect.StreamType.unary,
    deliverability.UpdatePolicyRequest.new,
    deliverability.UpdatePolicyResponse.new,
  );

  static const listPolicies = connect.Spec(
    '/$name/ListPolicies',
    connect.StreamType.unary,
    deliverability.ListPoliciesRequest.new,
    deliverability.ListPoliciesResponse.new,
  );

  static const deletePolicy = connect.Spec(
    '/$name/DeletePolicy',
    connect.StreamType.unary,
    deliverability.DeletePolicyRequest.new,
    deliverability.DeletePolicyResponse.new,
  );

  /// Reputation
  static const getReputation = connect.Spec(
    '/$name/GetReputation',
    connect.StreamType.unary,
    deliverability.GetReputationRequest.new,
    deliverability.GetReputationResponse.new,
  );

  static const getReputationHistory = connect.Spec(
    '/$name/GetReputationHistory',
    connect.StreamType.unary,
    deliverability.GetReputationHistoryRequest.new,
    deliverability.GetReputationHistoryResponse.new,
  );

  /// MTA Nodes
  static const registerNode = connect.Spec(
    '/$name/RegisterNode',
    connect.StreamType.unary,
    deliverability.RegisterNodeRequest.new,
    deliverability.RegisterNodeResponse.new,
  );

  static const listNodes = connect.Spec(
    '/$name/ListNodes',
    connect.StreamType.unary,
    deliverability.ListNodesRequest.new,
    deliverability.ListNodesResponse.new,
  );

  static const nodeHeartbeat = connect.Spec(
    '/$name/NodeHeartbeat',
    connect.StreamType.unary,
    deliverability.NodeHeartbeatRequest.new,
    deliverability.NodeHeartbeatResponse.new,
  );

  /// Operations
  static const pauseDomain = connect.Spec(
    '/$name/PauseDomain',
    connect.StreamType.unary,
    deliverability.PauseDomainRequest.new,
    deliverability.PauseDomainResponse.new,
  );

  static const resumeDomain = connect.Spec(
    '/$name/ResumeDomain',
    connect.StreamType.unary,
    deliverability.ResumeDomainRequest.new,
    deliverability.ResumeDomainResponse.new,
  );

  static const pausePool = connect.Spec(
    '/$name/PausePool',
    connect.StreamType.unary,
    deliverability.PausePoolRequest.new,
    deliverability.PausePoolResponse.new,
  );

  static const resumePool = connect.Spec(
    '/$name/ResumePool',
    connect.StreamType.unary,
    deliverability.ResumePoolRequest.new,
    deliverability.ResumePoolResponse.new,
  );

  /// Suppression
  static const checkSuppression = connect.Spec(
    '/$name/CheckSuppression',
    connect.StreamType.unary,
    deliverability.CheckSuppressionRequest.new,
    deliverability.CheckSuppressionResponse.new,
  );

  /// Health
  static const getDomainHealth = connect.Spec(
    '/$name/GetDomainHealth',
    connect.StreamType.unary,
    deliverability.GetDomainHealthRequest.new,
    deliverability.GetDomainHealthResponse.new,
  );

  static const getSystemHealth = connect.Spec(
    '/$name/GetSystemHealth',
    connect.StreamType.unary,
    deliverability.GetSystemHealthRequest.new,
    deliverability.GetSystemHealthResponse.new,
  );
}
abstract final class AgentService {
  /// Fully-qualified name of the AgentService service.
  static const name = 'deliverability.v1.AgentService';

  static const policyCheck = connect.Spec(
    '/$name/PolicyCheck',
    connect.StreamType.unary,
    deliverability.PolicyCheckRequest.new,
    deliverability.PolicyCheckResponse.new,
  );

  static const reportDelivery = connect.Spec(
    '/$name/ReportDelivery',
    connect.StreamType.unary,
    deliverability.ReportDeliveryRequest.new,
    deliverability.ReportDeliveryResponse.new,
  );

  static const getRouting = connect.Spec(
    '/$name/GetRouting',
    connect.StreamType.unary,
    deliverability.GetRoutingRequest.new,
    deliverability.GetRoutingResponse.new,
  );

  static const heartbeat = connect.Spec(
    '/$name/Heartbeat',
    connect.StreamType.unary,
    deliverability.NodeHeartbeatRequest.new,
    deliverability.NodeHeartbeatResponse.new,
  );
}
