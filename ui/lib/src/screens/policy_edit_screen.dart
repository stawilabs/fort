import 'package:stawi_api_deliverability/stawi_api_deliverability.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/policy_providers.dart';
import '../widgets/policy_condition_tree.dart';

class PolicyEditScreen extends ConsumerStatefulWidget {
  const PolicyEditScreen({super.key, this.policyId, this.initialPolicy});

  final String? policyId;
  final Policy? initialPolicy;

  @override
  ConsumerState<PolicyEditScreen> createState() => _PolicyEditScreenState();
}

class _PolicyEditScreenState extends ConsumerState<PolicyEditScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priorityController;
  late final TextEditingController _cooldownController;

  bool get _isEditing => widget.policyId != null;

  @override
  void initState() {
    super.initState();
    final policy = widget.initialPolicy;
    _nameController = TextEditingController(text: policy?.name ?? '');
    _descriptionController = TextEditingController(
      text: policy?.description ?? '',
    );
    _priorityController = TextEditingController(
      text: policy != null ? '${policy.priority}' : '0',
    );
    _cooldownController = TextEditingController(
      text: policy != null ? '${policy.cooldownSeconds}' : '0',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priorityController.dispose();
    _cooldownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifierState = ref.watch(policyNotifierProvider);
    final theme = Theme.of(context);
    final policy = widget.initialPolicy;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Policy' : 'New Policy'),
        actions: [
          FilledButton(
            onPressed: notifierState.isLoading ? null : _save,
            child: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Policy Details', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      hintText: 'e.g. High bounce rate throttle',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'What does this policy do?',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _priorityController,
                          decoration: const InputDecoration(
                            labelText: 'Priority',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _cooldownController,
                          decoration: const InputDecoration(
                            labelText: 'Cooldown (seconds)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Show conditions for existing policies
          if (_isEditing && policy != null && policy.hasConditions()) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Conditions', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    PolicyConditionTree(conditions: policy.conditions),
                  ],
                ),
              ),
            ),
          ],

          if (notifierState.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Card(
                color: theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Error: ${notifierState.error}',
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Name is required')));
      return;
    }

    final priority = int.tryParse(_priorityController.text.trim());
    final cooldown = int.tryParse(_cooldownController.text.trim());
    final description = _descriptionController.text.trim();

    if (_isEditing) {
      await ref
          .read(policyNotifierProvider.notifier)
          .update(
            id: widget.policyId!,
            name: name,
            description: description.isNotEmpty ? description : null,
            priority: priority,
            cooldownSeconds: cooldown,
          );
    } else {
      await ref
          .read(policyNotifierProvider.notifier)
          .create(
            name: name,
            description: description.isNotEmpty ? description : null,
            priority: priority,
            cooldownSeconds: cooldown,
          );
    }

    if (mounted && !ref.read(policyNotifierProvider).hasError) {
      context.go('/services/fort/policies');
    }
  }
}
