import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_controller.dart';
import '../widgets/permission_status_card.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  Future<void> _setPinDialog(BuildContext context, AppController controller) async {
    final TextEditingController pinController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Set PIN'),
          content: TextField(
            controller: pinController,
            maxLength: 6,
            keyboardType: TextInputType.number,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Enter PIN',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final String pin = pinController.text.trim();
                if (pin.length < 4) {
                  return;
                }
                await controller.setPinCode(pin);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Save PIN'),
            ),
          ],
        );
      },
    );
    pinController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Privacy & Security')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      title: const Text('Enable App Lock'),
                      value: controller.settings.appLockEnabled,
                      onChanged: controller.setAppLock,
                    ),
                    SwitchListTile(
                      title: const Text('Enable Biometric Unlock'),
                      subtitle: const Text('Falls back to PIN when unavailable'),
                      value: controller.settings.biometricEnabled,
                      onChanged: controller.setBiometricLock,
                    ),
                    ListTile(
                      title: const Text('PIN Management'),
                      subtitle: Text(
                        controller.settings.pinCode == null
                            ? 'No PIN set'
                            : 'PIN saved',
                      ),
                      trailing: Wrap(
                        spacing: 8,
                        children: <Widget>[
                          OutlinedButton(
                            onPressed: () => _setPinDialog(context, controller),
                            child: const Text('Set PIN'),
                          ),
                          if (controller.settings.pinCode != null)
                            TextButton(
                              onPressed: () => controller.setPinCode(null),
                              child: const Text('Clear'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Local Data Tools', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          FilledButton.icon(
                            onPressed: () async {
                              final String path = await controller.exportData();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Exported to: $path')),
                                );
                              }
                            },
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Export JSON'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final bool ok = await controller.importData();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(ok
                                        ? 'Import completed'
                                        : 'Import cancelled or failed'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.download),
                            label: const Text('Import JSON'),
                          ),
                          TextButton.icon(
                            onPressed: controller.refreshPermissionStatus,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Refresh Permissions'),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              await controller.requestEssentialPermissions();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Permission requests completed.')),
                                );
                              }
                            },
                            icon: const Icon(Icons.security),
                            label: const Text('Request Permissions'),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              final bool opened = await controller.openSystemSettings();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      opened
                                          ? 'Opened system settings.'
                                          : 'Unable to open system settings.',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Open System Settings'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              PermissionStatusCard(items: controller.permissionStatus),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Privacy Mode Info', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      const Text(
                        'This app is offline-first and privacy-first. No schedule, reminder, profile, or personal data leaves your device. There is no cloud sync, analytics, or background network API usage.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
