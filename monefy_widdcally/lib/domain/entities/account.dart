/// Jenis akun keuangan.
enum AccountType {
  cash,
  bank,
  eWallet,
  savings,
}

extension AccountTypeX on AccountType {
  String get label => switch (this) {
        AccountType.cash => 'Tunai',
        AccountType.bank => 'Rekening bank',
        AccountType.eWallet => 'E-wallet',
        AccountType.savings => 'Tabungan',
      };

  String get iconKey => switch (this) {
        AccountType.cash => 'cash',
        AccountType.bank => 'bank',
        AccountType.eWallet => 'wallet',
        AccountType.savings => 'savings',
      };

  static AccountType fromName(String name) => AccountType.values.firstWhere(
        (e) => e.name == name,
        orElse: () => AccountType.cash,
      );
}

/// Akun keuangan pengguna.
///
/// [balance] dihitung oleh repository (saldo awal +/- mutasi),
/// bukan disimpan ganda untuk menghindari duplikasi data.
class Account {
  const Account({
    this.id,
    required this.name,
    required this.type,
    this.initialBalance = 0,
    this.colorValue = 0xFF007AFF,
    this.iconKey = 'wallet',
    this.isArchived = false,
    required this.createdAt,
    this.balance = 0,
  });

  final int? id;
  final String name;
  final AccountType type;
  final int initialBalance;
  final int colorValue;
  final String iconKey;
  final bool isArchived;
  final DateTime createdAt;

  /// Hasil kalkulasi repository (bukan kolom database).
  final int balance;

  Account copyWith({
    int? id,
    String? name,
    AccountType? type,
    int? initialBalance,
    int? colorValue,
    String? iconKey,
    bool? isArchived,
    DateTime? createdAt,
    int? balance,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      balance: balance ?? this.balance,
    );
  }
}
