import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period/core/database/app_database.dart';
import 'package:period/core/utils/date_service.dart';
import 'package:period/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:period/features/tasks/data/repositories/tasks_repository_impl.dart';

void main() {
  late AppDatabase db;
  late CategoriesRepositoryImpl categoriesRepo;
  late TasksRepositoryImpl tasksRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    categoriesRepo = CategoriesRepositoryImpl(db.categoriesDao, db.tasksDao);
    tasksRepo = TasksRepositoryImpl(db.tasksDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('Database & Repositories Tests', () {
    test('Create category and task, verify retrieval', () async {
      final catId = await categoriesRepo.createCategory(
        name: 'Дом',
        colorKey: 'blue',
        iconKey: 'home',
      );
      expect(catId, greaterThan(0));

      final taskId = await tasksRepo.createTask(
        title: 'Уборка',
        description: 'Помыть полы',
        periodDays: 30,
        lastCompletedDate: DateService.parseIsoDate('2023-12-01'),
        categoryId: catId,
      );
      expect(taskId, greaterThan(0));

      final task = await tasksRepo.getTaskById(taskId);
      expect(task, isNotNull);
      expect(task!.title, 'Уборка');
      expect(task.periodDays, 30);
      expect(task.categoryId, catId);
      expect(DateService.formatIsoDate(task.lastCompletedDate), '2023-12-01');
    });

    test('Deleting category cascades deletion to related tasks in one transaction', () async {
      final catId = await categoriesRepo.createCategory(
        name: 'Работа',
        colorKey: 'red',
        iconKey: 'work',
      );

      final t1 = await tasksRepo.createTask(
        title: 'Отчёт 1',
        periodDays: 7,
        lastCompletedDate: DateService.today(),
        categoryId: catId,
      );
      final t2 = await tasksRepo.createTask(
        title: 'Отчёт 2',
        periodDays: 14,
        lastCompletedDate: DateService.today(),
        categoryId: catId,
      );

      expect(await tasksRepo.getTasksCountForCategory(catId), 2);

      // Delete category
      await categoriesRepo.deleteCategory(catId);

      final cat = await categoriesRepo.getCategoryById(catId);
      expect(cat, isNull);

      final task1 = await tasksRepo.getTaskById(t1);
      final task2 = await tasksRepo.getTaskById(t2);
      expect(task1, isNull);
      expect(task2, isNull);
    });

    test('Updating category order', () async {
      final id1 = await categoriesRepo.createCategory(name: 'Cat 1', colorKey: 'blue', iconKey: 'home');
      final id2 = await categoriesRepo.createCategory(name: 'Cat 2', colorKey: 'red', iconKey: 'work');

      var cats = await categoriesRepo.getAllCategories();
      expect(cats[0].id, id1);
      expect(cats[1].id, id2);

      // Swap order
      await categoriesRepo.updateCategoriesOrder([cats[1], cats[0]]);

      cats = await categoriesRepo.getAllCategories();
      expect(cats[0].id, id2);
      expect(cats[1].id, id1);
    });

    test('Updating task completion date', () async {
      final taskId = await tasksRepo.createTask(
        title: 'Полить цветы',
        periodDays: 5,
        lastCompletedDate: DateService.parseIsoDate('2023-12-01'),
      );

      final newDate = DateService.parseIsoDate('2023-12-16');
      await tasksRepo.updateTaskCompletionDate(taskId, newDate);

      final task = await tasksRepo.getTaskById(taskId);
      expect(task!.lastCompletedDate, newDate);
    });
  });
}
