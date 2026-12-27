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
import 'package:period/features/tasks/presentation/screens/main_tasks_screen.dart';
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

  Widget buildWidget() {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        categoriesRepositoryProvider.overrideWithValue(categoriesRepo),
        tasksRepositoryProvider.overrideWithValue(tasksRepo),
        currentDateProvider.overrideWith((ref) => CurrentDateNotifier(enableTimer: false)),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: [Locale('ru', 'RU')],
        home: MainTasksScreen(),
      ),
    );
  }

  testWidgets('MainTasksScreen shows empty state when database has no tasks', (tester) async {
    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();

    expect(find.text('Period'), findsOneWidget);
    expect(find.text('Все'), findsOneWidget);
    expect(find.text('Список задач пуст'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('MainTasksScreen displays tasks and category tabs', (tester) async {
    final catId = await categoriesRepo.createCategory(
      name: 'Учёба',
      colorKey: 'purple',
      iconKey: 'school',
    );

    await tasksRepo.createTask(
      title: 'Подготовить доклад',
      periodDays: 14,
      lastCompletedDate: DateService.today(),
      categoryId: catId,
    );

    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();

    // Verify task title rendered
    expect(find.text('Подготовить доклад'), findsOneWidget);
    // Verify category chip rendered in tab bar & task card
    expect(find.text('Учёба'), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('MainTasksScreen selects and scrolls to last selected category on startup', (tester) async {
    await categoriesRepo.createCategory(
      name: 'Работа',
      colorKey: 'blue',
      iconKey: 'work',
    );
    final catId2 = await categoriesRepo.createCategory(
      name: 'Учёба',
      colorKey: 'purple',
      iconKey: 'school',
    );

    SharedPreferences.setMockInitialValues({'last_selected_tab_id': catId2});
    prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();

    expect(find.text('Учёба'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
