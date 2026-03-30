import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'screens/app_shell.dart';
import 'screens/lock_screen.dart';
import 'services/app_controller.dart';
import 'services/export_import_service.dart';
import 'services/local_storage_service.dart';
import 'services/notification_service.dart';
import 'services/permission_dashboard_service.dart';
import 'services/phone_mode_service.dart';
import 'services/schedule_engine_service.dart';
import 'services/security_service.dart';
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
    securityService: SecurityService(),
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

class _SmartMeetingAppState extends State<SmartMeetingApp> {
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppController>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        final Locale locale = Locale(controller.settings.languageCode);

        final bool lockRequired =
            controller.settings.appLockEnabled &&
                (controller.settings.pinCode != null ||
                    controller.settings.biometricEnabled);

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
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF115173)),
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
