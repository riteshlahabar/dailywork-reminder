import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/alarm/alarm_scheduler.dart';
import 'core/alarm/notification_service.dart';
import 'core/db/app_database.dart';
import 'core/providers.dart';
import 'features/settings/presentation/settings_notifier.dart';
import 'features/tasks/presentation/pending_list_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = await AppDatabase.open();

  /// Set when an action button is tapped; acted on once the container exists.
  String? tappedAction;
  final notifications = await NotificationService.create(
    onResponse: (response) => tappedAction = response.actionId,
  );

  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(database),
      notificationServiceProvider.overrideWithValue(notifications),
    ],
  );

  // Load the window before booking anything, or the chain is built on defaults.
  await container.read(settingsProvider.notifier).load();
  final window = container.read(settingsProvider);

  // Snooze from the lock screen: the app is launched headless to reschedule.
  if (tappedAction == AlarmAction.snooze) {
    await container.read(alarmSchedulerProvider).snooze(window);
  }

  // Rebuild on every launch. Alarms do not survive a reboot or a force-stop,
  // and this is the cheapest place to put them back.
  await container.read(alarmSchedulerProvider).rebuild(window);

  final openAlarm = NotificationService.launchPayload == AlarmScheduler.alarmPayload ||
      tappedAction == AlarmAction.done;

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: DailyWorkApp(openAlarm: openAlarm),
    ),
  );

  // Warm the list so the first frame is not a spinner.
  unawaited(container.read(pendingListProvider.future));
}

void unawaited(Future<void> future) {}
