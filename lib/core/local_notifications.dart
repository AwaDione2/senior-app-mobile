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
    bool repeatDaily = false,
  }) async {
    var when = tz.TZDateTime.from(scheduledAt, tz.local);
    final now = tz.TZDateTime.now(tz.local);
    if (when.isBefore(now)) {
      // A one-off reminder in the past is just stale — skip it. A daily
      // one only means its first occurrence already happened today;
      // roll forward to tomorrow at the same time instead of dropping it.
      if (!repeatDaily) return;
      when = when.add(const Duration(days: 1));
    }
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
      matchDateTimeComponents: repeatDaily ? DateTimeComponents.time : null,
    );
  }

  static Future<void> cancel(String reminderId) =>
      _plugin.cancel(id: _notificationId(reminderId));

  /// A fixed id, distinct from any reminder's hashed one — there's only
  /// ever one daily-digest notification, rescheduling it (e.g. every time
  /// Accueil opens) just replaces the same entry rather than stacking up.
  static const _dailyDigestId = 999001;

  /// Repeats every day at 8h — matches the "diffusion d'informations"
  /// schedule from the concept doc and is the one daily habit cue this
  /// app relies on (see the "rituel quotidien" discussion, 2026-12).
  /// `matchDateTimeComponents: time` is what makes the OS replay this
  /// itself every day, with no server or daily re-scheduling needed.
  static Future<void> scheduleDailyDigest() async {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, 8);
    if (when.isBefore(now)) when = when.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: _dailyDigestId,
      title: 'Ma radio du jour',
      body: 'Votre résumé du jour est prêt à écouter.',
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_digest',
          'Ma radio du jour',
          channelDescription: 'Rappel quotidien pour écouter le résumé du jour',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
