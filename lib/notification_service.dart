import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(initializationSettings);

    // initialize timezone
    tz.initializeTimeZones();
  }

  static Future<String> fetchQuote() async {
    final response = await http.get(Uri.parse("https://api.quotable.io/random"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["content"];
    }
    return "Stay motivated!";
  }

  static Future<void> showQuoteNotification() async {
    String quote = await fetchQuote();

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'quote_channel',
      'Motivation Quotes',
      channelDescription: 'Daily motivational quotes',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics =
    NotificationDetails(android: androidPlatformChannelSpecifics);

    await _notificationsPlugin.show(
      0,
      'Your Motivation',
      quote,
      platformChannelSpecifics,
    );
  }

  static Future<void> scheduleDailyQuote(int hour, int minute) async {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled =
    tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    // agar time guzar chuka hai toh next din schedule karo
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      0,
      'Your Motivation',
      await fetchQuote(),
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'quote_channel',
          'Motivation Quotes',
          channelDescription: 'Daily motivational quotes',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      // uiLocalNotificationDateInterpretation:
      // UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // daily repeat
    );
  }
}
