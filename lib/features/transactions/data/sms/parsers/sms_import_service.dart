import 'package:another_telephony/telephony.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../domain/i_transactions_repository.dart';
import '../../../presentation/transactions_provider.dart';
import '../../../../accounts/domain/account.dart';
import '../../../../accounts/presentation/accounts_provider.dart';
import 'parser_registry.dart';

part 'sms_import_service.g.dart';

@Riverpod(keepAlive: true)
SmsImportService smsImportService(Ref ref) {
  return SmsImportService(
    txRepo: ref.watch(transactionsRepositoryProvider),
    ref: ref,
  );
}

/// Result of an SMS import run
class ImportResult {
  const ImportResult({
    required this.imported,
    required this.skipped,
    required this.failed,
  });

  final int imported; // new transactions added
  final int skipped;  // duplicates ignored
  final int failed;   // messages that couldn't be parsed

  int get total => imported + skipped + failed;

  @override
  String toString() =>
      'ImportResult(imported: $imported, skipped: $skipped, failed: $failed)';
}

class SmsImportService {
  SmsImportService({required this.txRepo, required this.ref});

  final ITransactionsRepository txRepo;
  final Ref ref;

  final _telephony = Telephony.instance;
  final _registry  = ParserRegistry.instance;

  /// Scans the entire SMS inbox and imports transactions for all tracked accounts.
  /// Safe to call multiple times — deduplication hash prevents re-imports.
  Future<ImportResult> importAll() async {
    final accounts = await ref.read(accountsRepositoryProvider).getAll();
    if (accounts.isEmpty) return const ImportResult(imported: 0, skipped: 0, failed: 0);

    // Build a map of senderId → account for fast lookup
    final senderMap = <String, Account>{};
    for (final account in accounts) {
      for (final id in account.smsSenderId.split(',')) {
        senderMap[id.trim().toLowerCase()] = account;
      }
    }

    int imported = 0;
    int skipped  = 0;
    int failed   = 0;

    try {
      final messages = await _telephony.getInboxSms(
        columns: [
          SmsColumn.ADDRESS,
          SmsColumn.BODY,
          SmsColumn.DATE,
        ],
      );

      for (final sms in messages) {
        final sender = sms.address ?? '';
        final body   = sms.body ?? '';
        final date   = sms.date != null
            ? DateTime.fromMillisecondsSinceEpoch(sms.date!)
            : DateTime.now();

        // Find matching account
        final account = senderMap[sender.toLowerCase()];
        if (account == null) {
          failed++;
          continue;
        }

        // Try to parse
        final tx = _registry.parse(
          message: body,
          sender: sender,
          accountId: account.id,
          receivedAt: date,
        );

        if (tx == null) {
          failed++;
          continue;
        }

        // Check for duplicate
        if (tx.deduplicationHash != null &&
            await txRepo.existsByHash(tx.deduplicationHash!)) {
          skipped++;
          continue;
        }

        await txRepo.addTransaction(tx);
        imported++;
      }
    } catch (e) {
      // Telephony permission not granted or other error
      rethrow;
    }

    return ImportResult(imported: imported, skipped: skipped, failed: failed);
  }

  /// Listen for new incoming SMS in real time and auto-import
  void startListening() {
    _telephony.listenIncomingSms(
      onNewMessage: (SmsMessage message) async {
        final sender  = message.address ?? '';
        final body    = message.body ?? '';
        final date    = DateTime.now();
        final account = await _resolveAccount(sender);
        if (account == null) return;

        final tx = _registry.parse(
          message: body,
          sender: sender,
          accountId: account.id,
          receivedAt: date,
        );
        if (tx == null) { return; }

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