import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database_provider.dart';
import '../../categories/presentation/categories_provider.dart';
import '../../transactions/presentation/transactions_provider.dart';
import '../data/budgets_repository.dart';
import '../domain/budget.dart';
import '../domain/i_budgets_repository.dart';

part 'budgets_provider.g.dart';

// ── Repository ─────────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
IBudgetsRepository budgetsRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return BudgetsRepository(db.budgetsDao);
}

// ── Streams ────────────────────────────────────────────────────────────────

@riverpod
Stream<List<Budget>> budgetsStream(Ref ref) =>
    ref.watch(budgetsRepositoryProvider).watchAll();

// ── Computed: BudgetStatus list ────────────────────────────────────────────

/// Joins active budgets with real spending and category info.
/// This is what the UI consumes — never raw Budget objects.
@riverpod
Future<List<BudgetStatus>> activeBudgetStatuses(Ref ref) async {
  final budgetRepo = ref.watch(budgetsRepositoryProvider);
  final txRepo = ref.watch(transactionsRepositoryProvider);
  final categories = await ref.watch(categoriesStreamProvider.future);

  final activeBudgets = await budgetRepo.getActive();
  final categoryMap = {for (final c in categories) c.id: c};

  final statuses = await Future.wait(
    activeBudgets.map((budget) async {
      final category = categoryMap[budget.categoryId];
      final spent = await txRepo.getSpentForCategory(
        categoryId: budget.categoryId,
        from: budget.startDate,
        to: budget.endDate,
      );

      return BudgetStatus(
        budget: budget,
        spent: spent,
        categoryName: category?.name ?? 'Unknown',
        categoryColorHex: category?.colorHex ?? '9E9E9E',
        categoryIconName: category?.iconName ?? 'dots_horizontal',
      );
    }),
  );

  return statuses;
}

// ── Notifier ────────────────────────────────────────────────────────────────

@riverpod
class BudgetsNotifier extends _$BudgetsNotifier {
  @override
  AsyncValue<List<Budget>> build() =>
      ref.watch(budgetsStreamProvider).when(
            data: AsyncData.new,
            loading: () => const AsyncLoading(),
            error: AsyncError.new,
          );

  IBudgetsRepository get _repo => ref.read(budgetsRepositoryProvider);

  Future<bool> addBudget(Budget budget) async {
    try {
      final overlap = await _repo.hasOverlap(
        categoryId: budget.categoryId,
        startDate: budget.startDate,
        endDate: budget.endDate,
      );
      if (overlap) return false;
      await _repo.addBudget(budget);
      return true;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> updateBudget(Budget budget) async {
    final overlap = await _repo.hasOverlap(
      categoryId: budget.categoryId,
      startDate: budget.startDate,
      endDate: budget.endDate,
      excludeId: budget.id,
    );
    if (overlap) return false;
    await _repo.updateBudget(budget);
    return true;
  }

  Future<void> deleteBudget(String id) => _repo.deleteBudget(id);

  Future<void> markThresholdFired(String budgetId, int threshold) =>
      _repo.markThresholdFired(budgetId, threshold);
}