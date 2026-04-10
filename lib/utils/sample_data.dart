import 'package:flutter/material.dart';

import '../models/meeting_profile.dart';
import '../models/schedule.dart';
import '../models/world_city.dart';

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
    return <Schedule>[];
  }

  static const List<WorldCity> cities = <WorldCity>[
    WorldCity(
      name: 'Sydney',
      country: 'Australia',
      utcOffsetMinutes: 600,
      timezoneId: 'Australia/Sydney',
    ),
    WorldCity(
      name: 'Kathmandu',
      country: 'Nepal',
      utcOffsetMinutes: 345,
      timezoneId: 'Asia/Kathmandu',
    ),
    WorldCity(
      name: 'London',
      country: 'United Kingdom',
      utcOffsetMinutes: 0,
      timezoneId: 'Europe/London',
    ),
    WorldCity(
      name: 'New York',
      country: 'USA',
      utcOffsetMinutes: -300,
      timezoneId: 'America/New_York',
    ),
    WorldCity(
      name: 'Tokyo',
      country: 'Japan',
      utcOffsetMinutes: 540,
      timezoneId: 'Asia/Tokyo',
    ),
  ];
}
