import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/ip_pool_providers.dart';

class IPPoolListScreen extends ConsumerStatefulWidget {
  const IPPoolListScreen({super.key});

  @override
  ConsumerState<IPPoolListScreen> createState() => _IPPoolListScreenState();
}

class _IPPoolListScreenState extends ConsumerState<IPPoolListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final poolsAsync = ref.watch(
      ipPoolSearchProvider(PoolSearchParams(query: _searchQuery)),
    );

    return poolsAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        body: Center(child: Text('Failed to load IP pools: $error')),
      ),
      data: (pools) => AdminEntityListPage<IPPool>(
        title: 'IP Pools',
        breadcrumbs: const ['Fort', 'IP Pools'],
        columns: const [
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Purpose')),
          DataColumn(label: Text('State')),
          DataColumn(label: Text('IPs'), numeric: true),
        ],
        items: pools,
        onSearch: (query) => setState(() => _searchQuery = query),
        searchHint: 'Search pools...',
        onRowNavigate: (pool) =>
            context.go('/services/fort/pools/${pool.id}', extra: pool),
        rowBuilder: (pool, selected, onSelect) => DataRow(
          selected: selected,
          onSelectChanged: (_) => onSelect(),
          cells: [
            DataCell(Text(pool.name)),
            DataCell(Text(pool.purpose)),
            DataCell(
              StatusBadge(
                label: pool.state.isNotEmpty ? pool.state : 'active',
                color: pool.state == 'paused' ? Colors.orange : Colors.green,
              ),
            ),
            DataCell(Text('${pool.addresses.length}')),
          ],
        ),
        actions: [
          FilledButton.icon(
            onPressed: () => _showCreatePoolDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Create Pool'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreatePoolDialog(BuildContext context) async {
    final nameController = TextEditingController();
    String selectedPurpose = 'transactional';

    final result = await showDialog<(String, String)?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create IP Pool'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Pool name',
                  hintText: 'e.g. production-pool-1',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedPurpose,
                decoration: const InputDecoration(labelText: 'Purpose'),
                items: const [
                  DropdownMenuItem(
                    value: 'transactional',
                    child: Text('Transactional'),
                  ),
                  DropdownMenuItem(
                    value: 'marketing',
                    child: Text('Marketing'),
                  ),
                  DropdownMenuItem(value: 'shared', child: Text('Shared')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setDialogState(() => selectedPurpose = v);
                  }
                },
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
                      .pop((nameController.text.trim(), selectedPurpose)),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    if (result != null && result.$1.isNotEmpty) {
      ref
          .read(ipPoolNotifierProvider.notifier)
          .create(result.$1, purpose: result.$2);
    }
  }
}
