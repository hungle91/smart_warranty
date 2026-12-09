import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/utils/money_format.dart';
import '../domain/warranty_status.dart';
import 'status_presentation.dart';

/// "Expires: date" with the icon and tone of the status that date gives today.
class WarrantyEndPreview extends StatelessWidget {
  const WarrantyEndPreview({
    super.key,
    required this.end,
    required this.today,
    required this.locale,
    required this.expiringSoonDays,
  });

  final DateTime end;
  final DateTime today;
  final String locale;
  final int expiringSoonDays;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = warrantyInfoOf(
      end,
      today,
      expiringSoonDays: expiringSoonDays,
    ).status;
    final colors = theme.extension<StatusColors>();
    final color = colors == null
        ? theme.colorScheme.primary
        : switch (status) {
            WarrantyStatus.active => colors.active,
            WarrantyStatus.expiringSoon => colors.expiringSoon,
            WarrantyStatus.expired => colors.expired,
            WarrantyStatus.none => colors.none,
          }.fg;
    final (:icon, label: statusLabel) = statusPresentation(l, status);
    return Semantics(
      container: true,
      label: '$statusLabel. ${l.warrantyExpires(formatDate(end, locale))}',
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              l.warrantyExpires(formatDate(end, locale)),
              style: theme.textTheme.labelLarge?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
