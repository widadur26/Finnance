import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/format/currency_formatter.dart';
import '../../core/format/date_formatter.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/finance_summary.dart';
import '../../domain/entities/transaction.dart';

/// Ekspor laporan keuangan ke CSV dan PDF.
///
/// File ditulis ke folder sementara perangkat; pengguna membagikannya
/// melalui share sheet iOS. Tidak ada data yang dikirim ke server.
class ExportService {
  /// Ekspor daftar transaksi ke CSV, mengembalikan path file.
  Future<String> exportTransactionsCsv({
    required List<FinanceTransaction> transactions,
    required List<Category> categories,
    required List<Account> accounts,
  }) async {
    final categoryById = {for (final c in categories) c.id: c};
    final accountById = {for (final a in accounts) a.id: a};

    final rows = <List<String>>[
      [
        'Tanggal',
        'Waktu',
        'Jenis',
        'Kategori',
        'Akun',
        'Akun Tujuan',
        'Nominal',
        'Catatan',
      ],
      for (final tx in transactions)
        [
          DateFormatter.isoDate(tx.occurredAt),
          DateFormatter.time(tx.occurredAt),
          tx.type.label,
          tx.categoryId != null
              ? (categoryById[tx.categoryId]?.name ?? '-')
              : '-',
          accountById[tx.accountId]?.name ?? '-',
          tx.toAccountId != null
              ? (accountById[tx.toAccountId]?.name ?? '-')
              : '-',
          tx.amount.toString(),
          tx.note,
        ],
    ];

    final csv = const ListToCsvConverter().convert(rows);
    final file = await _tempFile('monefy_transaksi_${_stamp()}.csv');
    await file.writeAsString(csv, flush: true);
    return file.path;
  }

  /// Ekspor laporan periode ke PDF, mengembalikan path file.
  Future<String> exportPeriodPdf({
    required String periodLabel,
    required String currencySymbol,
    required int totalBalance,
    required PeriodSummary summary,
    required List<CategoryTotal> expenseTotals,
    required List<FinanceTransaction> transactions,
    required List<Category> categories,
    required List<Account> accounts,
  }) async {
    final categoryById = {for (final c in categories) c.id: c};
    final accountById = {for (final a in accounts) a.id: a};
    final doc = pw.Document();

    String money(int v) => CurrencyFormatter.format(v, symbol: currencySymbol);

    const blue = PdfColor.fromInt(0xFF007AFF);
    const textDark = PdfColor.fromInt(0xFF111827);
    const textMuted = PdfColor.fromInt(0xFF6B7280);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Monefy WiddCally',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: blue,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Laporan Keuangan — $periodLabel',
                    style: const pw.TextStyle(
                      fontSize: 11,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
              pw.Text(
                'Dicetak ${DateFormatter.full(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 9, color: textMuted),
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: const PdfColor.fromInt(0xFFE5E7EB)),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
                color: textMuted,
              ),
              cellStyle: const pw.TextStyle(fontSize: 11, color: textDark),
              headerAlignment: pw.Alignment.centerLeft,
              cellAlignment: pw.Alignment.centerLeft,
              headers: [
                'Saldo Total',
                'Pemasukan',
                'Pengeluaran',
                'Selisih',
              ],
              data: [
                [
                  money(totalBalance),
                  money(summary.income),
                  money(summary.expense),
                  money(summary.net),
                ],
              ],
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
              },
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Pengeluaran per Kategori',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: textDark,
            ),
          ),
          pw.SizedBox(height: 8),
          if (expenseTotals.isEmpty)
            pw.Text(
              'Tidak ada pengeluaran pada periode ini.',
              style: const pw.TextStyle(fontSize: 10, color: textMuted),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
                color: textMuted,
              ),
              cellStyle: const pw.TextStyle(fontSize: 10, color: textDark),
              headers: ['Kategori', 'Total', 'Porsi'],
              data: [
                for (final t in expenseTotals)
                  [
                    t.category.name,
                    money(t.total),
                    '${t.percent.toStringAsFixed(1)}%',
                  ],
              ],
            ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Rincian Transaksi',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: textDark,
            ),
          ),
          pw.SizedBox(height: 8),
          if (transactions.isEmpty)
            pw.Text(
              'Tidak ada transaksi pada periode ini.',
              style: const pw.TextStyle(fontSize: 10, color: textMuted),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 9,
                color: textMuted,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9, color: textDark),
              headers: ['Tanggal', 'Jenis', 'Kategori', 'Akun', 'Nominal'],
              data: [
                for (final tx in transactions)
                  [
                    DateFormatter.isoDate(tx.occurredAt),
                    tx.type.label,
                    tx.categoryId != null
                        ? (categoryById[tx.categoryId]?.name ?? '-')
                        : 'Transfer',
                    accountById[tx.accountId]?.name ?? '-',
                    '${tx.type == TransactionType.income ? '+' : tx.type == TransactionType.expense ? '-' : ''}${money(tx.amount)}',
                  ],
              ],
            ),
          pw.SizedBox(height: 24),
          pw.Container(
            padding: const pw.EdgeInsets.only(top: 8),
            decoration: const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: PdfColor.fromInt(0xFFE5E7EB))),
            ),
            child: pw.Text(
              'Dibuat oleh Monefy WiddCally — data disimpan lokal di perangkat Anda.',
              style: const pw.TextStyle(fontSize: 8, color: textMuted),
            ),
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    final file = await _tempFile('monefy_laporan_${_stamp()}.pdf');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<File> _tempFile(String name) async {
    final dir = await getTemporaryDirectory();
    return File('${dir.path}${Platform.pathSeparator}$name');
  }

  String _stamp() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}';
  }
}
