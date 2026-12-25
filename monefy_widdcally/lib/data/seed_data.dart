import 'package:monefy_widdcally/domain/entities/account.dart';
import 'package:monefy_widdcally/domain/entities/category.dart';

/// Data bawaan aplikasi yang ditanam saat database dibuat pertama kali.
///
/// Tidak ada dummy transaksi — hanya struktur akun & kategori
/// dengan saldo awal 0 agar pengguna langsung memahami alurnya.
abstract class SeedData {
  static Category _expense(
    String name,
    int color,
    String icon,
  ) =>
      Category(
        name: name,
        type: CategoryType.expense,
        colorValue: color,
        iconKey: icon,
        isSystem: true,
        createdAt: DateTime.now(),
      );

  static Category _income(
    String name,
    int color,
    String icon,
  ) =>
      Category(
        name: name,
        type: CategoryType.income,
        colorValue: color,
        iconKey: icon,
        isSystem: true,
        createdAt: DateTime.now(),
      );

  static List<Category> expenseCategories() => [
        _expense('Makanan', 0xFFDC2626, 'food'),
        _expense('Transportasi', 0xFF007AFF, 'transport'),
        _expense('Belanja', 0xFF7C3AED, 'shopping'),
        _expense('Tagihan', 0xFFD97706, 'bills'),
        _expense('Pendidikan', 0xFF0F766E, 'education'),
        _expense('Kesehatan', 0xFFDB2777, 'health'),
        _expense('Hiburan', 0xFF4F46E5, 'entertainment'),
        _expense('Internet', 0xFF0891B2, 'internet'),
        _expense('Kebutuhan rumah', 0xFF65A30D, 'home'),
        _expense('Lainnya', 0xFF64748B, 'other'),
      ];

  static List<Category> incomeCategories() => [
        _income('Gaji', 0xFF16A34A, 'salary'),
        _income('Bisnis', 0xFF0F766E, 'business'),
        _income('Freelance', 0xFF65A30D, 'freelance'),
        _income('Investasi', 0xFF007AFF, 'investment'),
        _income('Hadiah', 0xFFDB2777, 'gift'),
        _income('Lainnya', 0xFF64748B, 'other_income'),
      ];

  static List<Account> accounts() => [
        Account(
          name: 'Tunai',
          type: AccountType.cash,
          initialBalance: 0,
          colorValue: 0xFF16A34A,
          iconKey: 'cash',
          createdAt: DateTime.now(),
        ),
        Account(
          name: 'Rekening Bank',
          type: AccountType.bank,
          initialBalance: 0,
          colorValue: 0xFF007AFF,
          iconKey: 'bank',
          createdAt: DateTime.now(),
        ),
        Account(
          name: 'E-wallet',
          type: AccountType.eWallet,
          initialBalance: 0,
          colorValue: 0xFF0891B2,
          iconKey: 'wallet',
          createdAt: DateTime.now(),
        ),
        Account(
          name: 'Tabungan',
          type: AccountType.savings,
          initialBalance: 0,
          colorValue: 0xFFD97706,
          iconKey: 'savings',
          createdAt: DateTime.now(),
        ),
      ];
}
