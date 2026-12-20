import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period/core/utils/date_service.dart';
import 'package:period/features/categories/domain/entities/category.dart';
import 'package:period/features/tasks/domain/entities/task.dart';
import 'package:period/features/tasks/domain/services/task_progress_calculator.dart';
import 'package:period/features/tasks/presentation/widgets/task_card.dart';

void main() {
  final now = DateService.parseIsoDate('2023-12-16');

  final testTask = Task(
    id: 1,
    title: 'Уборка квартиры',
    description: 'Помыть полы',
    periodDays: 45,
    lastCompletedDate: DateService.parseIsoDate('2023-12-03'), // 13 days passed
    categoryId: 10,
    createdAt: DateTime.now(),
  );

  final testCategory = Category(
    id: 10,
    name: 'Дом',
    colorKey: 'blue',
    iconKey: 'home',
    sortOrder: 1,
  );

  testWidgets('TaskCard displays title, category, progress, days and completion button', (tester) async {
    bool cardTapped = false;
    bool completeTapped = false;

    final progress = TaskProgressCalculator.calculate(testTask, currentDate: now);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: testTask,
            progress: progress,
            category: testCategory,
            onTap: () => cardTapped = true,
            onComplete: () => completeTapped = true,
          ),
        ),
      ),
    );

    // Verify task title & category name rendered
    expect(find.text('Уборка квартиры'), findsOneWidget);
    expect(find.text('Дом'), findsOneWidget);

    // Verify days text (13 из 45 дн.) & remaining (Осталось 32 d.)
    expect(find.text('13 из 45 дн.'), findsOneWidget);
    expect(find.text('Осталось 32 d.'), findsOneWidget);

    // Verify percentage (28.9%)
    expect(find.text('28.9%'), findsOneWidget);

    // Tap completion button
    await tester.tap(find.byTooltip('Выполнено'));
    await tester.pump();

    expect(completeTapped, isTrue);
    expect(cardTapped, isFalse);

    // Tap main card area
    await tester.tap(find.text('Уборка квартиры'));
    await tester.pump();

    expect(cardTapped, isTrue);
  });
}
