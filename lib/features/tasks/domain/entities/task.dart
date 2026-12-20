class Task {
  final int id;
  final String title;
  final String? description;
  final int periodDays;
  final DateTime lastCompletedDate;
  final int? categoryId;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.periodDays,
    required this.lastCompletedDate,
    this.categoryId,
    required this.createdAt,
  });

  Task copyWith({
    int? id,
    String? title,
    String? description,
    int? periodDays,
    DateTime? lastCompletedDate,
    int? categoryId,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      periodDays: periodDays ?? this.periodDays,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          periodDays == other.periodDays &&
          lastCompletedDate == other.lastCompletedDate &&
          categoryId == other.categoryId &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      description.hashCode ^
      periodDays.hashCode ^
      lastCompletedDate.hashCode ^
      categoryId.hashCode ^
      createdAt.hashCode;
}
