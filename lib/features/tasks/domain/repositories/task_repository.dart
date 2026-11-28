import '../entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks();
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<List<Task>> getUnsyncedTasks();
  Future<void> markSynced(String id);
  Future<bool> hasSeedData();
  Future<void> seedFromRemote();
}
