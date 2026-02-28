import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'budgets_table.dart';

part 'budgets_dao.g.dart';

@DriftAccessor(tables: [BudgetsTable])
class BudgetsDao extends DatabaseAccessor<AppDatabase>
    with _$BudgetsDaoMixin {
  BudgetsDao(super.db);

  Stream<List<BudgetsTableData>> watchAll() =>
      (select(budgetsTable)
            ..orderBy([(t) => OrderingTerm.desc(t.startDate)]))
          .watch();

  Future<BudgetsTableData?> getById(String id) =>
      (select(budgetsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<BudgetsTableData>> getActive(DateTime now) =>
      (select(budgetsTable)
            ..where((t) =>
                t.startDate.isSmallerOrEqualValue(now) &
                t.endDate.isBiggerOrEqualValue(now)))
          .get();

  Future<List<BudgetsTableData>> getByCategory(String categoryId) =>
      (select(budgetsTable)
            ..where((t) => t.categoryId.equals(categoryId)))
          .get();

  /// Returns true if a proposed [startDate, endDate] window overlaps any
  /// existing budget for [categoryId]. Pass [excludeId] when editing.
  Future<bool> hasOverlap({
    required String categoryId,
    required DateTime startDate,
    required DateTime endDate,
    String? excludeId,
  }) async {
    final query = select(budgetsTable)
      ..where((t) =>
          t.categoryId.equals(categoryId) &
          t.startDate.isSmallerOrEqualValue(endDate) &
          t.endDate.isBiggerOrEqualValue(startDate));

    if (excludeId != null) {
      query.where((t) => t.id.equals(excludeId).not());
    }

    return (await query.getSingleOrNull()) != null;
  }

  Future<void> insertBudget(BudgetsTableCompanion budget) =>
      into(budgetsTable).insert(budget);

  Future<bool> updateBudget(BudgetsTableCompanion budget) =>
      (update(budgetsTable)..where((t) => t.id.equals(budget.id.value)))
          .write(budget)
          .then((count) => count > 0);

  Future<void> markThresholdFired(String budgetId, int threshold) async {
    final budget = await getById(budgetId);
    if (budget == null) return;
    final existing = budget.firedThresholds.isEmpty
        ? <String>[]
        : budget.firedThresholds.split(',');
    if (!existing.contains('$threshold')) {
      existing.add('$threshold');
      await (update(budgetsTable)..where((t) => t.id.equals(budgetId))).write(
        BudgetsTableCompanion(firedThresholds: Value(existing.join(','))),
      );
    }
  }

  Future<int> deleteBudget(String id) =>
      (delete(budgetsTable)..where((t) => t.id.equals(id))).go();
}