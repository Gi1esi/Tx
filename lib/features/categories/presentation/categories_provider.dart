import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database_provider.dart';
import '../data/categories_repository.dart';
import '../domain/category.dart';
import '../domain/i_categories_repository.dart';

part 'categories_provider.g.dart';

@Riverpod(keepAlive: true)
ICategoriesRepository categoriesRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return CategoriesRepository(db.categoriesDao);
}

@riverpod
Stream<List<Category>> categoriesStream(Ref ref) =>
    ref.watch(categoriesRepositoryProvider).watchAll();

/// Only expense categories — used when filtering transaction lists
@riverpod
Stream<List<Category>> expenseCategoriesStream(Ref ref) =>
    ref.watch(categoriesRepositoryProvider).watchAll().map(
          (cats) => cats
              .where((c) =>
                  c.categoryType == CategoryType.expense ||
                  c.categoryType == CategoryType.both)
              .toList(),
        );

/// Only income categories
@riverpod
Stream<List<Category>> incomeCategoriesStream(Ref ref) =>
    ref.watch(categoriesRepositoryProvider).watchAll().map(
          (cats) => cats
              .where((c) =>
                  c.categoryType == CategoryType.income ||
                  c.categoryType == CategoryType.both)
              .toList(),
        );

@riverpod
class CategoriesNotifier extends _$CategoriesNotifier {
  @override
  AsyncValue<List<Category>> build() =>
      ref.watch(categoriesStreamProvider).when(
            data: AsyncData.new,
            loading: () => const AsyncLoading(),
            error: AsyncError.new,
          );

  ICategoriesRepository get _repo => ref.read(categoriesRepositoryProvider);

  Future<void> addCategory(Category category) => _repo.addCategory(category);

  Future<void> updateCategory(Category category) =>
      _repo.updateCategory(category);

  Future<void> deleteCategory(String id) => _repo.deleteCategory(id);
}