import '../models/schedule.dart';
import 'schedule_engine_service.dart';

class SmartSuggestionService {
  SmartSuggestionService(this._engine);

  final ScheduleEngineService _engine;

  List<String> buildSuggestions(List<Schedule> schedules) {
    if (schedules.isEmpty) {
      return <String>[
        'Create your first meeting schedule to start smart reminders.',
      ];
    }

    final Map<int, int> dayCounts = <int, int>{};
    for (final Schedule schedule in schedules) {
      switch (schedule.recurrence) {
        case RecurrenceType.daily:
          for (int day = DateTime.monday; day <= DateTime.sunday; day++) {
            dayCounts[day] = (dayCounts[day] ?? 0) + 1;
          }
          break;
        case RecurrenceType.weekdays:
          for (int day = DateTime.monday; day <= DateTime.friday; day++) {
            dayCounts[day] = (dayCounts[day] ?? 0) + 1;
          }
          break;
        case RecurrenceType.weekends:
          dayCounts[DateTime.saturday] = (dayCounts[DateTime.saturday] ?? 0) + 1;
          dayCounts[DateTime.sunday] = (dayCounts[DateTime.sunday] ?? 0) + 1;
          break;
        case RecurrenceType.custom:
          for (final int day in schedule.customWeekdays) {
            dayCounts[day] = (dayCounts[day] ?? 0) + 1;
          }
          break;
        case RecurrenceType.once:
          dayCounts[schedule.start.weekday] =
              (dayCounts[schedule.start.weekday] ?? 0) + 1;
          break;
      }
    }

    final List<String> suggestions = <String>[];
    final int? busiestDay = dayCounts.entries.isEmpty
        ? null
        : dayCounts.entries.reduce((MapEntry<int, int> a, MapEntry<int, int> b) {
            return a.value >= b.value ? a : b;
          }).key;

    if (busiestDay != null) {
      const List<String> dayNames = <String>[
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ];
      suggestions.add(
        'Your busiest meeting day is ${dayNames[busiestDay - 1]}. Consider a focused profile.',
      );
    }

    final int averageReminder =
        (schedules.map((Schedule s) => s.reminderMinutes).reduce((int a, int b) => a + b) /
                schedules.length)
            .round();
    suggestions.add('Average reminder is $averageReminder minutes before meetings.');

    final DateTime now = DateTime.now();
    final next = _engine.nextOccurrence(schedules, now);
    if (next != null) {
      suggestions.add('Next silence window starts at ${next.start.hour.toString().padLeft(2, '0')}:${next.start.minute.toString().padLeft(2, '0')}.');
    }

    return suggestions;
  }
}
