import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monefy_widdcally/app/monefy_app.dart';
import 'package:monefy_widdcally/core/format/currency_formatter.dart';
import 'package:monefy_widdcally/data/db/database.dart';
import 'package:monefy_widdcally/data/providers.dart';
import 'package:monefy_widdcally/domain/usecases/period_resolver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CurrencyFormatter', () {
    test('format rupiah dasar', () {
      expect(CurrencyFormatter.format(1500000), 'Rp 1.500.000');
      expect(CurrencyFormatter.format(-5000), '-Rp 5.000');
      expect(CurrencyFormatter.format(0), 'Rp 0');
    });

    test('abbrev ringkas', () {
      expect(CurrencyFormatter.abbrev(1500000), 'Rp 1,5jt');
      expect(CurrencyFormatter.abbrev(125000), 'Rp 125rb');
      expect(CurrencyFormatter.abbrev(2000000000), 'Rp 2M');
      expect(CurrencyFormatter.abbrev(500), 'Rp 500');
    });

    test('parseInput', () {
      expect(CurrencyFormatter.parseInput('Rp 1.500.000'), 1500000);
      expect(CurrencyFormatter.parseInput(''), 0);
    });
  });

  group('PeriodResolver', () {
    test('rentang bulan', () {
      final range =
          PeriodResolver.resolve(PeriodMode.month, DateTime(2026, 12, 24));
      expect(range.start, DateTime(2026, 12, 1));
      expect(range.end, DateTime(2027, 1, 1));
      expect(range.label, 'Desember 2026');
    });

    test('geser periode', () {
      final prev =
          PeriodResolver.shift(PeriodMode.month, DateTime(2026, 12, 24), -1);
      expect(prev.start, DateTime(2026, 11, 1));
      final next =
          PeriodResolver.shift(PeriodMode.year, DateTime(2026, 1, 1), 1);
      expect(next.start, DateTime(2027, 1, 1));
    });

    test('minggu dimulai Senin', () {
      // 24 Des 2026 adalah Kamis; Senin terdekat = 21 Des 2026.
      final range =
          PeriodResolver.resolve(PeriodMode.week, DateTime(2026, 12, 24));
      expect(range.start, DateTime(2026, 12, 21));
      expect(range.end, DateTime(2026, 12, 28));
    });
  });

  testWidgets('aplikasi boots dan menampilkan dashboard', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MonefyApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Monefy WiddCally'), findsWidgets);
    expect(find.text('Total Saldo Keseluruhan'), findsOneWidget);
    expect(find.text('Transaksi Terbaru'), findsOneWidget);

    // Navigasi ke tab Riwayat.
    await tester.tap(find.text('Riwayat'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Riwayat'), findsWidgets);
  });
}
