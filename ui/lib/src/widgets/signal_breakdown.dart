import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

class SignalBreakdown extends StatelessWidget {
  const SignalBreakdown({super.key, required this.snapshot});
  final ReputationSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final signals = [
      _Signal('DKIM', snapshot.dkimPassRate * 100, Colors.green),
      _Signal('SPF', snapshot.spfPassRate * 100, Colors.blue),
      _Signal('Bounce', (1 - snapshot.bounceRate) * 100, Colors.red),
      _Signal('Complaint', (1 - snapshot.complaintRate) * 100, Colors.purple),
      _Signal('Deferral', (1 - snapshot.deferralRate) * 100, Colors.orange),
    ];

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 100,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= signals.length)
                    return const SizedBox.shrink();
                  return Text(
                    signals[idx].label,
                    style: theme.textTheme.labelSmall,
                  );
                },
              ),
            ),
          ),
          barGroups: signals
              .asMap()
              .entries
              .map(
                (e) => BarChartGroupData(
                  x: e.key,
                  barRods: [
                    BarChartRodData(
                      toY: e.value.value,
                      color: e.value.color,
                      width: 20,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _Signal {
  const _Signal(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}
