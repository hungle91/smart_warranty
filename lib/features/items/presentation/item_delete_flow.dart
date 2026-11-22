import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../application/item_use_cases.dart';
import '../domain/item.dart';

/// Everything it needs is captured before the first await, so the Undo action
/// still works after the screen that started the delete has gone.
Future<bool> deleteItemWithUndo(
  BuildContext context,
  Item item, {
  required DeleteItem delete,
  required RestoreItem restore,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final view = View.of(context);
  final direction = Directionality.of(context);

  final result = await delete(item.id);
  if (result is Err) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.errGeneric)));
    return false;
  }
  final message = l.itemDeleted(item.name);
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: l.actionUndo,
          onPressed: () async {
            if (await restore(item.id) is Err) {
              messenger.showSnackBar(SnackBar(content: Text(l.errGeneric)));
            }
          },
        ),
      ),
    );
  SemanticsService.sendAnnouncement(
    view,
    '$message. ${l.actionUndo}',
    direction,
  );
  return true;
}
