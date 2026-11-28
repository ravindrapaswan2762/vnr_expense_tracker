import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';

class GetTasksUseCase {
  final TaskRepository repository;
  const GetTasksUseCase(this.repository);

  Future<List<Task>> call() => repository.getTasks();
}

class CreateTaskUseCase {
  final TaskRepository repository;
  const CreateTaskUseCase(this.repository);

  Future<Task> call(Task task) => repository.createTask(task);
}

class UpdateTaskUseCase {
  final TaskRepository repository;
  const UpdateTaskUseCase(this.repository);

  Future<Task> call(Task task) => repository.updateTask(task);
}

class DeleteTaskUseCase {
  final TaskRepository repository;
  const DeleteTaskUseCase(this.repository);

  Future<void> call(String id) => repository.deleteTask(id);
}

class SyncPendingTasksUseCase {
  final TaskRepository repository;
  const SyncPendingTasksUseCase(this.repository);

  Future<void> call() async {
    final unsynced = await repository.getUnsyncedTasks();
    for (final task in unsynced) {
      await Future.delayed(const Duration(milliseconds: 300));
      await repository.markSynced(task.id);
    }
  }
}

class SeedTasksUseCase {
  final TaskRepository repository;
  const SeedTasksUseCase(this.repository);

  Future<void> call() async {
    final hasData = await repository.hasSeedData();
    if (!hasData) {
      await repository.seedFromRemote();
    }
  }
}
