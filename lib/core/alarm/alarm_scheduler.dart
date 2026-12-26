import '../../features/tasks/domain/task_repository.dart';
import 'alarm_slots.dart';
import 'notification_service.dart';

/// Books the day's alarms and tears them down when the work is finished.
///
/// The chain is always rebuilt, never appended to, so a settings change or an
/// extra task cannot leave stale alarms behind. Two blocks of ids are reserved:
/// today's and tomorrow's. Tomorrow is booked in advance so the alarms restart
/// even if the app is never opened again.
class AlarmScheduler {
  AlarmScheduler({
    required NotificationService notifications,
    required TaskRepository tasks,
  })  : _notifications = notifications,
        _tasks = tasks;

  final NotificationService _notifications;
  final TaskRepository _tasks;

  static const int todayBase = 1000;
  static const int tomorrowBase = 2000;

  /// 00:00 to 24:00 at a 10 minute gap is 145 slots; 200 leaves headroom and
  /// keeps both blocks far inside Android's limit on pending alarms.
  static const int maxSlotsPerDay = 200;

  static const String alarmPayload = 'alarm';

  /// Clears both blocks and books the window again from [now].
  Future<void> rebuild(AlarmWindow window, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    await _cancelBlock(todayBase);
    await _cancelBlock(tomorrowBase);

    if (!window.isValid) return;

    final pending = await _tasks.pendingCount();
    if (pending == 0) {
      // Nothing outstanding: skip today entirely, but still book tomorrow so
      // the day starts on time.
      await _book(window, _startOfTomorrow(at), tomorrowBase, from: at);
      return;
    }

    await _book(window, at, todayBase, from: at);
    await _book(window, _startOfTomorrow(at), tomorrowBase, from: at);
  }

  /// Called when an alarm fires and nothing is left to do. Only today's block
  /// is dropped, so tomorrow still rings.
  Future<void> cancelRestOfToday() => _cancelBlock(todayBase);

  /// Pushes one alarm out by the snooze gap, without disturbing the chain.
  Future<void> snooze(AlarmWindow window, {DateTime? now}) async {
    final at = (now ?? DateTime.now()).add(Duration(minutes: window.snoozeMinutes));
    final count = await _tasks.pendingCount();
    if (count == 0) return;

    await _notifications.scheduleAt(
      id: todayBase + maxSlotsPerDay + 1,
      when: at,
      title: '\u0906\u091c\u091a\u0902 \u0915\u093e\u092e',
      body: _bodyFor(count),
      details: _notifications.detailsFor(count),
      payload: alarmPayload,
    );
  }

  Future<void> _book(
    AlarmWindow window,
    DateTime day,
    int base, {
    required DateTime from,
  }) async {
    final slots = window.slotsOn(day, from: from);
    final count = await _tasks.pendingCount();
    final details = _notifications.detailsFor(count);
    final body = _bodyFor(count);

    for (var i = 0; i < slots.length && i < maxSlotsPerDay; i++) {
      await _notifications.scheduleAt(
        id: base + i,
        when: slots[i],
        title: '\u0906\u091c\u091a\u0902 \u0915\u093e\u092e',
        body: body,
        details: details,
        payload: alarmPayload,
      );
    }
  }

  Future<void> _cancelBlock(int base) async {
    for (var i = 0; i <= maxSlotsPerDay + 1; i++) {
      await _notifications.cancel(base + i);
    }
  }

  static DateTime _startOfTomorrow(DateTime from) {
    final t = from.add(const Duration(days: 1));
    return DateTime(t.year, t.month, t.day);
  }

  static String _bodyFor(int count) => count == 1
      ? '1 \u0915\u093e\u092e \u092c\u093e\u0915\u0940'
      : '$count \u0915\u093e\u092e\u0947 \u092c\u093e\u0915\u0940';
}
