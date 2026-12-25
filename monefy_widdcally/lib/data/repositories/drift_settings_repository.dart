import 'package:monefy_widdcally/data/db/database.dart' show AppDatabase;
import 'package:monefy_widdcally/domain/entities/app_settings.dart';
import 'package:monefy_widdcally/domain/repositories/settings_repository.dart';

/// Implementasi repository pengaturan berbasis Drift.
class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<AppSettings> watchSettings() => _db.settingsDao.watch();

  @override
  Future<AppSettings> getSettings() => _db.settingsDao.get();

  @override
  Future<void> saveSettings(AppSettings settings) =>
      _db.settingsDao.save(settings);

  @override
  Future<void> setUserName(String name) => _db.settingsDao.setUserName(name);
}
