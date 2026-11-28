import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../models/task_dto.dart';

class TaskLocalDataSource {
  final Database db;

  const TaskLocalDataSource({required this.db});

  Future<List<TaskDto>> getAllTasks() async {
    final rows = await db.query(
      AppDatabase.tasksTable,
      orderBy: 'created_at DESC',
    );
    return rows.map(TaskDto.fromDb).toList();
  }

  Future<List<TaskDto>> getUnsyncedTasks() async {
    final rows = await db.query(
      AppDatabase.tasksTable,
      where: 'is_synced = ?',
      whereArgs: [0],
    );
    return rows.map(TaskDto.fromDb).toList();
  }

  Future<bool> hasAny() async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${AppDatabase.tasksTable}',
    );
    return (result.first['count'] as int) > 0;
  }

  Future<void> insertTask(TaskDto dto) async {
    await db.insert(
      AppDatabase.tasksTable,
      dto.toDb(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertAll(List<TaskDto> dtos) async {
    final batch = db.batch();
    for (final dto in dtos) {
      batch.insert(
        AppDatabase.tasksTable,
        dto.toDb(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> updateTask(TaskDto dto) async {
    await db.update(
      AppDatabase.tasksTable,
      dto.toDb(),
      where: 'id = ?',
      whereArgs: [dto.id],
    );
  }

  Future<void> deleteTask(String id) async {
    await db.delete(
      AppDatabase.tasksTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markSynced(String id) async {
    await db.update(
      AppDatabase.tasksTable,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
