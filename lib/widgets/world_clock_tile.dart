import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/world_city.dart';

class WorldClockTile extends StatelessWidget {
  const WorldClockTile({
    super.key,
    required this.city,
    required this.languageCode,
    this.onRemove,
  });

  final WorldCity city;
  final String languageCode;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final DateTime now = city.nowInCity();
    final DateFormat formatter = DateFormat('EEE HH:mm', languageCode);

    return Card(
      child: ListTile(
        leading: const Icon(Icons.public),
        title: Text('${city.name}, ${city.country}'),
        subtitle: Text(city.utcOffsetLabel),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              formatter.format(now),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (onRemove != null)
              IconButton(
                tooltip: 'Remove',
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}
