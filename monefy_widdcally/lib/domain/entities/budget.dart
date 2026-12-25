import 'category.dart';

/// Anggaran bulanan untuk satu kategori.
class Budget {
  const Budget({
    this.id,
    required this.categoryId,
    required this.month,
    required this.limitAmount,
    required this.createdAt,
  });

  final int? id;

  /// Kategori yang dibatasi.
  final int categoryId;

  /// Periode anggaran dalam format `YYYY-MM`.
  final String month;

  final int limitAmount;
  final DateTime createdAt;

  Budget copyWith({
    int? id,
    int? categoryId,
    String? month,
    int? limitAmount,
    DateTime? createdAt,
  }) {
    return Budget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      month: month ?? this.month,
      limitAmount: limitAmount ?? this.limitAmount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String monthOf(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';
}

/// Hasil perhitungan pemakaian anggaran.
class BudgetStatus {
  const BudgetStatus({
    required this.budget,
    required this.category,
    required this.spent,
  });

  final Budget budget;
  final Category category;

  /// Total pengeluaran kategori pada periode anggaran.
  final int spent;

  int get limit => budget.limitAmount;
  int get remaining => limit - spent;
  bool get isExceeded => spent > limit;

  /// 0.0 - 1.0+ (bisa melebihi 1 saat terlampaui).
  double get usage => limit <= 0 ? 0 : spent / limit;

  /// Mendekati batas: >= 80% pemakaian.
  bool get isNearLimit => !isExceeded && limit > 0 && usage >= 0.8;

  /// Tingkat kewaspadaan: ok | near | exceeded.
  BudgetAlertLevel get level {
    if (isExceeded) return BudgetAlertLevel.exceeded;
    if (isNearLimit) return BudgetAlertLevel.near;
    return BudgetAlertLevel.ok;
  }
}

enum BudgetAlertLevel { ok, near, exceeded }
