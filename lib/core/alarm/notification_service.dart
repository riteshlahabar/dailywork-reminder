import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Action ids on the notification. DONE lets the work be ticked straight from
/// the lock screen, without unlocking or opening the app.
abstract final class AlarmAction {
  static const String done = 'dailywork.done';
  static const String snooze = 'dailywork.snooze';
}

/// Channel for the ringing alarm. Separate from any quiet channel so the user
/// can mute one without silencing the other.
const AndroidNotificationChannel alarmChannel = AndroidNotificationChannel(
  'dailywork.alarm',
  'Work alarms',
  description: 'Rings until the day\u2019s work is ticked off.',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
  audioAttributesUsage: AudioAttributesUsage.alarm,
);

/// Fired when an action button is tapped while the app is not in the
/// foreground. It runs in its own isolate, so it must not reach for anything
/// the UI isolate set up.
@pragma('vm:entry-point')
void onBackgroundResponse(NotificationResponse response) {
  // The work itself is done on next launch via pendingActionId; a background
  // isolate has no database handle of its own.
}

class NotificationService {
  NotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  /// Set when a notification or full-screen intent brought the app up, so the
  /// router can open the alarm screen instead of the list.
  static String? launchPayload;

  static Future<NotificationService> create({
    required void Function(NotificationResponse) onResponse,
  }) async {
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone()));
    } catch (_) {
      // Falls back to UTC; alarm times would drift, so the window screen warns.
    }

    final plugin = FlutterLocalNotificationsPlugin();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: onResponse,
      onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
    );

    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(alarmChannel);

    final launch = await plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      launchPayload = launch!.notificationResponse?.payload;
    }

    return NotificationService(plugin);
  }

  FlutterLocalNotificationsPlugin get plugin => _plugin;

  /// Asks for the permissions the alarm cannot work without.
  ///
  /// Exact alarms and full-screen intent are separate grants on Android 13 and
  /// 14; without them the alarm degrades to a silent notification.
  Future<void> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
    await android?.requestFullScreenIntentPermission();
  }

  Future<bool> canScheduleExact() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.canScheduleExactNotifications() ?? false;
  }

  NotificationDetails detailsFor(int pendingCount) {
    final body = pendingCount == 1
        ? '1 \u0915\u093e\u092e \u092c\u093e\u0915\u0940'
        : '$pendingCount \u0915\u093e\u092e\u0947 \u092c\u093e\u0915\u0940';

    return NotificationDetails(
      android: AndroidNotificationDetails(
        alarmChannel.id,
        alarmChannel.name,
        channelDescription: alarmChannel.description,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        // Takes over the locked screen rather than sitting in the shade.
        fullScreenIntent: true,
        // Cannot be swiped away; only a tick or a snooze clears it.
        ongoing: true,
        autoCancel: false,
        visibility: NotificationVisibility.public,
        ticker: body,
        actions: const [
          AndroidNotificationAction(
            AlarmAction.done,
            'Done',
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            AlarmAction.snooze,
            'Snooze',
            showsUserInterface: false,
            cancelNotification: true,
          ),
        ],
      ),
    );
  }

  Future<void> cancel(int id) => _plugin.cancel(id);

  Future<void> cancelAll() => _plugin.cancelAll();

  Future<List<PendingNotificationRequest>> pending() =>
      _plugin.pendingNotificationRequests();

  Future<void> scheduleAt({
    required int id,
    required DateTime when,
    required String title,
    required String body,
    required NotificationDetails details,
    String? payload,
  }) async {
    final target = tz.TZDateTime.from(when, tz.local);
    if (target.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      target,
      details,
      // setAlarmClock survives Doze. exactAllowWhileIdle does not, and a
      // reminder that sleeps through the night is worse than no reminder.
      androidScheduleMode: AndroidScheduleMode.alarmClock,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }
}

/// Lets the UI isolate hand a tapped action to the app once it is running.
@immutable
class PendingAction {
  const PendingAction(this.action, this.payload);

  final String action;
  final String? payload;
}
