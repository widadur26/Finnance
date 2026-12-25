import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/icons/app_icons.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/format/currency_formatter.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/budget.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/usecases/budget_calculator.dart';

/// Layar manajemen anggaran bulanan.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final symbol = settings.currencySymbol;
    final budgets = ref.watch(budgetsProvider).valueOrNull ?? const [];
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final transactions =
        ref.watch(allTransactionsProvider).valueOrNull ?? const [];

    final now = DateTime.now();
    final month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final monthBudgets = budgets.where((b) => b.month == month).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Anggaran Bulanan')),
      body: monthBudgets.isEmpty
          ? _EmptyState(
              onAdd: () => context.push('/kelola/anggaran/tambah'),
            )
          : ListView.builder(
              itemCount: monthBudgets.length,
              itemBuilder: (context, index) {
                final budget = monthBudgets[index];
                final category =
                    categories.firstWhere((c) => c.id == budget.categoryId);
                final spentByCat = <int, int>{};
                for (final tx in transactions) {
                  if (tx.type != TransactionType.expense) continue;
                  final txMonth =
                      '${tx.occurredAt.year}-${tx.occurredAt.month.toString().padLeft(2, '0')}';
                  if (txMonth != month) continue;
                  spentByCat[tx.categoryId ?? -1] =
                      (spentByCat[tx.categoryId ?? -1] ?? 0) + tx.amount;
                }
                final spent = spentByCat[budget.categoryId] ?? 0;
                return _BudgetTile(
                  category: category,
                  limit: budget.limitAmount,
                  spent: spent,
                  symbol: symbol,
                  onEdit: () => context.push('/kelola/anggaran/${budget.id}/edit'),
                  onDelete: budget.id != null
                      ? () => _confirmDelete(context, ref, budget.id!)
                      : null,
                );
              },
            ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus anggaran?'),
        content: const Text('Anggaran ini akan dihapus dari daftar bulanan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(budgetRepositoryProvider).deleteBudget(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anggaran dihapus')),
        );
      }
    }
  }
}

class _BudgetTile extends ConsumerWidget {
  const _BudgetTile({
    required this.category,
    required this.limit,
    required this.spent,
    required this.symbol,
    required this.onEdit,
    required this.onDelete,
  });

  final Category category;
  final int limit;
  final int spent;
  final String symbol;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  double get usage => limit <= 0 ? 0 : spent / limit;
  bool get isExceeded => spent > limit;
  bool get isNearLimit => !isExceeded && limit > 0 && usage >= 0.8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(category.colorValue);
    final remaining = limit - spent;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Center(
          child: Icon(AppIcons.of(category.iconKey), size: 22, color: color),
        ),
      ),
      title: Text(
        category.name,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          LinearProgressIndicator(
            value: usage.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppColors.border,
            color: isExceeded
                ? AppColors.expense
                : isNearLimit
                    ? AppColors.warning
                    : AppColors.primary,
          ),
          const SizedBox(height: 6),
          Text(
            '${CurrencyFormatter.format(spent, symbol: symbol)} / ${CurrencyFormatter.format(limit, symbol: symbol)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (remaining < 0)
            Text(
              'Melebihi batas ${CurrencyFormatter.format(-remaining, symbol: symbol)}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.expense,
              ),
            )
          else if (isNearLimit)
            Text(
              'Mendekati batas anggaran',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.warning,
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_rounded, size: 20, color: AppColors.textTertiary),
            onPressed: onEdit,
          ),
          if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.expense),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.account_balance_rounded, size: 32, color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Belum ada anggaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Buat anggaran bulanan untuk melacak pengeluaran per kategori.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Buat Anggaran'),
            ),
          ],
        ),
      ),
    );
  }
}
