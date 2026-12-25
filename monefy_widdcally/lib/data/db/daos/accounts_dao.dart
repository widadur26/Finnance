import 'package:drift/drift.dart';

import '../../../core/errors.dart';
import '../../../core/utils/stream_combine.dart';
import '../../../domain/entities/account.dart' as entities;
import '../database.dart';
import '../tables.dart';

part 'accounts_dao.g.dart';

/// Akses data akun keuangan + kalkulasi saldo reaktif.
@DriftAccessor(tables: [Accounts, Transactions])
class AccountsDao extends DatabaseAccessor<AppDatabase>
    with _$AccountsDaoMixin {
  AccountsDao(super.db);

  /// SQL agregat saldo (hanya angka — aman dibaca via customSelect).
  static const _balanceSql = '''
    SELECT a.id AS aid,
           a.initial_balance + COALESCE((
             SELECT SUM(CASE
               WHEN t.type = 'income' AND t.account_id = a.id THEN t.amount
               WHEN t.type = 'expense' AND t.account_id = a.id THEN -t.amount
               WHEN t.type = 'transfer' AND t.account_id = a.id THEN -t.amount
               WHEN t.type = 'transfer' AND t.to_account_id = a.id THEN t.amount
               ELSE 0 END)
             FROM transactions t
             WHERE t.account_id = a.id OR t.to_account_id = a.id
           ), 0) AS balance
    FROM accounts a
  ''';

  entities.Account _map(Account row, int balance) => entities.Account(
        id: row.id,
        name: row.name,
        type: entities.AccountTypeX.fromName(row.type),
        initialBalance: row.initialBalance,
        colorValue: row.colorValue,
        iconKey: row.iconKey,
        isArchived: row.isArchived,
        createdAt: row.createdAt,
        balance: balance,
      );

  SimpleSelectStatement<Accounts, Account> _rows(
      {bool includeArchived = false}) {
    final query = select(accounts);
    if (!includeArchived) {
      query.where((a) => a.isArchived.equals(false));
    }
    query.orderBy([(a) => OrderingTerm.asc(a.name)]);
    return query;
  }

  Stream<Map<int, int>> _watchBalances() {
    return customSelect(
      _balanceSql,
      readsFrom: {accounts, transactions},
    ).watch().map((rows) {
      return {
        for (final row in rows) row.read<int>('aid'): row.read<int>('balance'),
      };
    });
  }

  Future<Map<int, int>> _balancesOnce() async {
    final rows = await customSelect(_balanceSql,
            readsFrom: {accounts, transactions})
        .get();
    return {
      for (final row in rows) row.read<int>('aid'): row.read<int>('balance'),
    };
  }

  Stream<List<entities.Account>> watchAccounts({bool includeArchived = false}) {
    return combineLatest2(
      _rows(includeArchived: includeArchived).watch(),
      _watchBalances(),
      (rows, balances) => rows
          .map((row) => _map(row, balances[row.id] ?? 0))
          .toList(growable: false),
    );
  }

  Future<List<entities.Account>> getAccounts(
      {bool includeArchived = false}) async {
    final rows = await _rows(includeArchived: includeArchived).get();
    final balances = await _balancesOnce();
    return rows
        .map((row) => _map(row, balances[row.id] ?? 0))
        .toList(growable: false);
  }

  Future<entities.Account?> getAccount(int id) async {
    final row = await (select(accounts)..where((a) => a.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    final balances = await _balancesOnce();
    return _map(row, balances[id] ?? 0);
  }

  Future<int> insertAccount(entities.Account account) {
    return into(accounts).insert(AccountsCompanion.insert(
      name: account.name,
      type: account.type.name,
      initialBalance: Value(account.initialBalance),
      colorValue: Value(account.colorValue),
      iconKey: Value(account.iconKey),
      createdAt: account.createdAt,
    ));
  }

  Future<void> updateAccount(entities.Account account) async {
    await (update(accounts)..where((a) => a.id.equals(account.id!))).write(
      AccountsCompanion(
        name: Value(account.name),
        type: Value(account.type.name),
        initialBalance: Value(account.initialBalance),
        colorValue: Value(account.colorValue),
        iconKey: Value(account.iconKey),
        isArchived: Value(account.isArchived),
      ),
    );
  }

  Future<void> deleteAccount(int id) async {
    final usage = await _usageCount(id);
    if (usage > 0) throw const AccountInUseException();
    await (delete(accounts)..where((a) => a.id.equals(id))).go();
  }

  Future<void> setArchived(int id, bool archived) async {
    await (update(accounts)..where((a) => a.id.equals(id)))
        .write(AccountsCompanion(isArchived: Value(archived)));
  }

  Future<int> balanceOf(int accountId) async {
    final balances = await _balancesOnce();
    return balances[accountId] ?? 0;
  }

  Future<int> _usageCount(int accountId) async {
    final count = countAll();
    final query = selectOnly(transactions)
      ..addColumns([count])
      ..where(transactions.accountId.equals(accountId) |
          transactions.toAccountId.equals(accountId));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }
}
