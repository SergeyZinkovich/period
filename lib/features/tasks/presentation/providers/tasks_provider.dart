import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/current_date_provider.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../categories/presentation/providers/selected_tab_provider.dart';
import '../../domain/entities/task.dart';
import '../../domain/services/task_sorting_service.dart';

final rawTasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(tasksRepositoryProvider);
  final selectedCategoryId = ref.watch(selectedTabProvider);
  return repo.watchTasksByCategory(selectedCategoryId);
});

final tasksForCategoryProvider = StreamProvider.family<List<Task>, int?>((ref, categoryId) {
  final repo = ref.watch(tasksRepositoryProvider);
  return repo.watchTasksByCategory(categoryId);
});

final sortedTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final rawAsync = ref.watch(rawTasksStreamProvider);
  final currentDate = ref.watch(currentDateProvider);

  return rawAsync.whenData((tasks) {
    return TaskSortingService.sortTasks(tasks, currentDate: currentDate);
  });
});

final sortedTasksForCategoryProvider = Provider.family<AsyncValue<List<Task>>, int?>((ref, categoryId) {
  final rawAsync = ref.watch(tasksForCategoryProvider(categoryId));
  final currentDate = ref.watch(currentDateProvider);

  return rawAsync.whenData((tasks) {
    return TaskSortingService.sortTasks(tasks, currentDate: currentDate);
  });
});

final allTasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(tasksRepositoryProvider);
  return repo.watchAllTasks();
});
