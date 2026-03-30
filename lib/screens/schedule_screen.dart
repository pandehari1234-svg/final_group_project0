import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/schedule.dart';
import '../services/app_controller.dart';
import '../widgets/schedule_tile.dart';
import 'add_edit_schedule_screen.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        return Scaffold(
          body: controller.schedules.isEmpty
              ? Center(child: Text(l10n.text('noSchedules')))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: controller.schedules.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Schedule schedule = controller.schedules[index];
                    return ScheduleTile(
                      schedule: schedule,
                      profile: controller.profileById(schedule.profileId),
                      languageCode: controller.settings.languageCode,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AddEditScheduleScreen(existing: schedule),
                          ),
                        );
                      },
                      onDelete: () => controller.deleteSchedule(schedule.id),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddEditScheduleScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: Text(l10n.text('addSchedule')),
          ),
        );
      },
    );
  }
}
