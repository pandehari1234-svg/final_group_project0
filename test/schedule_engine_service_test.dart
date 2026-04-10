import 'package:final_group_project/models/schedule.dart';
import 'package:final_group_project/services/schedule_engine_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ScheduleEngineService engine = ScheduleEngineService();

  Schedule createSchedule({
    required String id,
    required RecurrenceType recurrence,
    List<int> customWeekdays = const <int>[],
    int startHour = 9,
    int endHour = 10,
  }) {
    final DateTime start = DateTime(2026, 3, 30, startHour, 0);
    final DateTime end = DateTime(2026, 3, 30, endHour, 0);

    return Schedule(
      id: id,
      title: id,
      start: start,
      end: end,
      recurrence: recurrence,
      customWeekdays: customWeekdays,
      mode: SoundModeType.silent,
      reminderMinutes: 10,
      profileId: 'meeting',
    );
  }

  test('expands weekdays recurrence only on weekdays', () {
    final Schedule schedule = createSchedule(
      id: 'weekday',
      recurrence: RecurrenceType.weekdays,
    );

    final List occurrences = engine.expandOccurrencesInRange(
      schedules: <Schedule>[schedule],
      rangeStart: DateTime(2026, 3, 30),
      rangeEnd: DateTime(2026, 4, 6),
    );

    expect(occurrences.length, 5);
  });

  test('custom recurrence with empty days yields no occurrences', () {
    final Schedule schedule = createSchedule(
      id: 'custom-empty',
      recurrence: RecurrenceType.custom,
      customWeekdays: const <int>[],
    );

    final List occurrences = engine.expandOccurrencesInRange(
      schedules: <Schedule>[schedule],
      rangeStart: DateTime(2026, 3, 30),
      rangeEnd: DateTime(2026, 4, 6),
    );

    expect(occurrences, isEmpty);
  });

  test('overnight schedule spans into next day', () {
    final Schedule overnight = Schedule(
      id: 'overnight',
      title: 'overnight',
      start: DateTime(2026, 3, 30, 23, 0),
      end: DateTime(2026, 3, 30, 7, 0),
      recurrence: RecurrenceType.once,
      mode: SoundModeType.silent,
      reminderMinutes: 10,
      profileId: 'meeting',
    );

    final occurrences = engine.expandOccurrencesInRange(
      schedules: <Schedule>[overnight],
      rangeStart: DateTime(2026, 3, 30, 0, 0),
      rangeEnd: DateTime(2026, 3, 31, 23, 59),
    );

    expect(occurrences.length, 1);
    expect(occurrences.first.end.day, 31);
  });

  test('detects overlap conflicts', () {
    final DateTime base = DateTime.now().add(const Duration(days: 1));
    final Schedule a = createSchedule(
      id: 'A',
      recurrence: RecurrenceType.once,
      startHour: 10,
      endHour: 11,
    ).copyWith(
      start: DateTime(base.year, base.month, base.day, 10, 0),
      end: DateTime(base.year, base.month, base.day, 11, 0),
    );
    final Schedule b = createSchedule(
      id: 'B',
      recurrence: RecurrenceType.once,
      startHour: 10,
      endHour: 12,
    ).copyWith(
      start: DateTime(base.year, base.month, base.day, 10, 30),
      end: DateTime(base.year, base.month, base.day, 12, 0),
    );

    final List<String> conflicts = engine.detectConflicts(<Schedule>[a, b]);
    expect(conflicts, isNotEmpty);
  });

  test('single schedule should not conflict with itself', () {
    final DateTime base = DateTime.now().add(const Duration(days: 1));
    final Schedule only = createSchedule(
      id: 'single',
      recurrence: RecurrenceType.once,
      startHour: 10,
      endHour: 11,
    ).copyWith(
      start: DateTime(base.year, base.month, base.day, 10, 0),
      end: DateTime(base.year, base.month, base.day, 11, 0),
    );

    final List<String> conflicts = engine.detectConflicts(<Schedule>[only]);
    expect(conflicts, isEmpty);
  });

  test('duplicate records in memory do not generate false conflicts', () {
    final DateTime base = DateTime.now().add(const Duration(days: 1));
    final Schedule duplicate = createSchedule(
      id: 'dup-id',
      recurrence: RecurrenceType.once,
      startHour: 10,
      endHour: 11,
    ).copyWith(
      start: DateTime(base.year, base.month, base.day, 10, 0),
      end: DateTime(base.year, base.month, base.day, 11, 0),
      title: 'New Meeting',
    );

    final List<String> conflicts = engine.detectConflicts(<Schedule>[
      duplicate,
      duplicate.copyWith(),
    ]);
    expect(conflicts, isEmpty);
  });

  test('next occurrence returns the nearest upcoming event', () {
    final Schedule later = Schedule(
      id: 'later',
      title: 'later',
      start: DateTime(2026, 4, 1, 14, 0),
      end: DateTime(2026, 4, 1, 15, 0),
      recurrence: RecurrenceType.once,
      mode: SoundModeType.silent,
      reminderMinutes: 10,
      profileId: 'meeting',
    );

    final next = engine.nextOccurrence(<Schedule>[later], DateTime(2026, 4, 1, 13, 0));
    expect(next, isNotNull);
    expect(next!.schedule.id, 'later');
  });
}
