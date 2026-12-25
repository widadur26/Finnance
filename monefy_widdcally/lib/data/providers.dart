import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/account.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/budget.dart';
import '../domain/entities/category.dart';
import '../domain/entities/transaction.dart';
import 'db/database.dart' show AppDatabase;
import 'repositories/drift_account_repository.dart';
import 'repositories/drift_budget_repository.dart';
import 'repositories/drift_category_repository.dart';
import 'repositories/drift_settings_repository.dart';
import 'repositories/drift_transaction_repository.dart';

/// Instance database — di-override di `main()` dengan database nyata.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError(
    'databaseProvider harus di-override melalui ProviderScope.',
  ),
);

final accountRepositoryProvider = Provider((ref) =>
    DriftAccountRepository(ref.watch(databaseProvider)));

final categoryRepositoryProvider = Provider((ref) =>
    DriftCategoryRepository(ref.watch(databaseProvider)));

final transactionRepositoryProvider = Provider((ref) =>
    DriftTransactionRepository(ref.watch(databaseProvider)));

final budgetRepositoryProvider = Provider((ref) =>
    DriftBudgetRepository(ref.watch(databaseProvider)));

final settingsRepositoryProvider = Provider((ref) =>
    DriftSettingsRepository(ref.watch(databaseProvider)));

// ---------------------------------------------------------------------------
// Stream reaktif untuk UI
// ---------------------------------------------------------------------------

/// Pengaturan aplikasi (nilai awal default sebelum baris pertama terbaca).
final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watchSettings(),
);

/// Daftar akun aktif beserta saldo terkini.
final accountsProvider = StreamProvider<List<Account>>(
  (ref) => ref.watch(accountRepositoryProvider).watchAccounts(),
);

/// Daftar kategori.
final categoriesProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchCategories(),
);

/// Seluruh transaksi (terbaru di atas) untuk riwayat, dashboard & statistik.
final allTransactionsProvider = StreamProvider<List<FinanceTransaction>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAll(),
);

/// Semua anggaran.
final budgetsProvider = StreamProvider<List<Budget>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchBudgets(),
);
