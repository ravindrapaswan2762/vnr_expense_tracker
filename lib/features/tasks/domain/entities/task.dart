import 'package:equatable/equatable.dart';

enum TaskCategory { work, personal, travel, food }

enum TaskStatus { pending, completed }

extension TaskCategoryX on TaskCategory {
  String get displayName => switch (this) {
        TaskCategory.work => 'Work',
        TaskCategory.personal => 'Personal',
        TaskCategory.travel => 'Travel',
        TaskCategory.food => 'Food',
      };

  String get emoji => switch (this) {
        TaskCategory.work => '💼',
        TaskCategory.personal => '👤',
        TaskCategory.travel => '✈️',
        TaskCategory.food => '🍔',
      };
}

extension TaskStatusX on TaskStatus {
  String get displayName => switch (this) {
        TaskStatus.pending => 'Pending',
        TaskStatus.completed => 'Completed',
      };

  bool get isPending => this == TaskStatus.pending;
  bool get isCompleted => this == TaskStatus.completed;
}

class Task extends Equatable {
  final String id;
  final String title;
  final String? description;
  final TaskCategory category;
  final DateTime dueDate;
  final TaskStatus status;
  final double expenseAmount;
  final bool isSynced;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.dueDate,
    required this.status,
    required this.expenseAmount,
    required this.isSynced,
    required this.createdAt,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    TaskCategory? category,
    DateTime? dueDate,
    TaskStatus? status,
    double? expenseAmount,
    bool? isSynced,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      expenseAmount: expenseAmount ?? this.expenseAmount,
      isSynced: isSynced ?? this.isSynced,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        dueDate,
        status,
        expenseAmount,
        isSynced,
        createdAt,
      ];
}
