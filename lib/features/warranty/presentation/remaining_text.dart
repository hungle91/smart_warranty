import '../../../app/l10n/app_localizations.dart';
import '../domain/remaining_time.dart';

String remainingText(AppLocalizations l10n, RemainingTime t) {
  switch (t.kind) {
    case RemainingKind.none:
      return l10n.warrantyNoInfo;
    case RemainingKind.lastDay:
      return l10n.remainingLastDay;
    case RemainingKind.yesterday:
      return l10n.expiredYesterday;
    case RemainingKind.days:
      return _wrap(l10n, t, l10n.unitDays(t.days));
    case RemainingKind.months:
      final parts = [
        if (t.years > 0) l10n.unitYears(t.years),
        if (t.months > 0) l10n.unitMonths(t.months),
      ];
      return _wrap(l10n, t, parts.join(' '));
  }
}

String _wrap(AppLocalizations l10n, RemainingTime t, String text) =>
    t.expired ? l10n.expiredAgo(text) : l10n.remainingLeft(text);
