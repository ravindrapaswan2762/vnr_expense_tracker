part of 'task_bloc.dart';

abstract class TaskEvent {}

class TasksStarted extends TaskEvent {}

class TaskCreated extends TaskEvent {
  final String title;
  final String? description;
  final TaskCategory category;
  final DateTime dueDate;
  final double expenseAmount;
  TaskCreated({
    required this.title,
    this.description,
    required this.category,
    required this.dueDate,
    required this.expenseAmount,
  });
}

class TaskUpdated extends TaskEvent {
  final Task task;
  TaskUpdated(this.task);
}

class TaskDeleted extends TaskEvent {
  final String id;
  TaskDeleted(this.id);
}

class TaskStatusToggled extends TaskEvent {
  final Task task;
  TaskStatusToggled(this.task);
}

class TaskSearchChanged extends TaskEvent {
  final String query;
  TaskSearchChanged(this.query);
}

class TaskFilterChanged extends TaskEvent {
  final TaskStatusFilter filter;
  TaskFilterChanged(this.filter);
}

class TaskSyncTriggered extends TaskEvent {}

enum TaskStatusFilter { all, pending, completed }

extension TaskStatusFilterX on TaskStatusFilter {
  String get label => switch (this) {
        TaskStatusFilter.all => 'All',
        TaskStatusFilter.pending => 'Pending',
        TaskStatusFilter.completed => 'Completed',
      };
}
