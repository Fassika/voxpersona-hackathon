// lib/services/actions/reminder_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class ReminderService {
  static final _notifier = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _notifier.initialize(settings);
  }

  static Future<void> scheduleReminder(
    String message,
    DateTime time,
  ) async {
    await _notifier.zonedSchedule(
      time.millisecondsSinceEpoch ~/ 1000,
      "Reminder",
      message,
      time.toLocal(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'reminder_channel',
          'Reminders',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
