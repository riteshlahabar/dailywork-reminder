import 'package:flutter/foundation.dart';

/// One daily window: alarms fire from [startMinutes] to [endMinutes] every
/// [gapMinutes], and stop early once every task is ticked.
@immutable
class AlarmWindow {
  const AlarmWindow({
    required this.startMinutes,
    required this.endMinutes,
    required this.gapMinutes,
    required this.snoozeMinutes,
  });

  /// Minutes past midnight.
  final int startMinutes;
  final int endMinutes;

  /// Only 10 or 15 are offered in Settings, but any positive value works.
  final int gapMinutes;
  final int snoozeMinutes;

  static const AlarmWindow fallback = AlarmWindow(
    startMinutes: 7 * 60,
    endMinutes: 22 * 60,
    gapMinutes: 15,
    snoozeMinutes: 10,
  );

  bool get isValid =>
      gapMinutes > 0 &&
      startMinutes >= 0 &&
      endMinutes <= 24 * 60 &&
      endMinutes >= startMinutes;

  /// Every firing time in the window, as minutes past midnight.
  ///
  /// Inclusive of both ends when the gap divides the span exactly: 7:00-22:00
  /// at 15 minutes gives 61 slots, first 7:00 and last 22:00.
  List<int> slotMinutes() {
    if (!isValid) return const [];
    final slots = <int>[];
    for (var m = startMinutes; m <= endMinutes; m += gapMinutes) {
      slots.add(m);
    }
    return slots;
  }

  /// Resolves each slot to a real instant on [day], dropping those already past
  /// [from] so a mid-day reschedule does not try to book the morning again.
  List<DateTime> slotsOn(DateTime day, {required DateTime from}) {
    return slotMinutes()
        .map((m) => DateTime(day.year, day.month, day.day, m ~/ 60, m % 60))
        .where((t) => t.isAfter(from))
        .toList(growable: false);
  }

  AlarmWindow copyWith({
    int? startMinutes,
    int? endMinutes,
    int? gapMinutes,
    int? snoozeMinutes,
  }) {
    return AlarmWindow(
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      gapMinutes: gapMinutes ?? this.gapMinutes,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AlarmWindow &&
      other.startMinutes == startMinutes &&
      other.endMinutes == endMinutes &&
      other.gapMinutes == gapMinutes &&
      other.snoozeMinutes == snoozeMinutes;

  @override
  int get hashCode =>
      Object.hash(startMinutes, endMinutes, gapMinutes, snoozeMinutes);
}
