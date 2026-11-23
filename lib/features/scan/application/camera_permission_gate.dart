enum CameraPermission { granted, denied, permanentlyDenied }

enum CameraAccess { granted, askFirst, blocked }

enum CameraRequestResult { granted, denied, blocked }

abstract interface class CameraPermissionGateway {
  Future<CameraPermission> status();
  Future<CameraPermission> request();
  Future<void> openSettings();
}

/// Decides what to show before the camera opens. The status is read fresh on
/// every call, so coming back from system settings needs no extra wiring.
class CameraPermissionGate {
  const CameraPermissionGate(this._gateway);

  final CameraPermissionGateway _gateway;

  Future<CameraAccess> check() async => switch (await _gateway.status()) {
    CameraPermission.granted => CameraAccess.granted,
    CameraPermission.denied => CameraAccess.askFirst,
    CameraPermission.permanentlyDenied => CameraAccess.blocked,
  };

  Future<CameraRequestResult> request() async =>
      switch (await _gateway.request()) {
        CameraPermission.granted => CameraRequestResult.granted,
        CameraPermission.denied => CameraRequestResult.denied,
        CameraPermission.permanentlyDenied => CameraRequestResult.blocked,
      };

  Future<void> openSettings() => _gateway.openSettings();
}
