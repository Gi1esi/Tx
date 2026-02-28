import 'package:freezed_annotation/freezed_annotation.dart';

part 'account.freezed.dart';

enum AccountType { bank, mobileMoney }

@freezed
abstract class Account with _$Account {
  const factory Account({
    required String id,
    required String name,
    required String accountNumber,
    required String bankName,
    required String smsSenderId,
    required AccountType accountType,
    required String currency,
    required bool isActive,
    required DateTime createdAt,
  }) = _Account;
}