import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/policy_providers.dart';

class PolicyListScreen extends ConsumerStatefulWidget {
  const PolicyListScreen({super.key});

  @override
  ConsumerState<PolicyListScreen> createState() => _PolicyListScreenState();
}

class _PolicyListScreenState extends ConsumerState<PolicyListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final policiesAsync = ref.watch(
      policySearchProvider(PolicySearchParams(query: _searchQuery)),
    );

    return policiesAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        body: Center(child: Text('Failed to load policies: $error')),
      ),
      data: (policies) => AdminEntityListPage<Policy>(
        title: 'Policies',
        breadcrumbs: const ['Fort', 'Policies'],
        columns: const [
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Priority'), numeric: true),
          DataColumn(label: Text('Enabled')),
          DataColumn(label: Text('Cooldown')),
          DataColumn(label: Text('Last Fired')),
        ],
        items: policies,
        onSearch: (query) => setState(() => _searchQuery = query),
        searchHint: 'Search policies...',
        onRowNavigate: (policy) =>
            context.go('/services/fort/policies/${policy.id}', extra: policy),
        rowBuilder: (policy, selected, onSelect) => DataRow(
          selected: selected,
          onSelectChanged: (_) => onSelect(),
          cells: [
            DataCell(Text(policy.name)),
            DataCell(Text('${policy.priority}')),
            DataCell(
              Switch(
                value: policy.enabled,
                onChanged: (value) {
                  ref
                      .read(policyNotifierProvider.notifier)
                      .update(id: policy.id, enabled: value);
                },
              ),
            ),
            DataCell(
              Text(
                policy.cooldownSeconds > 0
                    ? '${policy.cooldownSeconds}s'
                    : '--',
              ),
            ),
            DataCell(
              Text(
                policy.hasLastFired()
                    ? _formatTimestamp(policy.lastFired)
                    : 'Never',
              ),
            ),
          ],
        ),
        actions: [
          FilledButton.icon(
            onPressed: () => context.go('/services/fort/policies/new'),
            icon: const Icon(Icons.add),
            label: const Text('New Policy'),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    try {
      final dt = timestamp.toDateTime();
      final diff = DateTime.now().toUtc().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '--';
    }
  }
}
