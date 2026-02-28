import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database_provider.dart';
import '../../accounts/presentation/accounts_provider.dart';
import '../data/transactions_repository.dart';
import '../domain/i_transactions_repository.dart';
import '../domain/transaction.dart';

part 'transactions_provider.g.dart';

// ── Repository ─────────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
ITransactionsRepository transactionsRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return TransactionsRepository(db.transactionsDao);
}

// ── Stream providers ────────────────────────────────────────────────────────

/// All transactions for the active account, newest first
@riverpod
Stream<List<Transaction>> transactionsStream(Ref ref) {
  final activeAccount = ref.watch(activeAccountStreamProvider).value;
  if (activeAccount == null) return const Stream.empty();
  return ref
      .watch(transactionsRepositoryProvider)
      .watchByAccount(activeAccount.id);
}

/// Recent transactions for dashboard — not a stream, one-shot future
@riverpod
Future<List<Transaction>> recentTransactions(Ref ref, {int limit = 5}) async {
  final activeAccount = ref.watch(activeAccountStreamProvider).value;
  if (activeAccount == null) return [];
  return ref
      .watch(transactionsRepositoryProvider)
      .getRecent(activeAccount.id, limit: limit);
}

// ── Notifier ────────────────────────────────────────────────────────────────

@riverpod
class TransactionsNotifier extends _$TransactionsNotifier {
  @override
  AsyncValue<List<Transaction>> build() =>
      ref.watch(transactionsStreamProvider).when(
            data: AsyncData.new,
            loading: () => const AsyncLoading(),
            error: AsyncError.new,
          );

  ITransactionsRepository get _repo =>
      ref.read(transactionsRepositoryProvider);

  Future<void> addTransaction(Transaction tx) => _repo.addTransaction(tx);

  Future<void> addAll(List<Transaction> txs) => _repo.addAll(txs);

  Future<void> updateTransaction(Transaction tx) =>
      _repo.updateTransaction(tx);

  Future<void> deleteTransaction(String id) => _repo.deleteTransaction(id);

  Future<void> splitTransaction({
    required String parentId,
    required double splitAmount,
    required String splitDescription,
    String? splitCategoryId,
  }) =>
      _repo.splitTransaction(
        parentId: parentId,
        splitAmount: splitAmount,
        splitDescription: splitDescription,
        splitCategoryId: splitCategoryId,
      );
}