import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  // Notification permission is handled by NotificationConsent: it is only
  // ever asked for after the user chooses to turn notifications on.

  // Request Location Permission
  static Future<void> requestLocationPermission() async {
    PermissionStatus status = await Permission.locationWhenInUse.status;

    if (status.isDenied) {
      status = await Permission.locationWhenInUse.request();
    }

    if (status.isPermanentlyDenied) {
      // Direct user to device system settings
      await openAppSettings();
    }
  }
}
