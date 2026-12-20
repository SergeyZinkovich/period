import 'package:flutter_test/flutter_test.dart';
import 'package:period/core/utils/date_service.dart';
import 'package:period/features/tasks/domain/entities/task.dart';
import 'package:period/features/tasks/domain/services/task_sorting_service.dart';

void main() {
  group('TaskSortingService Tests', () {
    final now = DateService.parseIsoDate('2023-12-16');

    test('Sorts tasks by priority descending', () {
      final taskLowPriority = Task(
        id: 1,
        title: 'Task Low',
        periodDays: 10,
        lastCompletedDate: DateService.parseIsoDate('2023-12-14'), // 2 days passed = 20%
        createdAt: DateTime(2023, 1, 1),
      );
      final taskHighPriority = Task(
        id: 2,
        title: 'Task High',
        periodDays: 10,
        lastCompletedDate: DateService.parseIsoDate('2023-12-08'), // 8 days passed = 80%
        createdAt: DateTime(2023, 1, 1),
      );

      final sorted = TaskSortingService.sortTasks([taskLowPriority, taskHighPriority], currentDate: now);
      expect(sorted[0].id, 2);
      expect(sorted[1].id, 1);
    });

    test('Tie-breaking by smaller period, then earlier creation date', () {
      final t1 = Task(
        id: 1,
        title: 'Equal Priority, Larger Period',
        periodDays: 20,
        lastCompletedDate: DateService.parseIsoDate('2023-12-06'), // 10 days passed = 50%
        createdAt: DateTime(2023, 1, 1),
      );
      final t2 = Task(
        id: 2,
        title: 'Equal Priority, Smaller Period',
        periodDays: 10,
        lastCompletedDate: DateService.parseIsoDate('2023-12-11'), // 5 days passed = 50%
        createdAt: DateTime(2023, 1, 2),
      );
      final t3 = Task(
        id: 3,
        title: 'Equal Priority & Period, Earlier Created',
        periodDays: 10,
        lastCompletedDate: DateService.parseIsoDate('2023-12-11'), // 5 days passed = 50%
        createdAt: DateTime(2023, 1, 1),
      );

      final sorted = TaskSortingService.sortTasks([t1, t2, t3], currentDate: now);
      // t3 and t2 both have periodDays 10, but t3 created earlier (1 Jan vs 2 Jan).
      // t1 has periodDays 20 (larger).
      expect(sorted[0].id, 3);
      expect(sorted[1].id, 2);
      expect(sorted[2].id, 1);
    });
  });
}
