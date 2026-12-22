import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/current_date_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../categories/presentation/providers/selected_tab_provider.dart';
import '../../domain/services/task_progress_calculator.dart';
import '../providers/task_undo_provider.dart';
import '../providers/tasks_provider.dart';
import '../widgets/category_tab_bar.dart';
import '../widgets/task_card.dart';

class MainTasksScreen extends ConsumerStatefulWidget {
  const MainTasksScreen({super.key});

  @override
  ConsumerState<MainTasksScreen> createState() => _MainTasksScreenState();
}

class _MainTasksScreenState extends ConsumerState<MainTasksScreen> {
  late PageController _pageController;
  bool _isAnimatingToPage = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final selectedCategoryId = ref.watch(selectedTabProvider);
    final categories = categoriesAsync.valueOrNull ?? [];
    final categoryMap = {for (final c in categories) c.id: c};

    // Tabs list: [null (Все), ...categories.map((c) => c.id)]
    final tabs = <int?>[null, ...categories.map((c) => c.id)];

    // Find index of selectedCategoryId in tabs
    int targetIndex = tabs.indexOf(selectedCategoryId);
    if (targetIndex == -1) {
      targetIndex = 0;
      if (selectedCategoryId != null && categoriesAsync.hasValue) {
        Future.microtask(() {
          ref.read(selectedTabProvider.notifier).selectTab(null);
        });
      }
    }

    // Sync PageView page if targetIndex changed externally (e.g. tab tapped)
    if (_pageController.hasClients && !_isAnimatingToPage) {
      final currentPage = _pageController.page?.round() ?? 0;
      if (currentPage != targetIndex) {
        _isAnimatingToPage = true;
        _pageController
            .animateToPage(
          targetIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        )
            .then((_) {
          _isAnimatingToPage = false;
        });
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Period',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Настройки',
            onPressed: () => context.push(AppRouter.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Tab Bar
          CategoryTabBar(
            categories: categories,
            selectedCategoryId: selectedCategoryId,
            onTabSelected: (id) {
              ref.read(selectedTabProvider.notifier).selectTab(id);
              final index = tabs.indexOf(id);
              if (index != -1 && _pageController.hasClients) {
                _isAnimatingToPage = true;
                _pageController
                    .animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                )
                    .then((_) {
                  _isAnimatingToPage = false;
                });
              }
            },
            onManageCategories: () => context.push(AppRouter.categories),
          ),

          const Divider(height: 1),

          // PageView for swiping between categories
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: tabs.length,
              onPageChanged: (index) {
                if (_isAnimatingToPage) return;
                final tabId = tabs[index];
                if (tabId != selectedCategoryId) {
                  ref.read(selectedTabProvider.notifier).selectTab(tabId);
                }
              },
              itemBuilder: (context, index) {
                final tabId = tabs[index];
                return _CategoryTaskPage(
                  categoryId: tabId,
                  categoryMap: categoryMap,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRouter.newTask),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Задача'),
      ),
    );
  }
}

class _CategoryTaskPage extends ConsumerWidget {
  final int? categoryId;
  final Map<int, Category> categoryMap;

  const _CategoryTaskPage({
    required this.categoryId,
    required this.categoryMap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tasksAsync = ref.watch(sortedTasksForCategoryProvider(categoryId));
    final currentDate = ref.watch(currentDateProvider);

    return tasksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Ошибка загрузки: $err')),
      data: (tasks) {
        if (tasks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.task_alt_rounded,
                  size: 64,
                  color: colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  categoryId == null
                      ? 'Список задач пуст'
                      : 'В этой категории пока нет задач',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Нажмите "+", чтобы добавить новую задачу',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.only(
            top: 8,
            bottom: 88 + MediaQuery.paddingOf(context).bottom,
          ),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            final progress = TaskProgressCalculator.calculate(task, currentDate: currentDate);
            final Category? category = task.categoryId != null ? categoryMap[task.categoryId] : null;

            return TaskCard(
              task: task,
              progress: progress,
              category: category,
              onTap: () {
                context.push('/tasks/detail/${task.id}');
              },
              onComplete: () async {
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
              },
            );
          },
        );
      },
    );
  }
}
