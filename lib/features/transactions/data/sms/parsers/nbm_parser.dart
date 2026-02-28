import 'package:uuid/uuid.dart';

import '../../../domain/transaction.dart';
import 'base_parser.dart';

/// Parses National Bank of Malawi SMS messages.
///
/// Handles two known formats:
///
/// Format A (standard txn):
///   Dear MISS GRACE GAUSI,
///   Acct: 1007135544 got a txn of: MWK2.50DR
///   Date/Time: 20/02/26 02:49
///   Desc: Levy Charge 30012026 FT260300V94D
///   Ref: FT26051Q81B6\BNK
///
/// Format B (funds transfer):
///   Acc: 1007135544 got a Funds Transfer by Mo626 of MWK55,000.00DR
///   To Acct: 1004591204
///   Date/Time: 19/02/26 20:21
///   Desc: Money exchange.
///   Ref: FT260512L59Z\BNK
class NbmParser extends BaseParser {
  @override
  List<String> get senderIds => ['626626'];

  // Matches "MWK2.50DR", "MWK1,009,812.01CR", "MWK55,000.00DR"
  static final _amountPattern = RegExp(
    r'MWK([\d,]+\.?\d*)(DR|CR)',
    caseSensitive: false,
  );

  // Matches "Date/Time: 20/02/26 02:49"
  static final _datePattern = RegExp(
    r'Date/Time:\s*(\d{2}/\d{2}/\d{2}\s+\d{2}:\d{2})',
    caseSensitive: false,
  );

  // Matches "Desc: Money exchange."
  static final _descPattern = RegExp(
    r'Desc:\s*(.+?)(?:\n|Ref:|$)',
    caseSensitive: false,
    dotAll: false,
  );

  // Matches "Ref: FT26051Q81B6\BNK" or "Ref: FT26051Q81B6/BNK"
  static final _refPattern = RegExp(
    r'Ref:\s*([A-Z0-9]+)[\\\/]',
    caseSensitive: false,
  );

  // Matches "To Acct: 1004591204"
  static final _toAcctPattern = RegExp(
    r'To Acct:\s*(\d+)',
    caseSensitive: false,
  );

  @override
  Transaction? parse({
    required String message,
    required String sender,
    required String accountId,
    required DateTime receivedAt,
  }) {
    final amountMatch = _amountPattern.firstMatch(message);
    if (amountMatch == null) return null;

    final rawAmount = amountMatch.group(1)!;
    final direction = amountMatch.group(2)!.toUpperCase();
    final amount = parseAmount(rawAmount);
    if (amount == null || amount <= 0) return null;

    final dateMatch = _datePattern.firstMatch(message);
    final txDate = dateMatch != null
        ? parseNbmDate(dateMatch.group(1)!)
        : receivedAt;

    final descMatch = _descPattern.firstMatch(message);
    final description = descMatch != null
        ? descMatch.group(1)!.trim()
        : (direction == 'DR' ? 'Debit' : 'Credit');

    final refMatch = _refPattern.firstMatch(message);
    final reference = refMatch?.group(1);

    final toAcctMatch = _toAcctPattern.firstMatch(message);
    final counterpartyNumber = toAcctMatch?.group(1);

    final date = txDate ?? receivedAt;
    final hash = buildHash(accountId, amount, date, reference);

    return Transaction(
      id: const Uuid().v4(),
      accountId: accountId,
      amount: amount,
      transactionType:
          direction == 'DR' ? TransactionType.debit : TransactionType.credit,
      description: description,
      originalDescription: description,
      transactionDate: date,
      createdAt: DateTime.now(),
      source: TransactionSource.sms,
      rawSms: message,
      referenceNumber: reference,
      counterpartyNumber: counterpartyNumber,
      deduplicationHash: hash,
    );
  }
}