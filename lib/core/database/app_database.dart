import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../features/accounts/data/accounts_dao.dart';
import '../../features/accounts/data/accounts_table.dart';
import '../../features/budgets/data/budgets_dao.dart';
import '../../features/budgets/data/budgets_table.dart';
import '../../features/categories/data/categories_dao.dart';
import '../../features/categories/data/categories_table.dart';
import '../../features/transactions/data/transactions_dao.dart';
import '../../features/transactions/data/transactions_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AccountsTable,
    CategoriesTable,
    TransactionsTable,
    BudgetsTable,
  ],
  daos: [
    AccountsDao,
    CategoriesDao,
    TransactionsDao,
    BudgetsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        onUpgrade: (m, from, to) async {
          // Future migrations:
          // if (from < 2) { await m.addColumn(...); }
        },
        beforeOpen: (details) async {
          // Foreign key support must be enabled per connection in SQLite
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  // ── Default category seeding ───────────────────────────────────────────────

  Future<void> _seedDefaultCategories() async {
    const uuid = Uuid();
    final now = DateTime.now();

    final defaults = [
      // Expenses
      _cat(uuid.v4(), 'Food & Dining',    'F44336', 'food',              'expense', now),
      _cat(uuid.v4(), 'Transport',        'FF9800', 'car',               'expense', now),
      _cat(uuid.v4(), 'Shopping',         '9C27B0', 'shopping_bag',      'expense', now),
      _cat(uuid.v4(), 'Utilities',        '2196F3', 'bolt',              'expense', now),
      _cat(uuid.v4(), 'Health',           'E91E63', 'heart_pulse',       'expense', now),
      _cat(uuid.v4(), 'Education',        '3F51B5', 'school',            'expense', now),
      _cat(uuid.v4(), 'Entertainment',    '00BCD4', 'music_note',        'expense', now),
      _cat(uuid.v4(), 'Bank Charges',     '607D8B', 'bank',              'expense', now),
      _cat(uuid.v4(), 'Mobile Money Fee', '795548', 'phone',             'expense', now),
      // Income
      _cat(uuid.v4(), 'Salary',           '4CAF50', 'wallet',            'income',  now),
      _cat(uuid.v4(), 'Business',         '8BC34A', 'briefcase',         'income',  now),
      _cat(uuid.v4(), 'Interest',         '009688', 'trending_up',       'income',  now),
      // Both
      _cat(uuid.v4(), 'Transfer',         '9E9E9E', 'arrows_swap',       'both',    now),
      _cat(uuid.v4(), 'Other',            'BDBDBD', 'dots_horizontal',   'both',    now),
    ];

    await batch((b) => b.insertAll(categoriesTable, defaults));
  }

  CategoriesTableCompanion _cat(
    String id,
    String name,
    String colorHex,
    String iconName,
    String categoryType,
    DateTime now,
  ) =>
      CategoriesTableCompanion.insert(
        id: id,
        name: name,
        colorHex: colorHex,
        iconName: iconName,
        categoryType: Value(categoryType),
        isDefault: const Value(true),
        createdAt: now,
      );
}

// ── Connection ────────────────────────────────────────────────────────────────

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'transactly.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}