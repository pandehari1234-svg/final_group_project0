import '../models/schedule.dart';
import '../models/schedule_occurrence.dart';

class ScheduleEngineService {
  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  bool _matchesDate(Schedule schedule, DateTime date) {
    final DateTime startDate = _dateOnly(schedule.start);
    final DateTime currentDate = _dateOnly(date);
    if (currentDate.isBefore(startDate)) {
      return false;
    }

    switch (schedule.recurrence) {
      case RecurrenceType.once:
        return currentDate == startDate;
      case RecurrenceType.daily:
        return true;
      case RecurrenceType.weekdays:
        return currentDate.weekday >= DateTime.monday &&
            currentDate.weekday <= DateTime.friday;
      case RecurrenceType.weekends:
        return currentDate.weekday == DateTime.saturday ||
            currentDate.weekday == DateTime.sunday;
      case RecurrenceType.custom:
        if (schedule.customWeekdays.isEmpty) {
          return false;
        }
        return schedule.customWeekdays.contains(currentDate.weekday);
    }
  }

  ScheduleOccurrence _buildOccurrence(Schedule schedule, DateTime date) {
    final DateTime start = DateTime(
      date.year,
      date.month,
      date.day,
      schedule.start.hour,
      schedule.start.minute,
    );

    DateTime end = DateTime(
      date.year,
      date.month,
      date.day,
      schedule.end.hour,
      schedule.end.minute,
    );

    if (!end.isAfter(start)) {
      end = end.add(const Duration(days: 1));
    }

    return ScheduleOccurrence(schedule: schedule, start: start, end: end);
  }

  List<ScheduleOccurrence> expandOccurrencesInRange({
    required List<Schedule> schedules,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    final List<ScheduleOccurrence> items = <ScheduleOccurrence>[];

    for (final Schedule schedule in schedules.where((Schedule s) => s.enabled)) {
      DateTime cursor = _dateOnly(rangeStart);
      final DateTime until = _dateOnly(rangeEnd);
      while (!cursor.isAfter(until)) {
        if (_matchesDate(schedule, cursor)) {
          final ScheduleOccurrence occurrence = _buildOccurrence(schedule, cursor);
          if (occurrence.end.isAfter(rangeStart) &&
              occurrence.start.isBefore(rangeEnd)) {
            items.add(occurrence);
          }
        }
        cursor = cursor.add(const Duration(days: 1));
      }
    }

    items.sort((ScheduleOccurrence a, ScheduleOccurrence b) {
      return a.start.compareTo(b.start);
    });

    return items;
  }

  ScheduleOccurrence? nextOccurrence(
    List<Schedule> schedules,
    DateTime now,
  ) {
    final List<ScheduleOccurrence> candidates = expandOccurrencesInRange(
      schedules: schedules,
      rangeStart: now,
      rangeEnd: now.add(const Duration(days: 90)),
    );

    for (final ScheduleOccurrence occurrence in candidates) {
      if (occurrence.end.isAfter(now)) {
        return occurrence;
      }
    }
    return null;
  }

  List<String> detectConflicts(List<Schedule> schedules) {
    final DateTime now = DateTime.now();
    final List<ScheduleOccurrence> occurrences = expandOccurrencesInRange(
      schedules: schedules,
      rangeStart: now,
      rangeEnd: now.add(const Duration(days: 30)),
    );

    final Set<String> conflicts = <String>{};
    for (int i = 0; i < occurrences.length; i++) {
      for (int j = i + 1; j < occurrences.length; j++) {
        final ScheduleOccurrence a = occurrences[i];
        final ScheduleOccurrence b = occurrences[j];
        if (a.overlapsWith(b)) {
          final List<String> pair = <String>[a.schedule.title, b.schedule.title]..sort();
          final String key = '${pair[0]}|${pair[1]}|${a.start.toIso8601String()}';
          conflicts.add(key);
        }
      }
    }
    return conflicts.toList();
  }
}
