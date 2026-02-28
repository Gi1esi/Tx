import 'budget.dart';

abstract class IBudgetsRepository {
  Stream<List<Budget>> watchAll();

  Future<Budget?> getById(String id);

  /// Currently active budgets (today within window)
  Future<List<Budget>> getActive();

  /// Budgets for a specific category
  Future<List<Budget>> getByCategory(String categoryId);

  /// Check for overlapping date ranges before inserting/updating
  Future<bool> hasOverlap({
    required String categoryId,
    required DateTime startDate,
    required DateTime endDate,
    String? excludeId,
  });

  Future<void> addBudget(Budget budget);

  Future<void> updateBudget(Budget budget);

  Future<void> deleteBudget(String id);

  /// Record that a threshold notification has been sent
  Future<void> markThresholdFired(String budgetId, int threshold);
}