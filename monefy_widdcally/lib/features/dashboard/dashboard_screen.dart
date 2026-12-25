import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/motion/premium_motion.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/format/currency_formatter.dart';
import '../../data/providers.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/summary_calculator.dart';
import '../common/period_filter.dart';
import '../common/transaction_tile.dart';

/// Tab Ringkasan: saldo total, ringkasan periode, transaksi terbaru.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final symbol = settings.currencySymbol;
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final transactions =
        ref.watch(allTransactionsProvider).valueOrNull ?? const [];
    final range = ref.watch(periodRangeProvider);

    final summary = const SummaryCalculator()
        .summarize(transactions, range.start, range.end);
    final netWorth = accounts.fold<int>(0, (sum, a) => sum + a.balance);

    final recent = transactions
        .where((t) => range.contains(t.occurredAt))
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final recentTop = recent.take(6).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Dompetku', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            Text('Halo, Widad', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: () => context.go('/kelola'),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          96,
        ),
        children: [
          PremiumReveal(
            child: _BalanceCard(
              netWorth: netWorth,
              accountCount: accounts.length,
              income: summary.income,
              expense: summary.expense,
              net: summary.net,
              symbol: symbol,
              onManage: () => context.go('/kelola'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const PremiumReveal(
            delay: Duration(milliseconds: 100),
            child: _QuickActions(),
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumReveal(
            delay: const Duration(milliseconds: 180),
            child: _RecentSection(
              transactions: recentTop,
              totalInPeriod: recent.length,
              onSeeAll: () => context.go('/riwayat'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/transaksi/baru'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Catat'),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = <(String, IconData, String)>[
      ('Pemasukan', Icons.arrow_downward_rounded, '/transaksi/baru'),
      ('Pengeluaran', Icons.arrow_upward_rounded, '/transaksi/baru'),
      ('Transfer', Icons.swap_horiz_rounded, '/transaksi/baru'),
      ('Target', Icons.track_changes_rounded, '/kelola'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: actions.map((action) {
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push(action.$3),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEDF5FF),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(action.$2, size: 19, color: AppColors.primary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      action.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.netWorth,
    required this.accountCount,
    required this.income,
    required this.expense,
    required this.net,
    required this.symbol,
    required this.onManage,
  });

  final int netWorth;
  final int accountCount;
  final int income;
  final int expense;
  final int net;
  final String symbol;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: const Color(0xFF0F74D6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Saldo',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFFE0EEFF),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormatter.format(netWorth, symbol: symbol),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$accountCount akun aktif',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFE0EEFF),
                ),
              ),
              const Text(
                ' · ',
                style: TextStyle(fontSize: 12, color: Color(0xFFE0EEFF)),
              ),
              GestureDetector(
                onTap: onManage,
                child: const Text(
                  'Kelola akun & kategori',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  label: 'Pemasukan',
                  value: CurrencyFormatter.abbrev(income, symbol: symbol),
                  color: Colors.white,
                ),
              ),
              Expanded(
                child: _Metric(
                  label: 'Pengeluaran',
                  value: CurrencyFormatter.abbrev(expense, symbol: symbol),
                  color: Colors.white,
                ),
              ),
              Expanded(
                child: _Metric(
                  label: 'Selisih Bersih',
                  value: CurrencyFormatter.abbrev(net, symbol: symbol),
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFE0EEFF),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentSection extends StatelessWidget {
  const _RecentSection({
    required this.transactions,
    required this.totalInPeriod,
    required this.onSeeAll,
  });

  final List<FinanceTransaction> transactions;
  final int totalInPeriod;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transaksi Terbaru',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (transactions.isNotEmpty)
                GestureDetector(
                  onTap: onSeeAll,
                  child: const Text(
                    'Lihat semua',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (transactions.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'Belum ada transaksi di periode ini.\nKetuk "Catat" untuk memulai.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < transactions.length; i++) ...[
                  if (i > 0)
                    const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                  TransactionTile(
                    transaction: transactions[i],
                    onTap: () =>
                        context.push('/transaksi/${transactions[i].id}'),
                  ),
                ],
              ],
            ),
          ),
        if (totalInPeriod > transactions.length)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: GestureDetector(
              onTap: onSeeAll,
              child: Text(
                'Lihat ${totalInPeriod - transactions.length} transaksi lainnya',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
