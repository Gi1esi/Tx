import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database_provider.dart';
import '../data/accounts_repository.dart';
import '../domain/account.dart';
import '../domain/i_accounts_repository.dart';

part 'accounts_provider.g.dart';

// ── Repository provider ────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
IAccountsRepository accountsRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return AccountsRepository(db.accountsDao);
}

// ── Stream providers (read) ────────────────────────────────────────────────

@riverpod
Stream<List<Account>> accountsStream(Ref ref) {
  return ref.watch(accountsRepositoryProvider).watchAll();
}

@riverpod
Stream<Account?> activeAccountStream(Ref ref) {
  return ref.watch(accountsRepositoryProvider).watchActive();
}

// ── Notifier (write) ───────────────────────────────────────────────────────

@riverpod
class AccountsNotifier extends _$AccountsNotifier {
  @override
  AsyncValue<List<Account>> build() {
    return ref.watch(accountsStreamProvider).when(
          data: AsyncData.new,
          loading: () => const AsyncLoading(),
          error: AsyncError.new,
        );
  }

  IAccountsRepository get _repo => ref.read(accountsRepositoryProvider);

  Future<void> addAccount(Account account) => _repo.addAccount(account);

  Future<void> updateAccount(Account account) => _repo.updateAccount(account);

  Future<void> deleteAccount(String id) => _repo.deleteAccount(id);

  Future<void> setActive(String id) => _repo.setActiveAccount(id);
}