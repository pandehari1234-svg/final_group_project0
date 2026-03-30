import 'package:final_group_project/models/schedule.dart';
import 'package:final_group_project/services/schedule_engine_service.dart';
import 'package:final_group_project/services/smart_suggestion_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final SmartSuggestionService service =
      SmartSuggestionService(ScheduleEngineService());

  test('returns onboarding suggestion when there are no schedules', () {
    final List<String> suggestions = service.buildSuggestions(const <Schedule>[]);
    expect(suggestions, isNotEmpty);
  });

  test('returns multi-item suggestions with schedules', () {
    final Schedule schedule = Schedule(
      id: 's1',
      title: 'Test',
      start: DateTime(2026, 3, 30, 9),
      end: DateTime(2026, 3, 30, 10),
      recurrence: RecurrenceType.weekdays,
      mode: SoundModeType.silent,
      reminderMinutes: 15,
      profileId: 'meeting',
    );

    final List<String> suggestions = service.buildSuggestions(<Schedule>[schedule]);
    expect(suggestions.length, greaterThanOrEqualTo(2));
  });
}
