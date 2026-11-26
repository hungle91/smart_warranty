import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/spacing.dart';

/// Small "PRO" pill next to a Premium feature. A lock icon would read as a
/// punishment, so it is text only.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key, this.inverted = false});

  /// Swaps the colors for a badge that sits on a `secondary` surface.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: AppLocalizations.of(context).premiumLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.sm,
          vertical: Space.xs / 2,
        ),
        decoration: BoxDecoration(
          color: inverted ? scheme.onSecondary : scheme.secondary,
          borderRadius: BorderRadius.circular(Radii.full),
        ),
        child: Text(
          'PRO',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: inverted ? scheme.secondary : scheme.onSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
