import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import 'accounts/accounts_screen.dart';
import 'budgets/budgets_screen.dart';
import 'categories/categories_screen.dart';
import 'settings/settings_screen.dart';

/// Tab Kelola: Akun, Kategori, Anggaran, Pengaturan.
class ManageScreen extends ConsumerStatefulWidget {
  const ManageScreen({super.key});

  @override
  ConsumerState<ManageScreen> createState() => _ManageScreenState();
}

class _ManageScreenState extends ConsumerState<ManageScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late final TabController _tabController;

  static const _tabs = [
    _TabInfo(label: 'Akun', icon: Icons.account_balance_wallet_rounded),
    _TabInfo(label: 'Kategori', icon: Icons.category_rounded),
    _TabInfo(label: 'Anggaran', icon: Icons.account_balance_rounded),
    _TabInfo(label: 'Pengaturan', icon: Icons.settings_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this)
      ..addListener(() {
        if (_tabController.indexIsChanging) {
          setState(() => _selectedIndex = _tabController.index);
        }
      });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          indicatorWeight: 2,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: [
            for (final tab in _tabs)
              Tab(icon: Icon(tab.icon), text: tab.label),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const AccountsScreen(),
          const CategoriesScreen(),
          const BudgetsScreen(),
          const SettingsScreen(),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.small(
              onPressed: () => context.push('/kelola/akun/tambah'),
              child: const Icon(Icons.add_rounded, size: 20),
            )
          : _selectedIndex == 1
              ? FloatingActionButton.small(
                  onPressed: () => context.push('/kelola/kategori/tambah'),
                  child: const Icon(Icons.add_rounded, size: 20),
                )
              : _selectedIndex == 2
                  ? FloatingActionButton.small(
                      onPressed: () => context.push('/kelola/anggaran/tambah'),
                      child: const Icon(Icons.add_rounded, size: 20),
                    )
                  : null,
    );
  }
}

class _TabInfo {
  final String label;
  final IconData icon;
  const _TabInfo({required this.label, required this.icon});
}
