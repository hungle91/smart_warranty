import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/result.dart';
import '../providers.dart';

/// Confirms a reset after a lost DEK, runs it and restarts the app.
class KeyResetDialog extends ConsumerStatefulWidget {
  const KeyResetDialog({super.key});

  @override
  ConsumerState<KeyResetDialog> createState() => _KeyResetDialogState();
}

class _KeyResetDialogState extends ConsumerState<KeyResetDialog> {
  var _running = false;
  var _failed = false;

  Future<void> _reset() async {
    setState(() {
      _running = true;
      _failed = false;
    });
    if (await ref.read(keyResetProvider)() is Err) {
      if (mounted) {
        setState(() {
          _running = false;
          _failed = true;
        });
      }
      return;
    }
    try {
      await ref.read(appRestarterProvider)();
    } on Object {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return PopScope(
      canPop: !_running,
      child: AlertDialog(
        title: Text(l.keyResetDialogTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.keyResetDialogLost),
              const SizedBox(height: Space.md),
              Text(l.keyResetDialogKept),
              if (_running) ...[
                const SizedBox(height: Space.lg),
                const LinearProgressIndicator(),
              ],
              if (_failed) ...[
                const SizedBox(height: Space.lg),
                Text(l.keyResetFailed, style: TextStyle(color: error)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _running ? null : () => Navigator.pop(context),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: _running ? null : _reset,
            child: Text(l.unreadableAction),
          ),
        ],
      ),
    );
  }
}
