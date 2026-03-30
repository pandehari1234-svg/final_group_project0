import 'package:flutter/material.dart';

class QuickActionsPanel extends StatelessWidget {
  const QuickActionsPanel({
    super.key,
    required this.onSilent30,
    required this.onVibrate60,
    required this.onUntilNext,
  });

  final VoidCallback? onSilent30;
  final VoidCallback? onVibrate60;
  final VoidCallback? onUntilNext;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: onSilent30,
                  icon: const Icon(Icons.volume_off),
                  label: const Text('Silence 30 min'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onVibrate60,
                  icon: const Icon(Icons.vibration),
                  label: const Text('Vibrate 1 hour'),
                ),
                OutlinedButton.icon(
                  onPressed: onUntilNext,
                  icon: const Icon(Icons.event_available),
                  label: const Text('Until next meeting'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
