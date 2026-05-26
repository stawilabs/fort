import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

class PolicySearchParams {
  const PolicySearchParams({this.query = ''});

  final String query;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PolicySearchParams && query == other.query;

  @override
  int get hashCode => query.hashCode;
}

final policySearchProvider = FutureProvider.autoDispose
    .family<List<Policy>, PolicySearchParams>((ref, params) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final request = ListPoliciesRequest()
    ..query = params.query
    ..pageSize = 100;
  final response = await client.listPolicies(null, request);
  return response.data;
});

class PolicyNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> create({
    required String name,
    String? description,
    int? priority,
    int? cooldownSeconds,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = CreatePolicyRequest()..name = name;
      if (description != null) request.description = description;
      if (priority != null) request.priority = priority;
      if (cooldownSeconds != null) request.cooldownSeconds = cooldownSeconds;
      await client.createPolicy(null, request);
      ref.invalidate(policySearchProvider);
    });
  }

  Future<void> update({
    required String id,
    String? name,
    String? description,
    int? priority,
    bool? enabled,
    int? cooldownSeconds,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = UpdatePolicyRequest()..id = id;
      if (name != null) request.name = name;
      if (description != null) request.description = description;
      if (priority != null) request.priority = priority;
      if (enabled != null) request.enabled = enabled;
      if (cooldownSeconds != null) request.cooldownSeconds = cooldownSeconds;
      await client.updatePolicy(null, request);
      ref.invalidate(policySearchProvider);
    });
  }

  Future<void> delete(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = DeletePolicyRequest()..id = id;
      await client.deletePolicy(null, request);
      ref.invalidate(policySearchProvider);
    });
  }
}

final policyNotifierProvider =
    NotifierProvider<PolicyNotifier, AsyncValue<void>>(PolicyNotifier.new);
