import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/icons/app_icons.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/category.dart';

/// Form tambah atau edit kategori.
class CategoryFormScreen extends ConsumerStatefulWidget {
  const CategoryFormScreen({this.categoryId, super.key});

  final int? categoryId;

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  CategoryType _selectedType = CategoryType.expense;
  int _selectedColor = AppColors.categoryPalette.first.value;
  String _selectedIconKey = 'other';

  bool _isLoading = false;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.categoryId != null;
    if (_isEdit) {
      _loadCategory();
    }
  }

  Future<void> _loadCategory() async {
    if (widget.categoryId == null) return;
    setState(() => _isLoading = true);
    try {
      final category =
          await ref.read(categoryRepositoryProvider).getCategory(widget.categoryId!);
      if (category == null) {
        if (mounted) context.pop();
        return;
      }
      _nameController.text = category.name;
      _selectedType = category.type;
      _selectedColor = category.colorValue;
      _selectedIconKey = category.iconKey;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final category = Category(
        id: widget.categoryId,
        name: _nameController.text.trim(),
        type: _selectedType,
        colorValue: _selectedColor,
        iconKey: _selectedIconKey,
        isSystem: false,
        createdAt: DateTime.now(),
      );
      if (_isEdit) {
        await ref.read(categoryRepositoryProvider).updateCategory(category);
      } else {
        await ref.read(categoryRepositoryProvider).insertCategory(category);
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
      appBar: AppBar(title: Text(_isEdit ? 'Edit Kategori' : 'Tambah Kategori')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama kategori',
                hintText: 'Contoh: Makanan, Gaji, Transportasi',
                prefixIcon: Icon(Icons.category_rounded),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Nama wajib diisi';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Tipe kategori',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                for (final type in CategoryType.values)
                  Expanded(
                    child: ChoiceChip(
                      selected: _selectedType == type,
                      onSelected: (v) => setState(() => _selectedType = type),
                      label: Text(type.label),
                      avatar: Icon(
                        _selectedType == CategoryType.income
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Warna',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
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
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final key in _iconKeysForType(_selectedType))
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
                      child: Center(child: Icon(AppIcons.of(key), size: 20)),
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
                child: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Kategori'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _iconKeysForType(CategoryType type) {
    switch (type) {
      case CategoryType.income:
        return ['salary', 'business', 'freelance', 'investment', 'gift', 'other_income'];
      case CategoryType.expense:
        return [
          'food',
          'transport',
          'shopping',
          'bills',
          'education',
          'health',
          'entertainment',
          'internet',
          'home',
          'other',
        ];
    }
  }
}
