enum AppThemeMode { light, dark }

class AppSettings {
  AppSettings({
    this.languageCode = 'en',
    this.defaultReminderMinutes = 10,
    this.privacyModeEnabled = false,
    this.appThemeMode = AppThemeMode.light,
    this.appLockEnabled = false,
    this.pinCode,
  });

  final String languageCode;
  final int defaultReminderMinutes;
  final bool privacyModeEnabled;
  final AppThemeMode appThemeMode;
  final bool appLockEnabled;
  final String? pinCode;

  AppSettings copyWith({
    String? languageCode,
    int? defaultReminderMinutes,
    bool? privacyModeEnabled,
    AppThemeMode? appThemeMode,
    bool? appLockEnabled,
    String? pinCode,
    bool clearPinCode = false,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      defaultReminderMinutes: defaultReminderMinutes ?? this.defaultReminderMinutes,
      privacyModeEnabled: privacyModeEnabled ?? this.privacyModeEnabled,
      appThemeMode: appThemeMode ?? this.appThemeMode,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      pinCode: clearPinCode ? null : (pinCode ?? this.pinCode),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'languageCode': languageCode,
      'defaultReminderMinutes': defaultReminderMinutes,
      'privacyModeEnabled': privacyModeEnabled,
      'appThemeMode': appThemeMode.name,
      'appLockEnabled': appLockEnabled,
      'pinCode': pinCode,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      languageCode: json['languageCode'] as String? ?? 'en',
      defaultReminderMinutes: (json['defaultReminderMinutes'] as num?)?.toInt() ?? 10,
      privacyModeEnabled: json['privacyModeEnabled'] as bool? ?? false,
      appThemeMode: AppThemeMode.values.firstWhere(
        (AppThemeMode mode) => mode.name == json['appThemeMode'],
        orElse: () => AppThemeMode.light,
      ),
      appLockEnabled: json['appLockEnabled'] as bool? ?? false,
      pinCode: json['pinCode'] as String?,
    );
  }
}
