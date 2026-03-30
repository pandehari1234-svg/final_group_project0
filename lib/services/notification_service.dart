import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/schedule.dart';
import '../models/schedule_occurrence.dart';
import 'schedule_engine_service.dart';

class NotificationService {
  NotificationService(this._engine);

  final ScheduleEngineService _engine;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool get _supportedOnThisPlatform => !kIsWeb;

  Future<void> initialize() async {
    if (!_supportedOnThisPlatform) {
      return;
    }

    tz.initializeTimeZones();

    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings();
    const InitializationSettings settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> cancelAll() async {
    if (!_supportedOnThisPlatform) {
      return;
    }
    await _plugin.cancelAll();
  }

  Future<void> scheduleReminders(List<Schedule> schedules) async {
    if (!_supportedOnThisPlatform) {
      return;
    }

    await cancelAll();

    final DateTime now = DateTime.now();
    final List<ScheduleOccurrence> upcoming = _engine.expandOccurrencesInRange(
      schedules: schedules,
      rangeStart: now,
      rangeEnd: now.add(const Duration(days: 14)),
    );

    int id = 1000;
    for (final ScheduleOccurrence occurrence in upcoming) {
      final DateTime reminderTime =
          occurrence.start.subtract(Duration(minutes: occurrence.schedule.reminderMinutes));
      if (!reminderTime.isAfter(now)) {
        continue;
      }

      await _plugin.zonedSchedule(
        id++,
        'Smart Meeting Assistant',
        'Upcoming: ${occurrence.schedule.title}',
        tz.TZDateTime.from(reminderTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'meeting_reminders_channel',
            'Meeting Reminders',
            channelDescription: 'Pre-meeting reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }
}
