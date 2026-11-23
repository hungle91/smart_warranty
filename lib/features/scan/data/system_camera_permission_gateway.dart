import 'package:permission_handler/permission_handler.dart';

import '../application/camera_permission_gate.dart';

class SystemCameraPermissionGateway implements CameraPermissionGateway {
  const SystemCameraPermissionGateway();

  @override
  Future<CameraPermission> status() async =>
      _map(await Permission.camera.status);

  @override
  Future<CameraPermission> request() async =>
      _map(await Permission.camera.request());

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }

  CameraPermission _map(PermissionStatus s) => switch (s) {
    PermissionStatus.granted ||
    PermissionStatus.limited => CameraPermission.granted,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => CameraPermission.permanentlyDenied,
    PermissionStatus.denied ||
    PermissionStatus.provisional => CameraPermission.denied,
  };
}
