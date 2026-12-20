import '../../../../core/utils/date_service.dart';
import '../entities/task.dart';

enum TaskProgressStatus {
  low, // < 60%
  approaching, // 60% - 99.99%
  dueOrOverdue, // >= 100%
}

class TaskProgress {
  final int daysPassed;
  final double percentage;
  final int daysRemaining;
  final bool isOverdue;
  final bool isDueToday;
  final int daysOverdue;
  final double priority;
  final double progressBarValue;
  final TaskProgressStatus status;

  const TaskProgress({
    required this.daysPassed,
    required this.percentage,
    required this.daysRemaining,
    required this.isOverdue,
    required this.isDueToday,
    required this.daysOverdue,
    required this.priority,
    required this.progressBarValue,
    required this.status,
  });
}

class TaskProgressCalculator {
  /// Calculates dynamically all progress metrics for a given task.
  /// [currentDate] can be injected for testing or calendar date changes (defaults to today).
  static TaskProgress calculate(Task task, {DateTime? currentDate}) {
    final now = currentDate != null
        ? DateService.normalize(currentDate)
        : DateService.today();

    final daysPassed = DateService.daysBetween(task.lastCompletedDate, now);
    // Ensure daysPassed is not negative if lastCompletedDate was set in past
    final safeDaysPassed = daysPassed < 0 ? 0 : daysPassed;

    final percentage = (safeDaysPassed / task.periodDays) * 100.0;
    final priority = safeDaysPassed / task.periodDays;
    final isOverdue = safeDaysPassed > task.periodDays;
    final isDueToday = safeDaysPassed == task.periodDays;
    final daysRemaining = task.periodDays - safeDaysPassed;
    final daysOverdue = isOverdue ? safeDaysPassed - task.periodDays : 0;
    final progressBarValue = (percentage / 100.0).clamp(0.0, 1.0);

    final TaskProgressStatus status;
    if (percentage < 60.0) {
      status = TaskProgressStatus.low;
    } else if (percentage < 100.0) {
      status = TaskProgressStatus.approaching;
    } else {
      status = TaskProgressStatus.dueOrOverdue;
    }

    return TaskProgress(
      daysPassed: safeDaysPassed,
      percentage: percentage,
      daysRemaining: daysRemaining,
      isOverdue: isOverdue,
      isDueToday: isDueToday,
      daysOverdue: daysOverdue,
      priority: priority,
      progressBarValue: progressBarValue,
      status: status,
    );
  }
}
