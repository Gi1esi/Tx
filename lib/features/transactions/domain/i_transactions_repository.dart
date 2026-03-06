import 'transaction.dart';

/// Insights period for filtering transactions
enum InsightsPeriod { day, week, month, sixMonths, allTime }

extension InsightsPeriodX on InsightsPeriod {
  /// [monthStartDay] — day of month the user's cycle starts (1–28).
  /// Default 1 = calendar month.
  DateTime? startDate(DateTime now, {int monthStartDay = 1}) {
    final today = DateTime(now.year, now.month, now.day);
    switch (this) {
      case InsightsPeriod.day:
        return today;
      case InsightsPeriod.week:
        return today.subtract(Duration(days: today.weekday - 1));
      case InsightsPeriod.month:
        // If today is on or after the start day → cycle started this month
        // If today is before the start day → cycle started last month
        if (now.day >= monthStartDay) {
          return DateTime(now.year, now.month, monthStartDay);
        } else {
          return DateTime(now.year, now.month - 1, monthStartDay);
        }
      case InsightsPeriod.sixMonths:
        return DateTime(now.year, now.month - 5, 1);
      case InsightsPeriod.allTime:
        return null;
    }
  }

  String get label => switch (this) {
        InsightsPeriod.day       => 'Today',
        InsightsPeriod.week      => 'Week',
        InsightsPeriod.month     => 'Month',
        InsightsPeriod.sixMonths => '6 Months',
        InsightsPeriod.allTime   => 'All Time',
      };

  String dateRangeLabel(DateTime now, {int monthStartDay = 1}) {
    final from = startDate(now, monthStartDay: monthStartDay);
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
                'Jul','Aug','Sep','Oct','Nov','Dec'];
    if (from == null) return 'All time';
    return '${m[from.month - 1]} ${from.day} – ${m[now.month - 1]} ${now.day}';
  }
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

  Future<Map<String?, double>> getIncomeByCategory({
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

  /// Returns monthly debit/credit totals for the last [months] months.
  /// Map key is "YYYY-MM", value is {'debit': x, 'credit': y}.
  Future<Map<String, Map<String, double>>> getMonthlyTotals({
    required String accountId,
    int months = 6,
  });
}