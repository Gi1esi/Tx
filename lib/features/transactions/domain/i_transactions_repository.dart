import 'transaction.dart';

/// Insights period for filtering transactions
enum InsightsPeriod { day, week, month, sixMonths, allTime }

extension InsightsPeriodX on InsightsPeriod {
  /// Returns the start date for this period relative to [now].
  /// Returns null for allTime (no lower bound).
  DateTime? startDate(DateTime now) => switch (this) {
        InsightsPeriod.day       => DateTime(now.year, now.month, now.day),
        InsightsPeriod.week      => now.subtract(const Duration(days: 7)),
        InsightsPeriod.month     => DateTime(now.year, now.month, 1),
        InsightsPeriod.sixMonths => DateTime(now.year, now.month - 6, 1),
        InsightsPeriod.allTime   => null,
      };

  String get label => switch (this) {
        InsightsPeriod.day       => 'Today',
        InsightsPeriod.week      => '7 Days',
        InsightsPeriod.month     => 'Month',
        InsightsPeriod.sixMonths => '6 Months',
        InsightsPeriod.allTime   => 'All Time',
      };
}

abstract class ITransactionsRepository {
  /// Live stream of top-level transactions for an account, newest first
  Stream<List<Transaction>> watchByAccount(String accountId);

  /// Live stream filtered to a date range
  Stream<List<Transaction>> watchByAccountAndRange(
    String accountId,
    DateTime from,
    DateTime to,
  );

  /// Most recent N transactions — for dashboard widget
  Future<List<Transaction>> getRecent(String accountId, {int limit = 10});

  /// Get a single transaction by ID
  Future<Transaction?> getById(String id);

  /// Get split children of a transaction
  Future<List<Transaction>> getChildren(String parentId);

  /// Check if a transaction with this dedup hash already exists
  Future<bool> existsByHash(String hash);

  /// Insert a single transaction
  Future<void> addTransaction(Transaction transaction);

  /// Batch insert — skips duplicates silently
  Future<void> addAll(List<Transaction> transactions);

  /// Update description, category, etc.
  Future<void> updateTransaction(Transaction transaction);

  /// Delete a transaction (cascades to split children)
  Future<void> deleteTransaction(String id);

  /// Split a transaction:
  /// reduces parent amount by splitAmount, creates a child transaction
  Future<void> splitTransaction({
    required String parentId,
    required double splitAmount,
    required String splitDescription,
    String? splitCategoryId,
  });

  // ── Aggregates ─────────────────────────────────────────────────────────────

  Future<Map<String, double>> getTotals({
    required String accountId,
    required DateTime from,
    required DateTime to,
  });

  Future<Map<String?, double>> getSpendingByCategory({
    required String accountId,
    required DateTime from,
    required DateTime to,
  });

  Future<double> getSpentForCategory({
    required String categoryId,
    required DateTime from,
    required DateTime to,
    String? accountId,
  });
}