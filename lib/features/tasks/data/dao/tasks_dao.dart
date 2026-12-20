import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';

part 'tasks_dao.g.dart';

@DriftAccessor(tables: [Tasks])
class TasksDao extends DatabaseAccessor<AppDatabase> with _$TasksDaoMixin {
  TasksDao(super.db);

  Stream<List<TaskData>> watchAllTasks() {
    return select(tasks).watch();
  }

  Stream<List<TaskData>> watchTasksByCategory(int categoryId) {
    return (select(tasks)..where((t) => t.categoryId.equals(categoryId))).watch();
  }

  Future<List<TaskData>> getAllTasks() {
    return select(tasks).get();
  }

  Future<TaskData?> getTaskById(int id) {
    return (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertTask(TasksCompanion task) {
    return into(tasks).insert(task);
  }

  Future<bool> updateTask(TaskData task) {
    return update(tasks).replace(task);
  }

  Future<int> deleteTask(int id) {
    return (delete(tasks)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateTaskCompletionDate(int taskId, DateTime completionDate) {
    return (update(tasks)..where((t) => t.id.equals(taskId)))
        .write(TasksCompanion(lastCompletedDate: Value(completionDate)));
  }

  Future<int> countTasksForCategory(int categoryId) async {
    final countExp = tasks.id.count();
    final query = selectOnly(tasks)
      ..addColumns([countExp])
      ..where(tasks.categoryId.equals(categoryId));
    final result = await query.map((row) => row.read(countExp)).getSingleOrNull();
    return result ?? 0;
  }
}
