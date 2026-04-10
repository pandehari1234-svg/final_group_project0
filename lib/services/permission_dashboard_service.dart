import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionStatusItem {
  const PermissionStatusItem({
    required this.label,
    required this.granted,
    required this.statusText,
  });

  final String label;
  final bool granted;
  final String statusText;
}

class PermissionDashboardService {
  Future<PermissionStatus> _safeStatus(Permission permission) async {
    try {
      return await permission.status;
    } catch (_) {
      return PermissionStatus.denied;
    }
  }

  Future<void> requestEssentialPermissions() async {
    try {
      await Permission.notification.request();
    } catch (_) {}

    try {
      await Permission.accessNotificationPolicy.request();
    } catch (_) {}

    // Do NOT request Permission.storage blindly.
    // On Android 13+ this is outdated and often stays denied.
    // If your export/import uses a file picker, the picker itself usually handles access.
    if (!kIsWeb && Platform.isAndroid) {
      return;
    }

    try {
      await Permission.storage.request();
    } catch (_) {}
  }

  Future<bool> openSystemSettings() {
    return openAppSettings();
  }

  Future<List<PermissionStatusItem>> buildStatus() async {
    final PermissionStatus notification =
        await _safeStatus(Permission.notification);

    final PermissionStatus policy =
        await _safeStatus(Permission.accessNotificationPolicy);

    PermissionStatus storage = PermissionStatus.denied;

    if (!kIsWeb && Platform.isAndroid) {
      // On Android 13+ or modern Android flows, broad storage permission may not apply.
      // Mark it as not required for dashboard purposes unless your app truly depends on it.
      storage = PermissionStatus.granted;
    } else {
      storage = await _safeStatus(Permission.storage);
    }

    return <PermissionStatusItem>[
      PermissionStatusItem(
        label: 'Notifications',
        granted: notification.isGranted,
        statusText: notification.name,
      ),
      PermissionStatusItem(
        label: 'Do Not Disturb Policy',
        granted: policy.isGranted,
        statusText: policy.name,
      ),
      PermissionStatusItem(
        label: 'Storage Access',
        granted: storage.isGranted || storage.isLimited,
        statusText: storage.name,
      ),
    ];
  }
}