import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/alarm/alarm_slots.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/glass_card.dart';
import 'settings_notifier.dart';

/// The window, and the permissions the alarm cannot work without.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    Future<void> pick(bool isStart) async {
      final minutes = isStart ? window.startMinutes : window.endMinutes;
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      );
      if (picked == null) return;
      final value = picked.hour * 60 + picked.minute;
      if (isStart) {
        await notifier.setStart(value);
      } else {
        await notifier.setEnd(value);
      }
      await ref.read(alarmSchedulerProvider).rebuild(ref.read(settingsProvider));
    }

    String hhmm(int m) =>
        '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

    return GradientScaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(Tokens.s4),
        children: [
          Text('Alarm window', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Tokens.s2),
          GlassCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Start'),
                  trailing: Text(hhmm(window.startMinutes),
                      style: Theme.of(context).textTheme.titleLarge),
                  onTap: () => pick(true),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('End'),
                  trailing: Text(hhmm(window.endMinutes),
                      style: Theme.of(context).textTheme.titleLarge),
                  onTap: () => pick(false),
                ),
              ],
            ),
          ),
          const SizedBox(height: Tokens.s4),
          Text('Ring every', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Tokens.s2),
          GlassCard(
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 10, label: Text('10 min')),
                ButtonSegment(value: 15, label: Text('15 min')),
              ],
              selected: {window.gapMinutes == 10 ? 10 : 15},
              onSelectionChanged: (s) async {
                await notifier.setGap(s.first);
                await ref
                    .read(alarmSchedulerProvider)
                    .rebuild(ref.read(settingsProvider));
              },
            ),
          ),
          const SizedBox(height: Tokens.s2),
          Text(
            '${window.slotMinutes().length} alarms between '
            '${hhmm(window.startMinutes)} and ${hhmm(window.endMinutes)}. '
            'They stop as soon as every job is ticked.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: Tokens.s4),
          Text('Snooze', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Tokens.s2),
          GlassCard(
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 5, label: Text('5')),
                ButtonSegment(value: 10, label: Text('10')),
                ButtonSegment(value: 20, label: Text('20')),
              ],
              selected: {window.snoozeMinutes},
              onSelectionChanged: (s) => notifier.setSnooze(s.first),
            ),
          ),
          const SizedBox(height: Tokens.s5),
          const _PermissionBlock(),
        ],
      ),
    );
  }
}

/// Battery optimisation is the one that decides whether the alarms survive the
/// night on Xiaomi, Realme, Oppo, Vivo and Samsung builds.
class _PermissionBlock extends StatefulWidget {
  const _PermissionBlock();

  @override
  State<_PermissionBlock> createState() => _PermissionBlockState();
}

class _PermissionBlockState extends State<_PermissionBlock> {
  Map<Permission, bool> _granted = {};

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final result = <Permission, bool>{};
    for (final p in [
      Permission.notification,
      Permission.scheduleExactAlarm,
      Permission.ignoreBatteryOptimizations,
    ]) {
      result[p] = await p.isGranted;
    }
    if (mounted) setState(() => _granted = result);
  }

  String _label(Permission p) => switch (p) {
        Permission.notification => 'Show notifications',
        Permission.scheduleExactAlarm => 'Exact alarms',
        Permission.ignoreBatteryOptimizations => 'Ignore battery saver',
        _ => '$p',
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Permissions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: Tokens.s2),
        GlassCard(
          child: Column(
            children: [
              for (final entry in _granted.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    entry.value
                        ? Icons.check_circle_rounded
                        : Icons.error_rounded,
                    color: entry.value ? scheme.primary : scheme.error,
                  ),
                  title: Text(_label(entry.key)),
                  subtitle: Text(entry.value ? 'Granted' : 'Needed'),
                  trailing: entry.value
                      ? null
                      : TextButton(
                          onPressed: () async {
                            await entry.key.request();
                            await _check();
                          },
                          child: const Text('Allow'),
                        ),
                ),
              if (_granted.values.any((v) => !v))
                Padding(
                  padding: const EdgeInsets.only(top: Tokens.s2),
                  child: Text(
                    'Without these the alarm becomes a silent notification, '
                    'and your phone may kill it overnight.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.error),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
