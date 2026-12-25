import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/icons/app_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/format/currency_formatter.dart';
import '../../core/format/date_formatter.dart';
import '../../data/providers.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';

/// Form tambah/edit transaksi: jenis, nominal, akun, kategori,
/// tanggal/waktu, dan catatan.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({this.transactionId, super.key});

  /// Null = transaksi baru; terisi = mode ubah.
  final int? transactionId;

  bool get isEditing => transactionId != null;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final TextEditingController _amountController =
      TextEditingController(text: '0');
  final TextEditingController _noteController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  int? _categoryId;
  int? _accountId;
  int? _toAccountId;
  DateTime _occurredAt = DateTime.now();
  String? _error;
  bool _loading = false;
  bool _initialized = false;
  bool _prefilled = false;
  bool _prefillStarted = false;

  /// Nama akun cadangan bila akun transaksi sudah diarsipkan
  /// (tidak ada dalam daftar akun aktif).
  String? _accountFallbackLabel;
  String? _toAccountFallbackLabel;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int get _amount => CurrencyFormatter.parseInput(_amountController.text);

  void _onAmountChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    final formatted = CurrencyFormatter.forInput(digits);
    _amountController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    if (_error != null) setState(() => _error = null);
  }

  /// Inisialisasi default saat data akun/kategori pertama tersedia,
  /// atau mengisi form dari transaksi yang akan diedit.
  void _initialize(List<Account> accounts, List<Category> categories) {
    if (_initialized) return;

    if (widget.isEditing) {
      // Penyimpanan data edit dilakukan terpisah (lihat _prefillFromDb).
      if (!_prefilled || accounts.isEmpty) return;
    } else {
      if (accounts.isEmpty) return;
      _accountId ??= accounts.first.id;
      _toAccountId ??=
          accounts.length > 1 ? accounts[1].id : accounts.first.id;
    }

    _ensureCategory(categories);
    // Tandai siap hanya jika kategori default sudah terpilih
    // (atau transaksi transfer yang tidak memerlukan kategori).
    if (_type == TransactionType.transfer || _categoryId != null) {
      _initialized = true;
    }
  }

  void _ensureCategory(List<Category> categories) {
    if (_type == TransactionType.transfer) {
      _categoryId = null;
      return;
    }
    final wanted = _type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;
    final available =
        categories.where((c) => c.type == wanted).toList(growable: false);
    final exists = available.any((c) => c.id == _categoryId);
    if (!exists) _categoryId = available.isEmpty ? null : available.first.id;
  }

  Future<void> _prefillFromDb() async {
    if (!widget.isEditing || _prefilled) return;
    final repo = ref.read(transactionRepositoryProvider);
    final tx = await repo.getTransaction(widget.transactionId!);
    if (!mounted) return;
    if (tx == null) {
      setState(() {
        _error = 'Transaksi tidak ditemukan.';
        _prefilled = true;
      });
      return;
    }

    final accountRepo = ref.read(accountRepositoryProvider);
    final source = await accountRepo.getAccount(tx.accountId);
    final destination = tx.toAccountId == null
        ? null
        : await accountRepo.getAccount(tx.toAccountId!);
    if (!mounted) return;

    setState(() {
      _type = tx.type;
      _amountController.text = CurrencyFormatter.forInput('${tx.amount}');
      _categoryId = tx.categoryId;
      _accountId = tx.accountId;
      _toAccountId = tx.toAccountId;
      _noteController.text = tx.note;
      _occurredAt = tx.occurredAt;
      _accountFallbackLabel = source?.name ?? 'Akun tersembunyi';
      _toAccountFallbackLabel = destination?.name;
      _prefilled = true;
      _initialized = false; // izinkan validasi kategori setelah prefill
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('id', 'ID'),
    );
    if (picked == null) return;
    setState(() {
      _occurredAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _occurredAt.hour,
        _occurredAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (picked == null) return;
    setState(() {
      _occurredAt = DateTime(
        _occurredAt.year,
        _occurredAt.month,
        _occurredAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _save() async {
    if (_loading) return;
    final accounts = ref.read(accountsProvider).valueOrNull ?? const [];
    final categories = ref.read(categoriesProvider).valueOrNull ?? const [];

    if (_amount <= 0) {
      setState(() => _error = 'Masukkan nominal lebih dari 0.');
      return;
    }
    if (_accountId == null) {
      setState(() => _error = 'Pilih akun terlebih dahulu.');
      return;
    }
    if (_type == TransactionType.transfer) {
      if (_toAccountId == null || _toAccountId == _accountId) {
        setState(() => _error = 'Pilih akun tujuan yang berbeda.');
        return;
      }
    } else if (_categoryId == null) {
      setState(() => _error = 'Pilih kategori terlebih dahulu.');
      return;
    }
    if (accounts.isEmpty || categories.isEmpty) {
      setState(() => _error = 'Data akun/kategori belum siap.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final repo = ref.read(transactionRepositoryProvider);
    try {
      if (widget.isEditing) {
        final existing = await repo.getTransaction(widget.transactionId!);
        if (existing == null) {
          throw StateError('Transaksi tidak ditemukan.');
        }
        await repo.updateTransaction(
          existing.copyWith(
            type: _type,
            amount: _amount,
            categoryId: _categoryId,
            clearCategory: _type == TransactionType.transfer,
            accountId: _accountId!,
            toAccountId: _toAccountId,
            clearToAccount: _type != TransactionType.transfer,
            note: _noteController.text.trim(),
            occurredAt: _occurredAt,
          ),
        );
      } else {
        await repo.insertTransaction(
          FinanceTransaction(
            type: _type,
            amount: _amount,
            categoryId:
                _type == TransactionType.transfer ? null : _categoryId,
            accountId: _accountId!,
            toAccountId:
                _type == TransactionType.transfer ? _toAccountId : null,
            note: _noteController.text.trim(),
            occurredAt: _occurredAt,
            createdAt: DateTime.now(),
          ),
        );
      }
      if (mounted) context.pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Gagal menyimpan transaksi. Coba lagi.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final symbol = settings.currencySymbol;
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];

    _initialize(accounts, categories);
    if (widget.isEditing && !_prefillStarted) {
      _prefillStarted = true;
      Future.microtask(_prefillFromDb);
    }

    final categoryType = _type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;
    final availableCategories = _type == TransactionType.transfer
        ? const <Category>[]
        : categories.where((c) => c.type == categoryType).toList(growable: false);

    final accent = switch (_type) {
      TransactionType.expense => AppColors.expense,
      TransactionType.income => AppColors.income,
      TransactionType.transfer => AppColors.transfer,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Ubah Transaksi' : 'Catat Transaksi'),
        actions: [
          if (widget.isEditing)
            IconButton(
              tooltip: 'Hapus transaksi',
              onPressed: _loading ? null : _confirmDelete,
              icon: const Icon(Icons.delete_outline_rounded),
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
          SegmentedButton<TransactionType>(
            showSelectedIcon: false,
            onSelectionChanged: (selection) {
              setState(() {
                _type = selection.first;
                _error = null;
                _ensureCategory(categories);
              });
            },
            segments: [
              for (final t in TransactionType.values)
                ButtonSegment(value: t, label: Text(t.label)),
            ],
            selected: {_type},
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _AmountField(
            controller: _amountController,
            symbol: symbol,
            accent: accent,
            onChanged: _onAmountChanged,
            presets: const [25000, 50000, 100000, 250000],
            onPreset: (value) {
              setState(() {
                _amountController.text = CurrencyFormatter.forInput('$value');
                _error = null;
              });
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_type == TransactionType.transfer) ...[
            Row(
              children: [
                Expanded(
                  child: _AccountDropdown(
                    label: 'Akun Sumber',
                    value: _accountId,
                    accounts: accounts,
                    fallbackLabel: _accountFallbackLabel,
                    onChanged: (v) => setState(() {
                      _accountId = v;
                      _error = null;
                    }),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _AccountDropdown(
                    label: 'Akun Tujuan',
                    value: _toAccountId,
                    accounts: accounts,
                    fallbackLabel: _toAccountFallbackLabel,
                    onChanged: (v) => setState(() {
                      _toAccountId = v;
                      _error = null;
                    }),
                  ),
                ),
              ],
            ),
          ] else
            _AccountDropdown(
              label: 'Akun',
              value: _accountId,
              accounts: accounts,
              fallbackLabel: _accountFallbackLabel,
              onChanged: (v) => setState(() {
                _accountId = v;
                _error = null;
              }),
            ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _PickerTile(
                  label: 'Tanggal',
                  value: DateFormatter.medium(_occurredAt),
                  icon: Icons.calendar_today_rounded,
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _PickerTile(
                  label: 'Waktu',
                  value: DateFormatter.time(_occurredAt),
                  icon: Icons.schedule_rounded,
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          if (_type != TransactionType.transfer) ...[
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Kategori',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (availableCategories.isEmpty)
              const Text(
                'Belum ada kategori untuk jenis ini.',
                style: TextStyle(fontSize: 13, color: AppColors.textTertiary),
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final cat in availableCategories)
                    _CategoryChip(
                      category: cat,
                      selected: cat.id == _categoryId,
                      onTap: () => setState(() {
                        _categoryId = cat.id;
                        _error = null;
                      }),
                    ),
                ],
              ),
          ],
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _noteController,
            maxLength: 80,
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
            decoration: const InputDecoration(
              counterText: '',
              hintText: 'Catatan atau deskripsi (opsional)',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.expense,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _loading ? null : _save,
            style: FilledButton.styleFrom(backgroundColor: accent),
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    widget.isEditing ? 'Simpan Perubahan' : 'Simpan Transaksi',
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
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
    if (confirmed != true || !mounted) return;

    await ref
        .read(transactionRepositoryProvider)
        .deleteTransaction(widget.transactionId!);
    if (mounted) context.pop();
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.symbol,
    required this.accent,
    required this.onChanged,
    required this.presets,
    required this.onPreset,
  });

  final TextEditingController controller;
  final String symbol;
  final Color accent;
  final ValueChanged<String> onChanged;
  final List<int> presets;
  final ValueChanged<int> onPreset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Text(
            'Nominal',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              prefixText: '$symbol ',
              prefixStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              for (final preset in presets)
                ActionChip(
                  label: Text(CurrencyFormatter.abbrev(preset)),
                  onPressed: () => onPreset(preset),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: AppColors.surfaceAlt,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountDropdown extends StatelessWidget {
  const _AccountDropdown({
    required this.label,
    required this.value,
    required this.accounts,
    required this.onChanged,
    this.fallbackLabel,
  });

  final String label;
  final int? value;
  final List<Account> accounts;
  final ValueChanged<int?> onChanged;

  /// Ditampilkan bila [value] tidak ada di [accounts] (akun diarsipkan).
  final String? fallbackLabel;

  @override
  Widget build(BuildContext context) {
    final valueInList =
        value != null && accounts.any((a) => a.id == value);

    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButton<int?>(
        value: value,
        isDense: true,
        underline: const SizedBox.shrink(),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        dropdownColor: AppColors.surface,
        items: [
          for (final a in accounts)
            DropdownMenuItem<int?>(
              value: a.id,
              child: Text(a.name, maxLines: 1),
            ),
          if (!valueInList && value != null)
            DropdownMenuItem<int?>(
              value: value,
              child: Text(fallbackLabel ?? 'Akun tersembunyi', maxLines: 1),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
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
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.colorValue);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        width: 76,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.of(category.iconKey),
              size: 18,
              color: selected ? Colors.white : color,
            ),
            const SizedBox(height: 4),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
