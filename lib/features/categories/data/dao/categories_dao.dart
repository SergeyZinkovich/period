import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [Categories, Tasks])
class CategoriesDao extends DatabaseAccessor<AppDatabase> with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  Stream<List<CategoryData>> watchAllCategories() {
    return (select(categories)..orderBy([(c) => OrderingTerm(expression: c.sortOrder, mode: OrderingMode.asc)])).watch();
  }

  Future<List<CategoryData>> getAllCategories() {
    return (select(categories)..orderBy([(c) => OrderingTerm(expression: c.sortOrder, mode: OrderingMode.asc)])).get();
  }

  Future<CategoryData?> getCategoryById(int id) {
    return (select(categories)..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  Future<int> getMaxSortOrder() async {
    final query = selectOnly(categories)..addColumns([categories.sortOrder.max()]);
    final result = await query.map((row) => row.read(categories.sortOrder.max())).getSingleOrNull();
    return result ?? 0;
  }

  Future<int> insertCategory(CategoriesCompanion category) {
    return into(categories).insert(category);
  }

  Future<bool> updateCategory(CategoryData category) {
    return update(categories).replace(category);
  }

  Future<void> deleteCategoryWithTasks(int categoryId) {
    return transaction(() async {
      await (delete(tasks)..where((t) => t.categoryId.equals(categoryId))).go();
      await (delete(categories)..where((c) => c.id.equals(categoryId))).go();
    });
  }

  Future<void> updateCategoriesOrder(List<CategoryData> list) {
    return transaction(() async {
      for (int i = 0; i < list.length; i++) {
        final cat = list[i];
        await (update(categories)..where((c) => c.id.equals(cat.id)))
            .write(CategoriesCompanion(sortOrder: Value(i)));
      }
    });
  }
}
