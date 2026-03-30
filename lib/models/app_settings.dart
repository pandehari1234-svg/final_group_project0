class AppSettings {
  AppSettings({
    this.languageCode = 'en',
    this.defaultReminderMinutes = 10,
    this.privacyModeEnabled = false,
    this.appLockEnabled = false,
    this.biometricEnabled = false,
    this.pinCode,
  });

  final String languageCode;
  final int defaultReminderMinutes;
  final bool privacyModeEnabled;
  final bool appLockEnabled;
  final bool biometricEnabled;
  final String? pinCode;

  AppSettings copyWith({
    String? languageCode,
    int? defaultReminderMinutes,
    bool? privacyModeEnabled,
    bool? appLockEnabled,
    bool? biometricEnabled,
    String? pinCode,
    bool clearPinCode = false,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      defaultReminderMinutes: defaultReminderMinutes ?? this.defaultReminderMinutes,
      privacyModeEnabled: privacyModeEnabled ?? this.privacyModeEnabled,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      pinCode: clearPinCode ? null : (pinCode ?? this.pinCode),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'languageCode': languageCode,
      'defaultReminderMinutes': defaultReminderMinutes,
      'privacyModeEnabled': privacyModeEnabled,
      'appLockEnabled': appLockEnabled,
      'biometricEnabled': biometricEnabled,
      'pinCode': pinCode,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      languageCode: json['languageCode'] as String? ?? 'en',
      defaultReminderMinutes: (json['defaultReminderMinutes'] as num?)?.toInt() ?? 10,
      privacyModeEnabled: json['privacyModeEnabled'] as bool? ?? false,
      appLockEnabled: json['appLockEnabled'] as bool? ?? false,
      biometricEnabled: json['biometricEnabled'] as bool? ?? false,
      pinCode: json['pinCode'] as String?,
    );
  }
}
