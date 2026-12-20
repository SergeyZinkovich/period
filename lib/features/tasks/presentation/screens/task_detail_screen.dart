import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/current_date_provider.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_service.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../categories/domain/services/category_colors.dart';
import '../../../categories/domain/services/category_icons.dart';
import '../../domain/services/task_progress_calculator.dart';
import '../providers/task_undo_provider.dart';
import '../widgets/task_progress_bar.dart';

class TaskDetailScreen extends ConsumerWidget {
  final int taskId;

  const TaskDetailScreen({
    super.key,
    required this.taskId,
  });

  String _formatPercentage(double percentage) {
    if (percentage % 1 == 0) {
      return '${percentage.toInt()}%';
    }
    return '${percentage.toStringAsFixed(2)}%';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final currentDate = ref.watch(currentDateProvider);
    final repo = ref.watch(tasksRepositoryProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final categories = categoriesAsync.valueOrNull ?? [];
    final categoryMap = {for (final c in categories) c.id: c};

    return FutureBuilder(
      future: repo.getTaskById(taskId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final task = snapshot.data;
        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Задача не найдена')),
            body: const Center(child: Text('Задача была удалена')),
          );
        }

        final progress = TaskProgressCalculator.calculate(task, currentDate: currentDate);
        final category = task.categoryId != null ? categoryMap[task.categoryId] : null;
        final statusColor = AppColors.getStatusColor(progress.status, isDark: isDark);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Детали задачи'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Редактировать',
                onPressed: () {
                  context.push('/tasks/edit/$taskId').then((_) {});
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Удалить',
                onPressed: () async {
                  final confirmed = await ConfirmDialog.show(
                    context,
                    title: 'Удалить задачу?',
                    message: 'Вы действительно хотите удалить задачу "${task.title}"?',
                  );
                  if (confirmed) {
                    await repo.deleteTask(task.id);
                    if (context.mounted) {
                      context.pop();
                    }
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Header Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (category != null) ...[
                        Chip(
                          avatar: Icon(
                            CategoryIcons.getIcon(category.iconKey),
                            size: 16,
                            color: CategoryColors.getColor(category.colorKey),
                          ),
                          label: Text(category.name),
                          backgroundColor: CategoryColors.getColor(category.colorKey).withValues(alpha: 0.15),
                          side: BorderSide.none,
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        task.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (task.description != null && task.description!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          task.description!,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Progress Section Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Прогресс выполнения',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _formatPercentage(progress.percentage),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TaskProgressBar(progress: progress),
                      const SizedBox(height: 16),

                      // Grid of stats
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'Прошло дней',
                              value: '${progress.daysPassed}',
                              icon: Icons.history_rounded,
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'Период',
                              value: '${task.periodDays} дн.',
                              icon: Icons.repeat_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: progress.isOverdue ? 'Просрочка' : 'Осталось',
                              value: progress.isOverdue
                                  ? '${progress.daysOverdue} дн.'
                                  : '${progress.daysRemaining} дн.',
                              icon: progress.isOverdue
                                  ? Icons.warning_amber_rounded
                                  : Icons.timer_outlined,
                              color: progress.isOverdue ? statusColor : null,
                            ),
                          ),
                          Expanded(
                            child: _StatTile(
                              label: 'Выполнение',
                              value: DateService.formatShortDisplayDate(task.lastCompletedDate),
                              icon: Icons.calendar_today_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Main Action Button: Complete
              FilledButton.icon(
                onPressed: () async {
                  final undoNotifier = ref.read(taskUndoProvider.notifier);
                  await undoNotifier.completeTask(task);

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Задача "${task.title}" выполнена'),
                      action: SnackBarAction(
                        label: 'Отменить',
                        onPressed: () {
                          ref.read(taskUndoProvider.notifier).undo();
                        },
                      ),
                    ),
                  );
                  context.pop();
                },
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Отметить выполненной'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: statusColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveColor = color ?? colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: colorScheme.outline),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: effectiveColor,
            ),
          ),
        ],
      ),
    );
  }
}
