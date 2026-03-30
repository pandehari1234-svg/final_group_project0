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
    try {
      await Permission.storage.request();
    } catch (_) {}
  }

  Future<bool> openSystemSettings() {
    return openAppSettings();
  }

  Future<List<PermissionStatusItem>> buildStatus() async {
    final PermissionStatus notification = await _safeStatus(Permission.notification);
    final PermissionStatus policy = await _safeStatus(Permission.accessNotificationPolicy);
    final PermissionStatus storage = await _safeStatus(Permission.storage);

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
