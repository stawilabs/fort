import 'package:antinvestor_api_deliverability/antinvestor_api_deliverability.dart';
import 'package:antinvestor_ui_core/antinvestor_ui_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/domain_providers.dart';
import '../widgets/dkim_key_state_badge.dart';
import '../widgets/dns_record_card.dart';
import '../widgets/domain_state_badge.dart';
import '../widgets/reputation_score_gauge.dart';

class DomainDetailScreen extends ConsumerWidget {
  const DomainDetailScreen({
    super.key,
    required this.domainId,
    this.initialDomain,
  });

  final String domainId;
  final SendingDomain? initialDomain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domainAsync = ref.watch(domainByIdProvider(domainId));
    final healthAsync = ref.watch(domainHealthProvider(domainId));
    final dkimKeysAsync = ref.watch(dkimKeysProvider(domainId));
    final notifierState = ref.watch(domainNotifierProvider);

    final domain = domainAsync.valueOrNull ?? initialDomain;
    if (domain == null) {
      return domainAsync.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Scaffold(
          body: Center(child: Text('Failed to load domain: $e')),
        ),
        data: (_) => const Scaffold(
          body: Center(child: Text('Domain not found')),
        ),
      );
    }

    final theme = Theme.of(context);
    final health = healthAsync.valueOrNull;
    final dkimKeys = dkimKeysAsync.valueOrNull ?? [];
    final isActive = domain.state == DomainState.DOMAIN_STATE_ACTIVE;
    final isSuspended = domain.state == DomainState.DOMAIN_STATE_SUSPENDED;
    final isPending =
        domain.state == DomainState.DOMAIN_STATE_PENDING_VERIFICATION;

    return Scaffold(
      appBar: AppBar(
        title: Text(domain.domain),
        actions: [
          if (isPending || isActive)
            TextButton.icon(
              onPressed: notifierState.isLoading
                  ? null
                  : () => ref
                      .read(domainNotifierProvider.notifier)
                      .verify(domain.id),
              icon: const Icon(Icons.verified),
              label: const Text('Verify DNS'),
            ),
          if (isActive)
            TextButton.icon(
              onPressed: notifierState.isLoading
                  ? null
                  : () => _showPauseDialog(context, ref, domain.id),
              icon: const Icon(Icons.pause),
              label: const Text('Pause'),
            ),
          if (isSuspended)
            TextButton.icon(
              onPressed: notifierState.isLoading
                  ? null
                  : () => ref
                      .read(domainNotifierProvider.notifier)
                      .resume(domain.id),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Resume'),
            ),
          if (isActive)
            TextButton.icon(
              onPressed: notifierState.isLoading
                  ? null
                  : () => ref
                      .read(domainNotifierProvider.notifier)
                      .rotateDKIM(domain.id, 'rsa'),
              icon: const Icon(Icons.rotate_right),
              label: const Text('Rotate DKIM'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header row: state badge + reputation gauge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(domain.domain,
                        style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    DomainStateBadge(state: domain.state),
                    const SizedBox(height: 16),
                    Text('Health Score',
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      domain.healthScore > 0
                          ? '${domain.healthScore.toStringAsFixed(1)}%'
                          : 'Not available',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              if (health?.hasReputation() == true)
                ReputationScoreGauge(
                  score: health!.reputation.score,
                  band: health.reputation.band,
                ),
            ],
          ),
          const SizedBox(height: 24),

          // DNS Records
          Text('DNS Records', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          DNSRecordCard(
            label: 'SPF',
            verified: domain.spfVerified,
            details: domain.spfRecord.isNotEmpty ? domain.spfRecord : null,
          ),
          DNSRecordCard(
            label: 'DKIM',
            verified: domain.dkimVerified,
          ),
          DNSRecordCard(
            label: 'DMARC',
            verified: domain.dmarcVerified,
            details: domain.dmarcPolicy.isNotEmpty
                ? 'p=${domain.dmarcPolicy} pct=${domain.dmarcPct}'
                : null,
          ),
          const SizedBox(height: 24),

          // Health warnings
          if (health != null && health.warnings.isNotEmpty) ...[
            Text('Warnings', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final warning in health.warnings)
              Card(
                color: theme.colorScheme.errorContainer,
                child: ListTile(
                  leading: Icon(Icons.warning_amber_rounded,
                      color: theme.colorScheme.error),
                  title: Text(warning),
                ),
              ),
            const SizedBox(height: 24),
          ],

          // DKIM Keys
          Text('DKIM Keys', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (dkimKeysAsync.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (dkimKeys.isEmpty)
            const Text('No DKIM keys found')
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Selector')),
                  DataColumn(label: Text('Algorithm')),
                  DataColumn(label: Text('State')),
                  DataColumn(label: Text('Public Key')),
                ],
                rows: dkimKeys
                    .map((key) => DataRow(cells: [
                          DataCell(Text(key.selector)),
                          DataCell(Text(key.algorithm)),
                          DataCell(DKIMKeyStateBadge(state: key.state)),
                          DataCell(
                            SizedBox(
                              width: 200,
                              child: Text(
                                key.publicKey,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ]))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showPauseDialog(
      BuildContext context, WidgetRef ref, String domainId) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pause Domain'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Reason',
            hintText: 'Why is this domain being paused?',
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
      ref.read(domainNotifierProvider.notifier).pause(domainId, result);
    }
  }
}
