import '../entities/app_settings.dart';

/// Kontrak pengaturan aplikasi & profil pengguna (single user lokal).
abstract class SettingsRepository {
  Stream<AppSettings> watchSettings();

  Future<AppSettings> getSettings();

  Future<void> saveSettings(AppSettings settings);

  Future<void> setUserName(String name);
}
