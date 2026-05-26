import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

class PoolSearchParams {
  const PoolSearchParams({this.query = ''});

  final String query;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PoolSearchParams && query == other.query;

  @override
  int get hashCode => query.hashCode;
}

final ipPoolSearchProvider = FutureProvider.autoDispose
    .family<List<IPPool>, PoolSearchParams>((ref, params) async {
  ref.watch(tenancyScopeProvider);
  final client = ref.watch(deliverabilityServiceClientProvider);
  final request = ListIPPoolsRequest()
    ..query = params.query
    ..pageSize = 100;
  final response = await client.listIPPools(null, request);
  return response.data;
});

final ipPoolByIdProvider =
    FutureProvider.autoDispose.family<IPPool?, String>((ref, id) async {
  final client = ref.watch(deliverabilityServiceClientProvider);
  final request = GetIPPoolRequest()..id = id;
  final response = await client.getIPPool(null, request);
  return response.data;
});

class IPPoolNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> create(String name, {String? purpose}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = CreateIPPoolRequest()..name = name;
      if (purpose != null) {
        request.purpose = purpose;
      }
      await client.createIPPool(null, request);
      ref.invalidate(ipPoolSearchProvider);
    });
  }

  Future<void> addIP(String poolId, String ip, {String? ptrRecord}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = AddIPToPoolRequest()
        ..poolId = poolId
        ..ip = ip;
      if (ptrRecord != null) {
        request.ptrRecord = ptrRecord;
      }
      await client.addIPToPool(null, request);
      ref.invalidate(ipPoolByIdProvider(poolId));
    });
  }

  Future<void> removeIP(String poolId, String ipId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = RemoveIPFromPoolRequest()
        ..poolId = poolId
        ..ipId = ipId;
      await client.removeIPFromPool(null, request);
      ref.invalidate(ipPoolByIdProvider(poolId));
    });
  }

  Future<void> pause(String poolId, String reason) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = PausePoolRequest()
        ..poolId = poolId
        ..reason = reason;
      await client.pausePool(null, request);
      ref.invalidate(ipPoolSearchProvider);
      ref.invalidate(ipPoolByIdProvider(poolId));
    });
  }

  Future<void> resume(String poolId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = ResumePoolRequest()..poolId = poolId;
      await client.resumePool(null, request);
      ref.invalidate(ipPoolSearchProvider);
      ref.invalidate(ipPoolByIdProvider(poolId));
    });
  }
}

final ipPoolNotifierProvider =
    NotifierProvider<IPPoolNotifier, AsyncValue<void>>(IPPoolNotifier.new);
