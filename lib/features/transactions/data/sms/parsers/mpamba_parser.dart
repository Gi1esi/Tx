import 'package:uuid/uuid.dart';

import '../../../domain/transaction.dart';
import 'base_parser.dart';

/// Parses TNM Mpamba mobile money SMS messages.
///
/// Handles 4 known formats:
///
/// Sent:
///   Money Sent to 0892433385 BLESSINGS GAUSI on 19/02/2026 07:48:19.
///   Amount: 6,400.00MWK Fee: 66.00MWK VAT: Levy: MWK0.00
///   Ref: DBJ22POBD4I Bal: 4,493.58MWK
///
/// Received:
///   Dear customer, you have received 10,000.00MWK
///   from NATIONAL BANK OF MALAWI Plc on 19/02/2026 07:37:13.
///   Ref: DBJ12POAHPX Balance: 10,959.58MWK
///
/// Cash Out:
///   Sent 20,000.00MWK and Cashout fee of 1,100.00MWK to 0887491741 Edina Banda
///   on 16/02/2026 17:46:23 Fee: 230.00MWK VAT: Levy: MWK0.00
///   Ref: DBG82PHQ6HA Bal: 95
///
/// Cash In:
///   Cash In from 442679-MARY FRIZADO on 16/02/2026 17:43:57.
///   Amt: 22,000.00MWK Fee: 0.00MWK
///   Ref: DBG12PHPV3N Bal: 22,289.58MWK
class MpambaParser extends BaseParser {
  @override
  List<String> get senderIds => ['MPAMBA', 'TNM'];

  static final _refPattern = RegExp(r'Ref:\s*([A-Z0-9]+)', caseSensitive: false);
  static final _datePattern = RegExp(r'on\s+(\d{2}/\d{2}/\d{4}\s+\d{2}:\d{2}:\d{2})');
  static final _balPattern  = RegExp(r'(?:Bal|Balance):\s*([\d,]+\.?\d*)', caseSensitive: false);
  static final _feePattern  = RegExp(r'Fee:\s*([\d,]+\.?\d*)MWK', caseSensitive: false);
  static final _levyPattern = RegExp(r'Levy:\s*MWK([\d,]+\.?\d*)', caseSensitive: false);

  @override
  Transaction? parse({
    required String message,
    required String sender,
    required String accountId,
    required DateTime receivedAt,
  }) {
    final msg = message.trim();

    if (_isSent(msg))     return _parseSent(msg, accountId, receivedAt);
    if (_isReceived(msg)) return _parseReceived(msg, accountId, receivedAt);
    if (_isCashOut(msg))  return _parseCashOut(msg, accountId, receivedAt);
    if (_isCashIn(msg))   return _parseCashIn(msg, accountId, receivedAt);

    return null;
  }

  // ── Type detection ─────────────────────────────────────────────────────────

  bool _isSent(String msg) =>
      msg.startsWith('Money Sent');

  bool _isReceived(String msg) =>
      msg.contains('you have received');

  bool _isCashOut(String msg) =>
      msg.startsWith('Sent ') && msg.contains('Cashout fee');

  bool _isCashIn(String msg) =>
      msg.startsWith('Cash In from');

  // ── Format parsers ─────────────────────────────────────────────────────────

  Transaction? _parseSent(String msg, String accountId, DateTime fallback) {
    // "Money Sent to 0892433385 BLESSINGS GAUSI on ..."
    final match = RegExp(
      r'Money Sent to (\d+)\s+([A-Z ]+)\s+on\s+(\d{2}/\d{2}/\d{4}\s+\d{2}:\d{2}:\d{2})',
      caseSensitive: false,
    ).firstMatch(msg);

    final amountMatch = RegExp(r'Amount:\s*([\d,]+\.?\d*)MWK').firstMatch(msg);
    if (amountMatch == null) return null;

    final amount = parseAmount(amountMatch.group(1)!);
    if (amount == null) return null;

    final date = match != null
        ? parseMpambaDate(match.group(3)!) ?? fallback
        : fallback;

    final ref = _refPattern.firstMatch(msg)?.group(1);
    final fee = parseAmount(_feePattern.firstMatch(msg)?.group(1) ?? '0');
    final levy = parseAmount(_levyPattern.firstMatch(msg)?.group(1) ?? '0');
    final balance = parseAmount(_balPattern.firstMatch(msg)?.group(1) ?? '');

    final description = match != null
        ? 'Sent to ${_titleCase(match.group(2)!.trim())}'
        : 'Money Sent';

    return Transaction(
      id: const Uuid().v4(),
      accountId: accountId,
      amount: amount,
      transactionType: TransactionType.debit,
      description: description,
      originalDescription: description,
      transactionDate: date,
      createdAt: DateTime.now(),
      source: TransactionSource.sms,
      rawSms: msg,
      referenceNumber: ref,
      fee: fee,
      levy: levy,
      balanceAfter: balance,
      counterpartyNumber: match?.group(1),
      counterpartyName: match != null
          ? _titleCase(match.group(2)!.trim())
          : null,
      deduplicationHash: buildHash(accountId, amount, date, ref),
    );
  }

