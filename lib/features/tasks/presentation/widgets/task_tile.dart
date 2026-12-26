import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/task.dart';

/// One outstanding job. The checkbox is deliberately large: it is tapped from
/// a lock screen, half awake, often one-handed.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.pending,
    required this.onComplete,
    this.onEdit,
    this.dense = false,
  });

  final PendingTask pending;
  final VoidCallback onComplete;
  final VoidCallback? onEdit;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final carried = pending.daysPending;

    return GlassCard(
      onTap: onEdit,
      padding: EdgeInsets.symmetric(
        horizontal: Tokens.s4,
        vertical: dense ? Tokens.s3 : Tokens.s4,
      ),
      child: Row(
        children: [
          _BigCheck(onTap: onComplete),
          const SizedBox(width: Tokens.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pending.task.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
                if (carried > 0) ...[
                  const SizedBox(height: Tokens.s1),
                  Text(
                    carried == 1
                        ? 'Carried over from yesterday'
                        : 'Pending $carried days',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.tertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BigCheck extends StatelessWidget {
  const _BigCheck({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Mark done',
      child: InkResponse(
        onTap: () {
          HapticFeedback.mediumImpact();
          onTap();
        },
        radius: 30,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.s3),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.7), width: 2.2),
            color: scheme.primary.withValues(alpha: 0.10),
          ),
          child: Icon(Icons.check_rounded, size: 22, color: scheme.primary.withValues(alpha: 0.35)),
        ),
      ),
    );
  }
}
