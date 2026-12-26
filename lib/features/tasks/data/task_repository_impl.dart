import '../../../core/db/date_keys.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import 'task_local_datasource.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._local, {TodayKey? todayKey})
      : _today = todayKey ?? systemTodayKey;

  final TaskLocalDataSource _local;

  /// Injected so tests can move the clock instead of waiting for midnight.
  final TodayKey _today;

  @override
  Future<List<Task>> allTasks() async {
    final rows = await _local.allTasks();
    return rows.map(Task.fromRow).toList(growable: false);
  }

  @override
  Future<List<PendingTask>> pendingToday() async {
    final dateKey = _today();
    final rows = await _local.pendingOn(dateKey);

    final pending = <PendingTask>[];
    for (final row in rows) {
      final task = Task.fromRow(row);
      final lastDone = await _local.lastCompletedDate(task.id);
      pending.add(PendingTask(
        task: task,
        dueDate: dateKey,
        pendingSince: lastDone == null
            ? task.createdAt
            : DateTime.parse(lastDone).add(const Duration(days: 1)),
      ));
    }
    return pending;
  }

  @override
  Future<int> pendingCount() => _local.pendingCountOn(_today());

  @override
  Future<Task> addTask(String title) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await _local.insertTask(title.trim(), now);
    final row = await _local.taskById(id);
    return Task.fromRow(row!);
  }

  @override
  Future<void> updateTask(Task task) =>
      _local.updateTask(task.id, task.title.trim(), task.enabled);

  @override
  Future<void> deleteTask(int taskId) => _local.deleteTask(taskId);

  @override
  Future<void> complete(int taskId) => _local.insertCompletion(
        taskId,
        _today(),
        DateTime.now().millisecondsSinceEpoch,
      );

  @override
  Future<void> uncomplete(int taskId) =>
      _local.deleteCompletion(taskId, _today());
}
