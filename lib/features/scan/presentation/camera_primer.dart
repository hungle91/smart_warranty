import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';

enum CameraPrimer { tip, askFirst, denied, blocked }

enum CameraPrimerAction { openCamera, allow, choosePhoto, openSettings, close }

/// One dialog for every step before the camera: the receipt tip when access is
/// already granted, the primer, the "not granted" notice and the way to system
/// settings. Dismissing it counts as [CameraPrimerAction.close].
Future<CameraPrimerAction> showCameraPrimer(
  BuildContext context,
  CameraPrimer kind,
) async {
  final l = AppLocalizations.of(context);
  final (body, secondary, primary) = switch (kind) {
    CameraPrimer.tip => (
      [l.receiptTip],
      (l.actionClose, CameraPrimerAction.close),
      (l.openCamera, CameraPrimerAction.openCamera),
    ),
    CameraPrimer.askFirst => (
      [l.cameraPrimerBody, l.receiptTip],
      (l.cameraChoosePhoto, CameraPrimerAction.choosePhoto),
      (l.cameraAllow, CameraPrimerAction.allow),
    ),
    CameraPrimer.denied => (
      [l.cameraDeniedBody],
      (l.actionClose, CameraPrimerAction.close),
      (l.cameraChoosePhoto, CameraPrimerAction.choosePhoto),
    ),
    CameraPrimer.blocked => (
      [l.cameraBlockedBody],
      (l.cameraChoosePhoto, CameraPrimerAction.choosePhoto),
      (l.openSettings, CameraPrimerAction.openSettings),
    ),
  };
  final action = await showDialog<CameraPrimerAction>(
    context: context,
    builder: (context) => AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < body.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Text(body[i]),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(secondary.$2),
          child: Text(secondary.$1),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(primary.$2),
          child: Text(primary.$1),
        ),
      ],
    ),
  );
  return action ?? CameraPrimerAction.close;
}
