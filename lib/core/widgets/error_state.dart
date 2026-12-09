import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/phosphor_icons.dart';
import 'empty_state.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.onRetry, this.message});

  final VoidCallback onRetry;

  /// Defaults to the generic error text.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EmptyState(
      icon: AppIcons.warningCircle,
      title: message ?? l.errGeneric,
      action: FilledButton.tonal(
        onPressed: onRetry,
        child: Text(l.actionRetry),
      ),
    );
  }
}

/// For content that is gone or cannot be read, where trying again won't help.
/// Opened from a notification the stack can be empty, so it falls back to Home.
class DeadEndState extends StatelessWidget {
  const DeadEndState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EmptyState(
      icon: AppIcons.warningCircle,
      title: message,
      action: FilledButton.tonal(
        onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        child: Text(l.actionGoBack),
      ),
    );
  }
}
