import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/tasks/data/task_local_datasource.dart';
import '../features/tasks/data/task_repository_impl.dart';
import '../features/tasks/domain/task_repository.dart';
import 'alarm/alarm_scheduler.dart';
import 'alarm/notification_service.dart';
import 'db/app_database.dart';

/// Wiring. Everything below is overridden in main() once the async setup is
/// done, and in tests with fakes, which is why each throws by default.
final databaseProvider = Provider<AppDatabase>(
  (_) => throw StateError('databaseProvider must be overridden'),
);

final notificationServiceProvider = Provider<NotificationService>(
  (_) => throw StateError('notificationServiceProvider must be overridden'),
);

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TaskRepositoryImpl(TaskLocalDataSource(db.db));
});

final alarmSchedulerProvider = Provider<AlarmScheduler>((ref) {
  return AlarmScheduler(
    notifications: ref.watch(notificationServiceProvider),
    tasks: ref.watch(taskRepositoryProvider),
  );
});
