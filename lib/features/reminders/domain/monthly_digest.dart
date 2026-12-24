import 'notification_plan.dart';
import 'reminder.dart';

/// Looks further ahead than the usual reminders, since the next one is a
/// month away.
const digestExpiringDays = 60;

const homePayload = 'sw://home';

int digestIdOf(DateTime month) =>
    stableNotificationId('digest:${month.year}-${month.month}');

/// The 1st of this month while its digest is still to come, else the 1st of
/// the next one. [pending]: still waiting to show, which an inexact alarm may
/// do after its time. [fired]: already shown, so a later reminder time chosen
/// on the 1st does not show it twice.
DateTime nextDigestAt({
  required DateTime now,
  required int timeOfDay,
  required bool pending,
  required bool fired,
}) {
  DateTime firstOf(int month) =>
      DateTime(now.year, month, 1, timeOfDay ~/ 60, timeOfDay % 60);
  final current = firstOf(now.month);
  return !fired && (pending || current.isAfter(now))
      ? current
      : firstOf(now.month + 1);
}

/// Null when there is nothing to report. An overdue backup alone is not worth
/// a digest: it has a notification of its own. Only counts, no item names, so
/// it reads the same with App Lock on.
PlannedNotification? planDigest({
  required DateTime fireAt,
  required int expiring,
  required int incomplete,
  required bool backupDue,
  required NotificationTexts texts,
}) {
  if (expiring == 0 && incomplete == 0) return null;
  final lines = [
    if (expiring > 0) texts.digestExpiring(expiring, digestExpiringDays),
    if (incomplete > 0) texts.digestIncomplete(incomplete),
    if (backupDue) texts.digestBackup(),
  ];
  return PlannedNotification(
    id: digestIdOf(fireAt),
    fireAt: fireAt,
    title: texts.digestTitle(),
    body: lines.join('\n'),
    payload: homePayload,
    channel: NotificationChannelKind.digest,
    lines: lines.length > 1 ? lines : const [],
  );
}
