import '../../../domain/transaction.dart';
import 'airtel_parser.dart';
import 'base_parser.dart';
import 'mpamba_parser.dart';
import 'nbm_parser.dart';

/// Holds all registered parsers and routes incoming SMS to the right one.
///
/// To add a new bank/provider:
///   1. Create a new parser extending BaseParser
///   2. Add it to the [_parsers] list below
///   Nothing else changes.
class ParserRegistry {
  ParserRegistry._();

  static final ParserRegistry instance = ParserRegistry._();

  final List<BaseParser> _parsers = [
    NbmParser(),
    MpambaParser(),
    AirtelParser(),
  ];

  /// Try to parse an SMS message.
  /// Returns a Transaction if any parser matches, null otherwise.
  Transaction? parse({
    required String message,
    required String sender,
    required String accountId,
    required DateTime receivedAt,
  }) {
    for (final parser in _parsers) {
      if (parser.canHandle(sender)) {
        final result = parser.parse(
          message: message,
          sender: sender,
          accountId: accountId,
          receivedAt: receivedAt,
        );
        if (result != null) return result;
      }
    }
    return null;
  }

  /// Returns true if any parser can handle this sender ID
  bool canHandle(String sender) =>
      _parsers.any((p) => p.canHandle(sender));
}