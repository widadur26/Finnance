import 'package:drift/drift.dart';

import '../../../domain/entities/transaction.dart' as entities;
import '../database.dart';
import '../tables.dart';

part 'transactions_dao.g.dart';

/// Akses data transaksi (CRUD + agregat laporan).
@DriftAccessor(tables: [Transactions])
class TransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(super.db);

  entities.FinanceTransaction _map(Transaction row) =>
      entities.FinanceTransaction(
        id: row.id,
        type: entities.TransactionTypeX.fromName(row.type),
        amount: row.amount,
        categoryId: row.categoryId,
        accountId: row.accountId,
        toAccountId: row.toAccountId,
        note: row.note,
        occurredAt: row.occurredAt,
        createdAt: row.createdAt,
      );

  SimpleSelectStatement<Transactions, Transaction> _ordered() {
    final query = select(transactions)
      ..orderBy([
        (t) => OrderingTerm.desc(t.occurredAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query;
  }

  Stream<List<entities.FinanceTransaction>> _watch(
    SimpleSelectStatement<Transactions, Transaction> query,
  ) {
    return query.watch().map(
        (rows) => rows.map(_map).toList(growable: false));
  }

  Stream<List<entities.FinanceTransaction>> watchAll() =>
      _watch(_ordered());

  Stream<List<entities.FinanceTransaction>> watchRange(
    DateTime start,
    DateTime end,
  ) {
    final query = _ordered()
      ..where((t) =>
          t.occurredAt.isBiggerOrEqualValue(start) &
          t.occurredAt.isSmallerThanValue(end));
    return _watch(query);
  }

  Future<List<entities.FinanceTransaction>> getRange(
    DateTime start,
    DateTime end,
  ) async {
    final query = _ordered()
      ..where((t) =>
          t.occurredAt.isBiggerOrEqualValue(start) &
          t.occurredAt.isSmallerThanValue(end));
    final rows = await query.get();
    return rows.map(_map).toList(growable: false);
  }

  Future<entities.FinanceTransaction?> getTransaction(int id) async {
    final row = await (select(transactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Future<int> insertTransaction(entities.FinanceTransaction tx) {
    return into(transactions).insert(_companion(tx));
  }

  Future<void> updateTransaction(entities.FinanceTransaction tx) async {
    await (update(transactions)..where((t) => t.id.equals(tx.id!)))
        .write(_companion(tx));
  }

  Future<void> deleteTransaction(int id) async {
    await (delete(transactions)..where((t) => t.id.equals(id))).go();
  }

  /// Total pengeluaran per kategori pada rentang waktu (transfer diabaikan).
  Future<Map<int, int>> expenseTotalsByCategory(
    DateTime start,
    DateTime end,
  ) async {
    final total = transactions.amount.sum();
    final query = selectOnly(transactions)
      ..addColumns([transactions.categoryId, total])
      ..where(transactions.type.equals('expense') &
          transactions.occurredAt.isBiggerOrEqualValue(start) &
          transactions.occurredAt.isSmallerThanValue(end) &
          transactions.categoryId.isNotNull())
      ..groupBy([transactions.categoryId]);

    final rows = await query.get();
    final result = <int, int>{};
    for (final row in rows) {
      final categoryId = row.read(transactions.categoryId);
      if (categoryId == null) continue;
      result[categoryId] = row.read(total) ?? 0;
    }
    return result;
  }

  TransactionsCompanion _companion(entities.FinanceTransaction tx) {
    return TransactionsCompanion.insert(
      type: tx.type.name,
      amount: tx.amount,
      categoryId: Value(tx.categoryId),
      accountId: tx.accountId,
      toAccountId: Value(tx.toAccountId),
      note: Value(tx.note),
      occurredAt: tx.occurredAt,
      createdAt: tx.createdAt,
    );
  }
}
