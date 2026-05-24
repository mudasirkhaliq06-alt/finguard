import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  LocalNotificationService._();

  static final instance = LocalNotificationService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  Future<void> scheduleReminder({required int id, required String title, required String body}) async {
    const android = AndroidNotificationDetails('finguard-reminders', 'FinGuard Reminders', importance: Importance.high);
    const details = NotificationDetails(android: android);
    await _plugin.show(id, title, body, details);
  }
}
