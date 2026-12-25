import 'package:material_ui/material_ui.dart';

/// Pemetaan `iconKey` (data) ke `IconData` Material.
///
/// Kategori memakai ikon gaya lifestyle, akun memakai ikon finansial.
abstract class AppIcons {
  static const Map<String, IconData> _map = {
    // Kategori pengeluaran
    'food': Icons.restaurant_rounded,
    'transport': Icons.directions_car_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'bills': Icons.receipt_long_rounded,
    'education': Icons.school_rounded,
    'health': Icons.favorite_rounded,
    'entertainment': Icons.sports_esports_rounded,
    'internet': Icons.wifi_rounded,
    'home': Icons.home_rounded,
    'other': Icons.category_rounded,
    // Kategori pemasukan
    'salary': Icons.payments_rounded,
    'business': Icons.storefront_rounded,
    'freelance': Icons.laptop_mac_rounded,
    'investment': Icons.trending_up_rounded,
    'gift': Icons.card_giftcard_rounded,
    'other_income': Icons.category_rounded,
    // Akun
    'cash': Icons.payments_rounded,
    'bank': Icons.account_balance_rounded,
    'wallet': Icons.wallet_rounded,
    'savings': Icons.savings_rounded,
    // Lain-lain
    'transfer': Icons.swap_horiz_rounded,
  };

  static IconData of(String? key, {IconData fallback = Icons.category_rounded}) {
    if (key == null) return fallback;
    return _map[key] ?? fallback;
  }
}
