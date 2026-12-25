import 'dart:ui';

import 'package:intl/intl.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/locale_resolver.dart';
import '../domain/notification_plan.dart';

class ArbNotificationTexts implements NotificationTexts {
  ArbNotificationTexts(this._l, this._localeTag);

  final AppLocalizations _l;
  final String _localeTag;

  static const _checkWithinDays = 7;

  @override
  String channelName(NotificationChannelKind channel) => switch (channel) {
    NotificationChannelKind.warranty => _l.notifChannelWarranty,
    NotificationChannelKind.maintenance => _l.notifChannelMaintenance,
    NotificationChannelKind.custom => _l.notifChannelCustom,
    NotificationChannelKind.backup => _l.backupTitle,
    NotificationChannelKind.digest => _l.setDigest,
  };

  @override
  String actionLabel(NotificationAction action) => switch (action) {
    NotificationAction.view => _l.notifActionView,
    NotificationAction.check => _l.notifActionCheck,
    NotificationAction.snoozeSevenDays => _l.notifActionSnoozeSevenDays,
    NotificationAction.snoozeToLastDay => _l.notifActionSnoozeToLastDay,
    NotificationAction.done => _l.notifActionDone,
    NotificationAction.mute => _l.notifActionMute,
  };

  @override
  String warrantyTitle(int daysLeft) => daysLeft <= 0
      ? _l.notifTitleLastDay
      : daysLeft <= _checkWithinDays
      ? _l.notifTitleDaysLeft(daysLeft)
      : _l.notifTitleSoon;

  @override
  String warrantyBody(int daysLeft, String itemName, DateTime end) =>
      daysLeft <= 0
      ? _l.notifBodyLastDay(itemName)
      : daysLeft <= _checkWithinDays
      ? _l.notifBodyCheck(itemName)
      : _l.notifBodySoon(
          itemName,
          DateFormat.yMd(_localeTag).format(end),
          daysLeft,
        );

  @override
  String groupTitle(int count) => _l.notifGroupTitle(count);

  @override
  String groupLine(String itemName, int daysLeft) => daysLeft <= 0
      ? _l.notifGroupLineToday(itemName)
      : _l.notifGroupLineDays(itemName, daysLeft);

  @override
  String returnTitle(int daysLeft) => _l.notifReturnTitle(daysLeft);

  @override
  String returnBody(String itemName, DateTime end) =>
      _l.notifReturnBody(itemName, DateFormat.yMd(_localeTag).format(end));

  @override
  String hiddenReturnBody() => _l.notifHiddenReturnBody;

  @override
  String repairTitle(int daysLeft) =>
      daysLeft <= 0 ? _l.notifRepairTitleToday : _l.notifRepairTitle;

  @override
  String repairBody(String itemName, DateTime end) =>
      _l.notifRepairBody(itemName, DateFormat.yMd(_localeTag).format(end));

  @override
  String hiddenTitle() => _l.notifHiddenTitle;

  @override
  String hiddenBody() => _l.notifHiddenBody;

  @override
  String hiddenCustomBody() => _l.notifHiddenCustomBody;

  @override
  String groupHiddenBody() => _l.notifGroupHiddenBody;

  @override
  String backupTitle() => _l.backupBannerTitle;

  @override
  String backupBody({bool onThisPhone = false}) =>
      onThisPhone ? _l.backupBannerBodyOnDevice : _l.backupBannerBody;

  @override
  String autoBackupTitle() => _l.notifAutoBackupTitle;

  @override
  String autoBackupBody({required bool needsAction}) => needsAction
      ? _l.notifAutoBackupBodyAction
      : _l.notifAutoBackupBodyWaiting;

  @override
  String digestTitle() => _l.digestTitle;

  @override
  String digestExpiring(int count, int days) => _l.digestExpiring(count, days);

  @override
  String digestIncomplete(int count) => _l.digestIncomplete(count);

  @override
  String digestBackup() => _l.digestBackup;
}

/// The scheduler also runs in a background isolate, so the language comes from
/// the stored setting or the device instead of a widget tree.
Future<NotificationTexts> loadNotificationTexts(
  Future<Map<String, String>> Function() readSettings,
) async {
  final stored = (await readSettings())['locale'];
  final locale = resolveLocaleList(stored, PlatformDispatcher.instance.locales);
  return ArbNotificationTexts(
    lookupAppLocalizations(locale),
    localeTag(locale),
  );
}
