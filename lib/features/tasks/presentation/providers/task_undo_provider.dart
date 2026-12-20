import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../../core/utils/date_service.dart';
import '../../domain/entities/task.dart';

class UndoCompletionInfo {
  final int taskId;
  final String taskTitle;
  final DateTime previousLastCompletedDate;

  const UndoCompletionInfo({
    required this.taskId,
    required this.taskTitle,
    required this.previousLastCompletedDate,
  });
}

class TaskUndoNotifier extends StateNotifier<UndoCompletionInfo?> {
  final Ref _ref;

  TaskUndoNotifier(this._ref) : super(null);

  /// Complete task: update lastCompletedDate to today, and save previous date in undo state
  Future<void> completeTask(Task task) async {
    final repo = _ref.read(tasksRepositoryProvider);
    final previousDate = task.lastCompletedDate;
    final today = DateService.today();

    state = UndoCompletionInfo(
      taskId: task.id,
      taskTitle: task.title,
      previousLastCompletedDate: previousDate,
    );

    await repo.updateTaskCompletionDate(task.id, today);
  }

  /// Reverts last completion to previousLastCompletedDate
  Future<void> undo() async {
    final info = state;
    if (info == null) return;

    final repo = _ref.read(tasksRepositoryProvider);
    await repo.updateTaskCompletionDate(info.taskId, info.previousLastCompletedDate);
    state = null;
  }

  void clearUndo() {
    state = null;
  }
}

final taskUndoProvider = StateNotifierProvider<TaskUndoNotifier, UndoCompletionInfo?>((ref) {
  return TaskUndoNotifier(ref);
});
