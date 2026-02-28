import 'package:uuid/uuid.dart';

import '../../../domain/transaction.dart';
import 'base_parser.dart';

/// Parses Airtel Money SMS messages.
///
/// Transaction ID prefixes encode the type:
///   CO = Cash Out / Send
///   CI = Cash In / Receive
///   XX = Interest / misc credit
///   PP = P2P transfer (send)
///   MP = Merchant payment
///
/// Examples:
///   Trans ID : CO260219.2140.B92966. You have sent MK 50000.00 to 1107482,MONICA BANDA. Your balance is MK 2537.14
///   Trans ID: CI260219.2026.G98260: You have received MK 55000.00 from 1164235, MARY FRIZADO. Bal MK55137.14.
///   Trans ID: XX260214.2126.Y39096: You have received MK 29.65 from AIRTEL, MONEY TRUST INTEREST. Bal MK137.14.
///   Trans_ID: PP260209.1802.L17966. Successful transfer of MK21500.00 to 996604572, SHIDAH GAUSI.
///   Trans ID: MP260207.1556.L22405. You have paid MK 2200.00 toward Airtel product.
class AirtelParser extends BaseParser {
  @override
  List<String> get senderIds => ['AIRTEL', 'AIRTELMW'];

  // Trans ID : CO260219.2140.B92966 (handles spaces, underscores, colons variations)
  static final _transIdPattern = RegExp(
    r'Trans[_\s]?ID\s*[:\s]+([A-Z]{2}\d{6}\.\d{4}\.[A-Z0-9]+)',
    caseSensitive: false,
  );

  // "MK 50000.00" or "MK50000.00"
  static final _amountPattern = RegExp(r'MK\s*([\d,]+\.?\d*)');

  // "Your balance is MK 2537.14" or "Bal MK55137.14"
  static final _balPattern = RegExp(
    r'(?:balance is|Bal)\s+MK\s*([\d,]+\.?\d*)',
    caseSensitive: false,
  );

  // Encodes date from Trans ID: CO260219 → year=2026, month=02, day=19
  // PP260209 → 2026-02-09
  DateTime? _dateFromTransId(String transId) {
    try {
      final digits = transId.substring(2, 8); // e.g. "260219"
      final year  = 2000 + int.parse(digits.substring(0, 2));
      final month = int.parse(digits.substring(2, 4));
      final day   = int.parse(digits.substring(4, 6));

      // Time from next part e.g. "2140" → 21:40
      final timePart = transId.split('.')[1]; // "2140"
      final hour   = int.parse(timePart.substring(0, 2));
      final minute = int.parse(timePart.substring(2, 4));

      return DateTime(year, month, day, hour, minute);
    } catch (_) {
      return null;
    }
  }

  @override
  Transaction? parse({
    required String message,
    required String sender,
    required String accountId,
    required DateTime receivedAt,
  }) {
    final transIdMatch = _transIdPattern.firstMatch(message);
    if (transIdMatch == null) return null;

    final transId = transIdMatch.group(1)!;
    final prefix  = transId.substring(0, 2).toUpperCase();
    final date    = _dateFromTransId(transId) ?? receivedAt;

    // All amounts in message — first is usually the transaction amount
    final amounts = _amountPattern
        .allMatches(message)
        .map((m) => parseAmount(m.group(1)!))
        .whereType<double>()
        .toList();

    if (amounts.isEmpty) return null;
    final amount  = amounts.first;
    final balance = parseAmount(_balPattern.firstMatch(message)?.group(1) ?? '');

    return switch (prefix) {
      'CO' => _parseSent(message, transId, amount, balance, accountId, date),
      'CI' => _parseReceived(message, transId, amount, balance, accountId, date),
      'XX' => _parseInterest(message, transId, amount, balance, accountId, date),
      'PP' => _parseP2P(message, transId, amount, balance, accountId, date),
      'MP' => _parseMerchant(message, transId, amount, balance, accountId, date),
      _    => null,
    };
  }

  // ── Format handlers ────────────────────────────────────────────────────────

