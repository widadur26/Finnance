import '../entities/category.dart';
import '../entities/finance_summary.dart';
import '../entities/transaction.dart';

/// Kalkulator ringkasan keuangan (fungsi murni, mudah diuji).
///
/// Aturan penting: transfer antar akun TIDAK dihitung sebagai
/// pemasukan maupun pengeluaran agar laporan tidak terdistorsi.
class SummaryCalculator {
  const SummaryCalculator();

  static bool _inRange(DateTime d, DateTime start, DateTime end) =>
      !d.isBefore(start) && d.isBefore(end);

  /// Ringkasan pemasukan/pengeluaran pada rentang waktu.
  PeriodSummary summarize(
    List<FinanceTransaction> transactions,
    DateTime start,
    DateTime end,
  ) {
    var income = 0;
    var expense = 0;
    var transfers = 0;
    for (final tx in transactions) {
      if (!_inRange(tx.occurredAt, start, end)) continue;
      switch (tx.type) {
        case TransactionType.income:
          income += tx.amount;
        case TransactionType.expense:
          expense += tx.amount;
        case TransactionType.transfer:
          transfers++;
      }
    }
    return PeriodSummary(
      start: start,
      end: end,
      income: income,
      expense: expense,
      transferCount: transfers,
    );
  }

  /// Total per kategori pada rentang waktu, diurutkan menurun,
  /// beserta persentasenya.
  List<CategoryTotal> categoryTotals({
    required List<FinanceTransaction> transactions,
    required List<Category> categories,
    required TransactionType type,
    required DateTime start,
    required DateTime end,
  }) {
    final totals = <int, int>{};
    var grand = 0;
    final categoryType = type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;
    for (final tx in transactions) {
      if (tx.type != type) continue;
      if (!_inRange(tx.occurredAt, start, end)) continue;
      final catId = tx.categoryId;
      if (catId == null) continue;
      totals[catId] = (totals[catId] ?? 0) + tx.amount;
      grand += tx.amount;
    }

    final result = <CategoryTotal>[];
    for (final cat in categories) {
      if (cat.type != categoryType) continue;
      final total = totals[cat.id];
      if (total == null || total == 0) continue;
      result.add(CategoryTotal(
        category: cat,
        total: total,
        percent: grand == 0 ? 0 : (total / grand) * 100,
      ));
    }
    result.sort((a, b) => b.total.compareTo(a.total));
    return result;
  }

  /// Deret per jam (untuk tampilan periode "Hari").
  List<DailyPoint> hourlySeries(
    List<FinanceTransaction> transactions,
    DateTime day,
  ) {
    final start = DateTime(day.year, day.month, day.day);
    final points = List.generate(24, (h) => DailyPoint(day: start.add(Duration(hours: h))));
    for (final tx in transactions) {
      if (!_inRange(tx.occurredAt, start, start.add(const Duration(days: 1)))) {
        continue;
      }
      if (tx.type == TransactionType.transfer) continue;
      final idx = tx.occurredAt.hour;
      final p = points[idx];
      points[idx] = DailyPoint(
        day: p.day,
        income: tx.type == TransactionType.income ? p.income + tx.amount : p.income,
        expense: tx.type == TransactionType.expense ? p.expense + tx.amount : p.expense,
      );
    }
    return points;
  }

  /// Deret harian (untuk periode "Minggu" dan "Bulan").
  List<DailyPoint> dailySeries(
    List<FinanceTransaction> transactions,
    DateTime start,
    DateTime end,
  ) {
    final days = <DailyPoint>[];
    var cursor = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);
    while (cursor.isBefore(last)) {
      days.add(DailyPoint(day: cursor));
      cursor = cursor.add(const Duration(days: 1));
    }

    final index = <DateTime, int>{
      for (var i = 0; i < days.length; i++) days[i].day: i,
    };
    for (final tx in transactions) {
      if (!_inRange(tx.occurredAt, start, end)) continue;
      if (tx.type == TransactionType.transfer) continue;
      final d = DateTime(tx.occurredAt.year, tx.occurredAt.month, tx.occurredAt.day);
      final i = index[d];
      if (i == null) continue;
      final p = days[i];
      days[i] = DailyPoint(
        day: p.day,
        income: tx.type == TransactionType.income ? p.income + tx.amount : p.income,
        expense: tx.type == TransactionType.expense ? p.expense + tx.amount : p.expense,
      );
    }
    return days;
  }

  /// Deret bulanan untuk periode "Tahun" (12 titik).
  List<MonthlyPoint> monthlySeries(
    List<FinanceTransaction> transactions,
    int year,
  ) {
    final points = List.generate(
      12,
      (m) => MonthlyPoint(month: '$year-${(m + 1).toString().padLeft(2, '0')}'),
    );
    final start = DateTime(year);
    final end = DateTime(year + 1);
    for (final tx in transactions) {
      if (!_inRange(tx.occurredAt, start, end)) continue;
      if (tx.type == TransactionType.transfer) continue;
      final m = tx.occurredAt.month - 1;
      final p = points[m];
      points[m] = MonthlyPoint(
        month: p.month,
        income: tx.type == TransactionType.income ? p.income + tx.amount : p.income,
        expense: tx.type == TransactionType.expense ? p.expense + tx.amount : p.expense,
      );
    }
    return points;
  }

  /// Deret bulanan untuk rentang bulan tertentu (ringkasan tahunan/bulanan).
  List<MonthlyPoint> monthlySeriesRange(
    List<FinanceTransaction> transactions,
    DateTime start,
    DateTime end,
  ) {
    final points = <MonthlyPoint>[];
    var cursor = DateTime(start.year, start.month);
    final last = DateTime(end.year, end.month);
    while (!cursor.isAfter(last)) {
      points.add(MonthlyPoint(
        month: '${cursor.year}-${cursor.month.toString().padLeft(2, '0')}',
      ));
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
    final index = {for (var i = 0; i < points.length; i++) points[i].month: i};
    for (final tx in transactions) {
      if (!_inRange(tx.occurredAt, start, end)) continue;
      if (tx.type == TransactionType.transfer) continue;
      final key =
          '${tx.occurredAt.year}-${tx.occurredAt.month.toString().padLeft(2, '0')}';
      final i = index[key];
      if (i == null) continue;
      final p = points[i];
      points[i] = MonthlyPoint(
        month: p.month,
        income: tx.type == TransactionType.income ? p.income + tx.amount : p.income,
        expense: tx.type == TransactionType.expense ? p.expense + tx.amount : p.expense,
      );
    }
    return points;
  }
}
