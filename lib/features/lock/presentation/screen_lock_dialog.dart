import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../providers.dart';

/// Explains a missing screen lock and offers the system security settings.
Future<void> showScreenLockDialog(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String body,
}) {
  final l = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(l.actionClose),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(dialog).pop();
            ref.read(secureWindowProvider).openSecuritySettings();
          },
          child: Text(l.lockOpenSecuritySettings),
        ),
      ],
    ),
  );
}
