import 'package:sqflite/sqflite.dart';

/// Raw SQL. Nothing above this file writes a query.
class TaskLocalDataSource {
  const TaskLocalDataSource(this._db);

  final Database _db;

  Future<List<Map<String, Object?>>> allTasks() {
    return _db.query('tasks', orderBy: 'created_at ASC');
  }

  /// Enabled tasks with no completions row for [dateKey], plus the earliest day
  /// each has been outstanding.
  Future<List<Map<String, Object?>>> pendingOn(String dateKey) {
    return _db.rawQuery('''
      SELECT t.*
      FROM tasks t
      WHERE t.enabled = 1
        AND NOT EXISTS (
          SELECT 1 FROM completions c
          WHERE c.task_id = t.id AND c.due_date = ?
        )
      ORDER BY t.created_at ASC
    ''', [dateKey]);
  }

  Future<int> pendingCountOn(String dateKey) async {
    final rows = await _db.rawQuery('''
      SELECT COUNT(*) AS n
      FROM tasks t
      WHERE t.enabled = 1
        AND NOT EXISTS (
          SELECT 1 FROM completions c
          WHERE c.task_id = t.id AND c.due_date = ?
        )
    ''', [dateKey]);
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<int> insertTask(String title, int createdAt) {
    return _db.insert('tasks', {
      'title': title,
      'enabled': 1,
      'created_at': createdAt,
    });
  }

  Future<Map<String, Object?>?> taskById(int id) async {
    final rows = await _db.query('tasks', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> updateTask(int id, String title, bool enabled) {
    return _db.update(
      'tasks',
      {'title': title, 'enabled': enabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTask(int id) {
    return _db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  /// ON CONFLICT IGNORE keeps a double tick harmless, which matters because the
  /// tick can arrive from the list, the alarm screen and the notification.
  Future<void> insertCompletion(int taskId, String dateKey, int at) {
    return _db.insert(
      'completions',
      {'task_id': taskId, 'due_date': dateKey, 'completed_at': at},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> deleteCompletion(int taskId, String dateKey) {
    return _db.delete(
      'completions',
      where: 'task_id = ? AND due_date = ?',
      whereArgs: [taskId, dateKey],
    );
  }

  /// Earliest day this task has been continuously outstanding, used for the
  /// "pending since" line. Falls back to the task's creation day.
  Future<String?> lastCompletedDate(int taskId) async {
    final rows = await _db.query(
      'completions',
      columns: ['due_date'],
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'due_date DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['due_date'] as String;
  }
}
