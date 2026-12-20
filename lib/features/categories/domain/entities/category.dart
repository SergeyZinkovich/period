class Category {
  final int id;
  final String name;
  final String? colorKey;
  final String? iconKey;
  final int sortOrder;

  const Category({
    required this.id,
    required this.name,
    this.colorKey,
    this.iconKey,
    required this.sortOrder,
  });

  Category copyWith({
    int? id,
    String? name,
    String? colorKey,
    String? iconKey,
    int? sortOrder,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorKey: colorKey ?? this.colorKey,
      iconKey: iconKey ?? this.iconKey,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          colorKey == other.colorKey &&
          iconKey == other.iconKey &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      colorKey.hashCode ^
      iconKey.hashCode ^
      sortOrder.hashCode;
}
