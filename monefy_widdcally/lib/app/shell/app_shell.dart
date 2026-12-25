import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/premium_motion.dart';
import '../theme/app_colors.dart';

/// Shell navigasi bawah 4 tab: Ringkasan, Riwayat, Statistik, Kelola.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // StatefulNavigationShell membawa GlobalKey internal dari GoRouter,
      // jadi animasi masuk dilakukan oleh setiap halaman, bukan dengan
      // memindahkan shell ke AnimatedSwitcher.
      body: navigationShell,
      floatingActionButton: PremiumReveal(
        delay: const Duration(milliseconds: 220),
        offset: const Offset(0, 0.15),
        child: SizedBox(
        height: 54,
        width: 54,
        child: FloatingActionButton(
          heroTag: 'main_add',
          shape: const CircleBorder(),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          onPressed: () => context.push('/transaksi/baru'),
          child: const Icon(Icons.add_rounded, size: 28),
        ),
      ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        indicatorColor: AppColors.primary.withValues(alpha: 0.10),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 1,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: 'Ringkasan',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_rounded),
            selectedIcon: Icon(Icons.list_alt_rounded),
            label: 'Catat',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Kelola',
          ),
        ],
      ),
    );
  }
}
