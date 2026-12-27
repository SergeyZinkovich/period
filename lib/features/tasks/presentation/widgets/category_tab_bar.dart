import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/services/category_colors.dart';
import '../../../categories/domain/services/category_icons.dart';

class CategoryTabBar extends ConsumerStatefulWidget {
  final List<Category> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onTabSelected;
  final VoidCallback onManageCategories;

  const CategoryTabBar({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onTabSelected,
    required this.onManageCategories,
  });

  @override
  ConsumerState<CategoryTabBar> createState() => _CategoryTabBarState();
}

class _CategoryTabBarState extends ConsumerState<CategoryTabBar> {
  final ScrollController _scrollController = ScrollController();
  final Map<int?, GlobalKey> _tabKeys = {};

  GlobalKey _getKeyForTab(int? id) {
    return _tabKeys.putIfAbsent(id, () => GlobalKey());
  }

  @override
  void initState() {
    super.initState();
    if (widget.selectedCategoryId != null) {
      _scrollToSelectedTab();
    }
  }

  @override
  void didUpdateWidget(covariant CategoryTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategoryId != widget.selectedCategoryId ||
        (oldWidget.categories.isEmpty && widget.categories.isNotEmpty)) {
      _scrollToSelectedTab();
    }
  }

  void _scrollToSelectedTab() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _tabKeys[widget.selectedCategoryId];
      final context = key?.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // "Все" (All) Tab
          Container(
            key: _getKeyForTab(null),
            child: FilterChip(
              selected: widget.selectedCategoryId == null,
              label: const Text('Все'),
              avatar: const Icon(Icons.all_inclusive_rounded, size: 18),
              onSelected: (_) => widget.onTabSelected(null),
              showCheckmark: false,
            ),
          ),

          const SizedBox(width: 8),

          // User Categories
          ...widget.categories.map((cat) {
            final isSelected = widget.selectedCategoryId == cat.id;
            final catColor = CategoryColors.getColor(cat.colorKey);
            final catIcon = CategoryIcons.getIcon(cat.iconKey);

            return Padding(
              key: _getKeyForTab(cat.id),
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: isSelected,
                label: Text(cat.name),
                avatar: Icon(
                  catIcon,
                  size: 18,
                  color: isSelected ? colorScheme.onPrimaryContainer : catColor,
                ),
                onSelected: (_) => widget.onTabSelected(cat.id),
                showCheckmark: false,
                selectedColor: colorScheme.primaryContainer,
                side: isSelected
                    ? BorderSide(color: catColor, width: 1.5)
                    : BorderSide(color: colorScheme.outlineVariant),
              ),
            );
          }),

          // Manage categories button
          IconButton(
            onPressed: widget.onManageCategories,
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Управление категориями',
          ),
        ],
      ),
    );
  }
}
