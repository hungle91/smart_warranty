import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';

class LocalNotificationGateway implements NotificationGateway {
  LocalNotificationGateway(this._texts);

  final Future<NotificationTexts> Function() _texts;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  final _channelNames = <NotificationChannelKind, String>{};

  static const _icon = 'ic_stat_shield';
  static const _accent = Color(0xFF0F766E);

  /// A failed start is not remembered, so the next call tries again.
  Future<void> _ensureReady() => _ready ??= _init().catchError((Object e) {
    _ready = null;
    throw e;
  });

  Future<void> _init() async {
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
    );
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final texts = await _texts();
    for (final channel in NotificationChannelKind.values) {
      final name = texts.channelName(channel);
      _channelNames[channel] = name;
      await android?.createNotificationChannel(
        AndroidNotificationChannel(channel.name, name),
      );
    }
  }

  @override
  Future<String> timeZoneName() async {
    await _ensureReady();
    return tz.local.name;
  }

  @override
  Future<Set<int>> pendingIds() async {
    await _ensureReady();
    final pending = await _plugin.pendingNotificationRequests();
    return {for (final p in pending) p.id};
  }

  @override
  Future<void> schedule(PlannedNotification notification) async {
    await _ensureReady();
    final at = notification.fireAt;
    await _plugin.zonedSchedule(
      id: notification.id,
      scheduledDate: tz.TZDateTime(
        tz.local,
        at.year,
        at.month,
        at.day,
        at.hour,
        at.minute,
      ),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          notification.channel.name,
          _channelNames[notification.channel]!,
          icon: _icon,
          color: _accent,
          styleInformation: notification.lines.isEmpty
              ? null
              : InboxStyleInformation(
                  notification.lines,
                  contentTitle: notification.title,
                ),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: notification.title,
      body: notification.body,
      payload: notification.payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _ensureReady();
    await _plugin.cancel(id: id);
  }
}
