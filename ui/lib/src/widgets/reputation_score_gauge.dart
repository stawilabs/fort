import 'dart:math' as math;

import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:material_ui/material_ui.dart';

class ReputationScoreGauge extends StatelessWidget {
  const ReputationScoreGauge({
    super.key,
    required this.score,
    required this.band,
    this.size = 120,
  });

  final double score;
  final ReputationBand band;
  final double size;

  Color get _color => switch (band) {
    ReputationBand.REPUTATION_BAND_EXCELLENT => Colors.green,
    ReputationBand.REPUTATION_BAND_GOOD => Colors.lightGreen,
    ReputationBand.REPUTATION_BAND_FAIR => Colors.orange,
    ReputationBand.REPUTATION_BAND_BAD => Colors.deepOrange,
    ReputationBand.REPUTATION_BAND_CRITICAL => Colors.red,
    _ => Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GaugePainter(
          score: score,
          color: _color,
          trackColor: theme.colorScheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                score.toStringAsFixed(0),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _color,
                ),
              ),
              Text('/ 100', style: theme.textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.score,
    required this.color,
    required this.trackColor,
  });

  final double score;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;
    final sweepValue = sweepTotal * (score / 100).clamp(0.0, 1.0);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = trackColor;

    final valuePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal,
      false,
      trackPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepValue,
      false,
      valuePaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      score != old.score || color != old.color;
}
