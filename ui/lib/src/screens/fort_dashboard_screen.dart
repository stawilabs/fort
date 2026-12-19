import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../analytics/fort_activity_section.dart';
import '../providers/stats_providers.dart';

class FortDashboardScreen extends ConsumerWidget {
  const FortDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(fortStatsProvider);
    final healthAsync = ref.watch(systemHealthProvider);

    final events = <ServiceEvent>[
      for (final alert in stats.alerts)
        ServiceEvent(
          title: alert,
          timeAgo: 'now',
          icon: Icons.warning_amber_rounded,
          severity: EventSeverity.warning,
        ),
    ];

    return ServiceAnalyticsPage(
      title: 'Fort Dashboard',
      breadcrumbs: const ['Fort'],
      kpis: [
        ServiceKpi(
          label: 'Active Domains',
          value: '${stats.activeDomains}',
          change: '${stats.totalDomains} total',
          icon: Icons.domain,
        ),
        ServiceKpi(
          label: 'Reputation',
          value: stats.avgReputationScore > 0
              ? stats.avgReputationScore.toStringAsFixed(0)
              : '--',
          change: 'avg score',
          icon: Icons.trending_up,
        ),
        ServiceKpi(
          label: 'Healthy Nodes',
          value: '${stats.healthyNodes}/${stats.totalNodes}',
          changePositive: stats.healthyNodes == stats.totalNodes,
          icon: Icons.dns,
        ),
        ServiceKpi(
          label: 'Warming IPs',
          value: '${stats.warmingIPs}',
          change: '${stats.totalIPs} total',
          icon: Icons.whatshot,
        ),
      ],
      chartTitle: 'Domain State Summary',
      chartSubtitle: 'Breakdown of sending domain states',
      chartWidget: _DomainStateSummary(
        active: stats.activeDomains,
        suspended: stats.suspendedDomains,
        other:
            stats.totalDomains - stats.activeDomains - stats.suspendedDomains,
      ),
      events: events,
      onViewAllEvents: events.isNotEmpty ? () {} : null,
      bottomSection: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          healthAsync.when(
            data: (_) => const SizedBox.shrink(),
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Failed to load system health: $e',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
          // Gate-backed activity trends (delivery events, complaints,
          // policy decisions, verifications) from the Thesa analytics API.
          const FortActivitySection(),
        ],
      ),
    );
  }
}

class _DomainStateSummary extends StatelessWidget {
  const _DomainStateSummary({
    required this.active,
    required this.suspended,
    required this.other,
  });

  final int active;
  final int suspended;
  final int other;

  @override
  Widget build(BuildContext context) {
    final total = active + suspended + other;
    if (total == 0) {
      return const Center(child: Text('No domains'));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          _bar(context, 'Active', active, total, Colors.green),
          const SizedBox(height: 8),
          _bar(context, 'Suspended', suspended, total, Colors.red),
          const SizedBox(height: 8),
          _bar(context, 'Other', other, total, Colors.grey),
        ],
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    String label,
    int count,
    int total,
    Color color,
  ) {
    final fraction = total > 0 ? count / total : 0.0;
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: theme.textTheme.bodySmall),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: fraction,
            backgroundColor: color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 16,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: Text(
            '$count',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
