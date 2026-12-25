import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/icons/app_icons.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/format/currency_formatter.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/account.dart';

/// Layar manajemen akun: daftar akun, saldo, aksi arsip/hapus.
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: accounts.isEmpty
          ? _EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Belum ada akun',
              subtitle: 'Tambah akun untuk mulai mencatat saldo.',
              onAdd: () => context.push('/kelola/akun/tambah'),
            )
          : ListView.builder(
              itemCount: accounts.length,
              itemBuilder: (context, index) {
                final account = accounts[index];
                return _AccountTile(account: account);
              },
            ),
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(settingsProvider).valueOrNull?.currencySymbol ?? 'Rp';
    final color = Color(account.colorValue);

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
          child: Icon(AppIcons.of(account.iconKey), size: 22, color: color),
        ),
      ),
      title: Text(
        account.name,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        '${account.type.label} · ${CurrencyFormatter.format(account.balance, symbol: symbol)}',
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (account.isArchived)
            const Icon(Icons.archive_rounded, size: 18, color: AppColors.textTertiary),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.edit_rounded, size: 20, color: AppColors.textTertiary),
            onPressed: () => context.push('/kelola/akun/${account.id}/edit'),
          ),
          if (!account.isArchived)
            IconButton(
              icon: const Icon(Icons.archive_rounded, size: 20, color: AppColors.expense),
              tooltip: 'Arsipkan',
              onPressed: () => _confirmArchive(context, ref, account),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmArchive(BuildContext context, WidgetRef ref, Account account) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arsipkan akun?'),
        content: Text(
          '${account.name} akan disembunyikan dari pemilihan transaksi. Data transaksi tetap tersimpan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Arsipkan', style: TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );
    if (ok == true && account.id != null) {
      await ref.read(accountRepositoryProvider).setArchived(account.id!, true);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Akun diarsipkan')),
        );
      }
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onAdd,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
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
              child: Icon(icon, size: 32, color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah Akun'),
            ),
          ],
        ),
      ),
    );
  }
}
