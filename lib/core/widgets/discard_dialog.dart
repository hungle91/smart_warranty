import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';

/// Asks before throwing away unsaved input. True means discard.
Future<bool> confirmDiscard(
  BuildContext context, {
  required String title,
}) async {
  final l = AppLocalizations.of(context);
  final discard = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(l.discardConfirm),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(l.discardKeepEditing),
        ),
      ],
    ),
  );
  return discard ?? false;
}
