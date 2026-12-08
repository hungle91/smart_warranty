import 'package:material_ui/material_ui.dart';

import '../../attachments/domain/attachment_picker.dart';
import '../application/camera_permission_gate.dart';
import 'camera_primer.dart';

/// Runs the camera permission and primer flow and returns where to pick the
/// receipt from, or null when the user backed out or went to system settings.
Future<PickSource?> chooseCaptureSource(
  BuildContext context,
  CameraPermissionGate gate,
) async {
  switch (await gate.check()) {
    case CameraAccess.granted:
      if (!context.mounted) return null;
      final action = await showCameraPrimer(context, CameraPrimer.tip);
      return action == CameraPrimerAction.openCamera ? PickSource.camera : null;
    case CameraAccess.askFirst:
      if (!context.mounted) return null;
      final action = await showCameraPrimer(context, CameraPrimer.askFirst);
      if (action == CameraPrimerAction.allow) {
        if (!context.mounted) return null;
        return _request(context, gate);
      }
      return action == CameraPrimerAction.choosePhoto
          ? PickSource.gallery
          : null;
    case CameraAccess.blocked:
      return _blocked(context, gate);
  }
}

/// For an attachment the user already chose a source for: only the camera
/// needs the permission flow, and a granted camera opens without the tip.
Future<PickSource?> resolveAttachmentSource(
  BuildContext context,
  CameraPermissionGate gate,
  PickSource source,
) async {
  if (source != PickSource.camera) return source;
  if (await gate.check() == CameraAccess.granted) return source;
  if (!context.mounted) return null;
  return chooseCaptureSource(context, gate);
}

Future<PickSource?> _request(
  BuildContext context,
  CameraPermissionGate gate,
) async {
  final result = await gate.request();
  if (!context.mounted) return null;
  switch (result) {
    case CameraRequestResult.granted:
      return PickSource.camera;
    case CameraRequestResult.denied:
      final action = await showCameraPrimer(context, CameraPrimer.denied);
      return action == CameraPrimerAction.choosePhoto
          ? PickSource.gallery
          : null;
    case CameraRequestResult.blocked:
      return _blocked(context, gate);
  }
}

Future<PickSource?> _blocked(
  BuildContext context,
  CameraPermissionGate gate,
) async {
  if (!context.mounted) return null;
  final action = await showCameraPrimer(context, CameraPrimer.blocked);
  switch (action) {
    case CameraPrimerAction.openSettings:
      await gate.openSettings();
      return null;
    case CameraPrimerAction.choosePhoto:
      return PickSource.gallery;
    default:
      return null;
  }
}
