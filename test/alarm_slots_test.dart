import 'package:dailywork/core/alarm/alarm_slots.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlarmWindow slots', () {
    test('7:00 to 22:00 at a 15 minute gap gives 61 slots', () {
      const window = AlarmWindow(
        startMinutes: 7 * 60,
        endMinutes: 22 * 60,
        gapMinutes: 15,
        snoozeMinutes: 10,
      );

      final slots = window.slotMinutes();

      expect(slots.length, 61);
      expect(slots.first, 7 * 60);
      expect(slots.last, 22 * 60);
    });

    test('a 10 minute gap packs the same window more tightly', () {
      const window = AlarmWindow(
        startMinutes: 7 * 60,
        endMinutes: 22 * 60,
        gapMinutes: 10,
        snoozeMinutes: 10,
      );

      expect(window.slotMinutes().length, 91);
    });

    test('slots already past are dropped, so a midday rebuild books only ahead',
        () {
      const window = AlarmWindow(
        startMinutes: 7 * 60,
        endMinutes: 22 * 60,
        gapMinutes: 15,
        snoozeMinutes: 10,
      );
      final day = DateTime(2026, 12, 26);

      final remaining = window.slotsOn(
        day,
        from: DateTime(2026, 12, 26, 21, 30),
      );

      expect(remaining.length, 2);
      expect(remaining.first, DateTime(2026, 12, 26, 21, 45));
      expect(remaining.last, DateTime(2026, 12, 26, 22, 0));
    });

    test('an end before the start is rejected rather than ringing forever', () {
      const window = AlarmWindow(
        startMinutes: 22 * 60,
        endMinutes: 7 * 60,
        gapMinutes: 15,
        snoozeMinutes: 10,
      );

      expect(window.isValid, isFalse);
      expect(window.slotMinutes(), isEmpty);
    });
  });
}
