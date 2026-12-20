import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/services/task_progress_calculator.dart';

class TaskProgressBar extends StatelessWidget {
  final TaskProgress progress;

  const TaskProgressBar({
    super.key,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = AppColors.getStatusColor(progress.status, isDark: isDark);
    final backgroundColor = AppColors.getStatusContainerColor(progress.status, isDark: isDark);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: progress.progressBarValue,
        minHeight: 8,
        color: color,
        backgroundColor: backgroundColor,
      ),
    );
  }
}
