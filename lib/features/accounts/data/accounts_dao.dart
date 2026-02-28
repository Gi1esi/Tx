import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'accounts_table.dart';

part 'accounts_dao.g.dart';

@DriftAccessor(tables: [AccountsTable])
class AccountsDao extends DatabaseAccessor<AppDatabase>
    with _$AccountsDaoMixin {
  AccountsDao(super.db);

  // ── Reads ──────────────────────────────────────────────────────────────────

  Stream<List<AccountsTableData>> watchAll() =>
      (select(accountsTable)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  Future<List<AccountsTableData>> getAll() =>
      (select(accountsTable)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<AccountsTableData?> getById(String id) =>
      (select(accountsTable)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Stream<AccountsTableData?> watchActive() =>
      (select(accountsTable)..where((t) => t.isActive.equals(true)))
          .watchSingleOrNull();

  // ── Writes ─────────────────────────────────────────────────────────────────

  Future<void> insertAccount(AccountsTableCompanion account) =>
      into(accountsTable).insert(account);

  Future<bool> updateAccount(AccountsTableCompanion account) =>
      (update(accountsTable)..where((t) => t.id.equals(account.id.value)))
          .write(account)
          .then((count) => count > 0);

  Future<int> deleteAccount(String id) =>
      (delete(accountsTable)..where((t) => t.id.equals(id))).go();

  /// Atomically unsets all active flags then marks the given account active.
  Future<void> setActive(String id) async {
    await transaction(() async {
      await (update(accountsTable))
          .write(const AccountsTableCompanion(isActive: Value(false)));
      await (update(accountsTable)..where((t) => t.id.equals(id)))
          .write(const AccountsTableCompanion(isActive: Value(true)));
    });
  }
}