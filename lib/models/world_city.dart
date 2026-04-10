import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class WorldCity {
  const WorldCity({
    required this.name,
    required this.country,
    required this.utcOffsetMinutes,
    this.timezoneId,
  });

  final String name;
  final String country;
  final int utcOffsetMinutes;
  final String? timezoneId;

  static bool _timeZonesInitialized = false;

  static void _ensureTimeZonesInitialized() {
    if (_timeZonesInitialized) {
      return;
    }
    tz_data.initializeTimeZones();
    _timeZonesInitialized = true;
  }

  int get currentUtcOffsetMinutes {
    if (timezoneId != null && timezoneId!.isNotEmpty) {
      try {
        _ensureTimeZonesInitialized();
        final tz.Location location = tz.getLocation(timezoneId!);
        final tz.TZDateTime now = tz.TZDateTime.now(location);
        return now.timeZoneOffset.inMinutes;
      } catch (_) {
        // Fallback to legacy fixed offset for invalid or unknown zone IDs.
      }
    }
    return utcOffsetMinutes;
  }

  DateTime nowInCity() {
    if (timezoneId != null && timezoneId!.isNotEmpty) {
      try {
        _ensureTimeZonesInitialized();
        final tz.Location location = tz.getLocation(timezoneId!);
        return tz.TZDateTime.now(location);
      } catch (_) {
        // Fallback to legacy fixed offset for invalid or unknown zone IDs.
      }
    }
    return DateTime.now().toUtc().add(Duration(minutes: utcOffsetMinutes));
  }

  String get utcOffsetLabel {
    final int effectiveOffset = currentUtcOffsetMinutes;
    final int absolute = effectiveOffset.abs();
    final int hours = absolute ~/ 60;
    final int minutes = absolute % 60;
    final String sign = effectiveOffset >= 0 ? '+' : '-';
    return 'UTC $sign${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'country': country,
      'utcOffsetMinutes': utcOffsetMinutes,
      'timezoneId': timezoneId,
    };
  }

  factory WorldCity.fromJson(Map<String, dynamic> json) {
    final int? offsetMinutes = (json['utcOffsetMinutes'] as num?)?.toInt();
    final int? legacyHours = (json['utcOffsetHours'] as num?)?.toInt();

    return WorldCity(
      name: json['name'] as String,
      country: json['country'] as String,
      utcOffsetMinutes: offsetMinutes ?? ((legacyHours ?? 0) * 60),
      timezoneId: json['timezoneId'] as String?,
    );
  }
}
