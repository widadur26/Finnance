import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Tab Statistik — diisi penuh pada Tahap 6 (grafik fl_chart).
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: const Center(
        child: Text(
          'Grafik & analitik — Tahap 6',
          style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
