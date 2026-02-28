import 'package:drift/drift.dart';

import '../../categories/data/categories_table.dart';

class BudgetsTable extends Table {
  @override
  String get tableName => 'budgets';

  TextColumn get id => text()();

  TextColumn get categoryId => text().references(CategoriesTable, #id,
      onDelete: KeyAction.cascade)();

  /// Maximum spend allowed in this budget window
  RealColumn get amount => real()();

  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();

  /// Comma-separated thresholds already notified e.g. "90,95"
  TextColumn get firedThresholds =>
      text().withDefault(const Constant(''))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}