import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/utils/money_format.dart';
import '../domain/remaining_time.dart';
import '../domain/warranty_meter.dart';
import '../domain/warranty_status.dart';
import 'remaining_text.dart';
import 'status_presentation.dart';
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
    final (:icon, label: statusLabel) = statusPresentation(l, info.status);
    final ring = switch (info.status) {
      WarrantyStatus.active => colors.ringActive,
      WarrantyStatus.expiringSoon => colors.ringExpiring,
      WarrantyStatus.expired => colors.ringExpired,
      WarrantyStatus.none => colors.none.fg,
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
                          alignment: AlignmentDirectional.centerStart,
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
                alignment: AlignmentDirectional.centerStart,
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
