class WorldCity {
  const WorldCity({
    required this.name,
    required this.country,
    required this.utcOffsetMinutes,
  });

  final String name;
  final String country;
  final int utcOffsetMinutes;

  DateTime nowInCity() {
    return DateTime.now().toUtc().add(Duration(minutes: utcOffsetMinutes));
  }

  String get utcOffsetLabel {
    final int absolute = utcOffsetMinutes.abs();
    final int hours = absolute ~/ 60;
    final int minutes = absolute % 60;
    final String sign = utcOffsetMinutes >= 0 ? '+' : '-';
    return 'UTC $sign${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'country': country,
      'utcOffsetMinutes': utcOffsetMinutes,
    };
  }

  factory WorldCity.fromJson(Map<String, dynamic> json) {
    final int? offsetMinutes = (json['utcOffsetMinutes'] as num?)?.toInt();
    final int? legacyHours = (json['utcOffsetHours'] as num?)?.toInt();

    return WorldCity(
      name: json['name'] as String,
      country: json['country'] as String,
      utcOffsetMinutes: offsetMinutes ?? ((legacyHours ?? 0) * 60),
    );
  }
}
