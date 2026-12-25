import 'package:drift/drift.dart';

/// Akun keuangan (Tunai, Rekening bank, E-wallet, Tabungan, ...).
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// AccountType.name
  TextColumn get type => text()();

  IntColumn get initialBalance => integer().withDefault(const Constant(0))();

  IntColumn get colorValue =>
      integer().withDefault(const Constant(0xFF007AFF))();

  TextColumn get iconKey => text().withDefault(const Constant('wallet'))();

  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();
}

/// Kategori pemasukan/pengeluaran (bawaan + buatan pengguna).
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// CategoryType.name
  TextColumn get type => text()();

  IntColumn get colorValue => integer()();

  TextColumn get iconKey => text()();

  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();
}

/// Transaksi keuangan.
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// TransactionType.name — income | expense | transfer
  TextColumn get type => text()();

  /// Nominal bulat (tanpa desimal) dalam mata uang utama.
  IntColumn get amount => integer()();

  /// Null khusus untuk transfer.
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();

  IntColumn get accountId => integer().references(Accounts, #id)();

  /// Tujuan transfer; null untuk income/expense.
  IntColumn get toAccountId => integer().nullable().references(Accounts, #id)();

  TextColumn get note => text().withDefault(const Constant(''))();

  /// Tanggal + jam kejadian.
  DateTimeColumn get occurredAt => dateTime()();

  DateTimeColumn get createdAt => dateTime()();
}

/// Anggaran bulanan per kategori (`month` = YYYY-MM).
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.cascade)();

  TextColumn get month => text()();

  IntColumn get limitAmount => integer()();

  DateTimeColumn get createdAt => dateTime()();
}

/// Pasangan kunci-nilai pengaturan aplikasi.
class Settings extends Table {
  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Profil pengguna lokal (single user).
class UserProfiles extends Table {
  IntColumn get id => integer()();

  TextColumn get name => text()();

  TextColumn get email => text().withDefault(const Constant(''))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
