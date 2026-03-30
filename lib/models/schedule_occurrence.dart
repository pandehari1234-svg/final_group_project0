import 'schedule.dart';

class ScheduleOccurrence {
  const ScheduleOccurrence({
    required this.schedule,
    required this.start,
    required this.end,
  });

  final Schedule schedule;
  final DateTime start;
  final DateTime end;

  bool overlapsWith(ScheduleOccurrence other) {
    return start.isBefore(other.end) && end.isAfter(other.start);
  }
}
