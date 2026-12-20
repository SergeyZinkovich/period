import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/categories_repository.dart';
import '../dao/categories_dao.dart';
import '../../../tasks/data/dao/tasks_dao.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  final CategoriesDao _categoriesDao;
  final TasksDao _tasksDao;

  CategoriesRepositoryImpl(this._categoriesDao, this._tasksDao);

  Category _toDomain(CategoryData data) {
    return Category(
      id: data.id,
      name: data.name,
      colorKey: data.colorKey,
      iconKey: data.iconKey,
      sortOrder: data.sortOrder,
    );
  }

  @override
  Stream<List<Category>> watchAllCategories() {
    return _categoriesDao.watchAllCategories().map(
          (list) => list.map(_toDomain).toList(),
        );
  }

  @override
  Future<List<Category>> getAllCategories() async {
    final list = await _categoriesDao.getAllCategories();
    return list.map(_toDomain).toList();
  }

  @override
  Future<Category?> getCategoryById(int id) async {
    final data = await _categoriesDao.getCategoryById(id);
    return data != null ? _toDomain(data) : null;
  }

  @override
  Future<int> createCategory({
    required String name,
    String? colorKey,
    String? iconKey,
  }) async {
    final maxSortOrder = await _categoriesDao.getMaxSortOrder();
    final companion = CategoriesCompanion.insert(
      name: name,
      colorKey: Value(colorKey),
      iconKey: Value(iconKey),
      sortOrder: maxSortOrder + 1,
    );
    return await _categoriesDao.insertCategory(companion);
  }

  @override
  Future<bool> updateCategory(Category category) {
    final data = CategoryData(
      id: category.id,
      name: category.name,
      colorKey: category.colorKey,
      iconKey: category.iconKey,
      sortOrder: category.sortOrder,
    );
    return _categoriesDao.updateCategory(data);
  }

  @override
  Future<void> deleteCategory(int id) {
    return _categoriesDao.deleteCategoryWithTasks(id);
  }

  @override
  Future<void> updateCategoriesOrder(List<Category> categories) {
    final list = categories
        .map(
          (c) => CategoryData(
            id: c.id,
            name: c.name,
            colorKey: c.colorKey,
            iconKey: c.iconKey,
            sortOrder: c.sortOrder,
          ),
        )
        .toList();
    return _categoriesDao.updateCategoriesOrder(list);
  }

  @override
  Future<int> getTasksCountForCategory(int categoryId) {
    return _tasksDao.countTasksForCategory(categoryId);
  }
}
