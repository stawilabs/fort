import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics_states.dart';
import 'fort_analytics_spec.dart';

/// Gate-backed email activity for the Fort dashboard.
///
/// Renders the KPIs and charts declared by [fortAnalyticsSpec] through the
/// shared `analyticsDataSourceProvider`, with a time-range selector and
/// friendly error states for analytics gate failures.
class FortActivitySection extends ConsumerStatefulWidget {
  const FortActivitySection({super.key});

  @override
  ConsumerState<FortActivitySection> createState() =>
      _FortActivitySectionState();
}

class _FortActivitySectionState extends ConsumerState<FortActivitySection> {
  AnalyticsTimeRange _range = AnalyticsTimeRange.last30Days();

  void _refresh() {
    ref.invalidate(serviceMetricsProvider);
    ref.invalidate(serviceTimeSeriesProvider);
    ref.invalidate(serviceDistributionProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metricsAsync = ref.watch(
      serviceMetricsProvider(
        ServiceMetricsParams(fortAnalyticsSpec.service, timeRange: _range),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Email Activity',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh activity',
              onPressed: _refresh,
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: TimeRangeSelector(
            value: _range,
            onChanged: (range) => setState(() => _range = range),
          ),
        ),
        const SizedBox(height: 16),
        metricsAsync.when(
          data: (metrics) => MetricsRow(metrics: metrics),
          loading: () => MetricsRow(
            metrics: const [],
            isLoading: true,
            skeletonCount: fortAnalyticsSpec.kpis.length,
          ),
          error: (error, _) =>
              AnalyticsErrorCard(error: error, onRetry: _refresh),
        ),
        const SizedBox(height: 16),
        _ChartGrid(
          charts: [
            for (final chart in fortAnalyticsSpec.charts)
              _ChartCard(chart: chart, timeRange: _range, onRetry: _refresh),
          ],
        ),
      ],
    );
  }
}

/// Responsive 2-column grid on desktop, single column otherwise.
class _ChartGrid extends StatelessWidget {
  const _ChartGrid({required this.charts});

  final List<Widget> charts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return Column(
            children: [
              for (var i = 0; i < charts.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                charts[i],
              ],
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < charts.length; i += 2) {
          if (i > 0) rows.add(const SizedBox(height: 16));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: charts[i]),
                  const SizedBox(width: 16),
                  Expanded(
                    child: i + 1 < charts.length
                        ? charts[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

class _ChartCard extends ConsumerWidget {
  const _ChartCard({
    required this.chart,
    required this.timeRange,
    required this.onRetry,
  });

  final ChartConfig chart;
  final AnalyticsTimeRange timeRange;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chart.label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          if (chart.type == ChartType.timeSeries)
            _timeSeries(ref)
          else
            _distribution(ref),
        ],
      ),
    );
  }

  Widget _timeSeries(WidgetRef ref) {
    final async = ref.watch(
      serviceTimeSeriesProvider(
        ServiceTimeSeriesParams(
          fortAnalyticsSpec.service,
          chart.metric,
          timeRange: timeRange,
        ),
      ),
    );
    return async.when(
      data: (series) => TimeSeriesChart(
        series: series,
        granularity: chart.granularity ?? timeRange.granularity,
      ),
      loading: () => const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => AnalyticsErrorCard(error: error, onRetry: onRetry),
    );
  }

  Widget _distribution(WidgetRef ref) {
    final async = ref.watch(
      serviceDistributionProvider(
        ServiceDistributionParams(
          fortAnalyticsSpec.service,
          chart.metric,
          chart.groupBy ?? '',
          timeRange: timeRange,
        ),
      ),
    );
    return async.when(
      data: (segments) => DistributionChart(segments: segments),
      loading: () => const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => AnalyticsErrorCard(error: error, onRetry: onRetry),
    );
  }
}
