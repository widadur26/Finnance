import 'package:monefy_widdcally/data/db/database.dart' show AppDatabase;
import 'package:monefy_widdcally/domain/entities/transaction.dart';
import 'package:monefy_widdcally/domain/repositories/transaction_repository.dart';

/// Implementasi repository transaksi berbasis Drift.
class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<FinanceTransaction>> watchAll() =>
      _db.transactionsDao.watchAll();

  @override
  Stream<List<FinanceTransaction>> watchRange(DateTime start, DateTime end) =>
      _db.transactionsDao.watchRange(start, end);

  @override
  Future<List<FinanceTransaction>> getRange(DateTime start, DateTime end) =>
      _db.transactionsDao.getRange(start, end);

  @override
  Future<FinanceTransaction?> getTransaction(int id) =>
      _db.transactionsDao.getTransaction(id);

  @override
  Future<int> insertTransaction(FinanceTransaction transaction) =>
      _db.transactionsDao.insertTransaction(transaction);

  @override
  Future<void> updateTransaction(FinanceTransaction transaction) =>
      _db.transactionsDao.updateTransaction(transaction);

  @override
  Future<void> deleteTransaction(int id) =>
      _db.transactionsDao.deleteTransaction(id);

  @override
  Future<Map<int, int>> expenseTotalsByCategory(DateTime start, DateTime end) =>
      _db.transactionsDao.expenseTotalsByCategory(start, end);
}
