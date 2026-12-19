import 'package:protobuf/well_known_types/google/protobuf/struct.pb.dart';
import 'package:material_ui/material_ui.dart';

class PolicyConditionTree extends StatelessWidget {
  const PolicyConditionTree({super.key, required this.conditions});
  final Struct? conditions;

  @override
  Widget build(BuildContext context) {
    if (conditions == null || conditions!.fields.isEmpty) {
      return const Text('No conditions defined');
    }
    return _buildNode(context, conditions!.fields, 0);
  }

  Widget _buildNode(
    BuildContext context,
    Map<String, Value> fields,
    int depth,
  ) {
    final theme = Theme.of(context);
    final entries = <Widget>[];

    final op = fields['op']?.stringValue ?? '';
    if (op.isNotEmpty) {
      entries.add(
        Padding(
          padding: EdgeInsets.only(left: depth * 16.0),
          child: Text(
            op.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
        ),
      );
    }

    if (fields.containsKey('signal')) {
      final signal = fields['signal']?.stringValue ?? '';
      final operator = fields['operator']?.stringValue ?? '';
      final value =
          fields['value']?.stringValue ??
          fields['value']?.numberValue.toString() ??
          '';
      entries.add(
        Padding(
          padding: EdgeInsets.only(left: depth * 16.0),
          child: Text(
            '$signal $operator $value',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final conditionsField = fields['conditions'];
    if (conditionsField != null && conditionsField.hasListValue()) {
      for (final child in conditionsField.listValue.values) {
        if (child.hasStructValue()) {
          entries.add(_buildNode(context, child.structValue.fields, depth + 1));
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: entries,
    );
  }
}
