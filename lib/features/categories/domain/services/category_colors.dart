import 'package:flutter/material.dart';

class CategoryColorOption {
  final String key;
  final String name;
  final Color color;

  const CategoryColorOption({
    required this.key,
    required this.name,
    required this.color,
  });
}

class CategoryColors {
  static const List<CategoryColorOption> options = [
    CategoryColorOption(key: 'blue', name: 'Синий', color: Color(0xFF2196F3)),
    CategoryColorOption(key: 'green', name: 'Зелёный', color: Color(0xFF4CAF50)),
    CategoryColorOption(key: 'orange', name: 'Оранжевый', color: Color(0xFFFF9800)),
    CategoryColorOption(key: 'purple', name: 'Фиолетовый', color: Color(0xFF9C27B0)),
    CategoryColorOption(key: 'red', name: 'Красный', color: Color(0xFFF44336)),
    CategoryColorOption(key: 'teal', name: 'Бирюзовый', color: Color(0xFF009688)),
    CategoryColorOption(key: 'pink', name: 'Розовый', color: Color(0xFFE91E63)),
    CategoryColorOption(key: 'indigo', name: 'Индиго', color: Color(0xFF3F51B5)),
    CategoryColorOption(key: 'amber', name: 'Янтарный', color: Color(0xFFFFC107)),
    CategoryColorOption(key: 'brown', name: 'Коричневый', color: Color(0xFF795548)),
  ];

  static Color getColor(String? key) {
    if (key == null || key.isEmpty) {
      return const Color(0xFF78909C); // default blue-grey
    }
    final option = options.firstWhere(
      (o) => o.key == key,
      orElse: () => options.first,
    );
    return option.color;
  }
}
