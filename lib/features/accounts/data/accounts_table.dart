import 'package:drift/drift.dart';

class AccountsTable extends Table {
  @override
  String get tableName => 'accounts';

  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get accountNumber => text()();
  TextColumn get bankName => text()();

  /// Sender ID(s) used to match incoming SMS to this account.
  /// Comma-separated if multiple e.g. "Mo626,NATBANK"
  TextColumn get smsSenderId => text()();

  /// 'bank' | 'mobile_money'
  TextColumn get accountType => text().withDefault(const Constant('bank'))();

  TextColumn get currency => text().withDefault(const Constant('MWK'))();

  BoolColumn get isActive => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}