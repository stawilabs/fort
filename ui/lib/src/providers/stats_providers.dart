import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain_providers.dart';
import 'fort_transport_provider.dart';

final systemHealthProvider =
    FutureProvider.autoDispose<GetSystemHealthResponse>((ref) async {
  final client = ref.watch(deliverabilityServiceClientProvider);
  return client.getSystemHealth(null, GetSystemHealthRequest());
});

class FortStats {
  const FortStats({
    required this.totalDomains,
    required this.activeDomains,
    required this.suspendedDomains,
    required this.totalNodes,
    required this.healthyNodes,
    required this.totalIPs,
    required this.warmingIPs,
    required this.activePolicies,
    required this.alerts,
    required this.avgReputationScore,
  });

  factory FortStats.empty() => const FortStats(
        totalDomains: 0,
        activeDomains: 0,
        suspendedDomains: 0,
        totalNodes: 0,
        healthyNodes: 0,
        totalIPs: 0,
        warmingIPs: 0,
        activePolicies: 0,
        alerts: [],
        avgReputationScore: 0.0,
      );

  factory FortStats.fromHealth(
    GetSystemHealthResponse health,
    List<SendingDomain> domains,
  ) {
    return FortStats(
      totalDomains: health.totalDomains,
      activeDomains: health.activeDomains,
      suspendedDomains: health.suspendedDomains,
      totalNodes: health.totalMtaNodes,
      healthyNodes: health.healthyMtaNodes,
      totalIPs: health.totalIpAddresses,
      warmingIPs: health.warmingIpAddresses,
      activePolicies: health.activePolicies,
      alerts: health.alerts,
      avgReputationScore: 0.0,
    );
  }

  final int totalDomains;
  final int activeDomains;
  final int suspendedDomains;
  final int totalNodes;
  final int healthyNodes;
  final int totalIPs;
  final int warmingIPs;
  final int activePolicies;
  final List<String> alerts;
  final double avgReputationScore;
}

final fortStatsProvider = Provider.autoDispose<FortStats>((ref) {
  final healthAsync = ref.watch(systemHealthProvider);
  final domainsAsync =
      ref.watch(domainSearchProvider(const DomainSearchParams()));

  return healthAsync.when(
    data: (health) => domainsAsync.when(
      data: (domains) => FortStats.fromHealth(health, domains),
      loading: FortStats.empty,
      error: (_, __) => FortStats.fromHealth(health, const []),
    ),
    loading: FortStats.empty,
    error: (_, __) => FortStats.empty(),
  );
});
