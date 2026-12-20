import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period/core/database/app_database.dart';
import 'package:period/core/providers/database_provider.dart';
import 'package:period/core/utils/date_service.dart';
import 'package:period/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:period/features/tasks/presentation/providers/task_undo_provider.dart';

void main() {
  late AppDatabase db;
  late TasksRepositoryImpl tasksRepo;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    tasksRepo = TasksRepositoryImpl(db.tasksDao);

    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        tasksRepositoryProvider.overrideWithValue(tasksRepo),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('Complete task updates date to today and allows undo', () async {
    final oldDate = DateService.parseIsoDate('2023-11-01');
    final taskId = await tasksRepo.createTask(
      title: 'Полить цветы',
      periodDays: 10,
      lastCompletedDate: oldDate,
    );

    final task = await tasksRepo.getTaskById(taskId);
    expect(task!.lastCompletedDate, oldDate);

    final undoNotifier = container.read(taskUndoProvider.notifier);
    await undoNotifier.completeTask(task);

    // Verify task date updated to today
    var updatedTask = await tasksRepo.getTaskById(taskId);
    expect(DateService.formatIsoDate(updatedTask!.lastCompletedDate), DateService.formatIsoDate(DateService.today()));

    // Verify undo state stored
    final undoInfo = container.read(taskUndoProvider);
    expect(undoInfo, isNotNull);
    expect(undoInfo!.taskId, taskId);
    expect(undoInfo.previousLastCompletedDate, oldDate);

    // Perform undo
    await undoNotifier.undo();

    // Verify task date reverted back to oldDate
    updatedTask = await tasksRepo.getTaskById(taskId);
    expect(updatedTask!.lastCompletedDate, oldDate);
    expect(container.read(taskUndoProvider), isNull);
  });
}
