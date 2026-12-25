import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../db/database.dart';

/// Backup & restore seluruh data aplikasi dalam format JSON.
///
/// Data tidak pernah dikirim ke server — hanya dibagikan oleh
/// pengguna melalui share sheet penyimpanan perangkat.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const String appName = 'monefy_widdcally';
  static const int formatVersion = 1;

  /// Ekspor seluruh tabel menjadi JSON.
  Future<String> exportJson() async {
    final accounts = await _db.select(_db.accounts).get();
    final categories = await _db.select(_db.categories).get();
    final transactions = await _db.select(_db.transactions).get();
    final budgets = await _db.select(_db.budgets).get();
    final settings = await _db.select(_db.settings).get();
    final profiles = await _db.select(_db.userProfiles).get();

    final payload = <String, dynamic>{
      'app': appName,
      'version': formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'accounts': [
        for (final r in accounts)
          {
            'id': r.id,
            'name': r.name,
            'type': r.type,
            'initialBalance': r.initialBalance,
            'colorValue': r.colorValue,
            'iconKey': r.iconKey,
            'isArchived': r.isArchived,
            'createdAt': r.createdAt.toIso8601String(),
          },
      ],
      'categories': [
        for (final r in categories)
          {
            'id': r.id,
            'name': r.name,
            'type': r.type,
            'colorValue': r.colorValue,
            'iconKey': r.iconKey,
            'isSystem': r.isSystem,
            'createdAt': r.createdAt.toIso8601String(),
          },
      ],
      'transactions': [
        for (final r in transactions)
          {
            'id': r.id,
            'type': r.type,
            'amount': r.amount,
            'categoryId': r.categoryId,
            'accountId': r.accountId,
            'toAccountId': r.toAccountId,
            'note': r.note,
            'occurredAt': r.occurredAt.toIso8601String(),
            'createdAt': r.createdAt.toIso8601String(),
          },
      ],
      'budgets': [
        for (final r in budgets)
          {
            'id': r.id,
            'categoryId': r.categoryId,
            'month': r.month,
            'limitAmount': r.limitAmount,
            'createdAt': r.createdAt.toIso8601String(),
          },
      ],
      'settings': [
        for (final r in settings) {'key': r.key, 'value': r.value},
      ],
      'userProfiles': [
        for (final r in profiles)
          {
            'id': r.id,
            'name': r.name,
            'email': r.email,
            'createdAt': r.createdAt.toIso8601String(),
          },
      ],
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Pulihkan data dari JSON backup (mengganti seluruh isi database).
  Future<void> importJson(String raw) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      throw const InvalidBackupException();
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['app'] != appName ||
        decoded['version'] != formatVersion) {
      throw const InvalidBackupException();
    }

    try {
      final accounts = _asMaps(decoded['accounts']);
      final categories = _asMaps(decoded['categories']);
      final transactions = _asMaps(decoded['transactions']);
      final budgets = _asMaps(decoded['budgets']);
      final settings = _asMaps(decoded['settings']);
      final profiles = _asMaps(decoded['userProfiles']);

      await _db.transaction(() async {
        // Hapus sesuai urutan aman terhadap foreign key.
        await _db.delete(_db.transactions).go();
        await _db.delete(_db.budgets).go();
        await _db.delete(_db.categories).go();
        await _db.delete(_db.accounts).go();
        await _db.delete(_db.settings).go();
        await _db.delete(_db.userProfiles).go();

        for (final r in accounts) {
          await _db.into(_db.accounts).insert(AccountsCompanion.insert(
                id: Value(r['id']! as int),
                name: r['name']! as String,
                type: r['type']! as String,
                initialBalance: Value(r['initialBalance']! as int),
                colorValue: Value(r['colorValue']! as int),
                iconKey: Value(r['iconKey']! as String),
                isArchived: Value(r['isArchived']! as bool),
                createdAt: DateTime.parse(r['createdAt']! as String),
              ));
        }

        for (final r in categories) {
          await _db.into(_db.categories).insert(CategoriesCompanion.insert(
                id: Value(r['id']! as int),
                name: r['name']! as String,
                type: r['type']! as String,
                colorValue: r['colorValue']! as int,
                iconKey: r['iconKey']! as String,
                isSystem: Value(r['isSystem']! as bool),
                createdAt: DateTime.parse(r['createdAt']! as String),
              ));
        }

        for (final r in transactions) {
          await _db.into(_db.transactions).insert(TransactionsCompanion.insert(
                id: Value(r['id']! as int),
                type: r['type']! as String,
                amount: r['amount']! as int,
                categoryId: Value(r['categoryId'] as int?),
                accountId: r['accountId']! as int,
                toAccountId: Value(r['toAccountId'] as int?),
                note: Value(r['note']! as String),
                occurredAt: DateTime.parse(r['occurredAt']! as String),
                createdAt: DateTime.parse(r['createdAt']! as String),
              ));
        }

        for (final r in budgets) {
          await _db.into(_db.budgets).insert(BudgetsCompanion.insert(
                id: Value(r['id']! as int),
                categoryId: r['categoryId']! as int,
                month: r['month']! as String,
                limitAmount: r['limitAmount']! as int,
                createdAt: DateTime.parse(r['createdAt']! as String),
              ));
        }

        for (final r in settings) {
          await _db.into(_db.settings).insertOnConflictUpdate(
                SettingsCompanion.insert(
                  key: r['key']! as String,
                  value: r['value']! as String,
                ),
              );
        }

        for (final r in profiles) {
          await _db.into(_db.userProfiles).insertOnConflictUpdate(
                UserProfilesCompanion.insert(
                  id: Value(r['id']! as int),
                  name: r['name']! as String,
                  email: Value(r['email']! as String),
                  createdAt: DateTime.parse(r['createdAt']! as String),
                ),
              );
        }
      });
    } on InvalidBackupException {
      rethrow;
    } catch (_) {
      throw const InvalidBackupException();
    }
  }

  List<Map<String, dynamic>> _asMaps(Object? value) {
    if (value is! List) return const [];
    return value
        .map((e) => e as Map<String, dynamic>)
        .toList(growable: false);
  }
}
