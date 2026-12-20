import '../entities/category.dart';

abstract class CategoriesRepository {
  Stream<List<Category>> watchAllCategories();
  Future<List<Category>> getAllCategories();
  Future<Category?> getCategoryById(int id);
  Future<int> createCategory({
    required String name,
    String? colorKey,
    String? iconKey,
  });
  Future<bool> updateCategory(Category category);
  Future<void> deleteCategory(int id);
  Future<void> updateCategoriesOrder(List<Category> categories);
  Future<int> getTasksCountForCategory(int categoryId);
}
