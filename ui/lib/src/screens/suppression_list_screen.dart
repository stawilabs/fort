import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/suppression_providers.dart';

class SuppressionListScreen extends ConsumerStatefulWidget {
  const SuppressionListScreen({super.key});

  @override
  ConsumerState<SuppressionListScreen> createState() =>
      _SuppressionListScreenState();
}

class _SuppressionListScreenState
    extends ConsumerState<SuppressionListScreen> {
  final _emailController = TextEditingController();
  String? _checkedEmail;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Suppression Check')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Suppression List',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Check if an email address is on the suppression list.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      hintText: 'user@example.com',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    onSubmitted: (_) => _check(),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _check,
                  icon: const Icon(Icons.search),
                  label: const Text('Check'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_checkedEmail != null) _buildResult(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(ThemeData theme) {
    final resultAsync = ref.watch(suppressionCheckProvider(_checkedEmail!));
    return resultAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Card(
        color: theme.colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.error, color: theme.colorScheme.error),
              const SizedBox(width: 12),
              Expanded(child: Text('Error checking suppression: $e')),
            ],
          ),
        ),
      ),
      data: (response) {
        final suppressed = response.suppressed;
        final color =
            suppressed ? theme.colorScheme.error : Colors.green;
        final icon =
            suppressed ? Icons.block : Icons.check_circle;
        final label = suppressed ? 'Suppressed' : 'Not Suppressed';

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_checkedEmail!,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(label,
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: color, fontWeight: FontWeight.w600)),
                      if (suppressed && response.reason.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Reason: ${response.reason}',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _check() {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    setState(() => _checkedEmail = email);
  }
}
