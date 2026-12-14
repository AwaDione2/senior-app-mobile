import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Schedules the OS-level notification for a reminder (rendez-vous /
/// médicament) directly on-device — no push server needed, since the
/// time is already known when the reminder is created. See the
/// "Système de rappel" requirement under Santé in the concept doc.
class LocalNotifications {
  LocalNotifications._();
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Unknown/unsupported IANA name — fall back to UTC rather than crash.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    _initialized = true;
  }

  static Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// A stable 31-bit int id from the reminder's cuid, since the plugin
  /// needs an int, not the string id the API uses.
  static int _notificationId(String reminderId) => reminderId.hashCode & 0x7fffffff;

  static Future<void> schedule({
    required String reminderId,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    final when = tz.TZDateTime.from(scheduledAt, tz.local);
    if (when.isBefore(tz.TZDateTime.now(tz.local))) return;
    await _plugin.zonedSchedule(
      id: _notificationId(reminderId),
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'reminders',
          'Rappels',
          channelDescription: 'Rappels de rendez-vous et de médicaments',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> cancel(String reminderId) =>
      _plugin.cancel(id: _notificationId(reminderId));
}
