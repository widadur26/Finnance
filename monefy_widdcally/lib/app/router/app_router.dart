import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/login_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/manage/accounts/account_form_screen.dart';
import '../../features/manage/accounts/accounts_screen.dart';
import '../../features/manage/budgets/budget_form_screen.dart';
import '../../features/manage/budgets/budgets_screen.dart';
import '../../features/manage/categories/category_form_screen.dart';
import '../../features/manage/categories/categories_screen.dart';
import '../../features/manage/manage_screen.dart';
import '../../features/manage/settings/settings_screen.dart';
import '../../features/stats/stats_screen.dart';
import '../../features/transactions/add_transaction_screen.dart';
import '../../features/transactions/transaction_detail_screen.dart';
import '../shell/app_shell.dart';

/// Router utama aplikasi (GoRouter dengan shell navigasi bawah).
final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ringkasan',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/riwayat',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/statistik',
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/kelola',
                builder: (context, state) => const ManageScreen(),
              ),
            ],
          ),
        ],
      ),

      // Rute top-level (di atas shell, menutupi tab)
      GoRoute(
        path: '/transaksi/baru',
        builder: (context, state) => const AddTransactionScreen(),
      ),
      GoRoute(
        path: '/transaksi/edit/:id',
        builder: (context, state) => AddTransactionScreen(
          transactionId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/transaksi/:id',
        builder: (context, state) => TransactionDetailScreen(
          transactionId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/kelola/akun',
        builder: (context, state) => const AccountsScreen(),
      ),
      GoRoute(
        path: '/kelola/akun/tambah',
        builder: (context, state) => const AccountFormScreen(),
      ),
      GoRoute(
        path: '/kelola/akun/:id/edit',
        builder: (context, state) => AccountFormScreen(
          accountId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/kelola/kategori',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/kelola/kategori/tambah',
        builder: (context, state) => const CategoryFormScreen(),
      ),
      GoRoute(
        path: '/kelola/kategori/:id/edit',
        builder: (context, state) => CategoryFormScreen(
          categoryId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/kelola/anggaran',
        builder: (context, state) => const BudgetsScreen(),
      ),
      GoRoute(
        path: '/kelola/anggaran/tambah',
        builder: (context, state) => const BudgetFormScreen(),
      ),
      GoRoute(
        path: '/kelola/anggaran/:id/edit',
        builder: (context, state) => BudgetFormScreen(
          budgetId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/pengaturan',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  ),
);

class _StubSubScreen extends StatelessWidget {
  const _StubSubScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title — tahap berikutnya',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
