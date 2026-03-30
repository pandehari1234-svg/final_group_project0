import 'package:flutter/material.dart';

class ConflictBanner extends StatelessWidget {
  const ConflictBanner({super.key, required this.conflicts});

  final List<String> conflicts;

  @override
  Widget build(BuildContext context) {
    if (conflicts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.warning_amber_rounded, color: Colors.red),
                const SizedBox(width: 8),
                Text(
                  'Schedule Conflicts',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final String message in conflicts.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(message),
              ),
          ],
        ),
      ),
    );
  }
}
