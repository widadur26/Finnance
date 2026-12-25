import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/icons/app_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/format/currency_formatter.dart';
import '../../core/format/date_formatter.dart';
import '../../data/providers.dart';
import '../../domain/entities/transaction.dart';

/// Satu baris transaksi pada daftar (dashboard/riwayat).
class TransactionTile extends ConsumerWidget {
  const TransactionTile({
    required this.transaction,
    this.showDate = false,
    this.onTap,
    super.key,
  });

  final FinanceTransaction transaction;

  /// Tampilkan tanggal ringkas di baris kedua (untuk riwayat).
  final bool showDate;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final settings = ref.watch(settingsProvider).valueOrNull;
    final symbol = settings?.currencySymbol ?? 'Rp';

    final catMap = {
      for (final c in categories)
        if (c.id != null) c.id!: c,
    };
    final accMap = {
      for (final a in accounts)
        if (a.id != null) a.id!: a,
    };

    final tx = transaction;
    final category = tx.categoryId == null ? null : catMap[tx.categoryId];
    final account = accMap[tx.accountId];
    final toAccount = tx.toAccountId == null ? null : accMap[tx.toAccountId];

    final title =
        tx.note.isNotEmpty ? tx.note : (category?.name ?? tx.type.label);

    final subtitleParts = <String>[
      if (tx.note.isNotEmpty && category != null) category.name,
      if (account != null) account.name,
      if (toAccount != null) '→ ${toAccount.name}',
      if (showDate) DateFormatter.relativeDay(tx.occurredAt),
    ];
    final subtitle = subtitleParts.join(' · ');

    final (amountColor, amountText) = switch (tx.type) {
      TransactionType.income => (
          AppColors.income,
          '+${CurrencyFormatter.format(tx.amount, symbol: symbol)}',
        ),
      TransactionType.expense => (
          AppColors.expense,
          '-${CurrencyFormatter.format(tx.amount, symbol: symbol)}',
        ),
      TransactionType.transfer => (
          AppColors.transfer,
          CurrencyFormatter.format(tx.amount, symbol: symbol),
        ),
    };

    final accent = switch (tx.type) {
      TransactionType.income => AppColors.income,
      TransactionType.expense => AppColors.expense,
      TransactionType.transfer => AppColors.transfer,
    };
    final iconColor = category == null ? accent : Color(category.colorValue);
    final icon = tx.isTransfer
        ? AppIcons.of('transfer')
        : AppIcons.of(category?.iconKey);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle.isEmpty
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            amountText,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: amountColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            tx.isTransfer ? 'Transfer' : DateFormatter.time(tx.occurredAt),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
