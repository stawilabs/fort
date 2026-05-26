import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';

class DKIMKeyStateBadge extends StatelessWidget {
  const DKIMKeyStateBadge({super.key, required this.state});
  final DKIMKeyState state;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      DKIMKeyState.DKIM_KEY_STATE_GENERATED => ('Generated', Colors.blue),
      DKIMKeyState.DKIM_KEY_STATE_PROPAGATING => ('Propagating', Colors.orange),
      DKIMKeyState.DKIM_KEY_STATE_ACTIVE => ('Active', Colors.green),
      DKIMKeyState.DKIM_KEY_STATE_RETIRING => ('Retiring', Colors.amber),
      DKIMKeyState.DKIM_KEY_STATE_RETIRED => ('Retired', Colors.grey),
      DKIMKeyState.DKIM_KEY_STATE_REVOKED => ('Revoked', Colors.red),
      _ => ('Unknown', Colors.grey),
    };
    return StatusBadge(label: label, color: color);
  }
}
