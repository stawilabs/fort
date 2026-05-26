//
//  Generated code. Do not modify.
//  source: deliverability.proto
//
// @dart = 2.12

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_final_fields
// ignore_for_file: unnecessary_import, unnecessary_this, unused_import

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'deliverability.pb.dart' as $5;
import 'deliverability.pbjson.dart';

export 'deliverability.pb.dart';

abstract class DeliverabilityServiceBase extends $pb.GeneratedService {
  $async.Future<$5.CreateDomainResponse> createDomain($pb.ServerContext ctx, $5.CreateDomainRequest request);
  $async.Future<$5.GetDomainResponse> getDomain($pb.ServerContext ctx, $5.GetDomainRequest request);
  $async.Future<$5.ListDomainsResponse> listDomains($pb.ServerContext ctx, $5.ListDomainsRequest request);
  $async.Future<$5.VerifyDomainResponse> verifyDomain($pb.ServerContext ctx, $5.VerifyDomainRequest request);
  $async.Future<$5.DeleteDomainResponse> deleteDomain($pb.ServerContext ctx, $5.DeleteDomainRequest request);
  $async.Future<$5.RotateDKIMResponse> rotateDKIM($pb.ServerContext ctx, $5.RotateDKIMRequest request);
  $async.Future<$5.ListDKIMKeysResponse> listDKIMKeys($pb.ServerContext ctx, $5.ListDKIMKeysRequest request);
  $async.Future<$5.CreateIPPoolResponse> createIPPool($pb.ServerContext ctx, $5.CreateIPPoolRequest request);
  $async.Future<$5.GetIPPoolResponse> getIPPool($pb.ServerContext ctx, $5.GetIPPoolRequest request);
  $async.Future<$5.ListIPPoolsResponse> listIPPools($pb.ServerContext ctx, $5.ListIPPoolsRequest request);
  $async.Future<$5.AddIPToPoolResponse> addIPToPool($pb.ServerContext ctx, $5.AddIPToPoolRequest request);
  $async.Future<$5.RemoveIPFromPoolResponse> removeIPFromPool($pb.ServerContext ctx, $5.RemoveIPFromPoolRequest request);
  $async.Future<$5.CreateWarmupPlanResponse> createWarmupPlan($pb.ServerContext ctx, $5.CreateWarmupPlanRequest request);
  $async.Future<$5.GetWarmupPlanResponse> getWarmupPlan($pb.ServerContext ctx, $5.GetWarmupPlanRequest request);
  $async.Future<$5.PauseWarmupResponse> pauseWarmup($pb.ServerContext ctx, $5.PauseWarmupRequest request);
  $async.Future<$5.ResumeWarmupResponse> resumeWarmup($pb.ServerContext ctx, $5.ResumeWarmupRequest request);
  $async.Future<$5.CreatePolicyResponse> createPolicy($pb.ServerContext ctx, $5.CreatePolicyRequest request);
  $async.Future<$5.UpdatePolicyResponse> updatePolicy($pb.ServerContext ctx, $5.UpdatePolicyRequest request);
  $async.Future<$5.ListPoliciesResponse> listPolicies($pb.ServerContext ctx, $5.ListPoliciesRequest request);
  $async.Future<$5.DeletePolicyResponse> deletePolicy($pb.ServerContext ctx, $5.DeletePolicyRequest request);
  $async.Future<$5.GetReputationResponse> getReputation($pb.ServerContext ctx, $5.GetReputationRequest request);
  $async.Future<$5.GetReputationHistoryResponse> getReputationHistory($pb.ServerContext ctx, $5.GetReputationHistoryRequest request);
  $async.Future<$5.RegisterNodeResponse> registerNode($pb.ServerContext ctx, $5.RegisterNodeRequest request);
  $async.Future<$5.ListNodesResponse> listNodes($pb.ServerContext ctx, $5.ListNodesRequest request);
  $async.Future<$5.NodeHeartbeatResponse> nodeHeartbeat($pb.ServerContext ctx, $5.NodeHeartbeatRequest request);
  $async.Future<$5.PauseDomainResponse> pauseDomain($pb.ServerContext ctx, $5.PauseDomainRequest request);
  $async.Future<$5.ResumeDomainResponse> resumeDomain($pb.ServerContext ctx, $5.ResumeDomainRequest request);
  $async.Future<$5.PausePoolResponse> pausePool($pb.ServerContext ctx, $5.PausePoolRequest request);
  $async.Future<$5.ResumePoolResponse> resumePool($pb.ServerContext ctx, $5.ResumePoolRequest request);
  $async.Future<$5.CheckSuppressionResponse> checkSuppression($pb.ServerContext ctx, $5.CheckSuppressionRequest request);
  $async.Future<$5.GetDomainHealthResponse> getDomainHealth($pb.ServerContext ctx, $5.GetDomainHealthRequest request);
  $async.Future<$5.GetSystemHealthResponse> getSystemHealth($pb.ServerContext ctx, $5.GetSystemHealthRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreateDomain': return $5.CreateDomainRequest();
      case 'GetDomain': return $5.GetDomainRequest();
      case 'ListDomains': return $5.ListDomainsRequest();
      case 'VerifyDomain': return $5.VerifyDomainRequest();
      case 'DeleteDomain': return $5.DeleteDomainRequest();
      case 'RotateDKIM': return $5.RotateDKIMRequest();
      case 'ListDKIMKeys': return $5.ListDKIMKeysRequest();
      case 'CreateIPPool': return $5.CreateIPPoolRequest();
      case 'GetIPPool': return $5.GetIPPoolRequest();
      case 'ListIPPools': return $5.ListIPPoolsRequest();
      case 'AddIPToPool': return $5.AddIPToPoolRequest();
      case 'RemoveIPFromPool': return $5.RemoveIPFromPoolRequest();
      case 'CreateWarmupPlan': return $5.CreateWarmupPlanRequest();
      case 'GetWarmupPlan': return $5.GetWarmupPlanRequest();
      case 'PauseWarmup': return $5.PauseWarmupRequest();
      case 'ResumeWarmup': return $5.ResumeWarmupRequest();
      case 'CreatePolicy': return $5.CreatePolicyRequest();
      case 'UpdatePolicy': return $5.UpdatePolicyRequest();
      case 'ListPolicies': return $5.ListPoliciesRequest();
      case 'DeletePolicy': return $5.DeletePolicyRequest();
      case 'GetReputation': return $5.GetReputationRequest();
      case 'GetReputationHistory': return $5.GetReputationHistoryRequest();
      case 'RegisterNode': return $5.RegisterNodeRequest();
      case 'ListNodes': return $5.ListNodesRequest();
      case 'NodeHeartbeat': return $5.NodeHeartbeatRequest();
      case 'PauseDomain': return $5.PauseDomainRequest();
      case 'ResumeDomain': return $5.ResumeDomainRequest();
      case 'PausePool': return $5.PausePoolRequest();
      case 'ResumePool': return $5.ResumePoolRequest();
      case 'CheckSuppression': return $5.CheckSuppressionRequest();
      case 'GetDomainHealth': return $5.GetDomainHealthRequest();
      case 'GetSystemHealth': return $5.GetSystemHealthRequest();
      default: throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx, $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreateDomain': return this.createDomain(ctx, request as $5.CreateDomainRequest);
      case 'GetDomain': return this.getDomain(ctx, request as $5.GetDomainRequest);
      case 'ListDomains': return this.listDomains(ctx, request as $5.ListDomainsRequest);
      case 'VerifyDomain': return this.verifyDomain(ctx, request as $5.VerifyDomainRequest);
      case 'DeleteDomain': return this.deleteDomain(ctx, request as $5.DeleteDomainRequest);
      case 'RotateDKIM': return this.rotateDKIM(ctx, request as $5.RotateDKIMRequest);
      case 'ListDKIMKeys': return this.listDKIMKeys(ctx, request as $5.ListDKIMKeysRequest);
      case 'CreateIPPool': return this.createIPPool(ctx, request as $5.CreateIPPoolRequest);
      case 'GetIPPool': return this.getIPPool(ctx, request as $5.GetIPPoolRequest);
      case 'ListIPPools': return this.listIPPools(ctx, request as $5.ListIPPoolsRequest);
      case 'AddIPToPool': return this.addIPToPool(ctx, request as $5.AddIPToPoolRequest);
      case 'RemoveIPFromPool': return this.removeIPFromPool(ctx, request as $5.RemoveIPFromPoolRequest);
      case 'CreateWarmupPlan': return this.createWarmupPlan(ctx, request as $5.CreateWarmupPlanRequest);
      case 'GetWarmupPlan': return this.getWarmupPlan(ctx, request as $5.GetWarmupPlanRequest);
      case 'PauseWarmup': return this.pauseWarmup(ctx, request as $5.PauseWarmupRequest);
      case 'ResumeWarmup': return this.resumeWarmup(ctx, request as $5.ResumeWarmupRequest);
      case 'CreatePolicy': return this.createPolicy(ctx, request as $5.CreatePolicyRequest);
      case 'UpdatePolicy': return this.updatePolicy(ctx, request as $5.UpdatePolicyRequest);
      case 'ListPolicies': return this.listPolicies(ctx, request as $5.ListPoliciesRequest);
      case 'DeletePolicy': return this.deletePolicy(ctx, request as $5.DeletePolicyRequest);
      case 'GetReputation': return this.getReputation(ctx, request as $5.GetReputationRequest);
      case 'GetReputationHistory': return this.getReputationHistory(ctx, request as $5.GetReputationHistoryRequest);
      case 'RegisterNode': return this.registerNode(ctx, request as $5.RegisterNodeRequest);
      case 'ListNodes': return this.listNodes(ctx, request as $5.ListNodesRequest);
      case 'NodeHeartbeat': return this.nodeHeartbeat(ctx, request as $5.NodeHeartbeatRequest);
      case 'PauseDomain': return this.pauseDomain(ctx, request as $5.PauseDomainRequest);
      case 'ResumeDomain': return this.resumeDomain(ctx, request as $5.ResumeDomainRequest);
      case 'PausePool': return this.pausePool(ctx, request as $5.PausePoolRequest);
      case 'ResumePool': return this.resumePool(ctx, request as $5.ResumePoolRequest);
      case 'CheckSuppression': return this.checkSuppression(ctx, request as $5.CheckSuppressionRequest);
      case 'GetDomainHealth': return this.getDomainHealth(ctx, request as $5.GetDomainHealthRequest);
      case 'GetSystemHealth': return this.getSystemHealth(ctx, request as $5.GetSystemHealthRequest);
      default: throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => DeliverabilityServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>> get $messageJson => DeliverabilityServiceBase$messageJson;
}

abstract class AgentServiceBase extends $pb.GeneratedService {
  $async.Future<$5.PolicyCheckResponse> policyCheck($pb.ServerContext ctx, $5.PolicyCheckRequest request);
  $async.Future<$5.ReportDeliveryResponse> reportDelivery($pb.ServerContext ctx, $5.ReportDeliveryRequest request);
  $async.Future<$5.GetRoutingResponse> getRouting($pb.ServerContext ctx, $5.GetRoutingRequest request);
  $async.Future<$5.NodeHeartbeatResponse> heartbeat($pb.ServerContext ctx, $5.NodeHeartbeatRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'PolicyCheck': return $5.PolicyCheckRequest();
      case 'ReportDelivery': return $5.ReportDeliveryRequest();
      case 'GetRouting': return $5.GetRoutingRequest();
      case 'Heartbeat': return $5.NodeHeartbeatRequest();
      default: throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx, $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'PolicyCheck': return this.policyCheck(ctx, request as $5.PolicyCheckRequest);
      case 'ReportDelivery': return this.reportDelivery(ctx, request as $5.ReportDeliveryRequest);
      case 'GetRouting': return this.getRouting(ctx, request as $5.GetRoutingRequest);
      case 'Heartbeat': return this.heartbeat(ctx, request as $5.NodeHeartbeatRequest);
      default: throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => AgentServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>> get $messageJson => AgentServiceBase$messageJson;
}

