import '../../../domain/transaction.dart';

/// Contract every SMS parser must implement.
/// Each parser handles one provider's message format.
abstract class BaseParser {
  /// The SMS sender ID(s) this parser handles.
  /// Matched against the incoming message's sender address.
  /// Can be comma-separated e.g. "626626,NATBANK"
  List<String> get senderIds;

  /// Try to parse [message] into a Transaction.
  /// Returns null if the message doesn't match this parser's patterns.
  Transaction? parse({
    required String message,
    required String sender,
    required String accountId,
    required DateTime receivedAt,
  });

  /// Whether this parser can handle a given sender ID
  bool canHandle(String sender) =>
      senderIds.any((id) => id.trim().toLowerCase() == sender.toLowerCase());

  // ── Shared parsing utilities ──────────────────────────────────────────────

  /// Parses "1,009,812.01" or "55,000.00" or "6400" → 1009812.01
  double? parseAmount(String raw) {
    try {
      final cleaned = raw.replaceAll(',', '').trim();
      return double.parse(cleaned);
    } catch (_) {
      return null;
    }
  }

  /// Parses "20/02/26 02:49" → DateTime
  DateTime? parseNbmDate(String raw) {
    try {
      final parts = raw.trim().split(' ');
      final dateParts = parts[0].split('/');
      final timeParts = parts[1].split(':');
      return DateTime(
        2000 + int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );
    } catch (_) {
      return null;
    }
  }

  /// Parses "19/02/2026 07:48:19" → DateTime
  DateTime? parseMpambaDate(String raw) {
    try {
      final parts = raw.trim().split(' ');
      final dateParts = parts[0].split('/');
      final timeParts = parts[1].split(':');
      return DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
        int.parse(timeParts[2]),
      );
    } catch (_) {
      return null;
    }
  }

  /// Builds a deduplication hash from key fields
  String buildHash(String accountId, double amount, DateTime date, String? ref) =>
      '$accountId|$amount|${date.millisecondsSinceEpoch}|${ref ?? ''}';
}