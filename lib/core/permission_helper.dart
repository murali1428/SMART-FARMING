import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  /// Checks and requests necessary permissions for using the camera.
  /// On Android 12 (API 32) and below, both CAMERA and STORAGE permissions are requested.
  /// On Android 13+ and iOS, only CAMERA permission is requested.
  static Future<bool> requestCameraPermission() async {
    if (Platform.isAndroid) {
      try {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        if (androidInfo.version.sdkInt <= 32) {
          final Map<Permission, PermissionStatus> statuses = await [
            Permission.camera,
            Permission.storage,
          ].request();

          return statuses[Permission.camera] == PermissionStatus.granted &&
              statuses[Permission.storage] == PermissionStatus.granted;
        }
      } catch (_) {
        // Fallback to standard request on error
      }
    }

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Checks if any required camera permissions are permanently denied.
  static Future<bool> isCameraPermissionPermanentlyDenied() async {
    if (Platform.isAndroid) {
      try {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        if (androidInfo.version.sdkInt <= 32) {
          final cameraDenied = await Permission.camera.isPermanentlyDenied;
          final storageDenied = await Permission.storage.isPermanentlyDenied;
          return cameraDenied || storageDenied;
        }
      } catch (_) {
        // Fallback
      }
    }
    return await Permission.camera.isPermanentlyDenied;
  }
}
