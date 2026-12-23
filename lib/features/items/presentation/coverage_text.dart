import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/utils/money_format.dart';
import '../domain/coverage.dart';
import '../domain/dates.dart';

String coverageKindName(AppLocalizations l, CoverageKind kind) =>
    switch (kind) {
      CoverageKind.extendedWarranty => l.coverageKindExtended,
      CoverageKind.returnWindow => l.coverageKindReturn,
    };

String coverageTitle(AppLocalizations l, Coverage c) {
  final label = c.label?.trim() ?? '';
  return label.isEmpty ? coverageKindName(l, c.kind) : label;
}

String coverageRangeText(AppLocalizations l, Coverage c, String locale) =>
    switch (c.kind) {
      CoverageKind.returnWindow => l.coverageUntil(formatDate(c.end, locale)),
      CoverageKind.extendedWarranty => l.coverageRange(
        formatDate(c.start, locale),
        formatDate(c.end, locale),
      ),
    };

/// Both days are inclusive: a coverage is still active on its last day.
({String text, IconData icon}) coverageStateOf(
  AppLocalizations l,
  Coverage c,
  DateTime today,
) {
  final day = toEpochDay(today);
  return day > toEpochDay(c.end)
      ? (text: l.coverageStateEnded, icon: AppIcons.shieldSlash)
      : day < toEpochDay(c.start)
      ? (text: l.coverageStateUpcoming, icon: AppIcons.clock)
      : (text: l.coverageStateActive, icon: AppIcons.shieldCheck);
}
