import 'package:flutter/foundation.dart';

/// A piece of daily work. It repeats every day until it is switched off or
/// deleted, so it carries no date of its own.
@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.enabled,
    required this.createdAt,
  });

  final int id;
  final String title;

  /// False silences the task without deleting it.
  final bool enabled;
  final DateTime createdAt;

  factory Task.fromRow(Map<String, Object?> row) => Task(
        id: row['id']! as int,
        title: row['title']! as String,
        enabled: (row['enabled']! as int) == 1,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
      );

  Task copyWith({String? title, bool? enabled}) => Task(
        id: id,
        title: title ?? this.title,
        enabled: enabled ?? this.enabled,
        createdAt: createdAt,
      );

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.title == title &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(id, title, enabled);
}

/// A task that is still outstanding for a given day.
///
/// [pendingSince] is the day the task first went unticked, so the list can say
/// how long something has been carried over.
@immutable
class PendingTask {
  const PendingTask({
    required this.task,
    required this.dueDate,
    required this.pendingSince,
  });

  final Task task;
  final String dueDate;
  final DateTime pendingSince;

  int get daysPending => DateTime.now().difference(pendingSince).inDays;

  @override
  bool operator ==(Object other) =>
      other is PendingTask && other.task == task && other.dueDate == dueDate;

  @override
  int get hashCode => Object.hash(task, dueDate);
}
