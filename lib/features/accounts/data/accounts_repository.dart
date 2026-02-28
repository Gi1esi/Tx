import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import 'accounts_dao.dart';
import '../domain/account.dart';
import '../domain/i_accounts_repository.dart';

class AccountsRepository implements IAccountsRepository {
  AccountsRepository(this._dao);

  final AccountsDao _dao;

  // ── Interface implementation ───────────────────────────────────────────────

  @override
  Stream<List<Account>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(_toModel).toList());

  @override
  Future<List<Account>> getAll() async {
    final rows = await _dao.getAll();
    return rows.map(_toModel).toList();
  }

  @override
  Stream<Account?> watchActive() =>
      _dao.watchActive().map((row) => row != null ? _toModel(row) : null);

  @override
  Future<void> addAccount(Account account) =>
      _dao.insertAccount(_toCompanion(account));

  @override
  Future<void> updateAccount(Account account) =>
      _dao.updateAccount(_toCompanion(account));

  @override
  Future<void> deleteAccount(String id) => _dao.deleteAccount(id);

  @override
  Future<void> setActiveAccount(String id) => _dao.setActive(id);

  // ── Mappers ────────────────────────────────────────────────────────────────

  /// DB row → domain model
  Account _toModel(AccountsTableData row) => Account(
        id: row.id,
        name: row.name,
        accountNumber: row.accountNumber,
        bankName: row.bankName,
        smsSenderId: row.smsSenderId,
        accountType: row.accountType == 'mobile_money'
            ? AccountType.mobileMoney
            : AccountType.bank,
        currency: row.currency,
        isActive: row.isActive,
        createdAt: row.createdAt,
      );

  /// Domain model → DB companion
  AccountsTableCompanion _toCompanion(Account account) =>
      AccountsTableCompanion(
        id: Value(account.id),
        name: Value(account.name),
        accountNumber: Value(account.accountNumber),
        bankName: Value(account.bankName),
        smsSenderId: Value(account.smsSenderId),
        accountType: Value(
          account.accountType == AccountType.mobileMoney
              ? 'mobile_money'
              : 'bank',
        ),
        currency: Value(account.currency),
        isActive: Value(account.isActive),
        createdAt: Value(account.createdAt),
      );
}

/// Helper to create a new Account with a generated ID
Account createAccount({
  required String name,
  required String accountNumber,
  required String bankName,
  required String smsSenderId,
  required AccountType accountType,
  String currency = 'MWK',
  bool isActive = false,
}) =>
    Account(
      id: const Uuid().v4(),
      name: name,
      accountNumber: accountNumber,
      bankName: bankName,
      smsSenderId: smsSenderId,
      accountType: accountType,
      currency: currency,
      isActive: isActive,
      createdAt: DateTime.now(),
    );