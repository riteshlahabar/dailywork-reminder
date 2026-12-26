import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/glass_card.dart';
import '../../settings/presentation/settings_notifier.dart';
import '../../tasks/presentation/pending_list_notifier.dart';

/// What the alarm puts on the locked screen.
///
/// Read at 3 a.m., half awake: high contrast, very large type, no thin weights,
/// and the tick targets are oversized.
class AlarmScreen extends ConsumerStatefulWidget {
  const AlarmScreen({super.key});

  @override
  ConsumerState<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends ConsumerState<AlarmScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(pendingListProvider);
    final now = TimeOfDay.now();

    // Once the last job is ticked, stop the rest of today's chain and leave.
    ref.listen(pendingListProvider, (_, next) async {
      final items = next.valueOrNull;
      if (items != null && items.isEmpty) {
        await ref.read(alarmSchedulerProvider).cancelRestOfToday();
        if (mounted) context.go('/');
      }
    });

    return GradientScaffold(
      gradient: Tokens.alarm,
      child: Column(
        children: [
          const SizedBox(height: Tokens.s6),
          _Clock(pulse: _pulse, time: now),
          const SizedBox(height: Tokens.s5),
          Expanded(
            child: pending.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (items) => ListView(
                padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
                children: [
                  for (final item in items) ...[
                    GlassCard(
                      emphasis: 1.4,
                      padding: const EdgeInsets.all(Tokens.s4),
                      onTap: () {
                        HapticFeedback.heavyImpact();
                        ref
                            .read(pendingListProvider.notifier)
                            .complete(item.task.id);
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.radio_button_unchecked_rounded,
                              size: 36, color: Colors.white),
                          const SizedBox(width: Tokens.s4),
                          Expanded(
                            child: Text(
                              item.task.title,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Tokens.s3),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Tokens.s4),
            child: SizedBox(
              width: double.infinity,
              height: 64,
              child: FilledButton.tonal(
                onPressed: () async {
                  await ref
                      .read(alarmSchedulerProvider)
                      .snooze(ref.read(settingsProvider));
                  if (context.mounted) context.go('/');
                },
                child: Text(
                  'Snooze ${ref.watch(settingsProvider).snoozeMinutes} min',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Clock extends StatelessWidget {
  const _Clock({required this.pulse, required this.time});

  final AnimationController pulse;
  final TimeOfDay time;

  @override
  Widget build(BuildContext context) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');

    return SizedBox(
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: pulse,
            builder: (_, child) {
              final t = pulse.value;
              return Container(
                width: 150 + 40 * t,
                height: 150 + 40 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.26 * (1 - t)),
                    width: 2,
                  ),
                ),
              );
            },
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$hh:$mm',
                style: const TextStyle(
                  fontSize: 58,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: Tokens.s1),
              Text(
                '\u0915\u093e\u092e \u092c\u093e\u0915\u0940 \u0906\u0939\u0947',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
