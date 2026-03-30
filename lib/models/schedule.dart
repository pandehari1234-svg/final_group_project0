enum RecurrenceType { once, daily, weekdays, weekends, custom }

enum SoundModeType { silent, vibrate }

class Schedule {
  Schedule({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.recurrence,
    required this.mode,
    required this.reminderMinutes,
    required this.profileId,
    this.enabled = true,
    this.customWeekdays = const <int>[],
    this.notes,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final RecurrenceType recurrence;
  final List<int> customWeekdays;
  final SoundModeType mode;
  final int reminderMinutes;
  final String profileId;
  final bool enabled;
  final String? notes;

  Schedule copyWith({
    String? id,
    String? title,
    DateTime? start,
    DateTime? end,
    RecurrenceType? recurrence,
    List<int>? customWeekdays,
    SoundModeType? mode,
    int? reminderMinutes,
    String? profileId,
    bool? enabled,
    String? notes,
  }) {
    return Schedule(
      id: id ?? this.id,
      title: title ?? this.title,
      start: start ?? this.start,
      end: end ?? this.end,
      recurrence: recurrence ?? this.recurrence,
      customWeekdays: customWeekdays ?? this.customWeekdays,
      mode: mode ?? this.mode,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      profileId: profileId ?? this.profileId,
      enabled: enabled ?? this.enabled,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'start': start.toIso8601String(),
      'end': end.toIso8601String(),
      'recurrence': recurrence.name,
      'customWeekdays': customWeekdays,
      'mode': mode.name,
      'reminderMinutes': reminderMinutes,
      'profileId': profileId,
      'enabled': enabled,
      'notes': notes,
    };
  }

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] as String,
      title: json['title'] as String,
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      recurrence: RecurrenceType.values.firstWhere(
        (RecurrenceType type) => type.name == json['recurrence'],
        orElse: () => RecurrenceType.once,
      ),
      customWeekdays: (json['customWeekdays'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic day) => day as int)
          .toList(),
      mode: SoundModeType.values.firstWhere(
        (SoundModeType item) => item.name == json['mode'],
        orElse: () => SoundModeType.silent,
      ),
      reminderMinutes: (json['reminderMinutes'] as num?)?.toInt() ?? 10,
      profileId: json['profileId'] as String? ?? 'meeting',
      enabled: json['enabled'] as bool? ?? true,
      notes: json['notes'] as String?,
    );
  }
}
