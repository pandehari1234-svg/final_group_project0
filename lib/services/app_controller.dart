import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/meeting_profile.dart';
import '../models/schedule.dart';
import '../models/schedule_occurrence.dart';
import '../models/world_city.dart';
import '../l10n/app_localizations.dart';
import '../utils/id_generator.dart';
import '../utils/sample_data.dart';
import 'export_import_service.dart';
import 'local_storage_service.dart';
import 'notification_service.dart';
import 'permission_dashboard_service.dart';
import 'phone_mode_service.dart';
import 'schedule_engine_service.dart';
import 'smart_suggestion_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required LocalStorageService storageService,
    required ScheduleEngineService scheduleEngineService,
    required NotificationService notificationService,
    required PhoneModeService phoneModeService,
    required SmartSuggestionService suggestionService,
    required ExportImportService exportImportService,
    required PermissionDashboardService permissionDashboardService,
  })  : _storage = storageService,
        _engine = scheduleEngineService,
        _notifications = notificationService,
        _phoneMode = phoneModeService,
        _suggestions = suggestionService,
        _exportImport = exportImportService,
        _permissionDashboard = permissionDashboardService;

  final LocalStorageService _storage;
  final ScheduleEngineService _engine;
  final NotificationService _notifications;
  final PhoneModeService _phoneMode;
  final SmartSuggestionService _suggestions;
  final ExportImportService _exportImport;
  final PermissionDashboardService _permissionDashboard;

  bool _isInitialized = false;
  bool _isBusy = false;
  String? _initializationError;
  bool _startupPermissionCheckComplete = false;
  bool _startupRequirementsGranted = false;
  List<String> _missingStartupPermissions = <String>[];
  bool _exactAlarmPermissionGranted = true;

  List<Schedule> _schedules = <Schedule>[];
  List<MeetingProfile> _profiles = <MeetingProfile>[];
  List<WorldCity> _worldCities = <WorldCity>[];
  AppSettings _settings = AppSettings();
  List<PermissionStatusItem> _permissionStatus = <PermissionStatusItem>[];
  Timer? _runtimeModeTimer;
  Timer? _quickActionTimer;
  String? _lastAppliedRuntimeKey;
  DateTime? _quickActionActiveUntil;
  String? _quickActionLabel;

  bool get isInitialized => _isInitialized;
  bool get isBusy => _isBusy;
  String? get initializationError => _initializationError;
  bool get startupPermissionCheckComplete => _startupPermissionCheckComplete;
  bool get startupRequirementsGranted => _startupRequirementsGranted;
  List<String> get missingStartupPermissions =>
      List<String>.unmodifiable(_missingStartupPermissions);
  bool get exactAlarmPermissionGranted => _exactAlarmPermissionGranted;

  List<Schedule> get schedules => List<Schedule>.unmodifiable(_schedules);
  List<MeetingProfile> get profiles => List<MeetingProfile>.unmodifiable(_profiles);
  AppSettings get settings => _settings;
  List<PermissionStatusItem> get permissionStatus =>
      List<PermissionStatusItem>.unmodifiable(_permissionStatus);
  DateTime? get quickActionActiveUntil => _quickActionActiveUntil;
  String? get quickActionLabel => _quickActionLabel;
  bool get supportsPhoneSoundControl => _phoneMode.supportsPhoneSoundControl;

  List<WorldCity> get worldCities => List<WorldCity>.unmodifiable(_worldCities);

  Future<void> bootstrapApp() async {
    _isBusy = true;
    _initializationError = null;
    _startupPermissionCheckComplete = false;
    _startupRequirementsGranted = false;
    _missingStartupPermissions = <String>[];
    notifyListeners();

    try {
      final StartupPermissionGateStatus permissionStatus =
          await _notifications.requestStartupPermissions();
      _startupPermissionCheckComplete = true;
      _startupRequirementsGranted = permissionStatus.requiredGranted;
      _missingStartupPermissions = permissionStatus.missingRequiredPermissions;
      _exactAlarmPermissionGranted = permissionStatus.exactAlarmGranted;

      if (!_startupRequirementsGranted) {
        _isInitialized = false;
        _isBusy = false;
        notifyListeners();
        return;
      }

      await initialize();
    } catch (e) {
      _startupPermissionCheckComplete = true;
      _startupRequirementsGranted = false;
      _isInitialized = false;
      _isBusy = false;
      _initializationError = 'Initialization failed: $e';
      notifyListeners();
    }
  }

  Future<void> initialize() async {
    _isBusy = true;
    _initializationError = null;
    notifyListeners();

    try {
      await _notifications.initialize();

      _profiles = await _storage.loadProfiles();
      _schedules = await _storage.loadSchedules();
      _worldCities = await _storage.loadWorldCities();
      _settings = await _storage.loadSettings();

      if (_profiles.isEmpty) {
        _profiles = SampleData.profiles();
      }

      if (_worldCities.isEmpty) {
        _worldCities = List<WorldCity>.from(SampleData.cities);
      }

      _worldCities = _withKnownTimezones(_worldCities);

      final bool isLanguageSupported = AppLocalizations.supportedLocales
          .map((Locale locale) => locale.languageCode)
          .contains(_settings.languageCode);
      if (_settings.languageCode.isEmpty || !isLanguageSupported) {
        _settings = _settings.copyWith(languageCode: 'en');
      }

      await _persistAll();
      await _notifications.scheduleReminders(_schedules);
      _exactAlarmPermissionGranted = _notifications.exactAlarmPermissionGranted;
      _permissionStatus = await _permissionDashboard.buildStatus();
      _startRuntimeModeTimer();

      _isInitialized = true;
      _isBusy = false;
      notifyListeners();
    } catch (e) {
      _isInitialized = false;
      _isBusy = false;
      _initializationError = 'Initialization failed: $e';
      notifyListeners();
    }
  }

  Future<void> resetLocalDataAndReinitialize() async {
    _profiles = SampleData.profiles();
    _schedules = <Schedule>[];
    _worldCities = List<WorldCity>.from(SampleData.cities);
    _settings = AppSettings();
    await _persistAll();
    await initialize();
  }

  Future<void> addWorldCity(WorldCity city) async {
    final bool exists = _worldCities.any(
      (WorldCity item) =>
          item.name.toLowerCase() == city.name.toLowerCase() &&
          item.country.toLowerCase() == city.country.toLowerCase(),
    );

    if (exists) {
      return;
    }

    _worldCities = <WorldCity>[..._worldCities, city];
    await _storage.saveWorldCities(_worldCities);
    notifyListeners();
  }

  Future<void> removeWorldCity(WorldCity city) async {
    _worldCities = _worldCities
        .where(
          (WorldCity item) =>
              !(item.name == city.name &&
                  item.country == city.country &&
                  item.utcOffsetMinutes == city.utcOffsetMinutes),
        )
        .toList();
    await _storage.saveWorldCities(_worldCities);
    notifyListeners();
  }

  Future<void> addSchedule(Schedule schedule) async {
    _schedules = <Schedule>[..._schedules, schedule];
    await _persistSchedulesAndNotifications();
  }

  Future<void> updateSchedule(Schedule schedule) async {
    _schedules = _schedules
        .map((Schedule item) => item.id == schedule.id ? schedule : item)
        .toList();
    await _persistSchedulesAndNotifications();
  }

  Future<void> deleteSchedule(String id) async {
    _schedules = _schedules.where((Schedule schedule) => schedule.id != id).toList();
    await _persistSchedulesAndNotifications();
  }

  Future<void> upsertProfile(MeetingProfile profile) async {
    final int index = _profiles.indexWhere((MeetingProfile p) => p.id == profile.id);
    if (index == -1) {
      _profiles = <MeetingProfile>[..._profiles, profile];
    } else {
      _profiles[index] = profile;
    }
    await _storage.saveProfiles(_profiles);
    notifyListeners();
  }

  MeetingProfile profileById(String id) {
    return _profiles.firstWhere(
      (MeetingProfile p) => p.id == id,
      orElse: () => _profiles.first,
    );
  }

  List<ScheduleOccurrence> weeklyOccurrences(DateTime weekStart) {
    return _engine.expandOccurrencesInRange(
      schedules: _schedules,
      rangeStart: weekStart,
      rangeEnd: weekStart.add(const Duration(days: 7)),
    );
  }

  ScheduleOccurrence? nextScheduleOccurrence() {
    return _engine.nextOccurrence(_schedules, DateTime.now());
  }

  List<String> conflictMessages() {
    final List<String> raw = _engine.detectConflicts(_schedules);
    return raw.map((String e) {
      final List<String> pieces = e.split('|');
      if (pieces.length < 3) {
        return e;
      }
      return 'Conflict: ${pieces[0]} overlaps with ${pieces[1]}';
    }).toList();
  }

  List<String> smartSuggestions() {
    return _suggestions.buildSuggestions(_schedules);
  }

  Future<void> setLanguage(String code) async {
    _settings = _settings.copyWith(languageCode: code);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setDefaultReminderMinutes(int minutes) async {
    _settings = _settings.copyWith(defaultReminderMinutes: minutes);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setPrivacyMode(bool value) async {
    _settings = _settings.copyWith(privacyModeEnabled: value);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    _settings = _settings.copyWith(appThemeMode: mode);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setAppLock(bool enabled) async {
    _settings = _settings.copyWith(appLockEnabled: enabled);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setPinCode(String? pinCode) async {
    _settings = _settings.copyWith(pinCode: pinCode, clearPinCode: pinCode == null);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  bool unlockWithPin(String input) {
    final String? savedPin = _settings.pinCode;
    if (savedPin == null || savedPin.isEmpty) {
      return false;
    }
    return input == savedPin;
  }

  Future<bool> runQuickActionSilence30Minutes() async {
    return _runManagedQuickAction(
      mode: SoundModeType.silent,
      duration: const Duration(minutes: 30),
      label: 'Silence for 30 minutes',
    );
  }

  Future<bool> runQuickActionVibrate1Hour() async {
    return _runManagedQuickAction(
      mode: SoundModeType.vibrate,
      duration: const Duration(hours: 1),
      label: 'Vibrate for 1 hour',
    );
  }

  Future<bool> runQuickActionUntilNextMeeting() async {
    final ScheduleOccurrence? next = nextScheduleOccurrence();
    if (next == null) {
      return false;
    }

    final Duration untilNext = next.start.difference(DateTime.now());
    if (untilNext <= Duration.zero) {
      return false;
    }

    return _runManagedQuickAction(
      mode: SoundModeType.silent,
      duration: untilNext,
      label: 'Silence until next meeting',
    );
  }

  Future<void> applyModeNow(SoundModeType mode) async {
    await _phoneMode.applyMode(mode);
  }

  Future<void> refreshPermissionStatus() async {
    _permissionStatus = await _permissionDashboard.buildStatus();
    notifyListeners();
  }

  Future<void> requestEssentialPermissions() async {
    await _permissionDashboard.requestEssentialPermissions();
    await refreshPermissionStatus();
  }

  Future<void> retryStartupPermissionFlow() async {
    await bootstrapApp();
  }

  Future<bool> openSystemSettings() {
    return _permissionDashboard.openSystemSettings();
  }

  Future<String> exportData() async {
    return _exportImport.exportData(
      schedules: _schedules,
      profiles: _profiles,
      settings: _settings,
    );
  }

  Future<bool> importData() async {
    final Map<String, dynamic>? data = await _exportImport.importDataFromFilePicker();
    if (data == null) {
      return false;
    }

    final List<dynamic> schedulesJson = data['schedules'] as List<dynamic>? ?? <dynamic>[];
    final List<dynamic> profilesJson = data['profiles'] as List<dynamic>? ?? <dynamic>[];
    final Map<String, dynamic>? settingsJson = data['settings'] as Map<String, dynamic>?;

    _schedules = schedulesJson
        .map((dynamic item) => Schedule.fromJson(item as Map<String, dynamic>))
        .toList();
    _profiles = profilesJson
        .map((dynamic item) => MeetingProfile.fromJson(item as Map<String, dynamic>))
        .toList();
    _settings = settingsJson == null ? AppSettings() : AppSettings.fromJson(settingsJson);

    if (_profiles.isEmpty) {
      _profiles = SampleData.profiles();
    }

    await _persistAll();
    await _notifications.scheduleReminders(_schedules);
    notifyListeners();
    return true;
  }

  Schedule buildNewScheduleTemplate() {
    final DateTime now = DateTime.now();
    final DateTime start = DateTime(now.year, now.month, now.day, now.hour + 1);
    final DateTime end = start.add(const Duration(hours: 1));

    return Schedule(
      id: IdGenerator.newId(),
      title: 'New Meeting',
      start: start,
      end: end,
      recurrence: RecurrenceType.once,
      mode: SoundModeType.silent,
      reminderMinutes: _settings.defaultReminderMinutes,
      profileId: _profiles.first.id,
    );
  }

  Future<void> _persistSchedulesAndNotifications() async {
    await _storage.saveSchedules(_schedules);
    await _notifications.scheduleReminders(_schedules);
    notifyListeners();
  }

  void _startRuntimeModeTimer() {
    _runtimeModeTimer?.cancel();
    _runtimeModeTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _evaluateRuntimeMode();
    });
    _evaluateRuntimeMode();
  }

  Future<void> _evaluateRuntimeMode() async {
    if (_quickActionActiveUntil != null && _quickActionActiveUntil!.isAfter(DateTime.now())) {
      return;
    }

    final DateTime now = DateTime.now();
    final List<ScheduleOccurrence> active = _engine
        .expandOccurrencesInRange(
          schedules: _schedules,
          rangeStart: now.subtract(const Duration(minutes: 1)),
          rangeEnd: now.add(const Duration(minutes: 1)),
        )
        .where((ScheduleOccurrence item) {
      return item.start.isBefore(now) && item.end.isAfter(now);
    }).toList();

    if (active.isEmpty) {
      _lastAppliedRuntimeKey = null;
      return;
    }

    final ScheduleOccurrence top = active.first;
    final String runtimeKey = '${top.schedule.id}_${top.start.toIso8601String()}';
    if (runtimeKey == _lastAppliedRuntimeKey) {
      return;
    }

    _lastAppliedRuntimeKey = runtimeKey;
    await _phoneMode.applyMode(top.schedule.mode);
  }

  Future<bool> _runManagedQuickAction({
    required SoundModeType mode,
    required Duration duration,
    required String label,
  }) async {
    final bool applied = await _phoneMode.applyMode(mode);
    if (!applied) {
      return false;
    }

    _quickActionTimer?.cancel();
    _quickActionLabel = label;
    _quickActionActiveUntil = DateTime.now().add(duration);
    notifyListeners();

    _quickActionTimer = Timer(duration, () {
      _quickActionActiveUntil = null;
      _quickActionLabel = null;
      _evaluateRuntimeMode();
      notifyListeners();
    });

    return true;
  }

  @override
  void dispose() {
    _runtimeModeTimer?.cancel();
    _quickActionTimer?.cancel();
    super.dispose();
  }

  Future<void> _persistAll() async {
    await _storage.saveAll(
      schedules: _schedules,
      profiles: _profiles,
      settings: _settings,
    );
    await _storage.saveWorldCities(_worldCities);
  }

  static const Map<String, String> _knownCityTimezones = <String, String>{
    'sydney|australia': 'Australia/Sydney',
    'kathmandu|nepal': 'Asia/Kathmandu',
    'london|united kingdom': 'Europe/London',
    'new york|usa': 'America/New_York',
    'tokyo|japan': 'Asia/Tokyo',
  };

  List<WorldCity> _withKnownTimezones(List<WorldCity> cities) {
    return cities.map((WorldCity city) {
      if (city.timezoneId != null && city.timezoneId!.isNotEmpty) {
        return city;
      }

      final String key = '${city.name.trim().toLowerCase()}|${city.country.trim().toLowerCase()}';
      final String? timezoneId = _knownCityTimezones[key];
      if (timezoneId == null) {
        return city;
      }

      return WorldCity(
        name: city.name,
        country: city.country,
        utcOffsetMinutes: city.utcOffsetMinutes,
        timezoneId: timezoneId,
      );
    }).toList();
  }
}
