import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/ip_pool_providers.dart';
import '../widgets/warmup_progress_bar.dart';

class IPPoolDetailScreen extends ConsumerWidget {
  const IPPoolDetailScreen({super.key, required this.poolId, this.initialPool});

  final String poolId;
  final IPPool? initialPool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poolAsync = ref.watch(ipPoolByIdProvider(poolId));
    final notifierState = ref.watch(ipPoolNotifierProvider);

    final pool = poolAsync.value ?? initialPool;
    if (pool == null) {
      return poolAsync.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) =>
            Scaffold(body: Center(child: Text('Failed to load pool: $e'))),
        data: (_) =>
            const Scaffold(body: Center(child: Text('Pool not found'))),
      );
    }

    final theme = Theme.of(context);
    final isPaused = pool.state == 'paused';

    return Scaffold(
      appBar: AppBar(
        title: Text(pool.name),
        actions: [
          if (!isPaused)
            TextButton.icon(
              onPressed: notifierState.isLoading
                  ? null
                  : () => _showPauseDialog(context, ref, pool.id),
              icon: const Icon(Icons.pause),
              label: const Text('Pause'),
            ),
          if (isPaused)
            TextButton.icon(
              onPressed: notifierState.isLoading
                  ? null
                  : () => ref
                        .read(ipPoolNotifierProvider.notifier)
                        .resume(pool.id),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Resume'),
            ),
          FilledButton.icon(
            onPressed: () => _showAddIPDialog(context, ref, pool.id),
            icon: const Icon(Icons.add),
            label: const Text('Add IP'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Pool info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pool Details', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _infoRow(theme, 'Name', pool.name),
                  _infoRow(theme, 'Purpose', pool.purpose),
                  _infoRow(
                    theme,
                    'State',
                    pool.state.isNotEmpty ? pool.state : 'active',
                  ),
                  _infoRow(theme, 'IP Count', '${pool.addresses.length}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // IP Addresses
          Text('IP Addresses', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (pool.addresses.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No IP addresses in this pool')),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('IP Address')),
                  DataColumn(label: Text('PTR Record')),
                  DataColumn(label: Text('Warmup')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: pool.addresses
                    .map(
                      (addr) => DataRow(
                        cells: [
                          DataCell(Text(addr.ip)),
                          DataCell(
                            Text(
                              addr.ptrRecord.isNotEmpty ? addr.ptrRecord : '--',
                            ),
                          ),
                          DataCell(
                            SizedBox(
                              width: 160,
                              child: WarmupProgressBar(
                                warmupState: addr.warmupState,
                                currentDay: addr.warmupDay,
                              ),
                            ),
                          ),
                          DataCell(
                            IconButton(
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                color: Colors.red,
                                size: 20,
                              ),
                              tooltip: 'Remove IP',
                              onPressed: notifierState.isLoading
                                  ? null
                                  : () => ref
                                        .read(ipPoolNotifierProvider.notifier)
                                        .removeIP(pool.id, addr.id),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }

  Future<void> _showPauseDialog(
    BuildContext context,
    WidgetRef ref,
    String poolId,
  ) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pause Pool'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Reason',
            hintText: 'Why is this pool being paused?',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Pause'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref.read(ipPoolNotifierProvider.notifier).pause(poolId, result);
    }
  }

  Future<void> _showAddIPDialog(
    BuildContext context,
    WidgetRef ref,
    String poolId,
  ) async {
    final ipController = TextEditingController();
    final ptrController = TextEditingController();
    final result = await showDialog<(String, String)?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add IP Address'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ipController,
              decoration: const InputDecoration(
                labelText: 'IP Address',
                hintText: '192.168.1.1',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ptrController,
              decoration: const InputDecoration(
                labelText: 'PTR Record (optional)',
                hintText: 'mail.example.com',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx)
                    .pop((ipController.text.trim(), ptrController.text.trim())),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result != null && result.$1.isNotEmpty) {
      ref
          .read(ipPoolNotifierProvider.notifier)
          .addIP(
            poolId,
            result.$1,
            ptrRecord: result.$2.isNotEmpty ? result.$2 : null,
          );
    }
  }
}
