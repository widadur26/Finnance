import '../entities/transaction.dart';

/// Kontrak akses data transaksi.
abstract class TransactionRepository {
  /// Semua transaksi (terbaru di atas), untuk pencarian & filter.
  Stream<List<FinanceTransaction>> watchAll();

  /// Transaksi pada rentang waktu [start, end).
  Stream<List<FinanceTransaction>> watchRange(DateTime start, DateTime end);

  Future<List<FinanceTransaction>> getRange(DateTime start, DateTime end);

  Future<FinanceTransaction?> getTransaction(int id);

  Future<int> insertTransaction(FinanceTransaction transaction);

  Future<void> updateTransaction(FinanceTransaction transaction);

  Future<void> deleteTransaction(int id);

  /// Total pengeluaran per kategori pada rentang waktu.
  Future<Map<int, int>> expenseTotalsByCategory(DateTime start, DateTime end);
}
