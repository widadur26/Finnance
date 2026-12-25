import 'package:drift/drift.dart';

import '../../../domain/entities/app_settings.dart';
import '../database.dart';
import '../tables.dart';

part 'settings_dao.g.dart';

/// Akses pengaturan aplikasi & profil pengguna (single user lokal).
@DriftAccessor(tables: [Settings, UserProfiles])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  static const _kThemeMode = 'theme_mode';
  static const _kCurrency = 'currency_symbol';
  static const _kDateFormat = 'date_format';
  static const _kNotifications = 'notifications_enabled';
  static const _kReminderHour = 'reminder_hour';
  static const _kReminderMinute = 'reminder_minute';
  static const _kBudgetAlerts = 'budget_alerts_enabled';
  static const _kLock = 'lock_enabled';
  static const _kBiometrics = 'biometrics_enabled';

  /// Gabungan pengaturan + nama profil dalam satu stream reaktif.
  static const _sql = '''
    SELECT "key" AS k, "value" AS v FROM settings
    UNION ALL
    SELECT 'user_name' AS k, name AS v FROM user_profiles WHERE id = 1
  ''';

  AppSettings _fromRows(List<QueryRow> rows) {
    final map = <String, String>{
      for (final row in rows) row.read<String>('k'): row.read<String>('v'),
    };
    final defaults = AppSettings();
    return AppSettings(
      userName: map['user_name'] ?? defaults.userName,
      themeMode: map[_kThemeMode] != null
          ? AppThemeModeX.fromName(map[_kThemeMode]!)
          : defaults.themeMode,
      currencySymbol: map[_kCurrency] ?? defaults.currencySymbol,
      dateFormat: map[_kDateFormat] != null
          ? AppDateFormatX.fromName(map[_kDateFormat]!)
          : defaults.dateFormat,
      notificationsEnabled: map[_kNotifications] != null
          ? map[_kNotifications] == 'true'
          : defaults.notificationsEnabled,
      reminderHour: map[_kReminderHour] != null
          ? (int.tryParse(map[_kReminderHour]!) ?? defaults.reminderHour)
          : defaults.reminderHour,
      reminderMinute: map[_kReminderMinute] != null
          ? (int.tryParse(map[_kReminderMinute]!) ?? defaults.reminderMinute)
          : defaults.reminderMinute,
      budgetAlertsEnabled: map[_kBudgetAlerts] != null
          ? map[_kBudgetAlerts] == 'true'
          : defaults.budgetAlertsEnabled,
      lockEnabled:
          map[_kLock] != null ? map[_kLock] == 'true' : defaults.lockEnabled,
      biometricsEnabled: map[_kBiometrics] != null
          ? map[_kBiometrics] == 'true'
          : defaults.biometricsEnabled,
    );
  }

  Stream<AppSettings> watch() {
    return customSelect(_sql, readsFrom: {settings, userProfiles})
        .watch()
        .map(_fromRows);
  }

  Future<AppSettings> get() async {
    final rows =
        await customSelect(_sql, readsFrom: {settings, userProfiles}).get();
    return _fromRows(rows);
  }

  Future<void> save(AppSettings s) async {
    final values = <String, String>{
      _kThemeMode: s.themeMode.name,
      _kCurrency: s.currencySymbol,
      _kDateFormat: s.dateFormat.name,
      _kNotifications: s.notificationsEnabled.toString(),
      _kReminderHour: s.reminderHour.toString(),
      _kReminderMinute: s.reminderMinute.toString(),
      _kBudgetAlerts: s.budgetAlertsEnabled.toString(),
      _kLock: s.lockEnabled.toString(),
      _kBiometrics: s.biometricsEnabled.toString(),
    };

    for (final entry in values.entries) {
      await into(settings).insertOnConflictUpdate(
        SettingsCompanion.insert(key: entry.key, value: entry.value),
      );
    }

    final existing =
        await (select(userProfiles)..where((p) => p.id.equals(1)))
            .getSingleOrNull();
    if (existing == null) {
      await into(userProfiles).insert(UserProfilesCompanion.insert(
        id: const Value(1),
        name: s.userName,
        createdAt: DateTime.now(),
      ));
    } else if (existing.name != s.userName) {
      await (update(userProfiles)..where((p) => p.id.equals(1)))
          .write(UserProfilesCompanion(name: Value(s.userName)));
    }
  }

  Future<void> setUserName(String name) async {
    final existing =
        await (select(userProfiles)..where((p) => p.id.equals(1)))
            .getSingleOrNull();
    if (existing == null) {
      await into(userProfiles).insert(UserProfilesCompanion.insert(
        id: const Value(1),
        name: name,
        createdAt: DateTime.now(),
      ));
    } else {
      await (update(userProfiles)..where((p) => p.id.equals(1)))
          .write(UserProfilesCompanion(name: Value(name)));
    }
  }
}
