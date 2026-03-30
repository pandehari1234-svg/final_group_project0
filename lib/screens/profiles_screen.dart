import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meeting_profile.dart';
import '../models/schedule.dart';
import '../services/app_controller.dart';

class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  Future<void> _showCreateProfileDialog(BuildContext context) async {
    final AppController controller = context.read<AppController>();
    final TextEditingController nameController = TextEditingController();
    SoundModeType mode = SoundModeType.silent;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('New Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Profile name'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<SoundModeType>(
                initialValue: mode,
                items: SoundModeType.values
                    .map(
                      (SoundModeType value) => DropdownMenuItem<SoundModeType>(
                        value: value,
                        child: Text(value.name),
                      ),
                    )
                    .toList(),
                onChanged: (SoundModeType? value) {
                  if (value != null) {
                    mode = value;
                  }
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final String trimmed = nameController.text.trim();
                if (trimmed.isEmpty) {
                  return;
                }

                final String id = trimmed.toLowerCase().replaceAll(' ', '_');
                final MeetingProfile profile = MeetingProfile(
                  id: '${id}_${DateTime.now().millisecondsSinceEpoch}',
                  name: trimmed,
                  colorValue: Colors.teal.toARGB32(),
                  iconKey: 'label',
                  defaultMode: mode,
                );

                await controller.upsertProfile(profile);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Profiles')),
          body: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: controller.profiles.length,
            itemBuilder: (BuildContext context, int index) {
              final MeetingProfile profile = controller.profiles[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: profile.color.withValues(alpha: 0.2),
                    child: Icon(profile.icon, color: profile.color),
                  ),
                  title: Text(profile.name),
                  subtitle: Text('Default mode: ${profile.defaultMode.name}'),
                ),
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showCreateProfileDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Profile'),
          ),
        );
      },
    );
  }
}
