import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../datasources/task_remote_datasource.dart';
import '../models/task_dto.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource local;
  final TaskRemoteDataSource remote;

  const TaskRepositoryImpl({required this.local, required this.remote});

  @override
  Future<List<Task>> getTasks() async {
    final dtos = await local.getAllTasks();
    return dtos.map((d) => d.toDomain()).toList();
  }

  @override
  Future<Task> createTask(Task task) async {
    final dto = TaskDto.fromDomain(task);
    await local.insertTask(dto);
    return task;
  }

  @override
  Future<Task> updateTask(Task task) async {
    final dto = TaskDto.fromDomain(task);
    await local.updateTask(dto);
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    await local.deleteTask(id);
  }

  @override
  Future<List<Task>> getUnsyncedTasks() async {
    final dtos = await local.getUnsyncedTasks();
    return dtos.map((d) => d.toDomain()).toList();
  }

  @override
  Future<void> markSynced(String id) async {
    await local.markSynced(id);
  }

  @override
  Future<bool> hasSeedData() async {
    return local.hasAny();
  }

  @override
  Future<void> seedFromRemote() async {
    try {
      final dtos = await remote.fetchSeedTasks();
      await local.insertAll(dtos);
    } catch (_) {
      // Seed failure is non-fatal; app works fully offline
    }
  }
}
