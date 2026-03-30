import 'package:flutter/material.dart';

import '../services/permission_dashboard_service.dart';

class PermissionStatusCard extends StatelessWidget {
  const PermissionStatusCard({super.key, required this.items});

  final List<PermissionStatusItem> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Permission Status', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final PermissionStatusItem item in items)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  item.granted ? Icons.check_circle : Icons.cancel,
                  color: item.granted ? Colors.green : Colors.red,
                ),
                title: Text(item.label),
                subtitle: Text(item.statusText),
              ),
          ],
        ),
      ),
    );
  }
}
