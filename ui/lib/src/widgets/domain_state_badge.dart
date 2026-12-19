import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';

class DomainStateBadge extends StatelessWidget {
  const DomainStateBadge({super.key, required this.state});
  final DomainState state;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      DomainState.DOMAIN_STATE_CREATED => ('Created', Colors.blue),
      DomainState.DOMAIN_STATE_PENDING_VERIFICATION => (
        'Pending',
        Colors.orange,
      ),
      DomainState.DOMAIN_STATE_ACTIVE => ('Active', Colors.green),
      DomainState.DOMAIN_STATE_SUSPENDED => ('Suspended', Colors.red),
      DomainState.DOMAIN_STATE_VERIFICATION_FAILED => ('Failed', Colors.red),
      _ => ('Unknown', Colors.grey),
    };
    return StatusBadge(label: label, color: color);
  }
}
