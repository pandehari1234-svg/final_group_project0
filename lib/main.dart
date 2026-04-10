import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'models/app_settings.dart';
import 'screens/app_shell.dart';
import 'screens/lock_screen.dart';
import 'services/app_controller.dart';
import 'services/export_import_service.dart';
import 'services/local_storage_service.dart';
import 'services/notification_service.dart';
import 'services/permission_dashboard_service.dart';
import 'services/phone_mode_service.dart';
import 'services/schedule_engine_service.dart';
import 'services/smart_suggestion_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final ScheduleEngineService engine = ScheduleEngineService();
  final AppController controller = AppController(
    storageService: LocalStorageService(),
    scheduleEngineService: engine,
    notificationService: NotificationService(engine),
    phoneModeService: PhoneModeService(),
    suggestionService: SmartSuggestionService(engine),
    exportImportService: ExportImportService(),
    permissionDashboardService: PermissionDashboardService(),
  );

  runApp(
    ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: const SmartMeetingApp(),
    ),
  );
}

class SmartMeetingApp extends StatefulWidget {
  const SmartMeetingApp({super.key});

  @override
  State<SmartMeetingApp> createState() => _SmartMeetingAppState();
}

class _SmartMeetingAppState extends State<SmartMeetingApp>
    with WidgetsBindingObserver {
  bool _unlocked = false;
  bool _sentToBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppController>().bootstrapApp();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _sentToBackground = true;
      return;
    }

    if (state == AppLifecycleState.resumed && _sentToBackground) {
      _sentToBackground = false;
      if (mounted) {
        setState(() {
          _unlocked = false;
        });
      }
    }
  }

  ThemeMode _themeModeFromSettings(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        if (!controller.startupPermissionCheckComplete ||
            (controller.isBusy && !controller.isInitialized)) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        if (!controller.startupRequirementsGranted) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.security_outlined, size: 54),
                        const SizedBox(height: 12),
                        Text(
                          'Permissions Required',
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'This app requires the following permission to continue:',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ...controller.missingStartupPermissions.map(
                          (String permission) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                const Icon(Icons.block, size: 18, color: Colors.red),
                                const SizedBox(width: 6),
                                Text(permission),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            FilledButton(
                              onPressed: controller.retryStartupPermissionFlow,
                              child: const Text('Retry Permissions'),
                            ),
                            OutlinedButton(
                              onPressed: controller.openSystemSettings,
                              child: const Text('Open App Settings'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final Locale locale = Locale(controller.settings.languageCode);

        final bool lockRequired =
          controller.settings.appLockEnabled &&
            (controller.settings.pinCode?.isNotEmpty ?? false);

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Smart Meeting Assistant',
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: _themeModeFromSettings(controller.settings.appThemeMode),
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF115173),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF115173),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: controller.initializationError != null
              ? Scaffold(
                  body: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.error_outline, size: 48, color: Colors.red),
                            const SizedBox(height: 12),
                            Text(
                              'Startup failed',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              controller.initializationError!,
                              textAlign: TextAlign.center,
                            ),
                            if (!controller.exactAlarmPermissionGranted) ...<Widget>[
                              const SizedBox(height: 8),
                              const Text(
                                'Exact alarm permission is not granted. Reminders will be scheduled approximately.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                FilledButton(
                                  onPressed: controller.initialize,
                                  child: const Text('Retry'),
                                ),
                                OutlinedButton(
                                  onPressed: controller.resetLocalDataAndReinitialize,
                                  child: const Text('Reset Local Data'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : !controller.isInitialized
                  ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : lockRequired && !_unlocked
                  ? LockScreen(
                      onUnlocked: () {
                        setState(() {
                          _unlocked = true;
                        });
                      },
                    )
                  : const AppShell(),
        );
      },
    );
  }
}
