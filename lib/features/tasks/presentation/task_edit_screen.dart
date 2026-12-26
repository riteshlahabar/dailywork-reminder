import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/glass_card.dart';
import 'pending_list_notifier.dart';

/// Rename a job, silence it, or remove it. There is no time picker here: the
/// window is one setting for the whole app.
class TaskEditScreen extends ConsumerWidget {
  const TaskEditScreen({super.key, required this.taskId});

  final int taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(allTasksProvider);

    return GradientScaffold(
      appBar: AppBar(title: const Text('Edit work')),
      body: tasks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          final task = list.where((t) => t.id == taskId).firstOrNull;
          if (task == null) {
            return const Center(child: Text('This job no longer exists.'));
          }

          final controller = TextEditingController(text: task.title);

          return ListView(
            padding: const EdgeInsets.all(Tokens.s4),
            children: [
              GlassCard(
                child: TextField(
                  controller: controller,
                  style: Theme.of(context).textTheme.titleLarge,
                  decoration: const InputDecoration(
                    labelText: 'Work',
                    border: InputBorder.none,
                  ),
                  onSubmitted: (v) =>
                      ref.read(pendingListProvider.notifier).rename(task, v),
                ),
              ),
              const SizedBox(height: Tokens.s3),
              GlassCard(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Remind me about this'),
                  subtitle: Text(
                    task.enabled
                        ? 'Included in the alarms'
                        : 'Silenced, but not deleted',
                  ),
                  value: task.enabled,
                  onChanged: (v) => ref
                      .read(pendingListProvider.notifier)
                      .setEnabled(task, v),
                ),
              ),
              const SizedBox(height: Tokens.s5),
              FilledButton(
                onPressed: () {
                  ref.read(pendingListProvider.notifier).rename(
                        task,
                        controller.text,
                      );
                  Navigator.of(context).pop();
                },
                child: const Text('Save'),
              ),
              const SizedBox(height: Tokens.s2),
              TextButton.icon(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete this work?'),
                      content: Text(
                        '"${task.title}" will be removed for good. '
                        'To keep it but stop the alarms, use the switch instead.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Keep'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (yes ?? false) {
                    await ref.read(pendingListProvider.notifier).delete(task.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete'),
              ),
            ],
          );
        },
      ),
    );
  }
}
