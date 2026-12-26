/// Supplies "today" as a yyyy-MM-dd key.
///
/// A task repeats every day, so completion is stored per date rather than as a
/// flag on the task. Everything that needs the current day goes through here so
/// tests can pin the date instead of waiting for midnight.
typedef TodayKey = String Function();

String dateKeyOf(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String systemTodayKey() => dateKeyOf(DateTime.now());
