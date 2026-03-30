import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/meeting_profile.dart';
import '../models/schedule.dart';
import '../models/world_city.dart';

class LocalStorageService {
  static const String _schedulesKey = 'schedules_json';
  static const String _profilesKey = 'profiles_json';
  static const String _settingsKey = 'app_settings_json';
  static const String _worldCitiesKey = 'world_cities_json';

  Future<List<Schedule>> loadSchedules() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String jsonText = prefs.getString(_schedulesKey) ?? '[]';
    final List<dynamic> data = jsonDecode(jsonText) as List<dynamic>;
    return data
        .map((dynamic item) => Schedule.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSchedules(List<Schedule> schedules) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      schedules.map((Schedule item) => item.toJson()).toList(),
    );
    await prefs.setString(_schedulesKey, encoded);
  }

  Future<List<MeetingProfile>> loadProfiles() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String jsonText = prefs.getString(_profilesKey) ?? '[]';
    final List<dynamic> data = jsonDecode(jsonText) as List<dynamic>;
    return data
        .map(
          (dynamic item) => MeetingProfile.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveProfiles(List<MeetingProfile> profiles) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      profiles.map((MeetingProfile item) => item.toJson()).toList(),
    );
    await prefs.setString(_profilesKey, encoded);
  }

  Future<AppSettings> loadSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? jsonText = prefs.getString(_settingsKey);
    if (jsonText == null || jsonText.isEmpty) {
      return AppSettings();
    }
    return AppSettings.fromJson(jsonDecode(jsonText) as Map<String, dynamic>);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<List<WorldCity>> loadWorldCities() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String jsonText = prefs.getString(_worldCitiesKey) ?? '[]';
    final List<dynamic> data = jsonDecode(jsonText) as List<dynamic>;
    return data
        .map((dynamic item) => WorldCity.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveWorldCities(List<WorldCity> cities) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      cities.map((WorldCity city) => city.toJson()).toList(),
    );
    await prefs.setString(_worldCitiesKey, encoded);
  }

  Future<void> saveAll({
    required List<Schedule> schedules,
    required List<MeetingProfile> profiles,
    required AppSettings settings,
  }) async {
    await saveSchedules(schedules);
    await saveProfiles(profiles);
    await saveSettings(settings);
  }
}
