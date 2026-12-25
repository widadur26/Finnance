import '../entities/budget.dart';

/// Kontrak akses data anggaran.
abstract class BudgetRepository {
  /// Semua anggaran, diurutkan berdasarkan periode lalu kategori.
  Stream<List<Budget>> watchBudgets();

  Future<List<Budget>> getBudgets();

  Future<List<Budget>> getBudgetsOfMonth(String month);

  /// Menyimpan anggaran; jika kategori+bulan sudah ada, maka diupdate.
  Future<int> saveBudget(Budget budget);

  Future<void> deleteBudget(int id);
}
