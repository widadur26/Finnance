import 'package:intl/intl.dart';

/// Format tanggal & waktu gaya Indonesia.
class DateFormatter {
  DateFormatter._();

  static String full(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);

  static String medium(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);

  static String dayLabel(DateTime d) => DateFormat('EEEE, d MMM yyyy', 'id_ID').format(d);

  static String shortDay(DateTime d) => DateFormat('EEE, d MMM', 'id_ID').format(d);

  static String time(DateTime d) => DateFormat('HH.mm', 'id_ID').format(d);

  static String dateTime(DateTime d) =>
      DateFormat('d MMM yyyy, HH.mm', 'id_ID').format(d);

  /// "Hari ini" / "Kemarin" / tanggal biasa.
  static String relativeDay(DateTime d, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final target = DateTime(d.year, d.month, d.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    if (diff == -1) return 'Besok';
    return dayLabel(d);
  }

  static String monthYear(DateTime d) =>
      DateFormat('MMMM yyyy', 'id_ID').format(d);

  static String monthShort(DateTime d) =>
      DateFormat('MMM', 'id_ID').format(d);

  static String monthName(int month) =>
      DateFormat('MMMM', 'id_ID').format(DateTime(2024, month));

  static String year(DateTime d) => DateFormat('yyyy', 'id_ID').format(d);

  static String isoDate(DateTime d) =>
      DateFormat('yyyy-MM-dd').format(d);

  static String isoDateTime(DateTime d) => DateFormat('yyyy-MM-dd HH:mm').format(d);
}
