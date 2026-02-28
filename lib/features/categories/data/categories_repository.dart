import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../data/categories_dao.dart';
import '../domain/category.dart';
import '../domain/i_categories_repository.dart';

class CategoriesRepository implements ICategoriesRepository {
  CategoriesRepository(this._dao);

  final CategoriesDao _dao;

  @override
  Stream<List<Category>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(_toModel).toList());

  @override
  Future<List<Category>> getAll() async {
    final rows = await _dao.getAll();
    return rows.map(_toModel).toList();
  }

  @override
  Future<Category?> getById(String id) async {
    final row = await _dao.getById(id);
    return row != null ? _toModel(row) : null;
  }

  @override
  Future<void> addCategory(Category category) =>
      _dao.insertCategory(_toCompanion(category));

  @override
  Future<void> updateCategory(Category category) =>
      _dao.updateCategory(_toCompanion(category));

  @override
  Future<int> deleteCategory(String id) => _dao.deleteCategory(id);

  // ── Mappers ────────────────────────────────────────────────────────────────

  Category _toModel(CategoriesTableData row) => Category(
        id: row.id,
        name: row.name,
        colorHex: row.colorHex,
        iconName: row.iconName,
        categoryType: _parseCategoryType(row.categoryType),
        isDefault: row.isDefault,
        createdAt: row.createdAt,
      );

  CategoriesTableCompanion _toCompanion(Category category) =>
      CategoriesTableCompanion(
        id: Value(category.id),
        name: Value(category.name),
        colorHex: Value(category.colorHex),
        iconName: Value(category.iconName),
        categoryType: Value(_categoryTypeString(category.categoryType)),
        isDefault: Value(category.isDefault),
        createdAt: Value(category.createdAt),
      );

  CategoryType _parseCategoryType(String value) => switch (value) {
        'expense' => CategoryType.expense,
        'income'  => CategoryType.income,
        _         => CategoryType.both,
      };

  String _categoryTypeString(CategoryType type) => switch (type) {
        CategoryType.expense => 'expense',
        CategoryType.income  => 'income',
        CategoryType.both    => 'both',
      };
}

/// Helper to create a new Category with a generated ID
Category createCategory({
  required String name,
  required String colorHex,
  required String iconName,
  required CategoryType categoryType,
}) =>
    Category(
      id: const Uuid().v4(),
      name: name,
      colorHex: colorHex,
      iconName: iconName,
      categoryType: categoryType,
      isDefault: false,
      createdAt: DateTime.now(),
    );