import 'package:flutter_test/flutter_test.dart';
import 'package:period/core/utils/date_service.dart';
import 'package:period/features/tasks/domain/entities/task.dart';
import 'package:period/features/tasks/domain/services/task_progress_calculator.dart';

void main() {
  group('TaskProgressCalculator Tests', () {
    final now = DateService.parseIsoDate('2023-12-16');

    test('0 out of 45 days = 0%', () {
      final task = Task(
        id: 1,
        title: 'Уборка',
        periodDays: 45,
        lastCompletedDate: DateService.parseIsoDate('2023-12-16'),
        createdAt: DateTime.now(),
      );

      final progress = TaskProgressCalculator.calculate(task, currentDate: now);
      expect(progress.daysPassed, 0);
      expect(progress.percentage, 0.0);
      expect(progress.daysRemaining, 45);
      expect(progress.isOverdue, false);
      expect(progress.daysOverdue, 0);
      expect(progress.progressBarValue, 0.0);
      expect(progress.status, TaskProgressStatus.low);
    });

    test('13 out of 45 days = 28.888...%', () {
      final task = Task(
        id: 1,
        title: 'Уборка',
        periodDays: 45,
        lastCompletedDate: DateService.parseIsoDate('2023-12-03'),
        createdAt: DateTime.now(),
      );

      final progress = TaskProgressCalculator.calculate(task, currentDate: now);
      expect(progress.daysPassed, 13);
      expect(progress.percentage, closeTo(28.89, 0.01));
      expect(progress.daysRemaining, 32);
      expect(progress.isOverdue, false);
      expect(progress.daysOverdue, 0);
      expect(progress.progressBarValue, closeTo(0.2889, 0.001));
      expect(progress.status, TaskProgressStatus.low);
    });

    test('45 out of 45 days = 100%, due today', () {
      final task = Task(
        id: 1,
        title: 'Уборка',
        periodDays: 45,
        lastCompletedDate: DateService.parseIsoDate('2023-11-01'),
        createdAt: DateTime.now(),
      );

      final progress = TaskProgressCalculator.calculate(task, currentDate: now);
      expect(progress.daysPassed, 45);
      expect(progress.percentage, 100.0);
      expect(progress.daysRemaining, 0);
      expect(progress.isDueToday, true);
      expect(progress.isOverdue, false);
      expect(progress.daysOverdue, 0);
      expect(progress.progressBarValue, 1.0);
      expect(progress.status, TaskProgressStatus.dueOrOverdue);
    });

    test('50 out of 45 days = 111.11%, overdue by 5 days, progress bar clamped at 100%', () {
      final task = Task(
        id: 1,
        title: 'Уборка',
        periodDays: 45,
        lastCompletedDate: DateService.parseIsoDate('2023-10-27'),
        createdAt: DateTime.now(),
      );

      final progress = TaskProgressCalculator.calculate(task, currentDate: now);
      expect(progress.daysPassed, 50);
      expect(progress.percentage, closeTo(111.11, 0.01));
      expect(progress.isOverdue, true);
      expect(progress.daysOverdue, 5);
      expect(progress.progressBarValue, 1.0);
      expect(progress.status, TaskProgressStatus.dueOrOverdue);
    });

    test('Approaching status threshold (60% to 99.99%)', () {
      final task = Task(
        id: 1,
        title: 'Полить цветы',
        periodDays: 10,
        lastCompletedDate: DateService.parseIsoDate('2023-12-09'), // 7 days passed = 70%
        createdAt: DateTime.now(),
      );

      final progress = TaskProgressCalculator.calculate(task, currentDate: now);
      expect(progress.daysPassed, 7);
      expect(progress.percentage, 70.0);
      expect(progress.status, TaskProgressStatus.approaching);
    });
  });
}
