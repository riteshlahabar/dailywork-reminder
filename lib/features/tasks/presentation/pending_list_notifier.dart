import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/alarm_scheduler.dart';
import '../../../core/providers.dart';
import '../../settings/presentation/settings_notifier.dart';
import '../domain/task.dart';

/// View model for the list. Holds no widgets and runs no SQL; both would put
/// the logic in the wrong layer.
class PendingListNotifier extends AsyncNotifier<List<PendingTask>> {
  @override
  Future<List<PendingTask>> build() async {
    return ref.watch(taskRepositoryProvider).pendingToday();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(taskRepositoryProvider).pendingToday(),
    );
  }

  /// Ticks the work off for today and rebuilds the chain, which is what
  /// silences the remaining alarms once the last item is done.
  Future<void> complete(int taskId) async {
    await ref.read(taskRepositoryProvider).complete(taskId);
    await refresh();
    await _resync();
  }

  Future<void> undo(int taskId) async {
    await ref.read(taskRepositoryProvider).uncomplete(taskId);
    await refresh();
    await _resync();
  }

  Future<void> add(String title) async {
    if (title.trim().isEmpty) return;
    await ref.read(taskRepositoryProvider).addTask(title);
    await refresh();
    await _resync();
  }

  Future<void> setEnabled(Task task, bool enabled) async {
    await ref
        .read(taskRepositoryProvider)
        .updateTask(task.copyWith(enabled: enabled));
    await refresh();
    await _resync();
  }

  Future<void> rename(Task task, String title) async {
    await ref.read(taskRepositoryProvider).updateTask(task.copyWith(title: title));
    await refresh();
  }

  Future<void> delete(int taskId) async {
    await ref.read(taskRepositoryProvider).deleteTask(taskId);
    await refresh();
    await _resync();
  }

  Future<void> _resync() async {
    final scheduler = ref.read(alarmSchedulerProvider);
    await scheduler.rebuild(ref.read(settingsProvider));
  }
}

final pendingListProvider =
    AsyncNotifierProvider<PendingListNotifier, List<PendingTask>>(
  PendingListNotifier.new,
);

/// Every task, for the manage screen. Pending-only is the default view, so this
/// is a separate read rather than a filter on the list above.
final allTasksProvider = FutureProvider<List<Task>>((ref) {
  ref.watch(pendingListProvider);
  return ref.watch(taskRepositoryProvider).allTasks();
});

/// Drives the alarm's own decision to ring or stay quiet.
final pendingCountProvider = FutureProvider<int>((ref) {
  ref.watch(pendingListProvider);
  return ref.watch(taskRepositoryProvider).pendingCount();
});

/// Exposed so the alarm screen can stop ringing the moment the list empties.
final AutoDisposeProvider<AlarmScheduler> schedulerRefProvider =
    Provider.autoDispose<AlarmScheduler>((ref) {
  return ref.watch(alarmSchedulerProvider);
});
