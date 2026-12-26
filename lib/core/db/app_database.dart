import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens the local store. Two tables only:
///
///   tasks        - the work itself, with an on/off switch
///   completions  - one row per (task, day) that was ticked
///
/// Completion lives in its own table keyed by date because tasks repeat daily,
/// so "ticked" has to reset each morning. Carry-over of unfinished work is then
/// automatic: the date key moves on and yesterday's row no longer matches.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const int _version = 1;

  static Future<AppDatabase> open({String? path}) async {
    final dbPath = path ?? p.join(await getDatabasesPath(), 'dailywork.db');
    final db = await openDatabase(
      dbPath,
      version: _version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async => createSchema(db),
    );
    return AppDatabase._(db);
  }

  /// Shared by the real database and by tests using an in-memory one.
  static Future<void> createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE tasks (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        title      TEXT    NOT NULL,
        enabled    INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE completions (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id      INTEGER NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
        due_date     TEXT    NOT NULL,
        completed_at INTEGER NOT NULL,
        UNIQUE(task_id, due_date)
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_completions_date ON completions(due_date)',
    );
  }

  Future<void> close() => db.close();
}
