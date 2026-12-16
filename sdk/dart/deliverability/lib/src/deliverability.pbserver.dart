// This is a generated file - do not edit.
//
// Generated from deliverability.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'deliverability.pb.dart' as $2;
import 'deliverability.pbjson.dart';

export 'deliverability.pb.dart';

abstract class DeliverabilityServiceBase extends $pb.GeneratedService {
  $async.Future<$2.CreateDomainResponse> createDomain(
      $pb.ServerContext ctx, $2.CreateDomainRequest request);
  $async.Future<$2.GetDomainResponse> getDomain(
      $pb.ServerContext ctx, $2.GetDomainRequest request);
  $async.Future<$2.ListDomainsResponse> listDomains(
      $pb.ServerContext ctx, $2.ListDomainsRequest request);
  $async.Future<$2.VerifyDomainResponse> verifyDomain(
      $pb.ServerContext ctx, $2.VerifyDomainRequest request);
  $async.Future<$2.DeleteDomainResponse> deleteDomain(
      $pb.ServerContext ctx, $2.DeleteDomainRequest request);
  $async.Future<$2.RotateDKIMResponse> rotateDKIM(
      $pb.ServerContext ctx, $2.RotateDKIMRequest request);
  $async.Future<$2.ListDKIMKeysResponse> listDKIMKeys(
      $pb.ServerContext ctx, $2.ListDKIMKeysRequest request);
  $async.Future<$2.CreateIPPoolResponse> createIPPool(
      $pb.ServerContext ctx, $2.CreateIPPoolRequest request);
  $async.Future<$2.GetIPPoolResponse> getIPPool(
      $pb.ServerContext ctx, $2.GetIPPoolRequest request);
  $async.Future<$2.ListIPPoolsResponse> listIPPools(
      $pb.ServerContext ctx, $2.ListIPPoolsRequest request);
  $async.Future<$2.AddIPToPoolResponse> addIPToPool(
      $pb.ServerContext ctx, $2.AddIPToPoolRequest request);
  $async.Future<$2.RemoveIPFromPoolResponse> removeIPFromPool(
      $pb.ServerContext ctx, $2.RemoveIPFromPoolRequest request);
  $async.Future<$2.CreateWarmupPlanResponse> createWarmupPlan(
      $pb.ServerContext ctx, $2.CreateWarmupPlanRequest request);
  $async.Future<$2.GetWarmupPlanResponse> getWarmupPlan(
      $pb.ServerContext ctx, $2.GetWarmupPlanRequest request);
  $async.Future<$2.PauseWarmupResponse> pauseWarmup(
      $pb.ServerContext ctx, $2.PauseWarmupRequest request);
  $async.Future<$2.ResumeWarmupResponse> resumeWarmup(
      $pb.ServerContext ctx, $2.ResumeWarmupRequest request);
  $async.Future<$2.CreatePolicyResponse> createPolicy(
      $pb.ServerContext ctx, $2.CreatePolicyRequest request);
  $async.Future<$2.UpdatePolicyResponse> updatePolicy(
      $pb.ServerContext ctx, $2.UpdatePolicyRequest request);
  $async.Future<$2.ListPoliciesResponse> listPolicies(
      $pb.ServerContext ctx, $2.ListPoliciesRequest request);
  $async.Future<$2.DeletePolicyResponse> deletePolicy(
      $pb.ServerContext ctx, $2.DeletePolicyRequest request);
  $async.Future<$2.GetReputationResponse> getReputation(
      $pb.ServerContext ctx, $2.GetReputationRequest request);
  $async.Future<$2.GetReputationHistoryResponse> getReputationHistory(
      $pb.ServerContext ctx, $2.GetReputationHistoryRequest request);
  $async.Future<$2.RegisterNodeResponse> registerNode(
      $pb.ServerContext ctx, $2.RegisterNodeRequest request);
  $async.Future<$2.ListNodesResponse> listNodes(
      $pb.ServerContext ctx, $2.ListNodesRequest request);
  $async.Future<$2.NodeHeartbeatResponse> nodeHeartbeat(
      $pb.ServerContext ctx, $2.NodeHeartbeatRequest request);
  $async.Future<$2.PauseDomainResponse> pauseDomain(
      $pb.ServerContext ctx, $2.PauseDomainRequest request);
  $async.Future<$2.ResumeDomainResponse> resumeDomain(
      $pb.ServerContext ctx, $2.ResumeDomainRequest request);
  $async.Future<$2.PausePoolResponse> pausePool(
      $pb.ServerContext ctx, $2.PausePoolRequest request);
  $async.Future<$2.ResumePoolResponse> resumePool(
      $pb.ServerContext ctx, $2.ResumePoolRequest request);
  $async.Future<$2.CheckSuppressionResponse> checkSuppression(
      $pb.ServerContext ctx, $2.CheckSuppressionRequest request);
  $async.Future<$2.GetDomainHealthResponse> getDomainHealth(
      $pb.ServerContext ctx, $2.GetDomainHealthRequest request);
  $async.Future<$2.GetSystemHealthResponse> getSystemHealth(
      $pb.ServerContext ctx, $2.GetSystemHealthRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreateDomain':
        return $2.CreateDomainRequest();
      case 'GetDomain':
        return $2.GetDomainRequest();
      case 'ListDomains':
        return $2.ListDomainsRequest();
      case 'VerifyDomain':
        return $2.VerifyDomainRequest();
      case 'DeleteDomain':
        return $2.DeleteDomainRequest();
      case 'RotateDKIM':
        return $2.RotateDKIMRequest();
      case 'ListDKIMKeys':
        return $2.ListDKIMKeysRequest();
      case 'CreateIPPool':
        return $2.CreateIPPoolRequest();
      case 'GetIPPool':
        return $2.GetIPPoolRequest();
      case 'ListIPPools':
        return $2.ListIPPoolsRequest();
      case 'AddIPToPool':
        return $2.AddIPToPoolRequest();
      case 'RemoveIPFromPool':
        return $2.RemoveIPFromPoolRequest();
      case 'CreateWarmupPlan':
        return $2.CreateWarmupPlanRequest();
      case 'GetWarmupPlan':
        return $2.GetWarmupPlanRequest();
      case 'PauseWarmup':
        return $2.PauseWarmupRequest();
      case 'ResumeWarmup':
        return $2.ResumeWarmupRequest();
      case 'CreatePolicy':
        return $2.CreatePolicyRequest();
      case 'UpdatePolicy':
        return $2.UpdatePolicyRequest();
      case 'ListPolicies':
        return $2.ListPoliciesRequest();
      case 'DeletePolicy':
        return $2.DeletePolicyRequest();
      case 'GetReputation':
        return $2.GetReputationRequest();
      case 'GetReputationHistory':
        return $2.GetReputationHistoryRequest();
      case 'RegisterNode':
        return $2.RegisterNodeRequest();
      case 'ListNodes':
        return $2.ListNodesRequest();
      case 'NodeHeartbeat':
        return $2.NodeHeartbeatRequest();
      case 'PauseDomain':
        return $2.PauseDomainRequest();
      case 'ResumeDomain':
        return $2.ResumeDomainRequest();
      case 'PausePool':
        return $2.PausePoolRequest();
      case 'ResumePool':
        return $2.ResumePoolRequest();
      case 'CheckSuppression':
        return $2.CheckSuppressionRequest();
      case 'GetDomainHealth':
        return $2.GetDomainHealthRequest();
      case 'GetSystemHealth':
        return $2.GetSystemHealthRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreateDomain':
        return createDomain(ctx, request as $2.CreateDomainRequest);
      case 'GetDomain':
        return getDomain(ctx, request as $2.GetDomainRequest);
      case 'ListDomains':
        return listDomains(ctx, request as $2.ListDomainsRequest);
      case 'VerifyDomain':
        return verifyDomain(ctx, request as $2.VerifyDomainRequest);
      case 'DeleteDomain':
        return deleteDomain(ctx, request as $2.DeleteDomainRequest);
      case 'RotateDKIM':
        return rotateDKIM(ctx, request as $2.RotateDKIMRequest);
      case 'ListDKIMKeys':
        return listDKIMKeys(ctx, request as $2.ListDKIMKeysRequest);
      case 'CreateIPPool':
        return createIPPool(ctx, request as $2.CreateIPPoolRequest);
      case 'GetIPPool':
        return getIPPool(ctx, request as $2.GetIPPoolRequest);
      case 'ListIPPools':
        return listIPPools(ctx, request as $2.ListIPPoolsRequest);
      case 'AddIPToPool':
        return addIPToPool(ctx, request as $2.AddIPToPoolRequest);
      case 'RemoveIPFromPool':
        return removeIPFromPool(ctx, request as $2.RemoveIPFromPoolRequest);
      case 'CreateWarmupPlan':
        return createWarmupPlan(ctx, request as $2.CreateWarmupPlanRequest);
      case 'GetWarmupPlan':
        return getWarmupPlan(ctx, request as $2.GetWarmupPlanRequest);
      case 'PauseWarmup':
        return pauseWarmup(ctx, request as $2.PauseWarmupRequest);
      case 'ResumeWarmup':
        return resumeWarmup(ctx, request as $2.ResumeWarmupRequest);
      case 'CreatePolicy':
        return createPolicy(ctx, request as $2.CreatePolicyRequest);
      case 'UpdatePolicy':
        return updatePolicy(ctx, request as $2.UpdatePolicyRequest);
      case 'ListPolicies':
        return listPolicies(ctx, request as $2.ListPoliciesRequest);
      case 'DeletePolicy':
        return deletePolicy(ctx, request as $2.DeletePolicyRequest);
      case 'GetReputation':
        return getReputation(ctx, request as $2.GetReputationRequest);
      case 'GetReputationHistory':
        return getReputationHistory(
            ctx, request as $2.GetReputationHistoryRequest);
      case 'RegisterNode':
        return registerNode(ctx, request as $2.RegisterNodeRequest);
      case 'ListNodes':
        return listNodes(ctx, request as $2.ListNodesRequest);
      case 'NodeHeartbeat':
        return nodeHeartbeat(ctx, request as $2.NodeHeartbeatRequest);
      case 'PauseDomain':
        return pauseDomain(ctx, request as $2.PauseDomainRequest);
      case 'ResumeDomain':
        return resumeDomain(ctx, request as $2.ResumeDomainRequest);
      case 'PausePool':
        return pausePool(ctx, request as $2.PausePoolRequest);
      case 'ResumePool':
        return resumePool(ctx, request as $2.ResumePoolRequest);
      case 'CheckSuppression':
        return checkSuppression(ctx, request as $2.CheckSuppressionRequest);
      case 'GetDomainHealth':
        return getDomainHealth(ctx, request as $2.GetDomainHealthRequest);
      case 'GetSystemHealth':
        return getSystemHealth(ctx, request as $2.GetSystemHealthRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      DeliverabilityServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => DeliverabilityServiceBase$messageJson;
}

abstract class AgentServiceBase extends $pb.GeneratedService {
  $async.Future<$2.PolicyCheckResponse> policyCheck(
      $pb.ServerContext ctx, $2.PolicyCheckRequest request);
  $async.Future<$2.ReportDeliveryResponse> reportDelivery(
      $pb.ServerContext ctx, $2.ReportDeliveryRequest request);
  $async.Future<$2.GetRoutingResponse> getRouting(
      $pb.ServerContext ctx, $2.GetRoutingRequest request);
  $async.Future<$2.NodeHeartbeatResponse> heartbeat(
      $pb.ServerContext ctx, $2.NodeHeartbeatRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'PolicyCheck':
        return $2.PolicyCheckRequest();
      case 'ReportDelivery':
        return $2.ReportDeliveryRequest();
      case 'GetRouting':
        return $2.GetRoutingRequest();
      case 'Heartbeat':
        return $2.NodeHeartbeatRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'PolicyCheck':
        return policyCheck(ctx, request as $2.PolicyCheckRequest);
      case 'ReportDelivery':
        return reportDelivery(ctx, request as $2.ReportDeliveryRequest);
      case 'GetRouting':
        return getRouting(ctx, request as $2.GetRoutingRequest);
      case 'Heartbeat':
        return heartbeat(ctx, request as $2.NodeHeartbeatRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => AgentServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => AgentServiceBase$messageJson;
}
