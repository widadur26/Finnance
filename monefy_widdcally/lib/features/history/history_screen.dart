import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/format/currency_formatter.dart';
import '../../core/format/date_formatter.dart';
import '../../data/providers.dart';
import '../../data/services/export_service.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../common/period_filter.dart';
import '../common/period_selector_bar.dart';
import '../common/transaction_tile.dart';

/// Filter jenis transaksi pada tab Riwayat.
enum _TypeFilter { all, expense, income, transfer }

extension on _TypeFilter {
  String get label => switch (this) {
        _TypeFilter.all => 'Semua',
        _TypeFilter.expense => 'Pengeluaran',
        _TypeFilter.income => 'Pemasukan',
        _TypeFilter.transfer => 'Transfer',
      };
}

/// Tab Riwayat: daftar transaksi per periode dengan pencarian,
/// filter jenis/akun, ringkasan, dan ekspor CSV.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _TypeFilter _typeFilter = _TypeFilter.all;
  int? _accountId;
  bool _exporting = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportCsv(
    List<FinanceTransaction> transactions,
    List<Category> categories,
    List<Account> accounts,
  ) async {
    if (_exporting || transactions.isEmpty) return;
    setState(() => _exporting = true);
    try {
      final path = await ExportService().exportTransactionsCsv(
        transactions: transactions,
        categories: categories,
        accounts: accounts,
      );
      await Share.shareXFiles(
        [XFile(path)],
        subject: 'Ekspor transaksi Monefy WiddCally',
        text: 'Berikut daftar transaksi Anda.',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengekspor transaksi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final symbol = settings.currencySymbol;
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final transactions =
        ref.watch(allTransactionsProvider).valueOrNull ?? const [];
    final range = ref.watch(periodRangeProvider);

    final q = _query.trim().toLowerCase();
    final categoryById = {
      for (final c in categories)
        if (c.id != null) c.id!: c,
    };
    final accountById = {
      for (final a in accounts)
        if (a.id != null) a.id!: a,
    };

    final filtered = transactions.where((tx) {
      if (!range.contains(tx.occurredAt)) return false;
      if (_typeFilter != _TypeFilter.all && tx.type.name != _typeFilter.name) {
        return false;
      }
      if (_accountId != null &&
          tx.accountId != _accountId &&
          tx.toAccountId != _accountId) {
        return false;
      }
      if (q.isEmpty) return true;
      final catName =
          (categoryById[tx.categoryId]?.name ?? '').toLowerCase();
      final accountName = (accountById[tx.accountId]?.name ?? '').toLowerCase();
      final toName = (accountById[tx.toAccountId]?.name ?? '').toLowerCase();
      return tx.note.toLowerCase().contains(q) ||
          catName.contains(q) ||
          accountName.contains(q) ||
          toName.contains(q);
    }).toList();

    var income = 0;
    var expense = 0;
    for (final tx in filtered) {
      if (tx.type == TransactionType.income) income += tx.amount;
      if (tx.type == TransactionType.expense) expense += tx.amount;
    }
    final net = income - expense;

    // Kelompokkan per hari (daftar sudah urut terbaru di atas).
    final groups = <String, List<FinanceTransaction>>{};
    final groupDates = <String, DateTime>{};
    for (final tx in filtered) {
      final key = DateFormatter.isoDate(tx.occurredAt);
      (groups[key] ??= []).add(tx);
      groupDates[key] ??= tx.occurredAt;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat'),
        actions: [
          IconButton(
            tooltip: 'Ekspor CSV',
            onPressed: filtered.isEmpty || _exporting
                ? null
                : () => _exportCsv(filtered, categories, accounts),
            icon: _exporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share_rounded),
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
          const PeriodSelectorBar(),
          const SizedBox(height: AppSpacing.lg),
          _FilterCard(
            query: _query,
            searchController: _searchController,
            typeFilter: _typeFilter,
            accountId: _accountId,
            accounts: accounts,
            count: filtered.length,
            periodLabel: range.label,
            onQueryChanged: (v) => setState(() => _query = v),
            onTypeChanged: (v) => setState(() => _typeFilter = v),
            onAccountChanged: (v) => setState(() => _accountId = v),
          ),
          const SizedBox(height: AppSpacing.md),
          _SummaryStrip(
            income: income,
            expense: expense,
            net: net,
            symbol: symbol,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (filtered.isEmpty)
            const _EmptyState()
          else
            for (final entry in groups.entries) ...[
              _DayHeader(
                label: DateFormatter.relativeDay(groupDates[entry.key]!),
                transactions: entry.value,
                symbol: symbol,
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < entry.value.length; i++) ...[
                      if (i > 0)
                        const Divider(
                          indent: AppSpacing.lg,
                          endIndent: AppSpacing.lg,
                        ),
                      TransactionTile(
                        transaction: entry.value[i],
                        onTap: () => context
                            .push('/transaksi/${entry.value[i].id}'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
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

class _FilterCard extends StatelessWidget {
  const _FilterCard({
    required this.query,
    required this.searchController,
    required this.typeFilter,
    required this.accountId,
    required this.accounts,
    required this.count,
    required this.periodLabel,
    required this.onQueryChanged,
    required this.onTypeChanged,
    required this.onAccountChanged,
  });

  final String query;
  final TextEditingController searchController;
  final _TypeFilter typeFilter;
  final int? accountId;
  final List<Account> accounts;
  final int count;
  final String periodLabel;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<_TypeFilter> onTypeChanged;
  final ValueChanged<int?> onAccountChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Riwayat Transaksi',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$periodLabel · $count catatan',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Cari catatan, kategori, atau akun...',
              hintStyle: const TextStyle(fontSize: 14),
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        searchController.clear();
                        onQueryChanged('');
                      },
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Akun',
              prefixIcon:
                  Icon(Icons.account_balance_wallet_rounded, size: 20),
            ),
            child: DropdownButton<int?>(
              value: accountId,
              isDense: true,
              underline: const SizedBox.shrink(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              dropdownColor: AppColors.surface,
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Semua Akun'),
                ),
                for (final a in accounts)
                  DropdownMenuItem<int?>(
                    value: a.id,
                    child: Text(a.name, maxLines: 1),
                  ),
              ],
              onChanged: onAccountChanged,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in _TypeFilter.values) ...[
                  if (filter != _TypeFilter.all) const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: Text(filter.label),
                    selected: typeFilter == filter,
                    onSelected: (_) => onTypeChanged(filter),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: typeFilter == filter
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: typeFilter == filter
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({
    required this.income,
    required this.expense,
    required this.net,
    required this.symbol,
  });

  final int income;
  final int expense;
  final int net;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StripItem(
              label: 'Masuk',
              value: '+${CurrencyFormatter.abbrev(income, symbol: symbol)}',
              color: AppColors.income,
            ),
          ),
          Expanded(
            child: _StripItem(
              label: 'Keluar',
              value: '-${CurrencyFormatter.abbrev(expense, symbol: symbol)}',
              color: AppColors.expense,
            ),
          ),
          Expanded(
            child: _StripItem(
              label: 'Selisih',
              value:
                  '${net >= 0 ? '+' : ''}${CurrencyFormatter.abbrev(net, symbol: symbol)}',
              color: net >= 0 ? AppColors.textPrimary : AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }
}

class _StripItem extends StatelessWidget {
  const _StripItem({
    required this.label,
    required this.color,
    this.value,
  });

  final String label;
  final String? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value ?? '',
            style: TextStyle(
              fontSize: 14,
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

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.label,
    required this.transactions,
    required this.symbol,
  });

  final String label;
  final List<FinanceTransaction> transactions;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    var expense = 0;
    for (final tx in transactions) {
      if (tx.type == TransactionType.expense) expense += tx.amount;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          if (expense > 0)
            Text(
              '-${CurrencyFormatter.abbrev(expense, symbol: symbol)}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.expense,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'Tidak ada transaksi yang cocok\n dengan pencarian atau filter.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          height: 1.5,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
