import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period/core/database/app_database.dart';
import 'package:period/core/providers/current_date_provider.dart';
import 'package:period/core/providers/database_provider.dart';
import 'package:period/core/providers/shared_preferences_provider.dart';
import 'package:period/core/utils/date_service.dart';
import 'package:period/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:period/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:period/features/tasks/presentation/screens/task_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late CategoriesRepositoryImpl categoriesRepo;
  late TasksRepositoryImpl tasksRepo;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    db = AppDatabase(NativeDatabase.memory());
    categoriesRepo = CategoriesRepositoryImpl(db.categoriesDao, db.tasksDao);
    tasksRepo = TasksRepositoryImpl(db.tasksDao);
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildWidget({int? taskId}) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        categoriesRepositoryProvider.overrideWithValue(categoriesRepo),
        tasksRepositoryProvider.overrideWithValue(tasksRepo),
        currentDateProvider.overrideWith((ref) => CurrentDateNotifier(enableTimer: false)),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ru', 'RU')],
        home: TaskFormScreen(taskId: taskId),
      ),
    );
  }

  testWidgets('TaskFormScreen renders correctly for new task', (tester) async {
    await categoriesRepo.createCategory(
      name: 'Дом',
      colorKey: 'blue',
      iconKey: 'home',
    );

    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();

    expect(find.text('Новая задача'), findsOneWidget);
    expect(find.text('Название задачи *'), findsOneWidget);
    expect(find.text('Без категории'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('TaskFormScreen opens category bottom sheet and selects a category', (tester) async {
    await categoriesRepo.createCategory(
      name: 'Здоровье',
      colorKey: 'green',
      iconKey: 'favorite',
    );

    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();

    // Tap category field to open bottom sheet
    await tester.tap(find.text('Без категории'));
    await tester.pumpAndSettle();

    // Bottom sheet title should appear
    expect(find.text('Выберите категорию'), findsOneWidget);
    expect(find.text('Здоровье'), findsOneWidget);

    // Select category 'Здоровье'
    await tester.tap(find.text('Здоровье'));
    await tester.pumpAndSettle();

    // Bottom sheet closed and category field displays 'Здоровье'
    expect(find.text('Выберите категорию'), findsNothing);
    expect(find.text('Здоровье'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('TaskFormScreen loads existing task and category correctly', (tester) async {
    final catId = await categoriesRepo.createCategory(
      name: 'Работа',
      colorKey: 'orange',
      iconKey: 'work',
    );

    final taskId = await tasksRepo.createTask(
      title: 'Написать отчёт',
      description: 'Годовой отчёт',
      periodDays: 7,
      lastCompletedDate: DateService.today(),
      categoryId: catId,
    );

    await tester.pumpWidget(buildWidget(taskId: taskId));
    await tester.pumpAndSettle();

    expect(find.text('Редактировать задачу'), findsOneWidget);
    expect(find.text('Написать отчёт'), findsOneWidget);
    expect(find.text('Работа'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('TaskFormScreen handles deleted/invalid category ID gracefully', (tester) async {
    final taskId = await tasksRepo.createTask(
      title: 'Задача с несуществующей категорией',
      periodDays: 30,
      lastCompletedDate: DateService.today(),
      categoryId: 9999, // Category does not exist
    );

    await tester.pumpWidget(buildWidget(taskId: taskId));
    await tester.pumpAndSettle();

    // Should fall back to "Без категории" without crashing
    expect(find.text('Без категории'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
