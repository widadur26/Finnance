import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Layanan notifikasi lokal: pengingat harian & peringatan anggaran.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int dailyReminderId = 1001;
  static const int budgetAlertBaseId = 2000;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      // Jika data zona waktu tidak tersedia, gunakan UTC.
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    try {
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (_) {
      // Perangkat tanpa dukungan notifikasi tidak boleh menjatuhkan aplikasi.
      _initialized = false;
    }
  }

  /// Minta izin notifikasi (iOS: alert/badge/sound).
  Future<bool> requestPermissions() async {
    if (!_initialized) return false;
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  NotificationDetails get _details => const NotificationDetails(
        iOS: DarwinNotificationDetails(),
        android: AndroidNotificationDetails(
          'monefy_reminders',
          'Pengingat',
          channelDescription: 'Pengingat pencatatan keuangan',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );

  /// Jadwalkan pengingat harian pada jam [hour]:[minute].
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    if (!_initialized) return;
    await _plugin.zonedSchedule(
      dailyReminderId,
      'Waktunya mencatat keuangan',
      'Jangan lupa catat pemasukan dan pengeluaran hari ini.',
      _nextInstanceOf(hour, minute),
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() async {
    if (!_initialized) return;
    await _plugin.cancel(dailyReminderId);
  }

  /// Tampilkan peringatan anggaran secara langsung.
  Future<void> showBudgetAlert({
    required int categoryId,
    required String categoryName,
    required String message,
  }) async {
    if (!_initialized) return;
    await _plugin.show(
      budgetAlertBaseId + categoryId,
      'Anggaran: $categoryName',
      message,
      _details,
    );
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day,
        hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
