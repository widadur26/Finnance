/// Jenis transaksi.
///
/// [transfer] hanya memindahkan saldo antar akun dan TIDAK
/// dihitung sebagai pemasukan/pengeluaran pada laporan.
enum TransactionType {
  income,
  expense,
  transfer,
}

extension TransactionTypeX on TransactionType {
  String get label => switch (this) {
        TransactionType.income => 'Pemasukan',
        TransactionType.expense => 'Pengeluaran',
        TransactionType.transfer => 'Transfer',
      };

  static TransactionType fromName(String name) =>
      TransactionType.values.firstWhere(
        (e) => e.name == name,
        orElse: () => TransactionType.expense,
      );
}

/// Transaksi keuangan.
class FinanceTransaction {
  const FinanceTransaction({
    this.id,
    required this.type,
    required this.amount,
    this.categoryId,
    required this.accountId,
    this.toAccountId,
    this.note = '',
    required this.occurredAt,
    required this.createdAt,
  });

  final int? id;

  /// income | expense | transfer
  final TransactionType type;

  /// Nominal dalam satuan mata uang utama (bilangan bulat, tanpa desimal).
  final int amount;

  /// Wajib untuk income/expense, null untuk transfer.
  final int? categoryId;

  /// Akun sumber dana.
  final int accountId;

  /// Akun tujuan (wajib untuk transfer).
  final int? toAccountId;

  final String note;

  /// Waktu kejadian transaksi (tanggal + jam).
  final DateTime occurredAt;

  final DateTime createdAt;

  bool get isTransfer => type == TransactionType.transfer;

  /// Tanda arus kas untuk laporan: pemasukan +, pengeluaran -.
  /// Transfer selalu 0 agar laporan tidak terdistorsi.
  int get signedAmount => switch (type) {
        TransactionType.income => amount,
        TransactionType.expense => -amount,
        TransactionType.transfer => 0,
      };

  FinanceTransaction copyWith({
    int? id,
    TransactionType? type,
    int? amount,
    int? categoryId,
    int? accountId,
    int? toAccountId,
    String? note,
    DateTime? occurredAt,
    DateTime? createdAt,
    bool clearCategory = false,
    bool clearToAccount = false,
  }) {
    return FinanceTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      accountId: accountId ?? this.accountId,
      toAccountId: clearToAccount ? null : (toAccountId ?? this.toAccountId),
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
