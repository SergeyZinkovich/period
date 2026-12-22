import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../../core/utils/date_service.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../categories/presentation/providers/selected_tab_provider.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/services/category_colors.dart';
import '../../../categories/domain/services/category_icons.dart';
import '../../domain/entities/task.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final int? taskId;

  const TaskFormScreen({
    super.key,
    this.taskId,
  });

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _periodController;

  DateTime _lastCompletedDate = DateService.today();
  int? _selectedCategoryId;
  bool _isLoading = false;
  Task? _existingTask;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _periodController = TextEditingController(text: '30');

    if (widget.taskId != null) {
      _loadTaskData();
    } else {
      _selectedCategoryId = ref.read(selectedTabProvider);
    }
  }

  Future<void> _loadTaskData() async {
    setState(() => _isLoading = true);
    final repo = ref.read(tasksRepositoryProvider);
    final task = await repo.getTaskById(widget.taskId!);
    if (task != null) {
      setState(() {
        _existingTask = task;
        _titleController.text = task.title;
        _descriptionController.text = task.description ?? '';
        _periodController.text = task.periodDays.toString();
        _lastCompletedDate = task.lastCompletedDate;
        _selectedCategoryId = task.categoryId;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    FocusScope.of(context).unfocus();
    final today = DateService.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastCompletedDate.isAfter(today) ? today : _lastCompletedDate,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: 'Выберите дату последнего выполнения',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
    );

    if (picked != null) {
      setState(() {
        _lastCompletedDate = DateService.normalize(picked);
      });
    }
  }

  Future<void> _selectCategory(List<Category> categories) async {
    FocusScope.of(context).unfocus();

    final validCategoryId = categories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : null;

    final picked = await showModalBottomSheet<int?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final colorScheme = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;

        return Material(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.65,
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 32,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Выберите категорию',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(ctx).pop(validCategoryId),
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // Options list
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      // "Без категории"
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.do_not_disturb_on_outlined,
                            size: 20,
                            color: colorScheme.outline,
                          ),
                        ),
                        title: const Text('Без категории'),
                        trailing: validCategoryId == null
                            ? Icon(Icons.check_rounded, color: colorScheme.primary)
                            : null,
                        selected: validCategoryId == null,
                        onTap: () => Navigator.of(ctx).pop(null),
                      ),

                      // User categories
                      ...categories.map((cat) {
                        final isSelected = cat.id == validCategoryId;
                        final catColor = CategoryColors.getColor(cat.colorKey);
                        final catIcon = CategoryIcons.getIcon(cat.iconKey);

                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: catColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              catIcon,
                              size: 20,
                              color: catColor,
                            ),
                          ),
                          title: Text(
                            cat.name,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(Icons.check_rounded, color: colorScheme.primary)
                              : null,
                          selected: isSelected,
                          onTap: () => Navigator.of(ctx).pop(cat.id),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

    if (mounted) {
      setState(() {
        _selectedCategoryId = picked;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final periodDays = int.parse(_periodController.text.trim());

    final repo = ref.read(tasksRepositoryProvider);

    if (_existingTask != null) {
      final updated = _existingTask!.copyWith(
        title: title,
        description: description.isEmpty ? null : description,
        periodDays: periodDays,
        lastCompletedDate: _lastCompletedDate,
        categoryId: _selectedCategoryId,
      );
      await repo.updateTask(updated);
    } else {
      await repo.createTask(
        title: title,
        description: description.isEmpty ? null : description,
        periodDays: periodDays,
        lastCompletedDate: _lastCompletedDate,
        categoryId: _selectedCategoryId,
      );
    }

    if (mounted) {
      context.pop();
    }
  }

  Widget _buildFieldLabel(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.taskId != null;
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final categories = categoriesAsync.valueOrNull ?? [];

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Редактирование' : 'Новая задача')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактировать задачу' : 'Новая задача'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            tooltip: 'Сохранить',
            onPressed: _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            _buildFieldLabel(context, 'Название задачи *'),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Например: Уборка квартиры',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Пожалуйста, введите название';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Description
            _buildFieldLabel(context, 'Описание (необязательно)'),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                hintText: 'Дополнительные заметки или важные детали',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 16),

            // Periodicity in Days
            _buildFieldLabel(context, 'Периодичность (в календарных днях) *'),
            TextFormField(
              controller: _periodController,
              decoration: const InputDecoration(
                hintText: 'Например: 30',
                prefixIcon: Icon(Icons.repeat_rounded),
                suffixText: 'дн.',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите периодичность в днях';
                }
                final parsed = int.tryParse(value.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Периодичность должна быть целым положительным числом';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Date of Last Completion
            _buildFieldLabel(context, 'Дата последнего выполнения'),
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateService.formatDisplayDate(_lastCompletedDate),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const Icon(Icons.arrow_drop_down_rounded),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Category Selection
            _buildFieldLabel(context, 'Категория'),
            Builder(
              builder: (context) {
                final validCategory = categories.cast<Category?>().firstWhere(
                      (c) => c?.id == _selectedCategoryId,
                      orElse: () => null,
                    );

                return InkWell(
                  onTap: () => _selectCategory(categories),
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.category_rounded),
                    ),
                    child: Row(
                      children: [
                        if (validCategory != null) ...[
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: CategoryColors.getColor(validCategory.colorKey)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              CategoryIcons.getIcon(validCategory.iconKey),
                              size: 18,
                              color: CategoryColors.getColor(validCategory.colorKey),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              validCategory.name,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.do_not_disturb_on_outlined,
                              size: 18,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Без категории',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ],
                        const Icon(Icons.arrow_drop_down_rounded),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            // Submit Button
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(isEditing ? 'Сохранить изменения' : 'Создать задачу'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
