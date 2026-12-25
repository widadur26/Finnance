/// Mode tema aplikasi.
enum AppThemeMode {
  system,
  light,
  dark,
}

extension AppThemeModeX on AppThemeMode {
  String get label => switch (this) {
        AppThemeMode.system => 'Sistem',
        AppThemeMode.light => 'Terang',
        AppThemeMode.dark => 'Gelap',
      };

  static AppThemeMode fromName(String name) =>
      AppThemeMode.values.firstWhere(
        (e) => e.name == name,
        orElse: () => AppThemeMode.system,
      );
}

/// Pilihan format tanggal.
enum AppDateFormat {
  /// 12 Des 2026
  medium,

  /// 12/12/2026
  numeric,
}

extension AppDateFormatX on AppDateFormat {
  String get label => switch (this) {
        AppDateFormat.medium => '12 Des 2026',
        AppDateFormat.numeric => '12/12/2026',
      };

  static AppDateFormat fromName(String name) =>
      AppDateFormat.values.firstWhere(
        (e) => e.name == name,
        orElse: () => AppDateFormat.medium,
      );
}

/// Pengaturan aplikasi (disimpan di database lokal).
class AppSettings {
  const AppSettings({
    this.userName = 'Pengguna',
    this.themeMode = AppThemeMode.system,
    this.currencySymbol = 'Rp',
    this.dateFormat = AppDateFormat.medium,
    this.notificationsEnabled = true,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.budgetAlertsEnabled = true,
    this.lockEnabled = false,
    this.biometricsEnabled = false,
  });

  final String userName;
  final AppThemeMode themeMode;
  final String currencySymbol;
  final AppDateFormat dateFormat;
  final bool notificationsEnabled;

  /// Jam pengingat harian mencatat transaksi.
  final int reminderHour;
  final int reminderMinute;
  final bool budgetAlertsEnabled;

  /// Kunci aplikasi (PIN).
  final bool lockEnabled;
  final bool biometricsEnabled;

  AppSettings copyWith({
    String? userName,
    AppThemeMode? themeMode,
    String? currencySymbol,
    AppDateFormat? dateFormat,
    bool? notificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? budgetAlertsEnabled,
    bool? lockEnabled,
    bool? biometricsEnabled,
  }) {
    return AppSettings(
      userName: userName ?? this.userName,
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      dateFormat: dateFormat ?? this.dateFormat,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
      lockEnabled: lockEnabled ?? this.lockEnabled,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
    );
  }
}
