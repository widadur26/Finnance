import 'package:material_ui/material_ui.dart';

/// Palet warna Monefy WiddCally.
///
/// Karakter: putih sebagai dasar, biru sebagai identitas utama,
/// hijau untuk pemasukan, merah untuk pengeluaran. Tanpa gradient.
abstract class AppColors {
  // Identitas
  static const Color primary = Color(0xFF007AFF);
  static const Color primaryPressed = Color(0xFF0062CC);
  static const Color income = Color(0xFF007AFF);
  static const Color expense = Color(0xFF005FCC);
  static const Color warning = Color(0xFF005FCC);
  static const Color transfer = Color(0xFF007AFF);

  // Terang
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF7F8FA);
  static const Color surfaceSunken = Color(0xFFF1F3F6);
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderStrong = Color(0xFFD1D5DB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color separator = Color(0xFFECEEF2);

  // Gelap
  static const Color darkBackground = Color(0xFF0B0D11);
  static const Color darkSurface = Color(0xFF161A22);
  static const Color darkSurfaceAlt = Color(0xFF1F242E);
  static const Color darkSurfaceSunken = Color(0xFF232834);
  static const Color darkBorder = Color(0xFF262B36);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkSeparator = Color(0xFF222734);

  /// Warna netral untuk kategori (dipakai saat pemilihan kategori).
  static const List<Color> categoryPalette = [
    Color(0xFF007AFF),
    Color(0xFF005FCC),
    Color(0xFF2D8CFF),
    Color(0xFF4DA3FF),
    Color(0xFF6BB5FF),
    Color(0xFF8AC7FF),
    Color(0xFFB8DCFF),
    Color(0xFF003D85),
    Color(0xFF1A6FD1),
    Color(0xFF397FCE),
    Color(0xFF6599D1),
    Color(0xFF8AAAD1),
  ];
}
