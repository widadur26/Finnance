import 'package:intl/intl.dart';

/// Formatter mata uang & angka (Rupiah default, tanpa desimal).
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _plain = NumberFormat.currency(
    locale: 'id_ID',
    symbol: '',
    decimalDigits: 0,
  );

  /// Rp 1.500.000
  static String format(int amount, {String symbol = 'Rp'}) {
    final body = _plain.format(amount.abs()).trim();
    final sign = amount < 0 ? '-' : '';
    return '$sign$symbol $body';
  }

  /// Format tanpa simbol (untuk grafik/sumbu).
  static String compact(int amount) => format(amount, symbol: '');

  /// Format ringkas untuk kolom sempit: `Rp 1,5jt`, `Rp 125rb`, `Rp 1,2M`.
  static String abbrev(int amount, {String symbol = 'Rp'}) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000000) {
      return '$sign$symbol ${_oneDecimal(abs / 1000000000)}M';
    }
    if (abs >= 1000000) {
      return '$sign$symbol ${_oneDecimal(abs / 1000000)}jt';
    }
    if (abs >= 1000) {
      return '$sign$symbol ${_plain.format((abs / 1000).round()).trim()}rb';
    }
    return '$sign$symbol ${_plain.format(abs).trim()}';
  }

  static String _oneDecimal(double v) {
    var s = v.toStringAsFixed(1);
    if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
    return s.replaceAll('.', ',');
  }

  /// Format amount untuk ditampilkan di input (hanya digit & separator).
  static String forInput(String digits) {
    if (digits.isEmpty) return '';
    final value = int.tryParse(digits) ?? 0;
    return _plain.format(value).trim();
  }

  /// Parsing input user ("1.500.000") menjadi int.
  static int parseInput(String input) {
    final cleaned = input.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.isEmpty) return 0;
    return int.tryParse(cleaned) ?? 0;
  }
}
