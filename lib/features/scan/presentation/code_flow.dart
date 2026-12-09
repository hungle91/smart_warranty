import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../items/domain/item.dart';
import '../../items/presentation/item_error_text.dart';
import '../../items/providers.dart';
import '../../../core/widgets/app_sheet.dart';

enum _MatchAction { open, use }

/// Looks a scanned [code] up for the form editing [selfId]. Returns the code to
/// put in the form, or null to leave the form as it is.
Future<String?> resolveScannedCode(
  BuildContext context,
  WidgetRef ref,
  String code, {
  String? selfId,
  required Future<void> Function() beforeLeaving,
}) async {
  final l = AppLocalizations.of(context);
  final found = await ref
      .read(itemRepositoryProvider)
      .findByBarcode(code, excludingId: selfId);
  if (!context.mounted) return null;
  // A failed lookup is not a successful scan, so it does not vibrate.
  if (found is Ok) HapticFeedback.mediumImpact();
  switch (found) {
    case Err(:final failure):
      showAppSnackBar(
        ScaffoldMessenger.of(context),
        saveFailureText(l, failure),
      );
      // The duplicate check failed, but the scanned code is still wanted.
      return code;
    case Ok(value: final Item item):
      final action = await showAppSheet<_MatchAction>(
        context: context,
        title: l.codeMatchTitle(item.name),
        builder: (_) => _MatchSheet(item: item),
      );
      if (!context.mounted) return null;
      switch (action) {
        case null:
          return null;
        case _MatchAction.use:
          return code;
        case _MatchAction.open:
          await beforeLeaving();
          // Pushed, not replaced: back returns to the unsaved form.
          if (context.mounted) await context.push('/item/${item.id}');
          return null;
      }
    case Ok():
      return code;
  }
}

class _MatchSheet extends StatelessWidget {
  const _MatchSheet({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.lg,
        Space.sm,
        Space.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_MatchAction.open),
            child: Text(l.codeOpenExisting),
          ),
          const SizedBox(height: Space.sm),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(_MatchAction.use),
            child: Text(l.codeKeepCode),
          ),
        ],
      ),
    );
  }
}
