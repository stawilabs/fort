import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/domain_providers.dart';
import '../providers/reputation_providers.dart';
import '../widgets/delivery_rate_chart.dart';
import '../widgets/reputation_band_badge.dart';
import '../widgets/reputation_score_gauge.dart';
import '../widgets/signal_breakdown.dart';

class ReputationScreen extends ConsumerStatefulWidget {
  const ReputationScreen({super.key});

  @override
  ConsumerState<ReputationScreen> createState() => _ReputationScreenState();
}

class _ReputationScreenState extends ConsumerState<ReputationScreen> {
  String? _selectedDomain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final domainsAsync = ref.watch(
      domainSearchProvider(const DomainSearchParams()),
    );
    final domains = domainsAsync.value ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Reputation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Reputation Monitor', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Monitor domain reputation scores and signal breakdown.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          // Domain selector
          DropdownButtonFormField<String>(
            initialValue: _selectedDomain,
            decoration: const InputDecoration(
              labelText: 'Select domain',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.domain),
            ),
            items: domains
                .map(
                  (d) =>
                      DropdownMenuItem(value: d.domain, child: Text(d.domain)),
                )
                .toList(),
            onChanged: (value) => setState(() => _selectedDomain = value),
            hint: domainsAsync.isLoading
                ? const Text('Loading domains...')
                : const Text('Choose a domain'),
          ),
          const SizedBox(height: 24),

          if (_selectedDomain != null) _buildReputationView(theme),
        ],
      ),
    );
  }

  Widget _buildReputationView(ThemeData theme) {
    final reputationAsync = ref.watch(
      reputationProvider(ReputationParams(domain: _selectedDomain!)),
    );
    final now = DateTime.now().toUtc();
    final historyAsync = ref.watch(
      reputationHistoryProvider(
        ReputationHistoryParams(
          domain: _selectedDomain!,
          start: now.subtract(const Duration(days: 30)),
          end: now,
        ),
      ),
    );

    return reputationAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (e, _) => Card(
        color: theme.colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Failed to load reputation: $e'),
        ),
      ),
      data: (snapshot) {
        if (snapshot == null) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('No reputation data available for this domain'),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score gauge + Signal breakdown side by side
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Reputation Score',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          ReputationScoreGauge(
                            score: snapshot.score,
                            band: snapshot.band,
                            size: 140,
                          ),
                          const SizedBox(height: 8),
                          ReputationBandBadge(band: snapshot.band),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Signal Breakdown',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          SignalBreakdown(snapshot: snapshot),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Key metrics chips
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Key Metrics', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _metricChip(
                          theme,
                          'Bounce',
                          '${(snapshot.bounceRate * 100).toStringAsFixed(2)}%',
                          _rateColor(snapshot.bounceRate, inverted: true),
                        ),
                        _metricChip(
                          theme,
                          'Deferral',
                          '${(snapshot.deferralRate * 100).toStringAsFixed(2)}%',
                          _rateColor(snapshot.deferralRate, inverted: true),
                        ),
                        _metricChip(
                          theme,
                          'Complaint',
                          '${(snapshot.complaintRate * 100).toStringAsFixed(2)}%',
                          _rateColor(snapshot.complaintRate, inverted: true),
                        ),
                        _metricChip(
                          theme,
                          'DKIM Pass',
                          '${(snapshot.dkimPassRate * 100).toStringAsFixed(1)}%',
                          _rateColor(snapshot.dkimPassRate),
                        ),
                        _metricChip(
                          theme,
                          'SPF Pass',
                          '${(snapshot.spfPassRate * 100).toStringAsFixed(1)}%',
                          _rateColor(snapshot.spfPassRate),
                        ),
                        _metricChip(
                          theme,
                          'Blocklist',
                          '${snapshot.blocklistCount}',
                          snapshot.blocklistCount > 0
                              ? Colors.red
                              : Colors.green,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 30-day trend chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('30-Day Trend', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Bounce, deferral, and complaint rates over time',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    historyAsync.when(
                      loading: () => const SizedBox(
                        height: 200,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (e, _) => SizedBox(
                        height: 200,
                        child: Center(
                          child: Text('Failed to load history: $e'),
                        ),
                      ),
                      data: (snapshots) =>
                          DeliveryRateChart(snapshots: snapshots),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _metricChip(ThemeData theme, String label, String value, Color color) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color, radius: 6),
      label: Text('$label: $value'),
      backgroundColor: color.withValues(alpha: 0.08),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
    );
  }

  Color _rateColor(double rate, {bool inverted = false}) {
    // For pass rates: higher is better. For bounce/complaint: lower is better.
    final effective = inverted ? rate : (1 - rate);
    if (effective < 0.01) return Colors.green;
    if (effective < 0.05) return Colors.orange;
    return Colors.red;
  }
}
