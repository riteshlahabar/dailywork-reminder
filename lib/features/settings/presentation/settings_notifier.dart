import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/alarm/alarm_slots.dart';

/// Holds the one window the whole app runs on.
class SettingsNotifier extends Notifier<AlarmWindow> {
  static const _kStart = 'start_minutes';
  static const _kEnd = 'end_minutes';
  static const _kGap = 'gap_minutes';
  static const _kSnooze = 'snooze_minutes';

  SharedPreferences? _prefs;

  @override
  AlarmWindow build() => AlarmWindow.fallback;

  Future<void> load() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    state = AlarmWindow(
      startMinutes: prefs.getInt(_kStart) ?? AlarmWindow.fallback.startMinutes,
      endMinutes: prefs.getInt(_kEnd) ?? AlarmWindow.fallback.endMinutes,
      gapMinutes: prefs.getInt(_kGap) ?? AlarmWindow.fallback.gapMinutes,
      snoozeMinutes:
          prefs.getInt(_kSnooze) ?? AlarmWindow.fallback.snoozeMinutes,
    );
  }

  Future<void> update(AlarmWindow window) async {
    if (!window.isValid) return;
    state = window;
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setInt(_kStart, window.startMinutes);
    await prefs.setInt(_kEnd, window.endMinutes);
    await prefs.setInt(_kGap, window.gapMinutes);
    await prefs.setInt(_kSnooze, window.snoozeMinutes);
  }

  Future<void> setStart(int minutes) =>
      update(state.copyWith(startMinutes: minutes));

  Future<void> setEnd(int minutes) => update(state.copyWith(endMinutes: minutes));

  Future<void> setGap(int minutes) => update(state.copyWith(gapMinutes: minutes));

  Future<void> setSnooze(int minutes) =>
      update(state.copyWith(snoozeMinutes: minutes));
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AlarmWindow>(SettingsNotifier.new);
