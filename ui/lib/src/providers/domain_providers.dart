import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fort_transport_provider.dart';
import 'tenancy_aware_providers.dart';

class DomainSearchParams {
  const DomainSearchParams({this.query = ''});

  final String query;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DomainSearchParams && query == other.query;

  @override
  int get hashCode => query.hashCode;
}

final domainSearchProvider = FutureProvider.autoDispose
    .family<List<SendingDomain>, DomainSearchParams>((ref, params) async {
      // Watch tenancy so the provider re-fetches when tenant changes.
      ref.watch(tenancyScopeProvider);
      final client = ref.watch(deliverabilityServiceClientProvider);
      final request = ListDomainsRequest()
        ..query = params.query
        ..pageSize = 100;
      final response = await client.listDomains(request);
      return response.data;
    });

final domainByIdProvider = FutureProvider.autoDispose
    .family<SendingDomain?, String>((ref, id) async {
      final client = ref.watch(deliverabilityServiceClientProvider);
      final request = GetDomainRequest()..id = id;
      final response = await client.getDomain(request);
      return response.data;
    });

final domainHealthProvider = FutureProvider.autoDispose
    .family<GetDomainHealthResponse, String>((ref, domainId) async {
      final client = ref.watch(deliverabilityServiceClientProvider);
      final request = GetDomainHealthRequest()..domainId = domainId;
      return client.getDomainHealth(request);
    });

final dkimKeysProvider = FutureProvider.autoDispose
    .family<List<DKIMKey>, String>((ref, domainId) async {
      final client = ref.watch(deliverabilityServiceClientProvider);
      final request = ListDKIMKeysRequest()..domainId = domainId;
      final response = await client.listDKIMKeys(request);
      return response.data;
    });

class DomainNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> create(String domain, {String? dnsProviderId}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = CreateDomainRequest()..domain = domain;
      if (dnsProviderId != null) {
        request.dnsProviderId = dnsProviderId;
      }
      await client.createDomain(request);
      ref.invalidate(domainSearchProvider);
    });
  }

  Future<void> verify(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = VerifyDomainRequest()..id = id;
      await client.verifyDomain(request);
      ref.invalidate(domainSearchProvider);
      ref.invalidate(domainByIdProvider(id));
    });
  }

  Future<void> pause(String domainId, String reason) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = PauseDomainRequest()
        ..domainId = domainId
        ..reason = reason;
      await client.pauseDomain(request);
      ref.invalidate(domainSearchProvider);
      ref.invalidate(domainByIdProvider(domainId));
    });
  }

  Future<void> resume(String domainId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = ResumeDomainRequest()..domainId = domainId;
      await client.resumeDomain(request);
      ref.invalidate(domainSearchProvider);
      ref.invalidate(domainByIdProvider(domainId));
    });
  }

  Future<void> delete(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = DeleteDomainRequest()..id = id;
      await client.deleteDomain(request);
      ref.invalidate(domainSearchProvider);
    });
  }

  Future<void> rotateDKIM(String domainId, String algorithm) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(deliverabilityServiceClientProvider);
      final request = RotateDKIMRequest()
        ..domainId = domainId
        ..algorithm = algorithm;
      await client.rotateDKIM(request);
      ref.invalidate(dkimKeysProvider(domainId));
      ref.invalidate(domainHealthProvider(domainId));
    });
  }
}

final domainNotifierProvider =
    NotifierProvider<DomainNotifier, AsyncValue<void>>(DomainNotifier.new);
