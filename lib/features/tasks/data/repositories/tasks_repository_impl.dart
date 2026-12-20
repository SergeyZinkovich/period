import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../dao/tasks_dao.dart';

class TasksRepositoryImpl implements TasksRepository {
  final TasksDao _tasksDao;

  TasksRepositoryImpl(this._tasksDao);

  Task _toDomain(TaskData data) {
    return Task(
      id: data.id,
      title: data.title,
      description: data.description,
      periodDays: data.periodDays,
      lastCompletedDate: data.lastCompletedDate,
      categoryId: data.categoryId,
      createdAt: data.createdAt,
    );
  }

  @override
  Stream<List<Task>> watchAllTasks() {
    return _tasksDao.watchAllTasks().map((list) => list.map(_toDomain).toList());
  }

  @override
  Stream<List<Task>> watchTasksByCategory(int? categoryId) {
    if (categoryId == null) {
      return watchAllTasks();
    }
    return _tasksDao.watchTasksByCategory(categoryId).map((list) => list.map(_toDomain).toList());
  }

  @override
  Future<List<Task>> getAllTasks() async {
    final list = await _tasksDao.getAllTasks();
    return list.map(_toDomain).toList();
  }

  @override
  Future<Task?> getTaskById(int id) async {
    final data = await _tasksDao.getTaskById(id);
    return data != null ? _toDomain(data) : null;
  }

  @override
  Future<int> createTask({
    required String title,
    String? description,
    required int periodDays,
    required DateTime lastCompletedDate,
    int? categoryId,
  }) async {
    final companion = TasksCompanion.insert(
      title: title,
      description: Value(description),
      periodDays: periodDays,
      lastCompletedDate: lastCompletedDate,
      categoryId: Value(categoryId),
      createdAt: Value(DateTime.now()),
    );
    return await _tasksDao.insertTask(companion);
  }

  @override
  Future<bool> updateTask(Task task) {
    final data = TaskData(
      id: task.id,
      title: task.title,
      description: task.description,
      periodDays: task.periodDays,
      lastCompletedDate: task.lastCompletedDate,
      categoryId: task.categoryId,
      createdAt: task.createdAt,
    );
    return _tasksDao.updateTask(data);
  }

  @override
  Future<void> deleteTask(int id) async {
    await _tasksDao.deleteTask(id);
  }

  @override
  Future<void> updateTaskCompletionDate(int taskId, DateTime completionDate) {
    return _tasksDao.updateTaskCompletionDate(taskId, completionDate);
  }

  @override
  Future<int> getTasksCountForCategory(int categoryId) {
    return _tasksDao.countTasksForCategory(categoryId);
  }
}
