import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:material_ui/material_ui.dart';

class WarmupProgressBar extends StatelessWidget {
  const WarmupProgressBar({
    super.key,
    required this.warmupState,
    required this.currentDay,
    this.totalDays = 30,
  });

  final WarmupState warmupState;
  final int currentDay;
  final int totalDays;

  @override
  Widget build(BuildContext context) {
    final progress = (currentDay / totalDays).clamp(0.0, 1.0);
    final theme = Theme.of(context);

    final (color, label) = switch (warmupState) {
      WarmupState.WARMUP_STATE_NEW => (Colors.blue, 'New'),
      WarmupState.WARMUP_STATE_WARMING => (Colors.orange, 'Warming'),
      WarmupState.WARMUP_STATE_PAUSED => (Colors.grey, 'Paused'),
      WarmupState.WARMUP_STATE_WARM => (Colors.green, 'Warm'),
      WarmupState.WARMUP_STATE_COOLING => (Colors.amber, 'Cooling'),
      _ => (Colors.grey, 'Unknown'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
            Text(
              'Day $currentDay/$totalDays',
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: color.withValues(alpha: 0.15),
          valueColor: AlwaysStoppedAnimation(color),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }
}
