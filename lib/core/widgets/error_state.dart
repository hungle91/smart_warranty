import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/phosphor_icons.dart';
import 'empty_state.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EmptyState(
      icon: AppIcons.warningCircle,
      title: l.errGeneric,
      action: FilledButton.tonal(
        onPressed: onRetry,
        child: Text(l.actionRetry),
      ),
    );
  }
}
