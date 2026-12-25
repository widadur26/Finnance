import '../entities/budget.dart';
import '../entities/category.dart';
import '../entities/transaction.dart';

/// Kalkulator status anggaran bulanan (fungsi murni).
class BudgetCalculator {
  const BudgetCalculator();

  /// Susun status anggaran untuk bulan [month] (`YYYY-MM`).
  ///
  /// [spent] dihitung dari total pengeluaran kategori pada bulan tersebut.
  List<BudgetStatus> buildStatuses({
    required List<Budget> budgets,
    required List<Category> categories,
    required List<FinanceTransaction> transactions,
    required String month,
  }) {
    final monthBudgets = budgets.where((b) => b.month == month).toList();

    // Total pengeluaran per kategori pada bulan berjalan.
    final spentByCategory = <int, int>{};
    for (final tx in transactions) {
      if (tx.type != TransactionType.expense) continue;
      final catId = tx.categoryId;
      if (catId == null) continue;
      final txMonth =
          '${tx.occurredAt.year}-${tx.occurredAt.month.toString().padLeft(2, '0')}';
      if (txMonth != month) continue;
      spentByCategory[catId] = (spentByCategory[catId] ?? 0) + tx.amount;
    }

    final byId = {for (final c in categories) c.id: c};
    final result = <BudgetStatus>[];
    for (final b in monthBudgets) {
      final cat = byId[b.categoryId];
      if (cat == null) continue;
      result.add(BudgetStatus(
        budget: b,
        category: cat,
        spent: spentByCategory[b.categoryId] ?? 0,
      ));
    }
    result.sort((a, b) => b.usage.compareTo(a.usage));
    return result;
  }

  /// Peringatan anggaran yang melewati/mendekati batas.
  List<BudgetStatus> alertsOf(List<BudgetStatus> statuses) => statuses
      .where((s) => s.level != BudgetAlertLevel.ok)
      .toList(growable: false);
}
