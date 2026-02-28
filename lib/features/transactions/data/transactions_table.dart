import 'package:drift/drift.dart';

import '../../accounts/data/accounts_table.dart';
import '../../categories/data/categories_table.dart';

class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get id => text()();

  // ── Relationships ───────────────────────────────────────────────────────────
  TextColumn get accountId => text().references(AccountsTable, #id,
      onDelete: KeyAction.cascade)();

  /// Non-null when this is a split child. Points to the original transaction.
  TextColumn get parentId => text()
      .references(TransactionsTable, #id, onDelete: KeyAction.cascade)
      .nullable()();

  TextColumn get categoryId => text()
      .references(CategoriesTable, #id, onDelete: KeyAction.setNull)
      .nullable()();

  // ── Core fields ─────────────────────────────────────────────────────────────
  /// Always positive. Direction is determined by transactionType.
  RealColumn get amount => real()();

  /// 'debit' | 'credit'
  TextColumn get transactionType => text()();

  /// User-editable description
  TextColumn get description => text()();

  /// Original parsed description — never modified after import
  TextColumn get originalDescription => text()();

  /// When the transaction actually occurred (from SMS or user input)
  DateTimeColumn get transactionDate => dateTime()();

  /// When this record was written to the local DB
  DateTimeColumn get createdAt => dateTime()();

  // ── Source metadata ──────────────────────────────────────────────────────────
  /// 'sms' | 'manual'
  TextColumn get source => text().withDefault(const Constant('sms'))();

  /// Full raw SMS body — kept for re-parsing if parsers improve
  TextColumn get rawSms => text().nullable()();

  /// Reference number from SMS e.g. "FT26051Q81B6", "DBJ22POBD4I"
  TextColumn get referenceNumber => text().nullable()();

  // ── Mobile money extras ──────────────────────────────────────────────────────
  RealColumn get fee => real().nullable()();
  RealColumn get vat => real().nullable()();
  RealColumn get levy => real().nullable()();

  /// Account/wallet balance immediately after this transaction (from SMS)
  RealColumn get balanceAfter => real().nullable()();

  // ── Counterparty ─────────────────────────────────────────────────────────────
  TextColumn get counterpartyNumber => text().nullable()();
  TextColumn get counterpartyName => text().nullable()();

  // ── Deduplication ────────────────────────────────────────────────────────────
  /// Hash of (accountId + amount + transactionDate + referenceNumber).
  /// Unique constraint prevents duplicate imports when re-scanning SMS inbox.
  TextColumn get deduplicationHash => text().unique().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}