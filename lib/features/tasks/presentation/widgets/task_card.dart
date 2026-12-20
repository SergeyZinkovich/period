import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/services/category_colors.dart';
import '../../../categories/domain/services/category_icons.dart';
import '../../domain/entities/task.dart';
import '../../domain/services/task_progress_calculator.dart';
import 'task_progress_bar.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final TaskProgress progress;
  final Category? category;
  final VoidCallback onTap;
  final VoidCallback onComplete;

  const TaskCard({
    super.key,
    required this.task,
    required this.progress,
    this.category,
    required this.onTap,
    required this.onComplete,
  });

  String _formatPercentage(double percentage) {
    if (percentage % 1 == 0) {
      return '${percentage.toInt()}%';
    }
    return '${percentage.toStringAsFixed(1)}%';
  }

  String _buildDaysRemainingText() {
    if (progress.isOverdue) {
      return 'Просрочено на ${progress.daysOverdue} d.';
    }
    if (progress.isDueToday) {
      return 'Срок сегодня!';
    }
    return 'Осталось ${progress.daysRemaining} d.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = AppColors.getStatusColor(progress.status, isDark: isDark);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Category (if present) and completion button
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (category != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: CategoryColors.getColor(category!.colorKey).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  CategoryIcons.getIcon(category!.iconKey),
                                  size: 14,
                                  color: CategoryColors.getColor(category!.colorKey),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  category!.name,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: CategoryColors.getColor(category!.colorKey),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          task.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // "Выполнено" Button
                  IconButton.filledTonal(
                    onPressed: onComplete,
                    icon: const Icon(Icons.check_rounded),
                    tooltip: 'Выполнено',
                    style: IconButton.styleFrom(
                      backgroundColor: statusColor.withValues(alpha: 0.15),
                      foregroundColor: statusColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Progress Bar
              TaskProgressBar(progress: progress),

              const SizedBox(height: 10),

              // Details: Days passed / total, percentage, remaining/overdue
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${progress.daysPassed} из ${task.periodDays} дн.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    _formatPercentage(progress.percentage),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _buildDaysRemainingText(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: progress.isOverdue || progress.isDueToday
                          ? statusColor
                          : colorScheme.onSurfaceVariant,
                      fontWeight: progress.isOverdue || progress.isDueToday
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
