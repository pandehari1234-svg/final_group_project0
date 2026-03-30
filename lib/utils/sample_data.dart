import 'package:flutter/material.dart';

import '../models/meeting_profile.dart';
import '../models/schedule.dart';
import '../models/world_city.dart';
import 'id_generator.dart';

class SampleData {
  static List<MeetingProfile> profiles() {
    return <MeetingProfile>[
      MeetingProfile(
        id: 'study',
        name: 'Study',
        colorValue: Colors.indigo.toARGB32(),
        iconKey: 'menu_book',
        defaultMode: SoundModeType.vibrate,
        description: 'Focused solo sessions and classes',
      ),
      MeetingProfile(
        id: 'work',
        name: 'Work',
        colorValue: Colors.blue.toARGB32(),
        iconKey: 'work',
        defaultMode: SoundModeType.silent,
        description: 'Professional meetings and calls',
      ),
      MeetingProfile(
        id: 'sleep',
        name: 'Sleep',
        colorValue: Colors.deepPurple.toARGB32(),
        iconKey: 'bed',
        defaultMode: SoundModeType.silent,
        description: 'Night routine and quiet hours',
      ),
      MeetingProfile(
        id: 'meeting',
        name: 'Meeting',
        colorValue: Colors.green.toARGB32(),
        iconKey: 'groups',
        defaultMode: SoundModeType.silent,
        description: 'General meetings and events',
      ),
    ];
  }

  static List<Schedule> schedules() {
    final DateTime now = DateTime.now();

    final DateTime classStart = DateTime(now.year, now.month, now.day, 9, 0);
    final DateTime classEnd = DateTime(now.year, now.month, now.day, 10, 30);

    final DateTime projectStart = DateTime(now.year, now.month, now.day, 14, 0);
    final DateTime projectEnd = DateTime(now.year, now.month, now.day, 15, 0);

    return <Schedule>[
      Schedule(
        id: IdGenerator.newId(),
        title: 'Morning Class',
        start: classStart,
        end: classEnd,
        recurrence: RecurrenceType.weekdays,
        mode: SoundModeType.vibrate,
        reminderMinutes: 20,
        profileId: 'study',
      ),
      Schedule(
        id: IdGenerator.newId(),
        title: 'Capstone Standup',
        start: projectStart,
        end: projectEnd,
        recurrence: RecurrenceType.custom,
        customWeekdays: const <int>[DateTime.monday, DateTime.wednesday, DateTime.friday],
        mode: SoundModeType.silent,
        reminderMinutes: 15,
        profileId: 'work',
      ),
    ];
  }

  static const List<WorldCity> cities = <WorldCity>[
    WorldCity(name: 'Sydney', country: 'Australia', utcOffsetMinutes: 600),
    WorldCity(name: 'Kathmandu', country: 'Nepal', utcOffsetMinutes: 345),
    WorldCity(name: 'London', country: 'United Kingdom', utcOffsetMinutes: 0),
    WorldCity(name: 'New York', country: 'USA', utcOffsetMinutes: -300),
    WorldCity(name: 'Tokyo', country: 'Japan', utcOffsetMinutes: 540),
  ];
}
