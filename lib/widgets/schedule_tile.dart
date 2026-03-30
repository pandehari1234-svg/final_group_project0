import 'package:flutter/material.dart';

import '../models/meeting_profile.dart';
import '../models/schedule.dart';
import '../utils/app_formatters.dart';

class ScheduleTile extends StatelessWidget {
  const ScheduleTile({
    super.key,
    required this.schedule,
    required this.profile,
    required this.languageCode,
    required this.onTap,
    required this.onDelete,
  });

  final Schedule schedule;
  final MeetingProfile profile;
  final String languageCode;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: profile.color.withValues(alpha: 0.2),
          child: Icon(profile.icon, color: profile.color),
        ),
        title: Text(schedule.title),
        subtitle: Text(
          '${AppFormatters.time(schedule.start, languageCode)} - ${AppFormatters.time(schedule.end, languageCode)} | ${schedule.recurrence.name}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
