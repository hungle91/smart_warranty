import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';

import '../../../support/scan_fakes.dart';

void main() {
  late FakeCameraPermissionGateway gateway;
  late CameraPermissionGate gate;

  setUp(() {
    gateway = FakeCameraPermissionGateway();
    gate = CameraPermissionGate(gateway);
  });

  group('check', () {
    test('never asked: show the primer first', () async {
      gateway.state = CameraPermission.denied;
      expect(await gate.check(), CameraAccess.askFirst);
    });

    test('already granted: open the camera straight away', () async {
      gateway.state = CameraPermission.granted;
      expect(await gate.check(), CameraAccess.granted);
    });

    test('blocked for good: point to system settings', () async {
      gateway.state = CameraPermission.permanentlyDenied;
      expect(await gate.check(), CameraAccess.blocked);
    });

    test('reads the status fresh every time', () async {
      gateway.state = CameraPermission.permanentlyDenied;
      expect(await gate.check(), CameraAccess.blocked);
      gateway.state = CameraPermission.granted;
      expect(await gate.check(), CameraAccess.granted);
    });
  });

  group('request', () {
    test('granted in the system dialog', () async {
      gateway.onRequest = CameraPermission.granted;
      expect(await gate.request(), CameraRequestResult.granted);
      expect(gateway.requests, 1);
    });

    test('denied in the system dialog, can be asked again', () async {
      gateway.onRequest = CameraPermission.denied;
      expect(await gate.request(), CameraRequestResult.denied);
    });

    test('"don\'t ask again" ends as blocked', () async {
      gateway.onRequest = CameraPermission.permanentlyDenied;
      expect(await gate.request(), CameraRequestResult.blocked);
    });
  });

  test('openSettings goes to the gateway', () async {
    await gate.openSettings();
    expect(gateway.settingsOpened, 1);
  });
}
