import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'categories_table.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [CategoriesTable])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  Stream<List<CategoriesTableData>> watchAll() =>
      (select(categoriesTable)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch();

  Future<List<CategoriesTableData>> getAll() =>
      (select(categoriesTable)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();

  Future<CategoriesTableData?> getById(String id) =>
      (select(categoriesTable)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<void> insertCategory(CategoriesTableCompanion category) =>
      into(categoriesTable).insert(category);

  Future<bool> updateCategory(CategoriesTableCompanion category) =>
      (update(categoriesTable)
            ..where((t) => t.id.equals(category.id.value)))
          .write(category)
          .then((count) => count > 0);

  /// Only non-default (user-created) categories can be deleted
  Future<int> deleteCategory(String id) =>
      (delete(categoriesTable)
            ..where((t) => t.id.equals(id) & t.isDefault.equals(false)))
          .go();
}