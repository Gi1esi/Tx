import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../data/transactions_dao.dart';
import '../domain/i_transactions_repository.dart';
import '../domain/transaction.dart';

class TransactionsRepository implements ITransactionsRepository {
  TransactionsRepository(this._dao);

  final TransactionsDao _dao;

  // ── Reads ──────────────────────────────────────────────────────────────────

  @override
  Stream<List<Transaction>> watchByAccount(String accountId) =>
      _dao.watchByAccount(accountId).map((rows) => rows.map(_toModel).toList());

  @override
  Stream<List<Transaction>> watchByAccountAndRange(
    String accountId,
    DateTime from,
    DateTime to,
  ) =>
      _dao
          .watchByAccountAndRange(accountId, from, to)
          .map((rows) => rows.map(_toModel).toList());

  @override
  Future<List<Transaction>> getRecent(String accountId, {int limit = 10}) async {
    final rows = await _dao.getRecent(accountId, limit: limit);
    return rows.map(_toModel).toList();
  }

  @override
  Future<Transaction?> getById(String id) async {
    final row = await _dao.getById(id);
    return row != null ? _toModel(row) : null;
  }

  @override
  Future<List<Transaction>> getChildren(String parentId) async {
    final rows = await _dao.getChildren(parentId);
    return rows.map(_toModel).toList();
  }

  @override
  Future<bool> existsByHash(String hash) => _dao.existsByHash(hash);

  // ── Writes ─────────────────────────────────────────────────────────────────

  @override
  Future<void> addTransaction(Transaction transaction) =>
      _dao.insertTransaction(_toCompanion(transaction));

  @override
  Future<void> addAll(List<Transaction> transactions) =>
      _dao.insertAll(transactions.map(_toCompanion).toList());

  @override
  Future<void> updateTransaction(Transaction transaction) =>
      _dao.updateTransaction(_toCompanion(transaction));

  @override
  Future<void> deleteTransaction(String id) => _dao.deleteTransaction(id);

  @override
  Future<void> splitTransaction({
    required String parentId,
    required double splitAmount,
    required String splitDescription,
    String? splitCategoryId,
  }) async {
    final parent = await _dao.getById(parentId);
    if (parent == null) return;

    final newParentAmount = parent.amount - splitAmount;
    if (newParentAmount < 0) {
      throw ArgumentError('Split amount exceeds transaction amount');
    }

    final child = Transaction(
      id: const Uuid().v4(),
      accountId: parent.accountId,
      parentId: parentId,
      categoryId: splitCategoryId,
      amount: splitAmount,
      transactionType: parent.transactionType == 'debit'
          ? TransactionType.debit
          : TransactionType.credit,
      description: splitDescription,
      originalDescription: splitDescription,
      transactionDate: parent.transactionDate,
      createdAt: DateTime.now(),
      source: TransactionSource.manual,
    );

    await _dao.splitTransaction(
      parentId: parentId,
      parentNewAmount: newParentAmount,
      child: _toCompanion(child),
    );
  }

  // ── Aggregates ─────────────────────────────────────────────────────────────

  @override
  Future<Map<String, double>> getTotals({
    required String accountId,
    required DateTime from,
    required DateTime to,
  }) =>
      _dao.getTotals(accountId: accountId, from: from, to: to);

  @override
  Future<Map<String?, double>> getSpendingByCategory({
    required String accountId,
    required DateTime from,
    required DateTime to,
  }) =>
      _dao.getSpendingByCategory(accountId: accountId, from: from, to: to);

  @override
  Future<Map<String?, double>> getIncomeByCategory({
    required String accountId,
    required DateTime from,
    required DateTime to,
  }) =>
      _dao.getIncomeByCategory(accountId: accountId, from: from, to: to);

  @override
  Future<double> getSpentForCategory({
    required String categoryId,
    required DateTime from,
    required DateTime to,
    String? accountId,
  }) =>
      _dao.getSpentForCategory(
        categoryId: categoryId,
        from: from,
        to: to,
        accountId: accountId,
      );

  @override
  Future<Map<String, Map<String, double>>> getMonthlyTotals({
    required String accountId,
    int months = 6,
  }) =>
      _dao.getMonthlyTotals(accountId: accountId, months: months);

  // ── Mappers ────────────────────────────────────────────────────────────────

  Transaction _toModel(TransactionsTableData row) => Transaction(
        id: row.id,
        accountId: row.accountId,
        parentId: row.parentId,
        categoryId: row.categoryId,
        amount: row.amount,
        transactionType: row.transactionType == 'debit'
            ? TransactionType.debit
            : TransactionType.credit,
        description: row.description,
        originalDescription: row.originalDescription,
        transactionDate: row.transactionDate,
        createdAt: row.createdAt,
        source: row.source == 'manual'
            ? TransactionSource.manual
            : TransactionSource.sms,
        rawSms: row.rawSms,
        referenceNumber: row.referenceNumber,
        fee: row.fee,
        vat: row.vat,
        levy: row.levy,
        balanceAfter: row.balanceAfter,
        counterpartyNumber: row.counterpartyNumber,
        counterpartyName: row.counterpartyName,
        deduplicationHash: row.deduplicationHash,
      );

  TransactionsTableCompanion _toCompanion(Transaction tx) =>
      TransactionsTableCompanion(
        id: Value(tx.id),
        accountId: Value(tx.accountId),
        parentId: Value(tx.parentId),
        categoryId: Value(tx.categoryId),
        amount: Value(tx.amount),
        transactionType: Value(
          tx.transactionType == TransactionType.debit ? 'debit' : 'credit',
        ),
        description: Value(tx.description),
        originalDescription: Value(tx.originalDescription),
        transactionDate: Value(tx.transactionDate),
        createdAt: Value(tx.createdAt),
        source: Value(
          tx.source == TransactionSource.manual ? 'manual' : 'sms',
        ),
        rawSms: Value(tx.rawSms),
        referenceNumber: Value(tx.referenceNumber),
        fee: Value(tx.fee),
        vat: Value(tx.vat),
        levy: Value(tx.levy),
        balanceAfter: Value(tx.balanceAfter),
        counterpartyNumber: Value(tx.counterpartyNumber),
        counterpartyName: Value(tx.counterpartyName),
        deduplicationHash: Value(tx.deduplicationHash),
      );
}