import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/icons/app_icons.dart';
import '../../../app/icons/app_icons.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/format/currency_formatter.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/budget.dart';
import '../../../domain/entities/category.dart';

/// Form buat atau edit anggaran bulanan.
class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({this.budgetId, super.key});

  final int? budgetId;

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _limitController = TextEditingController();

  int _selectedCategoryId = -1;
  String _selectedMonth = Budget.monthOf(DateTime.now());
  int _selectedColor = AppColors.categoryPalette.first.value;

  bool _isLoading = false;
  bool _isEdit = false;

  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.budgetId != null;
    if (_isEdit) {
      _loadBudget();
    } else {
      _loadCategories();
    }
  }

  Future<void> _loadBudget() async {
    if (widget.budgetId == null) return;
    setState(() => _isLoading = true);
    try {
      final budgets = await ref.read(budgetRepositoryProvider).getBudgets();
      final budget = budgets.firstWhere((b) => b.id == widget.budgetId, orElse: () => throw Exception('Tidak ditemukan'));
      _selectedCategoryId = budget.categoryId;
      _selectedMonth = budget.month;
      _limitController.text = budget.limitAmount.toString();
      _loadCategories();
    } catch (_) {
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCategories() async {
    final cats = await ref.read(categoryRepositoryProvider).getCategories();
    if (mounted) setState(() => _categories = cats);
    if (_selectedCategoryId == -1 && _categories.isNotEmpty) {
      setState(() => _selectedCategoryId = _categories.first.id ?? -1);
      _selectedColor = _categories.first.colorValue;
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == -1) return;
    setState(() => _isLoading = true);
    try {
      final budget = Budget(
        id: widget.budgetId,
        categoryId: _selectedCategoryId,
        month: _selectedMonth,
        limitAmount: int.tryParse(_limitController.text) ?? 0,
        createdAt: DateTime.now(),
      );
      await ref.read(budgetRepositoryProvider).saveBudget(budget);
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

    final category = _categories.firstWhere(
      (c) => c.id == _selectedCategoryId,
      orElse: () => _categories.isNotEmpty
          ? _categories.first
          : Category(id: -1, name: '-', type: CategoryType.expense, colorValue: 0xFF007AFF, iconKey: 'other', createdAt: DateTime.now()),
    );
    final color = Color(category.colorValue);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Anggaran' : 'Buat Anggaran')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const Text(
              'Kategori',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<int>(
              value: _selectedCategoryId == -1 ? null : _selectedCategoryId,
              items: [
                for (final c in _categories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) {
                setState(() {
                  _selectedCategoryId = v ?? -1;
                  final cat = _categories.firstWhere((c) => c.id == v);
                  _selectedColor = cat.colorValue;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Pilih kategori',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null ? 'Kategori wajib dipilih' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Bulan',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<String>(
              value: _selectedMonth,
              items: [
                for (int i = -2; i <= 2; i++)
                  DropdownMenuItem(
                    value: _monthLabel(DateTime.now().add(Duration(days: 30 * i))),
                    child: Text(_monthLabel(DateTime.now().add(Duration(days: 30 * i)))),
                  ),
              ],
              onChanged: (v) => setState(() => _selectedMonth = v!),
              decoration: const InputDecoration(
                labelText: 'Pilih bulan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _limitController,
              decoration: InputDecoration(
                labelText: 'Batas pengeluaran',
                prefixText: 'Rp ',
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Nominal wajib diisi';
                if (int.tryParse(v) == null) return 'Masukkan angka';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          'Bulan $_selectedMonth',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _isLoading ? null : _save,
                child: Text(_isEdit ? 'Simpan Anggaran' : 'Buat Anggaran'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _monthLabel(DateTime d) =>
      '${_bulanIndonesia(d.month)} ${d.year}';

  String _bulanIndonesia(int m) => const [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
  ][m];
}
