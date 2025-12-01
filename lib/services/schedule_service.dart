import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class ScheduleService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  static void init() {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    _notifications.initialize(const InitializationSettings(android: android));
  }

  static Future<void> scheduleReminder(DateTime when, String text) async {
    // TODO: Timezone-aware scheduling
    await _notifications.zonedSchedule(
      1,
      'Reminder',
      text,
      when,
      const NotificationDetails(android: AndroidNotificationDetails('rem', 'Reminders')),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time
    );
  }
}
