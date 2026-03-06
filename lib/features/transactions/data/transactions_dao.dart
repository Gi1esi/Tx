import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'transactions_table.dart';

part 'transactions_dao.g.dart';

@DriftAccessor(tables: [TransactionsTable])
class TransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(super.db);

  // ── Reads ──────────────────────────────────────────────────────────────────

  /// All transactions for an account including split children, newest first
  Stream<List<TransactionsTableData>> watchByAccount(String accountId) =>
      (select(transactionsTable)
            ..where((t) => t.accountId.equals(accountId))
            ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]))
          .watch();

  Stream<List<TransactionsTableData>> watchByAccountAndRange(
    String accountId,
    DateTime from,
    DateTime to,
  ) =>
      (select(transactionsTable)
            ..where((t) =>
                t.accountId.equals(accountId) &
                t.transactionDate.isBiggerOrEqualValue(from) &
                t.transactionDate.isSmallerOrEqualValue(to))
            ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]))
          .watch();

  Future<TransactionsTableData?> getById(String id) =>
      (select(transactionsTable)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<List<TransactionsTableData>> getChildren(String parentId) =>
      (select(transactionsTable)
            ..where((t) => t.parentId.equals(parentId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<List<TransactionsTableData>> getRecent(
    String accountId, {
    int limit = 10,
  }) =>
      (select(transactionsTable)
            ..where((t) => t.accountId.equals(accountId))
            ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)])
            ..limit(limit))
          .get();

  // ── Deduplication ──────────────────────────────────────────────────────────

  Future<bool> existsByHash(String hash) async {
    final result = await (select(transactionsTable)
          ..where((t) => t.deduplicationHash.equals(hash)))
        .getSingleOrNull();
    return result != null;
  }

  // ── Writes ─────────────────────────────────────────────────────────────────

  Future<void> insertTransaction(TransactionsTableCompanion tx) =>
      into(transactionsTable).insert(tx);

  /// Batch insert — silently ignores rows that would violate the dedup hash constraint
  Future<void> insertAll(List<TransactionsTableCompanion> txs) =>
      batch((b) => b.insertAll(
            transactionsTable,
            txs,
            mode: InsertMode.insertOrIgnore,
          ));

  Future<bool> updateTransaction(TransactionsTableCompanion tx) =>
      (update(transactionsTable)..where((t) => t.id.equals(tx.id.value)))
          .write(tx)
          .then((count) => count > 0);

  Future<int> deleteTransaction(String id) =>
      (delete(transactionsTable)..where((t) => t.id.equals(id))).go();

  // ── Split ──────────────────────────────────────────────────────────────────

  /// Atomically reduces the parent amount and inserts the split child
  Future<void> splitTransaction({
    required String parentId,
    required double parentNewAmount,
    required TransactionsTableCompanion child,
  }) =>
      transaction(() async {
        await (update(transactionsTable)
              ..where((t) => t.id.equals(parentId)))
            .write(TransactionsTableCompanion(amount: Value(parentNewAmount)));
        await into(transactionsTable).insert(child);
      });

  // ── Aggregates ─────────────────────────────────────────────────────────────

  Future<Map<String, double>> getTotals({
    required String accountId,
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await (select(transactionsTable)
          ..where((t) =>
              t.accountId.equals(accountId) &
              t.transactionDate.isBiggerOrEqualValue(from) &
              t.transactionDate.isSmallerOrEqualValue(to)))
        .get();

    double debit = 0;
    double credit = 0;
    for (final row in rows) {
      row.transactionType == 'debit' ? debit += row.amount : credit += row.amount;
    }
    return {'debit': debit, 'credit': credit};
  }

  Future<Map<String?, double>> getSpendingByCategory({
    required String accountId,
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await (select(transactionsTable)
          ..where((t) =>
              t.accountId.equals(accountId) &
              t.transactionType.equals('debit') &
              t.transactionDate.isBiggerOrEqualValue(from) &
              t.transactionDate.isSmallerOrEqualValue(to)))
        .get();

    final Map<String?, double> result = {};
    for (final row in rows) {
      result[row.categoryId] = (result[row.categoryId] ?? 0) + row.amount;
    }
    return result;
  }

  Future<Map<String?, double>> getIncomeByCategory({
    required String accountId,
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await (select(transactionsTable)
          ..where((t) =>
              t.accountId.equals(accountId) &
              t.transactionType.equals('credit') &
              t.transactionDate.isBiggerOrEqualValue(from) &
              t.transactionDate.isSmallerOrEqualValue(to)))
        .get();

    final Map<String?, double> result = {};
    for (final row in rows) {
      result[row.categoryId] = (result[row.categoryId] ?? 0) + row.amount;
    }
    return result;
  }

  Future<double> getSpentForCategory({
    required String categoryId,
    required DateTime from,
    required DateTime to,
    String? accountId,
  }) async {
    final query = select(transactionsTable)
      ..where((t) =>
          t.categoryId.equals(categoryId) &
          t.transactionType.equals('debit') &
          t.transactionDate.isBiggerOrEqualValue(from) &
          t.transactionDate.isSmallerOrEqualValue(to));
    if (accountId != null) {
      query.where((t) => t.accountId.equals(accountId));
    }
    final rows = await query.get();
    return rows.fold<double>(0.0, (sum, row) => sum + row.amount);
  }

  Future<Map<String, Map<String, double>>> getMonthlyTotals({
    required String accountId,
    int months = 6,
  }) async {
    final now  = DateTime.now();
    // Safe month subtraction — go back (months-1) full months
    final from = DateTime(now.year, now.month - (months - 1), 1);
    final rows = await (select(transactionsTable)
          ..where((t) =>
              t.accountId.equals(accountId) &
              t.transactionDate.isBiggerOrEqualValue(from)))
        .get();

    final Map<String, Map<String, double>> result = {};
    for (final row in rows) {
      final key = '${row.transactionDate.year}-'
          '${row.transactionDate.month.toString().padLeft(2, '0')}';
      result.putIfAbsent(key, () => {'debit': 0.0, 'credit': 0.0});
      if (row.transactionType == 'debit') {
        result[key]!['debit'] = result[key]!['debit']! + row.amount;
      } else {
        result[key]!['credit'] = result[key]!['credit']! + row.amount;
      }
    }
    return result;
  }
}