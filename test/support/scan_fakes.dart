import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';

class FakeCameraPermissionGateway implements CameraPermissionGateway {
  CameraPermission state = CameraPermission.denied;
  CameraPermission onRequest = CameraPermission.granted;
  var requests = 0;
  var settingsOpened = 0;

  @override
  Future<CameraPermission> status() async => state;

  @override
  Future<CameraPermission> request() async {
    requests++;
    state = onRequest;
    return onRequest;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}
