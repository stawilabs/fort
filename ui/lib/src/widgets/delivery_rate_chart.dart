import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

class DeliveryRateChart extends StatelessWidget {
  const DeliveryRateChart({super.key, required this.snapshots});
  final List<ReputationSnapshot> snapshots;

  @override
  Widget build(BuildContext context) {
    if (snapshots.isEmpty) {
      return const Center(child: Text('No data available'));
    }
    final theme = Theme.of(context);
    final sorted = [...snapshots]
      ..sort(
        (a, b) =>
            a.computedAt.toDateTime().compareTo(b.computedAt.toDateTime()),
      );

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineBarsData: [
            _line(sorted, (s) => s.bounceRate * 100, Colors.red),
            _line(sorted, (s) => s.deferralRate * 100, Colors.orange),
            _line(sorted, (s) => s.complaintRate * 100, Colors.deepPurple),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.surfaceContainer,
            ),
          ),
        ),
      ),
    );
  }

  LineChartBarData _line(
    List<ReputationSnapshot> data,
    double Function(ReputationSnapshot) getValue,
    Color color,
  ) {
    return LineChartBarData(
      spots: data
          .asMap()
          .entries
          .map((e) => FlSpot(e.key.toDouble(), getValue(e.value)))
          .toList(),
      isCurved: true,
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.08),
      ),
    );
  }
}
