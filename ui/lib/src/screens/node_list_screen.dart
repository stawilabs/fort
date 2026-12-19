import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/node_providers.dart';

class NodeListScreen extends ConsumerStatefulWidget {
  const NodeListScreen({super.key});

  @override
  ConsumerState<NodeListScreen> createState() => _NodeListScreenState();
}

class _NodeListScreenState extends ConsumerState<NodeListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final nodesAsync = ref.watch(
      nodeSearchProvider(NodeSearchParams(query: _searchQuery)),
    );

    return nodesAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) =>
          Scaffold(body: Center(child: Text('Failed to load nodes: $error'))),
      data: (nodes) => AdminEntityListPage<MTANode>(
        title: 'MTA Nodes',
        breadcrumbs: const ['Fort', 'Nodes'],
        columns: const [
          DataColumn(label: Text('Hostname')),
          DataColumn(label: Text('Type')),
          DataColumn(label: Text('State')),
          DataColumn(label: Text('Last Seen')),
        ],
        items: nodes,
        onSearch: (query) => setState(() => _searchQuery = query),
        searchHint: 'Search nodes...',
        rowBuilder: (node, selected, onSelect) => DataRow(
          selected: selected,
          onSelectChanged: (_) => onSelect(),
          cells: [
            DataCell(Text(node.hostname)),
            DataCell(Text(node.nodeType)),
            DataCell(
              StatusBadge(
                label: node.state.isNotEmpty ? node.state : 'unknown',
                color: _stateColor(node.state),
              ),
            ),
            DataCell(
              Text(
                node.hasLastSeen() ? _formatLastSeen(node.lastSeen) : 'Never',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _stateColor(String state) {
    return switch (state.toLowerCase()) {
      'healthy' || 'active' || 'online' => Colors.green,
      'degraded' || 'warming' => Colors.orange,
      'offline' || 'down' => Colors.red,
      'draining' => Colors.amber,
      _ => Colors.grey,
    };
  }

  String _formatLastSeen(dynamic timestamp) {
    try {
      final dt = timestamp.toDateTime();
      final diff = DateTime.now().toUtc().difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '--';
    }
  }
}
