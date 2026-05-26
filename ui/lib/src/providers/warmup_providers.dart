import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';

final warmupPlanByIdProvider =
    FutureProvider.autoDispose.family<WarmupPlan?, String>((ref, id) async {
  final client = ref.watch(deliverabilityServiceClientProvider);
  final request = GetWarmupPlanRequest()..id = id;
  final response = await client.getWarmupPlan(null, request);
  return response.hasData() ? response.data : null;
});

class WarmupNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> create({
    required String poolId,
    required String domainId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = CreateWarmupPlanRequest()
        ..poolId = poolId
        ..domainId = domainId;
      await client.createWarmupPlan(null, request);
    });
  }

  Future<void> pause(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = PauseWarmupRequest()..id = id;
      await client.pauseWarmup(null, request);
      ref.invalidate(warmupPlanByIdProvider(id));
    });
  }

  Future<void> resume(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = ResumeWarmupRequest()..id = id;
      await client.resumeWarmup(null, request);
      ref.invalidate(warmupPlanByIdProvider(id));
    });
  }
}

final warmupNotifierProvider =
    NotifierProvider<WarmupNotifier, AsyncValue<void>>(WarmupNotifier.new);
