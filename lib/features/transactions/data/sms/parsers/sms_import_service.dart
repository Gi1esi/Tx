import 'package:another_telephony/telephony.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/i_transactions_repository.dart';
import '../../../presentation/transactions_provider.dart';
import '../../../../accounts/domain/account.dart';
import '../../../../accounts/presentation/accounts_provider.dart';
import 'parser_registry.dart';

part 'sms_import_service.g.dart';

const _kLastImportKey = 'last_sms_import_ms';

@Riverpod(keepAlive: true)
SmsImportService smsImportService(Ref ref) {
  return SmsImportService(
    txRepo: ref.watch(transactionsRepositoryProvider),
    ref: ref,
  );
}

class ImportResult {
  const ImportResult({
    required this.imported,
    required this.skipped,
    required this.failed,
  });
  final int imported;
  final int skipped;
  final int failed;
  int get total => imported + skipped + failed;
}

class SmsImportService {
  SmsImportService({required this.txRepo, required this.ref});

  final ITransactionsRepository txRepo;
  final Ref ref;
  final _telephony = Telephony.instance;
  final _registry  = ParserRegistry.instance;

  /// Initial import — scans back 24 months. Used on onboarding step 4.
  Future<ImportResult> importInitial({int months = 24}) async {
    final cutoff = DateTime.now().subtract(Duration(days: months * 30));
    return _runImport(since: cutoff, saveTimestamp: true);
  }

  /// Refresh — scans only since last import. Falls back to 24 months.
  Future<ImportResult> importSinceLastRun() async {
    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_kLastImportKey);
    final since = lastMs != null
        ? DateTime.fromMillisecondsSinceEpoch(lastMs)
        : DateTime.now().subtract(const Duration(days: 730));
    return _runImport(since: since, saveTimestamp: true);
  }

  Future<ImportResult> _runImport({
    required DateTime since,
    required bool saveTimestamp,
  }) async {
    final accounts = await ref.read(accountsRepositoryProvider).getAll();
    if (accounts.isEmpty) {
      return const ImportResult(imported: 0, skipped: 0, failed: 0);
    }

    final senderMap = <String, Account>{};
    for (final account in accounts) {
      for (final id in account.smsSenderId.split(',')) {
        senderMap[id.trim().toLowerCase()] = account;
      }
    }

    int imported = 0;
    int skipped  = 0;
    int failed   = 0;

    final sinceMs = since.millisecondsSinceEpoch;

    final messages = await _telephony.getInboxSms(
      columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
      filter: SmsFilter.where(SmsColumn.DATE)
          .greaterThanOrEqualTo(sinceMs.toString()),
    );

    for (final sms in messages) {
      final sender = sms.address ?? '';
      final body   = sms.body ?? '';
      final date   = sms.date != null
          ? DateTime.fromMillisecondsSinceEpoch(sms.date!)
          : DateTime.now();

      final account = senderMap[sender.toLowerCase()];
      if (account == null) { failed++; continue; }

      final tx = _registry.parse(
        message: body,
        sender: sender,
        accountId: account.id,
        receivedAt: date,
      );

      if (tx == null) { failed++; continue; }

      if (tx.deduplicationHash != null &&
          await txRepo.existsByHash(tx.deduplicationHash!)) {
        skipped++;
        continue;
      }

      await txRepo.addTransaction(tx);
      imported++;
    }

    if (saveTimestamp) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kLastImportKey, DateTime.now().millisecondsSinceEpoch);
    }

    return ImportResult(imported: imported, skipped: skipped, failed: failed);
  }

  void startListening() {
    _telephony.listenIncomingSms(
      onNewMessage: (SmsMessage message) async {
        final sender  = message.address ?? '';
        final body    = message.body ?? '';
        final account = await _resolveAccount(sender);
        if (account == null) return;

        final tx = _registry.parse(
          message: body,
          sender: sender,
          accountId: account.id,
          receivedAt: DateTime.now(),
        );
        if (tx == null) return;

        if (tx.deduplicationHash != null &&
            await txRepo.existsByHash(tx.deduplicationHash!)) {
          return;
        }

        await txRepo.addTransaction(tx);
      },
      listenInBackground: false,
    );
  }

  Future<Account?> _resolveAccount(String sender) async {
    final accounts = await ref.read(accountsRepositoryProvider).getAll();
    for (final account in accounts) {
      for (final id in account.smsSenderId.split(',')) {
        if (id.trim().toLowerCase() == sender.toLowerCase()) return account;
      }
    }
    return null;
  }
}