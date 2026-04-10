import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/world_city.dart';

class WorldClockTile extends StatefulWidget {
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
  State<WorldClockTile> createState() => _WorldClockTileState();
}

class _WorldClockTileState extends State<WorldClockTile> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = widget.city.nowInCity();
    final DateFormat twelveHourFormatter = DateFormat('h:mm a', widget.languageCode);
    final DateFormat twentyFourHourFormatter = DateFormat('HH:mm', widget.languageCode);

    return Card(
      child: ListTile(
        leading: const Icon(Icons.public),
        title: Text('${widget.city.name}, ${widget.city.country}'),
        subtitle: Text(widget.city.utcOffsetLabel),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  twelveHourFormatter.format(now),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  twentyFourHourFormatter.format(now),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            if (widget.onRemove != null)
              IconButton(
                tooltip: 'Remove',
                onPressed: widget.onRemove,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}