  Transaction? _parseSent(String msg, String transId, double amount,
      double? balance, String accountId, DateTime date) {
    // "sent MK 50000.00 to 1107482,MONICA BANDA"
    final match = RegExp(
      r'sent MK\s*[\d,.]+\s+to\s+([\d]+),\s*([A-Z ]+)',
      caseSensitive: false,
    ).firstMatch(msg);

    final name   = match != null ? _titleCase(match.group(2)!.trim()) : null;
    final number = match?.group(1);
    final desc   = name != null ? 'Sent to $name' : 'Airtel Money Send';

    return _build(
      accountId: accountId,
      transId: transId,
      amount: amount,
      type: TransactionType.debit,
      description: desc,
      balance: balance,
      counterpartyNumber: number,
      counterpartyName: name,
      date: date,
      rawSms: msg,
    );
  }

  Transaction? _parseReceived(String msg, String transId, double amount,
      double? balance, String accountId, DateTime date) {
    // "received MK 55000.00 from 1164235, MARY FRIZADO"
    final match = RegExp(
      r'received MK\s*[\d,.]+\s+from\s+([\d]+),\s*([A-Z ]+)',
      caseSensitive: false,
    ).firstMatch(msg);

    final name   = match != null ? _titleCase(match.group(2)!.trim()) : null;
    final number = match?.group(1);
    final desc   = name != null ? 'Received from $name' : 'Airtel Money Receive';

    return _build(
      accountId: accountId,
      transId: transId,
      amount: amount,
      type: TransactionType.credit,
      description: desc,
      balance: balance,
      counterpartyNumber: number,
      counterpartyName: name,
      date: date,
      rawSms: msg,
    );
  }

  Transaction? _parseInterest(String msg, String transId, double amount,
      double? balance, String accountId, DateTime date) {
    return _build(
      accountId: accountId,
      transId: transId,
      amount: amount,
      type: TransactionType.credit,
      description: 'Airtel Money Interest',
      balance: balance,
      date: date,
      rawSms: msg,
    );
  }

  Transaction? _parseP2P(String msg, String transId, double amount,
      double? balance, String accountId, DateTime date) {
    // "transfer of MK21500.00 to 996604572, SHIDAH GAUSI"
    final match = RegExp(
      r'to\s+([\d]+),\s*([A-Z ]+)',
      caseSensitive: false,
    ).firstMatch(msg);

    final name   = match != null ? _titleCase(match.group(2)!.trim()) : null;
    final number = match?.group(1);
    final desc   = name != null ? 'Transfer to $name' : 'Airtel Money Transfer';

    return _build(
      accountId: accountId,
      transId: transId,
      amount: amount,
      type: TransactionType.debit,
      description: desc,
      balance: balance,
      counterpartyNumber: number,
      counterpartyName: name,
      date: date,
      rawSms: msg,
    );
  }

  Transaction? _parseMerchant(String msg, String transId, double amount,
      double? balance, String accountId, DateTime date) {
    return _build(
      accountId: accountId,
      transId: transId,
      amount: amount,
      type: TransactionType.debit,
      description: 'Airtel Merchant Payment',
      balance: balance,
      date: date,
      rawSms: msg,
    );
  }

  // ── Builder ────────────────────────────────────────────────────────────────

  Transaction _build({
    required String accountId,
    required String transId,
    required double amount,
    required TransactionType type,
    required String description,
    required DateTime date,
    required String rawSms,
    double? balance,
    String? counterpartyNumber,
    String? counterpartyName,
  }) =>
      Transaction(
        id: const Uuid().v4(),
        accountId: accountId,
        amount: amount,
        transactionType: type,
        description: description,
        originalDescription: description,
        transactionDate: date,
        createdAt: DateTime.now(),
        source: TransactionSource.sms,
        rawSms: rawSms,
        referenceNumber: transId,
        balanceAfter: balance,
        counterpartyNumber: counterpartyNumber,
        counterpartyName: counterpartyName,
        deduplicationHash: buildHash(accountId, amount, date, transId),
      );

  String _titleCase(String input) => input
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}