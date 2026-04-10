import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/schedule.dart';
import '../models/schedule_occurrence.dart';
import 'schedule_engine_service.dart';

class StartupPermissionGateStatus {
  const StartupPermissionGateStatus({
    required this.requiredGranted,
    required this.missingRequiredPermissions,
    required this.exactAlarmGranted,
  });

  final bool requiredGranted;
  final List<String> missingRequiredPermissions;
  final bool exactAlarmGranted;
}

class NotificationService {
  NotificationService(this._engine);

  final ScheduleEngineService _engine;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _pluginInitialized = false;

  // Exact alarms are optional on Android.
  bool _exactAlarmPermissionGranted = false;

  bool get _supportedOnThisPlatform => !kIsWeb;
  bool get exactAlarmPermissionGranted => _exactAlarmPermissionGranted;

  Future<StartupPermissionGateStatus> requestStartupPermissions() async {
    if (!_supportedOnThisPlatform) {
      return const StartupPermissionGateStatus(
        requiredGranted: true,
        missingRequiredPermissions: <String>[],
        exactAlarmGranted: true,
      );
    }

    await initialize();

    bool notificationsGranted = true;

    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? android =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      notificationsGranted =
          await android?.requestNotificationsPermission() ?? true;

      // Do not request exact alarm permission at startup.
      _exactAlarmPermissionGranted = false;
    } else if (Platform.isIOS || Platform.isMacOS) {
      final bool? granted = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      notificationsGranted = granted ?? true;
      _exactAlarmPermissionGranted = true;
    } else {
      _exactAlarmPermissionGranted = true;
    }

    final List<String> missing = <String>[];
    if (!notificationsGranted) {
      missing.add('Notifications');
    }

    return StartupPermissionGateStatus(
      requiredGranted: missing.isEmpty,
      missingRequiredPermissions: missing,
      exactAlarmGranted: _exactAlarmPermissionGranted,
    );
  }

  Future<void> initialize() async {
    if (!_supportedOnThisPlatform || _pluginInitialized) {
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
    _pluginInitialized = true;
  }

  Future<void> cancelAll() async {
    if (!_supportedOnThisPlatform) {
      return;
    }

    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Ignore plugin-side crashes from stale/corrupted scheduled notification state.
      // We do not want startup to fail because old notifications cannot be loaded.
    }
  }

  Future<void> scheduleReminders(List<Schedule> schedules) async {
    if (!_supportedOnThisPlatform) {
      return;
    }

    await initialize();

    // IMPORTANT:
    // Do NOT call cancelAll() here because some Android devices/plugin states
    // crash while loading old scheduled notifications with:
    // "Missing type parameter."
    // We skip bulk-cancel during startup to avoid that plugin bug.

    final DateTime now = DateTime.now();
    final List<ScheduleOccurrence> upcoming = _engine.expandOccurrencesInRange(
      schedules: schedules,
      rangeStart: now,
      rangeEnd: now.add(const Duration(days: 14)),
    );

    int id = 1000;

    for (final ScheduleOccurrence occurrence in upcoming) {
      final DateTime reminderTime = occurrence.start.subtract(
        Duration(minutes: occurrence.schedule.reminderMinutes),
      );

      if (!reminderTime.isAfter(now)) {
        continue;
      }

      const AndroidScheduleMode mode =
          AndroidScheduleMode.inexactAllowWhileIdle;

      try {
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
          androidScheduleMode: mode,
        );
      } catch (_) {
        // Never let a single reminder scheduling failure crash the app.
        continue;
      }
    }
  }
}