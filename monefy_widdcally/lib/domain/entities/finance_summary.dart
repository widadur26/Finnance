import 'category.dart';

/// Ringkasan keuangan pada sebuah periode.
class PeriodSummary {
  const PeriodSummary({
    required this.start,
    required this.end,
    this.income = 0,
    this.expense = 0,
    this.transferCount = 0,
  });

  final DateTime start;
  final DateTime end;
  final int income;
  final int expense;
  final int transferCount;

  /// Selisih bersih (bisa negatif).
  int get net => income - expense;

  bool get isSurplus => net >= 0;

  /// Tingkat tabungan: net / income (0 jika tidak ada pemasukan).
  double get savingsRate => income <= 0 ? 0 : net / income;
}

/// Total transaksi per kategori untuk diagram.
class CategoryTotal {
  const CategoryTotal({
    required this.category,
    required this.total,
    required this.percent,
  });

  final Category category;
  final int total;

  /// Persentase 0-100 terhadap total keseluruhan.
  final double percent;
}

/// Titik data harian untuk grafik pemasukan vs pengeluaran.
class DailyPoint {
  const DailyPoint({
    required this.day,
    this.income = 0,
    this.expense = 0,
  });

  final DateTime day;
  final int income;
  final int expense;
}

/// Titik data bulanan untuk grafik statistik.
class MonthlyPoint {
  const MonthlyPoint({
    required this.month,
    this.income = 0,
    this.expense = 0,
  });

  /// `YYYY-MM`
  final String month;
  final int income;
  final int expense;

  int get net => income - expense;
}
