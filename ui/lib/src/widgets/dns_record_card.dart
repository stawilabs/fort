import 'package:material_ui/material_ui.dart';

class DNSRecordCard extends StatelessWidget {
  const DNSRecordCard({
    super.key,
    required this.label,
    required this.verified,
    this.details,
  });

  final String label;
  final bool verified;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = verified ? Colors.green : Colors.orange;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              verified ? Icons.check_circle : Icons.warning_amber_rounded,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (details != null)
                    Text(
                      details!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              verified ? 'Verified' : 'Pending',
              style: theme.textTheme.labelMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
