import 'package:dailywork/core/db/app_database.dart';
import 'package:dailywork/features/tasks/data/task_local_datasource.dart';
import 'package:dailywork/features/tasks/data/task_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late TaskRepositoryImpl repo;

  /// The clock the repository sees. Moving this is how carry-over is tested
  /// without waiting for midnight.
  String today = '2026-12-26';

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await AppDatabase.createSchema(db);
    today = '2026-12-26';
    repo = TaskRepositoryImpl(TaskLocalDataSource(db), todayKey: () => today);
  });

  tearDown(() => db.close());

  test('pending lists every enabled task with no tick for today', () async {
    await repo.addTask('\u0926\u0942\u0927 \u0918\u0947\u0923\u0947');
    await repo.addTask('bank');

    final pending = await repo.pendingToday();

    expect(pending.length, 2);
    expect(await repo.pendingCount(), 2);
  });

  test('four jobs show four; tick one and three remain', () async {
    for (final title in ['one', 'two', 'three', 'four']) {
      await repo.addTask(title);
    }
    expect(await repo.pendingCount(), 4);

    final first = (await repo.pendingToday()).first;
    await repo.complete(first.task.id);

    expect(await repo.pendingCount(), 3);
    final titles =
        (await repo.pendingToday()).map((p) => p.task.title).toList();
    expect(titles, isNot(contains('one')));
  });

  test('unfinished work carries over to tomorrow', () async {
    final task = await repo.addTask('\u0926\u0942\u0927 \u0918\u0947\u0923\u0947');
    expect(await repo.pendingCount(), 1);

    // The day ends with nothing ticked.
    today = '2026-12-27';

    final pending = await repo.pendingToday();
    expect(pending.length, 1, reason: 'carried over, not dropped');
    expect(pending.single.task.id, task.id);
  });

  test('a ticked job returns the next day, because the work repeats', () async {
    final task = await repo.addTask('\u0926\u0942\u0927 \u0918\u0947\u0923\u0947');
    await repo.complete(task.id);
    expect(await repo.pendingCount(), 0);

    today = '2026-12-27';

    expect(await repo.pendingCount(), 1);
  });

  test('ticking twice is harmless', () async {
    final task = await repo.addTask('one');
    await repo.complete(task.id);
    await repo.complete(task.id);

    expect(await repo.pendingCount(), 0);
  });

  test('undo puts the job back in today list', () async {
    final task = await repo.addTask('one');
    await repo.complete(task.id);
    expect(await repo.pendingCount(), 0);

    await repo.uncomplete(task.id);

    expect(await repo.pendingCount(), 1);
  });

  test('a disabled task is silenced but not deleted', () async {
    final task = await repo.addTask('one');
    await repo.updateTask(task.copyWith(enabled: false));

    expect(await repo.pendingCount(), 0);
    expect((await repo.allTasks()).length, 1,
        reason: 'still there, just not reminding');
  });

  test('deleting a task takes its completion history with it', () async {
    final task = await repo.addTask('one');
    await repo.complete(task.id);

    await repo.deleteTask(task.id);

    expect(await repo.allTasks(), isEmpty);
    final rows = await db.query('completions');
    expect(rows, isEmpty, reason: 'ON DELETE CASCADE');
  });

  test('pendingSince reports how long work has been carried', () async {
    await repo.addTask('one');
    today = '2026-12-29';

    final pending = await repo.pendingToday();

    expect(pending.single.pendingSince.isBefore(DateTime(2026, 12, 29)), isTrue);
  });
}
