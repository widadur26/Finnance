import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/icons/app_icons.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/account.dart';

/// Form tambah atau edit akun.
class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({this.accountId, super.key});

  final int? accountId;

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();

  AccountType _selectedType = AccountType.cash;
  int _selectedColor = AppColors.categoryPalette.first.value;
  String _selectedIconKey = 'wallet';

  bool _isLoading = false;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.accountId != null;
    if (_isEdit) {
      _loadAccount();
    }
  }

  Future<void> _loadAccount() async {
    if (widget.accountId == null) return;
    setState(() => _isLoading = true);
    try {
      final account = await ref.read(accountRepositoryProvider).getAccount(widget.accountId!);
      if (account == null) {
        if (mounted) context.pop();
        return;
      }
      _nameController.text = account.name;
      _balanceController.text = account.initialBalance.toString();
      _selectedType = account.type;
      _selectedColor = account.colorValue;
      _selectedIconKey = account.iconKey;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final account = Account(
        id: widget.accountId,
        name: _nameController.text.trim(),
        type: _selectedType,
        initialBalance: int.tryParse(_balanceController.text) ?? 0,
        colorValue: _selectedColor,
        iconKey: _selectedIconKey,
        isArchived: false,
        createdAt: DateTime.now(),
      );
      if (_isEdit) {
        await ref.read(accountRepositoryProvider).updateAccount(account);
      } else {
        await ref.read(accountRepositoryProvider).insertAccount(account);
      }
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Akun' : 'Tambah Akun'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama akun',
                hintText: 'Contoh: Tunai, BCA, OVO',
                prefixIcon: Icon(Icons.account_balance_wallet_rounded),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Nama wajib diisi';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Jenis akun',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final type in AccountType.values)
                  FilterChip(
                    selected: _selectedType == type,
                    onSelected: (v) => setState(() => _selectedType = type),
                    label: Text(type.label),
                    avatar: Icon(AppIcons.of(type.iconKey), size: 16),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _balanceController,
              decoration: const InputDecoration(
                labelText: 'Saldo awal (Rp)',
                hintText: '0',
                prefixIcon: Icon(Icons.attach_money_rounded),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Saldo awal wajib diisi';
                if (int.tryParse(v) == null) return 'Masukkan angka';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Warna',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final color in AppColors.categoryPalette)
                  GestureDetector(
                    onTap: () => setState(() => _selectedColor = color.value),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(color.value),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedColor == color.value
                              ? AppColors.primary
                              : AppColors.border,
                          width: _selectedColor == color.value ? 2 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Ikon',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final key in ['wallet', 'cash', 'bank', 'savings'])
                  GestureDetector(
                    onTap: () => setState(() => _selectedIconKey = key),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: (_selectedIconKey == key
                                ? AppColors.primary
                                : AppColors.surfaceAlt)
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        border: Border.all(
                          color: _selectedIconKey == key
                              ? AppColors.primary
                              : AppColors.border,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Icon(AppIcons.of(key), size: 20),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _isLoading ? null : _save,
                child: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Akun'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
