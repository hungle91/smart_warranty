import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/utils/money_format.dart';
import '../domain/remaining_time.dart';
import '../domain/warranty_meter.dart';
import '../domain/warranty_status.dart';
import 'remaining_text.dart';
import 'status_badge.dart';

class WarrantyMeter extends StatelessWidget {
  const WarrantyMeter({
    super.key,
    required this.info,
    required this.purchaseDate,
    required this.locale,
    this.onAddWarranty,
  });

  final WarrantyInfo info;
  final DateTime? purchaseDate;
  final String locale;
  final VoidCallback? onAddWarranty;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>()!;
    final end = info.end;
    final remaining = remainingText(l, remainingTimeOf(info));
    final expires = end == null
        ? null
        : l.warrantyExpires(formatDate(end, locale));
    final (ring, icon) = switch (info.status) {
      WarrantyStatus.active => (colors.ringActive, AppIcons.checkCircle),
      WarrantyStatus.expiringSoon => (
        colors.ringExpiring,
        AppIcons.warningCircle,
      ),
      WarrantyStatus.expired => (colors.ringExpired, AppIcons.xCircle),
      WarrantyStatus.none => (colors.none.fg, AppIcons.minusCircle),
    };
    final statusLabel = switch (info.status) {
      WarrantyStatus.active => l.statusActive,
      WarrantyStatus.expiringSoon => l.statusExpiringSoon,
      WarrantyStatus.expired => l.statusExpired,
      WarrantyStatus.none => l.statusNone,
    };

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              label: [statusLabel, remaining, ?expires].join('. '),
              excludeSemantics: true,
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: warrantyMeterFraction(info, purchaseDate),
                            strokeWidth: 8,
                            color: ring,
                            backgroundColor: ring.withValues(alpha: 0.18),
                          ),
                        ),
                        Icon(icon, color: ring, size: 28),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(remaining, style: theme.textTheme.titleMedium),
                        if (expires != null)
                          Text(expires, style: theme.textTheme.bodyMedium),
                        const SizedBox(height: Space.sm),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: StatusBadge(status: info.status),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (info.status == WarrantyStatus.none && onAddWarranty != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onAddWarranty,
                  child: Text(l.addWarrantyInfo),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
