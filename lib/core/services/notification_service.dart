import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap
      },
    );

    // Create high importance channel for alarms
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'ATAMI_alarms', 
      'ATAMI Alarms', 
      description: 'High priority notifications for approaching stops.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> showApproachingNotification(String destinationName) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'ATAMI_alarms',
      'ATAMI Alarms',
      channelDescription: 'High priority notifications for approaching stops.',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true, // This launches the app if the screen is locked
      category: AndroidNotificationCategory.alarm,
      actions: [
        AndroidNotificationAction('dismiss', 'Dismiss', cancelNotification: true),
        AndroidNotificationAction('open_alarm', 'Open Alarm'),
      ],
    );

    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      0,
      'Your stop is approaching.',
      'Arriving at $destinationName shortly.',
      platformDetails,
    );
  }

  Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }
}
