import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule.dart';
import '../services/app_controller.dart';

class AddEditScheduleScreen extends StatefulWidget {
  const AddEditScheduleScreen({super.key, this.existing});

  final Schedule? existing;

  @override
  State<AddEditScheduleScreen> createState() => _AddEditScheduleScreenState();
}

class _AddEditScheduleScreenState extends State<AddEditScheduleScreen> {
  late TextEditingController _titleController;
  late TextEditingController _notesController;

  late Schedule _draft;

  @override
  void initState() {
    super.initState();
    final AppController controller = context.read<AppController>();
    _draft = widget.existing ?? controller.buildNewScheduleTemplate();

    _titleController = TextEditingController(text: _draft.title);
    _notesController = TextEditingController(text: _draft.notes ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final TimeOfDay initial = TimeOfDay.fromDateTime(isStart ? _draft.start : _draft.end);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (picked == null) {
      return;
    }

    final DateTime source = isStart ? _draft.start : _draft.end;
    final DateTime updated = DateTime(
      source.year,
      source.month,
      source.day,
      picked.hour,
      picked.minute,
    );

    setState(() {
      _draft = isStart ? _draft.copyWith(start: updated) : _draft.copyWith(end: updated);
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime initial = isStart ? _draft.start : _draft.end;
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: initial,
    );

    if (picked == null) {
      return;
    }

    setState(() {
      if (isStart) {
        _draft = _draft.copyWith(
          start: DateTime(picked.year, picked.month, picked.day, _draft.start.hour, _draft.start.minute),
        );
      } else {
        _draft = _draft.copyWith(
          end: DateTime(picked.year, picked.month, picked.day, _draft.end.hour, _draft.end.minute),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = context.watch<AppController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Schedule' : 'Edit Schedule'),
        actions: <Widget>[
          if (widget.existing != null)
            IconButton(
              onPressed: () async {
                final NavigatorState navigator = Navigator.of(context);
                await controller.deleteSchedule(widget.existing!.id);
                if (!mounted) return;
                navigator.pop();
              },
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            onChanged: (String value) {
              _draft = _draft.copyWith(title: value);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _draft.profileId,
            decoration: const InputDecoration(labelText: 'Profile'),
            items: controller.profiles
                .map(
                  (profile) => DropdownMenuItem<String>(
                    value: profile.id,
                    child: Text(profile.name),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              if (value != null) {
                setState(() {
                  _draft = _draft.copyWith(profileId: value);
                });
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<SoundModeType>(
            initialValue: _draft.mode,
            decoration: const InputDecoration(labelText: 'Mode'),
            items: SoundModeType.values
                .map(
                  (SoundModeType type) => DropdownMenuItem<SoundModeType>(
                    value: type,
                    child: Text(type.name),
                  ),
                )
                .toList(),
            onChanged: (SoundModeType? value) {
              if (value != null) {
                setState(() {
                  _draft = _draft.copyWith(mode: value);
                });
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<RecurrenceType>(
            initialValue: _draft.recurrence,
            decoration: const InputDecoration(labelText: 'Recurrence'),
            items: RecurrenceType.values
                .map(
                  (RecurrenceType type) => DropdownMenuItem<RecurrenceType>(
                    value: type,
                    child: Text(type.name),
                  ),
                )
                .toList(),
            onChanged: (RecurrenceType? value) {
              if (value != null) {
                setState(() {
                  _draft = _draft.copyWith(recurrence: value);
                });
              }
            },
          ),
          if (_draft.recurrence == RecurrenceType.custom)
            Wrap(
              spacing: 8,
              children: List<Widget>.generate(7, (int i) {
                final int day = i + 1;
                final bool selected = _draft.customWeekdays.contains(day);
                const List<String> labels = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                return FilterChip(
                  label: Text(labels[i]),
                  selected: selected,
                  onSelected: (bool value) {
                    final List<int> days = List<int>.from(_draft.customWeekdays);
                    if (value) {
                      days.add(day);
                    } else {
                      days.remove(day);
                    }
                    setState(() {
                      _draft = _draft.copyWith(customWeekdays: days);
                    });
                  },
                );
              }),
            ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Start Date/Time'),
            subtitle: Text('${_draft.start}'),
            trailing: Wrap(
              spacing: 8,
              children: <Widget>[
                IconButton(onPressed: () => _pickDate(isStart: true), icon: const Icon(Icons.date_range)),
                IconButton(onPressed: () => _pickTime(isStart: true), icon: const Icon(Icons.access_time)),
              ],
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('End Date/Time'),
            subtitle: Text('${_draft.end}'),
            trailing: Wrap(
              spacing: 8,
              children: <Widget>[
                IconButton(onPressed: () => _pickDate(isStart: false), icon: const Icon(Icons.date_range)),
                IconButton(onPressed: () => _pickTime(isStart: false), icon: const Icon(Icons.access_time)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Notes (Optional)'),
            onChanged: (String value) {
              _draft = _draft.copyWith(notes: value);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              const Text('Reminder'),
              const SizedBox(width: 12),
              DropdownButton<int>(
                value: _draft.reminderMinutes,
                items: const <int>[5, 10, 15, 20, 30, 60]
                    .map(
                      (int value) => DropdownMenuItem<int>(
                        value: value,
                        child: Text('$value min before'),
                      ),
                    )
                    .toList(),
                onChanged: (int? value) {
                  if (value != null) {
                    setState(() {
                      _draft = _draft.copyWith(reminderMinutes: value);
                    });
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final NavigatorState navigator = Navigator.of(context);
              final Schedule finalSchedule = _draft.copyWith(
                title: _titleController.text.trim().isEmpty ? 'Untitled Meeting' : _titleController.text.trim(),
                notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
              );

              if (widget.existing == null) {
                await controller.addSchedule(finalSchedule);
              } else {
                await controller.updateSchedule(finalSchedule);
              }

              if (!mounted) return;
              navigator.pop();
            },
            child: Text(widget.existing == null ? 'Create Schedule' : 'Save Changes'),
          ),
        ],
      ),
    );
  }
}
