import 'package:drift/drift.dart';

class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// Hex color without #, e.g. "E53935"
  TextColumn get colorHex => text().withLength(min: 6, max: 6)();

  /// Icon identifier string matching a key in our icon map
  TextColumn get iconName => text()();

  /// 'expense' | 'income' | 'both'
  TextColumn get categoryType => text().withDefault(const Constant('both'))();

  /// Default categories cannot be deleted
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}