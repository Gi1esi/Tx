import 'category.dart';

abstract class ICategoriesRepository {
  Stream<List<Category>> watchAll();
  Future<List<Category>> getAll();
  Future<Category?> getById(String id);
  Future<void> addCategory(Category category);
  Future<void> updateCategory(Category category);

  /// Only user-created categories can be deleted (isDefault = false).
  /// Returns the number of rows deleted (0 if it was a default category).
  Future<int> deleteCategory(String id);
}