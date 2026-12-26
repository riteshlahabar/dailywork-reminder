import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/glass_card.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'pending_list_notifier.dart';
import 'widgets/task_tile.dart';

/// The home screen. It shows pending work only: four jobs show four, tick one
/// and three remain.
class PendingListScreen extends ConsumerWidget {
  const PendingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingListProvider);
    final window = ref.watch(settingsProvider);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('\u0906\u091c\u091a\u0902 \u0915\u093e\u092e'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add work'),
      ),
      body: pending.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _Message(
          icon: Icons.error_outline_rounded,
          title: 'Could not read your work',
          body: '$err',
        ),
        data: (items) {
          if (items.isEmpty) {
            return const _Message(
              icon: Icons.check_circle_outline_rounded,
              title: '\u0906\u091c\u091a\u0902 \u0915\u093e\u092e \u092a\u0942\u0930\u094d\u0923',
              body: 'Everything is ticked off. No more alarms today.',
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
                Tokens.s4, Tokens.s2, Tokens.s4, Tokens.s7 + Tokens.s6),
            children: [
              _Header(done: 0, total: items.length, window: window),
              const SizedBox(height: Tokens.s4),
              for (final item in items) ...[
                TaskTile(
                  pending: item,
                  onComplete: () => ref
                      .read(pendingListProvider.notifier)
                      .complete(item.task.id),
                  onEdit: () => context.push('/task/${item.task.id}'),
                ),
                const SizedBox(height: Tokens.s3),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _addSheet(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + Tokens.s4,
          left: Tokens.s4,
          right: Tokens.s4,
          top: Tokens.s4,
        ),
        child: GlassCard(
          emphasis: 1.6,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New work', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: Tokens.s3),
              TextField(
                controller: controller,
                autofocus: true,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText: '\u0926\u0942\u0927 \u0918\u0947\u0923\u0947',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (v) => Navigator.pop(ctx, v),
              ),
              const SizedBox(height: Tokens.s4),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, controller.text),
                child: const Text('Add'),
              ),
            ],
          ),
        ),
      ),
    );

    if (text != null && text.trim().isNotEmpty) {
      await ref.read(pendingListProvider.notifier).add(text);
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.done, required this.total, required this.window});

  final int done;
  final int total;
  final dynamic window;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String hhmm(int m) =>
        '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

    return GlassCard(
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(
                    value: total == 0 ? 1 : done / total,
                    strokeWidth: 5,
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.18),
                  ),
                ),
                Text('$total',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          const SizedBox(width: Tokens.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  total == 1 ? '1 job left' : '$total jobs left',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: Tokens.s1),
                Text(
                  'Rings every ${window.gapMinutes} min, '
                  '${hhmm(window.startMinutes)} to ${hhmm(window.endMinutes)}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Tokens.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: Tokens.s4),
            Text(title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: Tokens.s2),
            Text(body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
