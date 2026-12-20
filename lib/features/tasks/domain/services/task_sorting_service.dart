import '../entities/task.dart';
import 'task_progress_calculator.dart';

class TaskSortingService {
  /// Sorts a list of tasks in place or returns a sorted list.
  /// Sorting rule:
  /// 1. Priority descending (`priority = daysPassed / periodDays`).
  /// 2. If priorities are equal: smaller periodDays ascending.
  /// 3. If periodDays are equal: earlier createdAt ascending.
  static List<Task> sortTasks(List<Task> tasks, {DateTime? currentDate}) {
    final sorted = List<Task>.from(tasks);
    sorted.sort((a, b) {
      final progressA = TaskProgressCalculator.calculate(a, currentDate: currentDate);
      final progressB = TaskProgressCalculator.calculate(b, currentDate: currentDate);

      // Compare priority descending
      final priorityCompare = progressB.priority.compareTo(progressA.priority);
      if (priorityCompare != 0) {
        return priorityCompare;
      }

      // Tie-break 1: smaller period first (ascending)
      final periodCompare = a.periodDays.compareTo(b.periodDays);
      if (periodCompare != 0) {
        return periodCompare;
      }

      // Tie-break 2: earlier creation date first (ascending)
      return a.createdAt.compareTo(b.createdAt);
    });
    return sorted;
  }
}
