part of 'task_bloc.dart';

abstract class TaskState {}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<Task> allTasks;
  final List<Task> filteredTasks;
  final TaskStatusFilter filter;
  final String searchQuery;
  final bool isSyncing;

  TaskLoaded({
    required this.allTasks,
    required this.filteredTasks,
    required this.filter,
    required this.searchQuery,
    this.isSyncing = false,
  });

  double get totalSpent =>
      allTasks.fold(0, (sum, t) => sum + t.expenseAmount);

  int get pendingCount =>
      allTasks.where((t) => t.status.isPending).length;

  int get completedCount =>
      allTasks.where((t) => t.status.isCompleted).length;

  int get unsyncedCount =>
      allTasks.where((t) => !t.isSynced).length;

  Map<TaskCategory, double> get spendingByCategory {
    final map = <TaskCategory, double>{};
    for (final task in allTasks) {
      map[task.category] = (map[task.category] ?? 0) + task.expenseAmount;
    }
    return map;
  }

  TaskLoaded copyWith({
    List<Task>? allTasks,
    List<Task>? filteredTasks,
    TaskStatusFilter? filter,
    String? searchQuery,
    bool? isSyncing,
  }) {
    return TaskLoaded(
      allTasks: allTasks ?? this.allTasks,
      filteredTasks: filteredTasks ?? this.filteredTasks,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }
}

class TaskError extends TaskState {
  final String message;
  TaskError(this.message);
}
