import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../utils/result.dart';
import 'saved_snack_bar.dart';

/// Everything it needs is captured before the first await, so the Undo action
/// still works after the screen that started the delete has gone.
Future<bool> deleteWithUndo(
  BuildContext context, {
  required String name,
  required Future<Result<void>> Function() delete,
  required Future<Result<void>> Function() restore,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final view = View.of(context);
  final direction = Directionality.of(context);

  if (await delete() is Err) {
    showAppSnackBar(messenger, l.errGeneric);
    return false;
  }
  final message = l.itemDeleted(name);
  showAppSnackBar(
    messenger,
    message,
    action: SnackBarAction(
      label: l.actionUndo,
      onPressed: () async {
        if (await restore() is Err) showAppSnackBar(messenger, l.errGeneric);
      },
    ),
  );
  SemanticsService.sendAnnouncement(
    view,
    '$message. ${l.actionUndo}',
    direction,
  );
  return true;
}
