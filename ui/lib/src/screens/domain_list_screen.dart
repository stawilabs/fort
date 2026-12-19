import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/domain_providers.dart';
import '../widgets/domain_state_badge.dart';

class DomainListScreen extends ConsumerStatefulWidget {
  const DomainListScreen({super.key});

  @override
  ConsumerState<DomainListScreen> createState() => _DomainListScreenState();
}

class _DomainListScreenState extends ConsumerState<DomainListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final domainsAsync = ref.watch(
      domainSearchProvider(DomainSearchParams(query: _searchQuery)),
    );

    return domainsAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) =>
          Scaffold(body: Center(child: Text('Failed to load domains: $error'))),
      data: (domains) => AdminEntityListPage<SendingDomain>(
        title: 'Sending Domains',
        breadcrumbs: const ['Fort', 'Domains'],
        columns: const [
          DataColumn(label: Text('Domain')),
          DataColumn(label: Text('State')),
          DataColumn(label: Text('SPF')),
          DataColumn(label: Text('DKIM')),
          DataColumn(label: Text('DMARC')),
          DataColumn(label: Text('Reputation')),
        ],
        items: domains,
        onSearch: (query) => setState(() => _searchQuery = query),
        searchHint: 'Search domains...',
        onRowNavigate: (domain) =>
            context.go('/services/fort/domains/${domain.id}', extra: domain),
        rowBuilder: (domain, selected, onSelect) => DataRow(
          selected: selected,
          onSelectChanged: (_) => onSelect(),
          cells: [
            DataCell(Text(domain.domain)),
            DataCell(DomainStateBadge(state: domain.state)),
            DataCell(_verifiedIcon(domain.spfVerified)),
            DataCell(_verifiedIcon(domain.dkimVerified)),
            DataCell(_verifiedIcon(domain.dmarcVerified)),
            DataCell(
              Text(
                domain.healthScore > 0
                    ? domain.healthScore.toStringAsFixed(0)
                    : '--',
              ),
            ),
          ],
        ),
        actions: [
          FilledButton.icon(
            onPressed: () => _showAddDomainDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Domain'),
          ),
        ],
      ),
    );
  }

  Widget _verifiedIcon(bool verified) {
    return Icon(
      verified ? Icons.check_circle : Icons.cancel,
      color: verified ? Colors.green : Colors.grey,
      size: 18,
    );
  }

  Future<void> _showAddDomainDialog(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Domain'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Domain name',
            hintText: 'example.com',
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
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      ref.read(domainNotifierProvider.notifier).create(result);
    }
  }
}
