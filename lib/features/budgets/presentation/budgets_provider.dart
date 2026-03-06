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
/// Stream-based so the UI updates immediately when a budget is added/deleted.
@riverpod
Stream<List<BudgetStatus>> activeBudgetStatuses(Ref ref) {
  final budgetRepo = ref.watch(budgetsRepositoryProvider);
  final txRepo     = ref.watch(transactionsRepositoryProvider);

  return budgetRepo.watchAll().asyncMap((allBudgets) async {
    try {
      final categories    = await ref.read(categoriesStreamProvider.future);
      final now           = DateTime.now();
      final activeBudgets = allBudgets.where((b) =>
          !b.startDate.isAfter(now) && !b.endDate.isBefore(now)).toList();
      final categoryMap   = {for (final c in categories) c.id: c};

      final statuses = await Future.wait(
        activeBudgets.map((budget) async {
          final category = categoryMap[budget.categoryId];
          final spent    = await txRepo.getSpentForCategory(
            categoryId: budget.categoryId,
            from: budget.startDate,
            to: budget.endDate,
          );
          return BudgetStatus(
            budget: budget,
            spent: spent,
            categoryName:     category?.name     ?? 'Unknown',
            categoryColorHex: category?.colorHex ?? '9E9E9E',
            categoryIconName: category?.iconName  ?? 'dots_horizontal',
          );
        }),
      );

      return statuses;
    } catch (_) {
      return <BudgetStatus>[];
    }
  });
}

// ── Notifier ────────────────────────────────────────────────────────────────

@riverpod
class BudgetsNotifier extends _$BudgetsNotifier {
  @override
  void build() {}  // stateless — UI reads from budgetsStream directly

  IBudgetsRepository get _repo => ref.read(budgetsRepositoryProvider);

  Future<bool> addBudget(Budget budget) async {
    final hasActive = await _repo.hasActiveBudget(budget.categoryId);
    if (hasActive) return false;
    await _repo.addBudget(budget);
    return true;
  }

  Future<bool> updateBudget(Budget budget) async {
    await _repo.updateBudget(budget);
    return true;
  }

  Future<void> deleteBudget(String id) => _repo.deleteBudget(id);

  Future<void> markThresholdFired(String budgetId, int threshold) =>
      _repo.markThresholdFired(budgetId, threshold);
}