import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/app_settings.dart';
/// Layar pengaturan aplikasi.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          _Section(title: 'Profil'),
          _SettingRow(
            icon: Icons.person_rounded,
            title: 'Nama pengguna',
            subtitle: settings.userName,
            onTap: () => _editUserName(context, ref, settings.userName),
          ),
          const Divider(height: 1),
          _Section(title: 'Tampilan'),
          _SettingRow(
            icon: Icons.brightness_6_rounded,
            title: 'Tema',
            subtitle: settings.themeMode.label,
            onTap: () => _showThemeDialog(context, ref, settings.themeMode),
          ),
          const Divider(height: 1),
          _SettingRow(
            icon: Icons.calendar_today_rounded,
            title: 'Format tanggal',
            subtitle: settings.dateFormat.label,
            onTap: () => _showDateFormatDialog(context, ref, settings.dateFormat),
          ),
          const Divider(height: 1),
          _Section(title: 'Notifikasi & Keamanan'),
          _SettingRow(
            icon: Icons.notifications_rounded,
            title: 'Peringatan anggaran',
            trailing: Switch(
              value: settings.budgetAlertsEnabled,
              onChanged: (v) => _toggleSetting(context, ref, 'budgetAlerts', v),
            ),
          ),
          const Divider(height: 1),
          _SettingRow(
            icon: Icons.lock_rounded,
            title: 'Kunci aplikasi',
            subtitle: 'PIN atau biometrik',
            trailing: Switch(
              value: settings.lockEnabled,
              onChanged: (v) => _toggleSetting(context, ref, 'lock', v),
            ),
          ),
          const Divider(height: 1),
          _Section(title: 'Data'),
          _SettingRow(
            icon: Icons.backup_rounded,
            title: 'Cadangkan data',
            subtitle: 'Simpan cadangan ke file',
            onTap: () => context.push('/pengaturan/backup'),
          ),
          const Divider(height: 1),
          _SettingRow(
            icon: Icons.file_download_rounded,
            title: 'Ekspor laporan',
            subtitle: 'CSV atau PDF',
            onTap: () => context.push('/pengaturan/ekspor'),
          ),
        ],
      ),
    );
  }

  void _toggleSetting(BuildContext context, WidgetRef ref, String key, bool value) {
    final current = ref.read(settingsProvider).valueOrNull ?? const AppSettings();
    late final AppSettings updated;
    switch (key) {
      case 'budgetAlerts':
        updated = current.copyWith(budgetAlertsEnabled: value);
        break;
      case 'lock':
        updated = current.copyWith(lockEnabled: value);
        break;
      default:
        return;
    }
    ref.read(settingsRepositoryProvider).saveSettings(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(value ? 'Diaktifkan' : 'Dinonaktifkan')),
      );
    }
  }

  Future<void> _editUserName(BuildContext context, WidgetRef ref, String current) async {
    final controller = TextEditingController(text: current);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nama pengguna'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok == true && controller.text.trim().isNotEmpty) {
      await ref.read(settingsRepositoryProvider).setUserName(controller.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nama diperbarui')),
        );
      }
    }
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref, AppThemeMode current) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tema aplikasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final mode in AppThemeMode.values)
              RadioListTile<AppThemeMode>(
                value: mode,
                groupValue: current,
                title: Text(mode.label),
                onChanged: (v) {
                  if (v == null) return;
                  final settings = ref.read(settingsProvider).valueOrNull ?? const AppSettings();
                  ref.read(settingsRepositoryProvider).saveSettings(settings.copyWith(themeMode: v));
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showDateFormatDialog(BuildContext context, WidgetRef ref, AppDateFormat current) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Format tanggal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final fmt in AppDateFormat.values)
              RadioListTile<AppDateFormat>(
                value: fmt,
                groupValue: current,
                title: Text(fmt.label),
                onChanged: (v) {
                  if (v == null) return;
                  final settings = ref.read(settingsProvider).valueOrNull ?? const AppSettings();
                  ref.read(settingsRepositoryProvider).saveSettings(settings.copyWith(dateFormat: v));
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20, color: AppColors.textSecondary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
