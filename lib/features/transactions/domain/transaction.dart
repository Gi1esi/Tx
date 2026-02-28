import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction.freezed.dart';

enum TransactionType { debit, credit }
enum TransactionSource { sms, manual }

@freezed
abstract class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String accountId,

    // Split support — null means top-level transaction
    String? parentId,

    // Category — null means uncategorised
    String? categoryId,

    required double amount,
    required TransactionType transactionType,

    // User-editable description
    required String description,

    // Locked original from SMS — never modified
    required String originalDescription,

    required DateTime transactionDate,
    required DateTime createdAt,
    required TransactionSource source,

    // Raw SMS stored for re-parsing
    String? rawSms,
    String? referenceNumber,

    // Mobile money extras
    double? fee,
    double? vat,
    double? levy,
    double? balanceAfter,

    // Counterparty
    String? counterpartyNumber,
    String? counterpartyName,

    // Deduplication
    String? deduplicationHash,
  }) = _Transaction;

  // Private constructor needed for custom getters
  const Transaction._();

  /// True if this is a split child
  bool get isSplitChild => parentId != null;

  /// Net amount including fee (for mobile money)
  double get totalDeducted => amount + (fee ?? 0) + (levy ?? 0) + (vat ?? 0);
}