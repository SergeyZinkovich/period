import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../domain/entities/category.dart';
import '../../domain/services/category_colors.dart';
import '../../domain/services/category_icons.dart';
import '../providers/categories_provider.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  List<Category>? _localCategories;
  bool _isReordering = false;

  Future<void> _deleteCategory(BuildContext context, WidgetRef ref, Category category) async {
    final repo = ref.read(categoriesRepositoryProvider);
    final tasksCount = await repo.getTasksCountForCategory(category.id);

    if (!context.mounted) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Удалить категорию?',
      message: tasksCount > 0
          ? 'Удаление категории "${category.name}" приведет к автоматическому удалению $tasksCount связанных задач.'
          : 'Вы действительно хотите удалить категорию "${category.name}"?',
      confirmLabel: 'Удалить',
    );

    if (confirmed) {
      await repo.deleteCategory(category.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    categoriesAsync.whenData((categories) {
      if (!_isReordering) {
        _localCategories = List<Category>.from(categories);
      }
    });

    final categories = _localCategories ?? categoriesAsync.valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Добавить категорию',
            onPressed: () => context.push(AppRouter.newCategory),
          ),
        ],
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Ошибка: $err')),
        data: (_) {
          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 64,
                    color: colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Список категорий пуст',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Нажмите "+", чтобы создать первую категорию',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ],
              ),
            );
          }

          return ReorderableListView.builder(
            padding: EdgeInsets.only(
              top: 8,
              bottom: 88 + MediaQuery.paddingOf(context).bottom,
            ),
            itemCount: categories.length,
            onReorderItem: (oldIndex, newIndex) async {
              setState(() {
                _isReordering = true;
                final list = List<Category>.from(categories);
                final item = list.removeAt(oldIndex);
                list.insert(newIndex, item);
                _localCategories = list;
              });

              final repo = ref.read(categoriesRepositoryProvider);
              await repo.updateCategoriesOrder(_localCategories!);

              if (mounted) {
                setState(() {
                  _isReordering = false;
                });
              }
            },
            itemBuilder: (context, index) {
              final cat = categories[index];
              final catColor = CategoryColors.getColor(cat.colorKey);
              final catIcon = CategoryIcons.getIcon(cat.iconKey);

              return Card(
                key: ValueKey(cat.id),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: catColor.withValues(alpha: 0.15),
                    child: Icon(catIcon, color: catColor),
                  ),
                  title: Text(
                    cat.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: 'Редактировать',
                        onPressed: () => context.push('/categories/edit/${cat.id}'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        tooltip: 'Удалить',
                        onPressed: () => _deleteCategory(context, ref, cat),
                      ),
                      const SizedBox(width: 4),
                      ReorderableDragStartListener(
                        index: index,
                        child: const Icon(Icons.drag_handle_rounded),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRouter.newCategory),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Категория'),
      ),
    );
  }
}
