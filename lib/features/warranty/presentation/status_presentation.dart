import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../domain/warranty_status.dart';

/// The icon and label every place that shows a warranty status agrees on.
({IconData icon, String label}) statusPresentation(
  AppLocalizations l,
  WarrantyStatus status,
) => switch (status) {
  WarrantyStatus.active => (icon: AppIcons.shieldCheck, label: l.statusActive),
  WarrantyStatus.expiringSoon => (
    icon: AppIcons.clock,
    label: l.statusExpiringSoon,
  ),
  WarrantyStatus.expired => (
    icon: AppIcons.shieldSlash,
    label: l.statusExpired,
  ),
  WarrantyStatus.none => (icon: AppIcons.question, label: l.statusNone),
};
