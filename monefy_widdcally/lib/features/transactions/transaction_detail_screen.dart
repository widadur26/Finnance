import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/icons/app_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/format/currency_formatter.dart';
import '../../core/format/date_formatter.dart';
import '../../data/providers.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/transaction.dart';

/// Detail transaksi: rincian lengkap + aksi ubah & hapus.
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({required this.transactionId, super.key});

  final int transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final symbol = settings.currencySymbol;
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final transactions =
        ref.watch(allTransactionsProvider).valueOrNull;

    if (transactions == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    FinanceTransaction? tx;
    for (final t in transactions) {
      if (t.id == transactionId) {
        tx = t;
        break;
      }
    }

    if (tx == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Transaksi')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Transaksi tidak ditemukan.',
                style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.tonal(
                onPressed: () => context.pop(),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    final categoryById = {
      for (final c in categories)
        if (c.id != null) c.id!: c,
    };
    final accountById = {
      for (final a in accounts)
        if (a.id != null) a.id!: a,
    };
    final category =
        tx.categoryId == null ? null : categoryById[tx.categoryId];
    final account = accountById[tx.accountId];
    final toAccount =
        tx.toAccountId == null ? null : accountById[tx.toAccountId];

    final accent = switch (tx.type) {
      TransactionType.income => AppColors.income,
      TransactionType.expense => AppColors.expense,
      TransactionType.transfer => AppColors.transfer,
    };
    final sign = switch (tx.type) {
      TransactionType.income => '+',
      TransactionType.expense => '-',
      TransactionType.transfer => '',
    };
    final iconColor = category == null ? accent : Color(category.colorValue);
    final icon = tx.isTransfer
        ? AppIcons.of('transfer')
        : AppIcons.of(category?.iconKey);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        actions: [
          IconButton(
            tooltip: 'Ubah transaksi',
            onPressed: () => context.push('/transaksi/edit/$transactionId'),
            icon: const Icon(Icons.edit_rounded),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 26, color: iconColor),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  tx.type.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$sign${CurrencyFormatter.format(tx.amount, symbol: symbol)}',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: accent,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  category?.name ?? (tx.isTransfer ? 'Transfer' : '-'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.account_balance_wallet_rounded,
                  label: tx.isTransfer ? 'Akun Sumber' : 'Akun',
                  value: account?.name ?? '-',
                ),
                if (tx.isTransfer && toAccount != null) ...[
                  const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                  _DetailRow(
                    icon: Icons.swap_horiz_rounded,
                    label: 'Akun Tujuan',
                    value: toAccount.name,
                  ),
                ],
                const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                _DetailRow(
                  icon: Icons.event_rounded,
                  label: 'Tanggal & Waktu',
                  value: DateFormatter.dateTime(tx.occurredAt),
                ),
                const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                _DetailRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Dicatat pada',
                  value: DateFormatter.dateTime(tx.createdAt),
                ),
                if (tx.note.isNotEmpty) ...[
                  const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'Catatan',
                    value: tx.note,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _confirmDelete(context, ref),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.expense,
                    side: const BorderSide(color: AppColors.expense),
                  ),
                  child: const Text('Hapus'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      context.push('/transaksi/edit/$transactionId'),
                  child: const Text('Ubah'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text(
          'Transaksi ini akan dihapus permanen. Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await ref.read(transactionRepositoryProvider).deleteTransaction(transactionId);
    if (context.mounted) context.pop();
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
