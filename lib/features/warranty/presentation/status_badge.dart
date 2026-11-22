import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../domain/warranty_status.dart';
import 'status_presentation.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final WarrantyStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).extension<StatusColors>()!;
    final (:icon, :label) = statusPresentation(l10n, status);
    final tone = switch (status) {
      WarrantyStatus.active => colors.active,
      WarrantyStatus.expiringSoon => colors.expiringSoon,
      WarrantyStatus.expired => colors.expired,
      WarrantyStatus.none => colors.none,
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.bg,
          borderRadius: BorderRadius.circular(Radii.full),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: Space.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: tone.fg),
              const SizedBox(width: Space.xs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: tone.fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
