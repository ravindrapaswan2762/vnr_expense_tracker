import 'dart:math';
import '../../domain/entities/task.dart';

class TaskDto {
  final String id;
  final String title;
  final String? description;
  final String category;
  final String dueDate;
  final String status;
  final double expenseAmount;
  final bool isSynced;
  final String createdAt;

  const TaskDto({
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

  factory TaskDto.fromDb(Map<String, dynamic> map) {
    return TaskDto(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      category: map['category'] as String,
      dueDate: map['due_date'] as String,
      status: map['status'] as String,
      expenseAmount: (map['expense_amount'] as num).toDouble(),
      isSynced: (map['is_synced'] as int) == 1,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toDb() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'due_date': dueDate,
      'status': status,
      'expense_amount': expenseAmount,
      'is_synced': isSynced ? 1 : 0,
      'created_at': createdAt,
    };
  }

  Task toDomain() {
    return Task(
      id: id,
      title: title,
      description: description,
      category: TaskCategory.values.firstWhere(
        (c) => c.name == category,
        orElse: () => TaskCategory.work,
      ),
      dueDate: DateTime.parse(dueDate),
      status: TaskStatus.values.firstWhere(
        (s) => s.name == status,
        orElse: () => TaskStatus.pending,
      ),
      expenseAmount: expenseAmount,
      isSynced: isSynced,
      createdAt: DateTime.parse(createdAt),
    );
  }

  factory TaskDto.fromDomain(Task task) {
    return TaskDto(
      id: task.id,
      title: task.title,
      description: task.description,
      category: task.category.name,
      dueDate: task.dueDate.toIso8601String(),
      status: task.status.name,
      expenseAmount: task.expenseAmount,
      isSynced: task.isSynced,
      createdAt: task.createdAt.toIso8601String(),
    );
  }

  /// Maps a JSONPlaceholder /todos item → TaskDto (seed data)
  factory TaskDto.fromJsonPlaceholder(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final rng = Random(id);
    final categories = TaskCategory.values;
    final category = categories[rng.nextInt(categories.length)];
    final expense = (rng.nextDouble() * 4800 + 200).roundToDouble();
    final dueDays = rng.nextInt(60) - 10; // -10 to +50 days
    final title = (json['title'] as String).replaceFirst(
      (json['title'] as String)[0],
      (json['title'] as String)[0].toUpperCase(),
    );

    return TaskDto(
      id: 'seed_$id',
      title: title,
      description: null,
      category: category.name,
      dueDate: DateTime.now().add(Duration(days: dueDays)).toIso8601String(),
      status: (json['completed'] as bool)
          ? TaskStatus.completed.name
          : TaskStatus.pending.name,
      expenseAmount: expense,
      isSynced: true,
      createdAt: DateTime.now()
          .subtract(Duration(days: rng.nextInt(30)))
          .toIso8601String(),
    );
  }
}
