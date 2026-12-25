/// Periode laporan: Hari, Minggu, Bulan, Tahun.
enum PeriodMode { day, week, month, year }

extension PeriodModeX on PeriodMode {
  String get label => switch (this) {
        PeriodMode.day => 'Hari',
        PeriodMode.week => 'Minggu',
        PeriodMode.month => 'Bulan',
        PeriodMode.year => 'Tahun',
      };
}

/// Hasil resolusi rentang waktu sebuah periode.
class PeriodRange {
  const PeriodRange({
    required this.mode,
    required this.anchor,
    required this.start,
    required this.end,
    required this.label,
  });

  final PeriodMode mode;
  final DateTime anchor;
  final DateTime start;

  /// Batas akhir (eksklusif).
  final DateTime end;
  final String label;

  bool contains(DateTime d) =>
      !d.isBefore(start) && d.isBefore(end);
}

/// Utilitas perhitungan rentang periode bergaya Indonesia
/// (minggu dimulai Senin).
class PeriodResolver {
  PeriodResolver._();

  static DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

  static PeriodRange resolve(PeriodMode mode, DateTime anchor) {
    final day = _date(anchor);
    switch (mode) {
      case PeriodMode.day:
        return PeriodRange(
          mode: mode,
          anchor: anchor,
          start: day,
          end: day.add(const Duration(days: 1)),
          label: _formatDay(day),
        );
      case PeriodMode.week:
        final start = day.subtract(Duration(days: day.weekday - 1));
        final end = start.add(const Duration(days: 7));
        return PeriodRange(
          mode: mode,
          anchor: anchor,
          start: start,
          end: end,
          label: _formatWeek(start, end),
        );
      case PeriodMode.month:
        final start = DateTime(day.year, day.month);
        final end = DateTime(day.year, day.month + 1);
        return PeriodRange(
          mode: mode,
          anchor: anchor,
          start: start,
          end: end,
          label: _formatMonth(start),
        );
      case PeriodMode.year:
        final start = DateTime(day.year);
        final end = DateTime(day.year + 1);
        return PeriodRange(
          mode: mode,
          anchor: anchor,
          start: start,
          end: end,
          label: '${day.year}',
        );
    }
  }

  /// Geser periode ke sebelumnya/berikutnya.
  static PeriodRange shift(PeriodMode mode, DateTime anchor, int delta) {
    final day = _date(anchor);
    switch (mode) {
      case PeriodMode.day:
        return resolve(mode, day.add(Duration(days: delta)));
      case PeriodMode.week:
        return resolve(mode, day.add(Duration(days: 7 * delta)));
      case PeriodMode.month:
        return resolve(mode, DateTime(day.year, day.month + delta, day.day));
      case PeriodMode.year:
        return resolve(mode, DateTime(day.year + delta, day.month, day.day));
    }
  }

  static String _formatDay(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  static String _formatWeek(DateTime start, DateTime end) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    if (start.month == end.month) {
      return '${start.day}\u2013${end.day} ${months[start.month - 1]} ${start.year}';
    }
    return '${start.day} ${months[start.month - 1]}\u2013${end.day} ${months[end.month - 1]} ${end.year}';
  }

  static String _formatMonth(DateTime d) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${months[d.month - 1]} ${d.year}';
  }

  static String monthName(int month) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return months[month - 1];
  }
}
