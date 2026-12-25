import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../seed_data.dart';
import 'daos/accounts_dao.dart';
import 'daos/budgets_dao.dart';
import 'daos/categories_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/transactions_dao.dart';
import 'tables.dart';

part 'database.g.dart';

/// Database lokal aplikasi (SQLite via Drift).
@DriftDatabase(
  tables: [Accounts, Categories, Transactions, Budgets, Settings, UserProfiles],
  daos: [
    AccountsDao,
    CategoriesDao,
    TransactionsDao,
    BudgetsDao,
    SettingsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase()
      : super(driftDatabase(
          name: 'monefy_widdcally',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm?v=2'),
            driftWorker: Uri.parse('drift_worker.js?v=2'),
          ),
        ));

  /// Untuk pengujian unit (in-memory / executor khusus).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seed();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _seed() async {
    final now = DateTime.now();

    for (final cat in [
      ...SeedData.expenseCategories(),
      ...SeedData.incomeCategories(),
    ]) {
      await into(categories).insert(CategoriesCompanion.insert(
        name: cat.name,
        type: cat.type.name,
        colorValue: cat.colorValue,
        iconKey: cat.iconKey,
        isSystem: Value(cat.isSystem),
        createdAt: cat.createdAt,
      ));
    }

    for (final acc in SeedData.accounts()) {
      await into(accounts).insert(AccountsCompanion.insert(
        name: acc.name,
        type: acc.type.name,
        initialBalance: Value(acc.initialBalance),
        colorValue: Value(acc.colorValue),
        iconKey: Value(acc.iconKey),
        createdAt: acc.createdAt,
      ));
    }

    await into(userProfiles).insert(UserProfilesCompanion.insert(
      id: const Value(1),
      name: 'Pengguna',
      createdAt: now,
    ));
  }
}
