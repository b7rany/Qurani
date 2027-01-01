import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// تذكير أسبوعي بقراءة سورة الكهف صباح الجمعة بتوقيت اليمن.
class FridayKahfReminder {
  FridayKahfReminder._();

  static const int _notificationId = 9042;
  static const String _channelId = 'friday_kahf_reminder';
  static const String _channelName = 'تذكير سورة الكهف';
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Aden'));
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
    _initialized = true;
  }

  static Future<bool> enable() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final permission = await android?.requestNotificationsPermission();
    if (permission == false) return false;

    final now = tz.TZDateTime.now(tz.local);
    var nextFriday = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      9,
    );
    while (nextFriday.weekday != DateTime.friday ||
        !nextFriday.isAfter(now)) {
      nextFriday = nextFriday.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _notificationId,
      'لا تنسَ قراءة سورة الكهف',
      'جمعة مباركة، خصص وقتاً لقراءة سورة الكهف.',
      nextFriday,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'تذكير أسبوعي صباح يوم الجمعة بقراءة سورة الكهف',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
    return true;
  }

  static Future<void> disable() async {
    await initialize();
    await _plugin.cancel(_notificationId);
  }

  /// Cancels only when the plugin has already been initialized by the app.
  /// This keeps settings reset safe in unit tests and non-platform contexts.
  static Future<void> cancelIfInitialized() async {
    if (!_initialized) return;
    await _plugin.cancel(_notificationId);
  }
}
