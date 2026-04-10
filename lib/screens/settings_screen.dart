import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../services/app_controller.dart';
import 'privacy_security_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        final AppLocalizations l10n = AppLocalizations.of(context);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(l10n.text('language'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: controller.settings.languageCode,
              items: AppLocalizations.languageNames.entries
                  .map(
                    (MapEntry<String, String> entry) => DropdownMenuItem<String>(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                if (value != null) {
                  controller.setLanguage(value);
                }
              },
            ),
            const SizedBox(height: 16),
            Text('Theme', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<AppThemeMode>(
              initialValue: controller.settings.appThemeMode,
              items: const <DropdownMenuItem<AppThemeMode>>[
                DropdownMenuItem<AppThemeMode>(
                  value: AppThemeMode.light,
                  child: Text('Light'),
                ),
                DropdownMenuItem<AppThemeMode>(
                  value: AppThemeMode.dark,
                  child: Text('Dark'),
                ),
              ],
              onChanged: (AppThemeMode? value) {
                if (value != null) {
                  controller.setThemeMode(value);
                }
              },
            ),
            const SizedBox(height: 16),
            Text('Default Reminder Minutes', style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: controller.settings.defaultReminderMinutes.toDouble(),
              min: 5,
              max: 60,
              divisions: 11,
              label: '${controller.settings.defaultReminderMinutes}',
              onChanged: (double value) {
                controller.setDefaultReminderMinutes(value.round());
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                title: const Text('Privacy Mode'),
                subtitle: const Text('Hide sensitive details in shared screens'),
                value: controller.settings.privacyModeEnabled,
                onChanged: controller.setPrivacyMode,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PrivacySecurityScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.privacy_tip),
              label: const Text('Open Privacy & Security'),
            ),
          ],
        );
      },
    );
  }
}