  Transaction? _parseReceived(String msg, String accountId, DateTime fallback) {
    // "you have received 10,000.00MWK from NATIONAL BANK ... on date"
    final amountMatch = RegExp(
      r'received\s+([\d,]+\.?\d*)MWK',
      caseSensitive: false,
    ).firstMatch(msg);
    if (amountMatch == null) return null;

    final amount = parseAmount(amountMatch.group(1)!);
    if (amount == null) return null;

    final senderMatch = RegExp(
      r'from\s+([A-Z0-9 ]+?)\s+(?:Plc\s+)?on\s+\d',
      caseSensitive: false,
    ).firstMatch(msg);

    final dateMatch = _datePattern.firstMatch(msg);
    final date = dateMatch != null
        ? parseMpambaDate(dateMatch.group(1)!) ?? fallback
        : fallback;

    final ref = _refPattern.firstMatch(msg)?.group(1);
    final balance = parseAmount(_balPattern.firstMatch(msg)?.group(1) ?? '');

    final senderName = senderMatch != null
        ? _titleCase(senderMatch.group(1)!.trim())
        : 'Unknown';
    final description = 'Received from $senderName';

    return Transaction(
      id: const Uuid().v4(),
      accountId: accountId,
      amount: amount,
      transactionType: TransactionType.credit,
      description: description,
      originalDescription: description,
      transactionDate: date,
      createdAt: DateTime.now(),
      source: TransactionSource.sms,
      rawSms: msg,
      referenceNumber: ref,
      balanceAfter: balance,
      counterpartyName: senderName,
      deduplicationHash: buildHash(accountId, amount, date, ref),
    );
  }

  Transaction? _parseCashOut(String msg, String accountId, DateTime fallback) {
    // "Sent 20,000.00MWK and Cashout fee of 1,100.00MWK to 0887491741 Edina Banda"
    final amountMatch = RegExp(r'Sent\s+([\d,]+\.?\d*)MWK').firstMatch(msg);
    if (amountMatch == null) return null;

    final amount = parseAmount(amountMatch.group(1)!);
    if (amount == null) return null;

    final recipientMatch = RegExp(
      r'to\s+(\d+)\s+([A-Za-z ]+)\s+on',
    ).firstMatch(msg);

    final dateMatch = _datePattern.firstMatch(msg);
    final date = dateMatch != null
        ? parseMpambaDate(dateMatch.group(1)!) ?? fallback
        : fallback;

    final ref     = _refPattern.firstMatch(msg)?.group(1);
    final fee     = parseAmount(_feePattern.firstMatch(msg)?.group(1) ?? '0');
    final levy    = parseAmount(_levyPattern.firstMatch(msg)?.group(1) ?? '0');
    final balance = parseAmount(_balPattern.firstMatch(msg)?.group(1) ?? '');

    final recipientName = recipientMatch != null
        ? _titleCase(recipientMatch.group(2)!.trim())
        : 'Unknown';
    final description = 'Cash Out to $recipientName';

    return Transaction(
      id: const Uuid().v4(),
      accountId: accountId,
      amount: amount,
      transactionType: TransactionType.debit,
      description: description,
      originalDescription: description,
      transactionDate: date,
      createdAt: DateTime.now(),
      source: TransactionSource.sms,
      rawSms: msg,
      referenceNumber: ref,
      fee: fee,
      levy: levy,
      balanceAfter: balance,
      counterpartyNumber: recipientMatch?.group(1),
      counterpartyName: recipientName,
      deduplicationHash: buildHash(accountId, amount, date, ref),
    );
  }

  Transaction? _parseCashIn(String msg, String accountId, DateTime fallback) {
    // "Cash In from 442679-MARY FRIZADO on 16/02/2026 17:43:57"
    final senderMatch = RegExp(
      r'Cash In from\s+([\w-]+)\s*[-–]?\s*([A-Z ]+)\s+on\s+(\d{2}/\d{2}/\d{4}\s+\d{2}:\d{2}:\d{2})',
      caseSensitive: false,
    ).firstMatch(msg);

    final amountMatch = RegExp(r'Amt:\s*([\d,]+\.?\d*)MWK').firstMatch(msg);
    if (amountMatch == null) return null;

    final amount = parseAmount(amountMatch.group(1)!);
    if (amount == null) return null;

    final date = senderMatch != null
        ? parseMpambaDate(senderMatch.group(3)!) ?? fallback
        : fallback;

    final ref     = _refPattern.firstMatch(msg)?.group(1);
    final balance = parseAmount(_balPattern.firstMatch(msg)?.group(1) ?? '');

    final senderName = senderMatch != null
        ? _titleCase(senderMatch.group(2)!.trim())
        : 'Unknown';
    final description = 'Cash In from $senderName';

    return Transaction(
      id: const Uuid().v4(),
      accountId: accountId,
      amount: amount,
      transactionType: TransactionType.credit,
      description: description,
      originalDescription: description,
      transactionDate: date,
      createdAt: DateTime.now(),
      source: TransactionSource.sms,
      rawSms: msg,
      referenceNumber: ref,
      balanceAfter: balance,
      counterpartyNumber: senderMatch?.group(1),
      counterpartyName: senderName,
      deduplicationHash: buildHash(accountId, amount, date, ref),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String _titleCase(String input) => input
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}