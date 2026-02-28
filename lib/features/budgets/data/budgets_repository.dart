import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../data/budgets_dao.dart';
import '../domain/budget.dart';
import '../domain/i_budgets_repository.dart';

class BudgetsRepository implements IBudgetsRepository {
  BudgetsRepository(this._dao);

  final BudgetsDao _dao;

  @override
  Stream<List<Budget>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(_toModel).toList());

  @override
  Future<Budget?> getById(String id) async {
    final row = await _dao.getById(id);
    return row != null ? _toModel(row) : null;
  }

  @override
  Future<List<Budget>> getActive() async {
    final rows = await _dao.getActive(DateTime.now());
    return rows.map(_toModel).toList();
  }

  @override
  Future<List<Budget>> getByCategory(String categoryId) async {
    final rows = await _dao.getByCategory(categoryId);
    return rows.map(_toModel).toList();
  }

  @override
  Future<bool> hasOverlap({
    required String categoryId,
    required DateTime startDate,
    required DateTime endDate,
    String? excludeId,
  }) =>
      _dao.hasOverlap(
        categoryId: categoryId,
        startDate: startDate,
        endDate: endDate,
        excludeId: excludeId,
      );

  @override
  Future<void> addBudget(Budget budget) =>
      _dao.insertBudget(_toCompanion(budget));

  @override
  Future<void> updateBudget(Budget budget) =>
      _dao.updateBudget(_toCompanion(budget));

  @override
  Future<void> deleteBudget(String id) => _dao.deleteBudget(id);

  @override
  Future<void> markThresholdFired(String budgetId, int threshold) =>
      _dao.markThresholdFired(budgetId, threshold);

  // ── Mappers ────────────────────────────────────────────────────────────────

  Budget _toModel(BudgetsTableData row) => Budget(
        id: row.id,
        categoryId: row.categoryId,
        amount: row.amount,
        startDate: row.startDate,
        endDate: row.endDate,
        firedThresholds: row.firedThresholds,
        createdAt: row.createdAt,
      );

  BudgetsTableCompanion _toCompanion(Budget budget) => BudgetsTableCompanion(
        id: Value(budget.id),
        categoryId: Value(budget.categoryId),
        amount: Value(budget.amount),
        startDate: Value(budget.startDate),
        endDate: Value(budget.endDate),
        firedThresholds: Value(budget.firedThresholds),
        createdAt: Value(budget.createdAt),
      );
}

/// Helper to create a new Budget with a generated ID
Budget createBudget({
  required String categoryId,
  required double amount,
  required DateTime startDate,
  required DateTime endDate,
}) =>
    Budget(
      id: const Uuid().v4(),
      categoryId: categoryId,
      amount: amount,
      startDate: startDate,
      endDate: endDate,
      firedThresholds: '',
      createdAt: DateTime.now(),
    );