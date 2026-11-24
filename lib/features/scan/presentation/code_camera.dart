import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../application/camera_permission_gate.dart';

/// Whether the camera may open for code scanning. A code has no photo to fall
/// back on, so a refusal only explains itself.
Future<bool> ensureCodeCamera(
  BuildContext context,
  CameraPermissionGate gate,
) async {
  switch (await gate.check()) {
    case CameraAccess.granted:
      return true;
    case CameraAccess.askFirst:
      if (!context.mounted) return false;
      final l = AppLocalizations.of(context);
      final allow = await _ask(context, l.codePrimerBody, l.cameraAllow);
      if (allow != true) return false;
      final result = await gate.request();
      if (!context.mounted) return false;
      switch (result) {
        case CameraRequestResult.granted:
          return true;
        case CameraRequestResult.denied:
          await _ask(context, l.codeDeniedBody, null);
        case CameraRequestResult.blocked:
          await _blocked(context, gate);
      }
      return false;
    case CameraAccess.blocked:
      if (!context.mounted) return false;
      await _blocked(context, gate);
      return false;
  }
}

Future<void> _blocked(BuildContext context, CameraPermissionGate gate) async {
  final l = AppLocalizations.of(context);
  final open = await _ask(context, l.codeBlockedBody, l.openSettings);
  if (open == true) await gate.openSettings();
}

Future<bool?> _ask(BuildContext context, String body, String? primary) {
  final l = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.actionClose),
        ),
        if (primary != null)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(primary),
          ),
      ],
    ),
  );
}
