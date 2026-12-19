import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';

class ReputationBandBadge extends StatelessWidget {
  const ReputationBandBadge({super.key, required this.band});
  final ReputationBand band;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (band) {
      ReputationBand.REPUTATION_BAND_EXCELLENT => ('Excellent', Colors.green),
      ReputationBand.REPUTATION_BAND_GOOD => ('Good', Colors.lightGreen),
      ReputationBand.REPUTATION_BAND_FAIR => ('Fair', Colors.orange),
      ReputationBand.REPUTATION_BAND_BAD => ('Bad', Colors.deepOrange),
      ReputationBand.REPUTATION_BAND_CRITICAL => ('Critical', Colors.red),
      _ => ('Unknown', Colors.grey),
    };
    return StatusBadge(label: label, color: color);
  }
}
