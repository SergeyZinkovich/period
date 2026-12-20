import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/database_provider.dart';
import '../../domain/entities/category.dart';
import '../../domain/services/category_colors.dart';
import '../../domain/services/category_icons.dart';
import 'icon_picker_dialog.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final int? categoryId;

  const CategoryFormScreen({
    super.key,
    this.categoryId,
  });

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  String? _selectedColorKey;
  String? _selectedIconKey;
  bool _isLoading = false;
  Category? _existingCategory;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    if (widget.categoryId != null) {
      _loadCategoryData();
    }
  }

  Future<void> _loadCategoryData() async {
    setState(() => _isLoading = true);
    final repo = ref.read(categoriesRepositoryProvider);
    final cat = await repo.getCategoryById(widget.categoryId!);
    if (cat != null) {
      setState(() {
        _existingCategory = cat;
        _nameController.text = cat.name;
        _selectedColorKey = cat.colorKey;
        _selectedIconKey = cat.iconKey;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final repo = ref.read(categoriesRepositoryProvider);

    if (_existingCategory != null) {
      final updated = _existingCategory!.copyWith(
        name: name,
        colorKey: _selectedColorKey,
        iconKey: _selectedIconKey,
      );
      await repo.updateCategory(updated);
    } else {
      await repo.createCategory(
        name: name,
        colorKey: _selectedColorKey,
        iconKey: _selectedIconKey,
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
    final isEditing = widget.categoryId != null;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Редактирование категории' : 'Новая категория')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final currentIcon = CategoryIcons.getIcon(_selectedIconKey);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактировать категорию' : 'Новая категория'),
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
            _buildFieldLabel(context, 'Название категории *'),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Например: Дом',
                prefixIcon: Icon(Icons.category_rounded),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Введите название категории';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            // Icon Picker Tile (Clean, uncluttered UX without icon name text)
            _buildFieldLabel(context, 'Иконка категории'),
            InkWell(
              onTap: () async {
                final pickedKey = await IconPickerDialog.show(
                  context,
                  selectedIconKey: _selectedIconKey,
                );
                if (pickedKey != null) {
                  setState(() {
                    _selectedIconKey = pickedKey;
                  });
                }
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(currentIcon, size: 24, color: colorScheme.onPrimaryContainer),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Выбрать иконку',
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Color Selection (with optional "No color")
            _buildFieldLabel(context, 'Цвет категории (необязательно)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // "No color" option
                InkWell(
                  onTap: () => setState(() => _selectedColorKey = null),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                      border: _selectedColorKey == null
                          ? Border.all(color: colorScheme.primary, width: 3)
                          : Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Icon(
                      Icons.format_color_reset_rounded,
                      size: 20,
                      color: _selectedColorKey == null
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                ...CategoryColors.options.map((option) {
                  final isSelected = option.key == _selectedColorKey;
                  return InkWell(
                    onTap: () => setState(() => _selectedColorKey = option.key),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: option.color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: colorScheme.onSurface, width: 3)
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 24)
                          : null,
                    ),
                  );
                }),
              ],
            ),

            const SizedBox(height: 36),

            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(isEditing ? 'Сохранить изменения' : 'Создать категорию'),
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
