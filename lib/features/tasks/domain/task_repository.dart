import 'task.dart';

/// The data boundary. Notifiers depend on this, never on sqflite, so the store
/// can be faked in tests.
abstract class TaskRepository {
  /// Every task, finished or not, for the manage screen.
  Future<List<Task>> allTasks();

  /// Enabled tasks with no completion recorded for today.
  ///
  /// This single query drives both the list and the alarm, so the count shown
  /// and the count that decides whether to ring can never drift apart.
  Future<List<PendingTask>> pendingToday();

  /// Pending count only. Called at alarm fire time, where building full objects
  /// would be wasted work.
  Future<int> pendingCount();

  Future<Task> addTask(String title);

  Future<void> updateTask(Task task);

  Future<void> deleteTask(int taskId);

  /// Records today's tick. Idempotent: ticking twice is not an error.
  Future<void> complete(int taskId);

  /// Removes today's tick, for an undo.
  Future<void> uncomplete(int taskId);
}
