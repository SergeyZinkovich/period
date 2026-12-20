import '../entities/task.dart';

abstract class TasksRepository {
  Stream<List<Task>> watchAllTasks();
  Stream<List<Task>> watchTasksByCategory(int? categoryId);
  Future<List<Task>> getAllTasks();
  Future<Task?> getTaskById(int id);
  Future<int> createTask({
    required String title,
    String? description,
    required int periodDays,
    required DateTime lastCompletedDate,
    int? categoryId,
  });
  Future<bool> updateTask(Task task);
  Future<void> deleteTask(int id);
  Future<void> updateTaskCompletionDate(int taskId, DateTime completionDate);
  Future<int> getTasksCountForCategory(int categoryId);
}
