import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:logging/logging.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/notification_plan.dart';
import '../domain/notification_ports.dart';
import 'local_location.dart';

final _log = Logger('LocalNotificationGateway');

class LocalNotificationGateway implements NotificationGateway {
  LocalNotificationGateway(this._texts, {this.onOpen, this.onBackground});

  /// Called with the payload when the user opens the app from a notification.
  final void Function(String? payload)? onOpen;

  /// Entry point for actions that run without the UI. It has to be a
  /// top-level function, and every isolate that initializes the plugin passes
  /// the same one.
  final DidReceiveBackgroundNotificationResponseCallback? onBackground;

  final Future<NotificationTexts> Function() _texts;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  final _channelNames = <NotificationChannelKind, String>{};
  final _actionLabels = <NotificationAction, String>{};

  static const _icon = 'ic_stat_shield';
  static const _accent = Color(0xFF0F766E);

  /// A failed start is not remembered, so the next call tries again.
  Future<void> _ensureReady() => _ready ??= _init().catchError((Object e) {
    _ready = null;
    throw e;
  });

  Future<void> _init() async {
    tzdata.initializeTimeZones();
    String? id;
    try {
      id = (await FlutterTimezone.getLocalTimezone()).identifier;
    } on Object catch (e) {
      _log.warning('could not read the time zone: $e');
    }
    tz.setLocalLocation(
      resolveLocalLocation(id, DateTime.now().timeZoneOffset),
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: onBackground,
    );
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final texts = await _texts();
    for (final action in NotificationAction.values) {
      _actionLabels[action] = texts.actionLabel(action);
    }
    for (final channel in NotificationChannelKind.values) {
      final name = texts.channelName(channel);
      _channelNames[channel] = name;
      await android?.createNotificationChannel(
        AndroidNotificationChannel(channel.name, name),
      );
    }
  }

  void _onResponse(NotificationResponse response) {
    if (_opensApp(response)) onOpen?.call(response.payload);
  }

  bool _opensApp(NotificationResponse response) =>
      response.actionId == NotificationAction.view.name ||
      (response.actionId == null &&
          response.notificationResponseType ==
              NotificationResponseType.selectedNotification);

  /// Set when the app was started by tapping a notification.
  Future<({String? payload})?> launchedFromNotification() async {
    await _ensureReady();
    final details = await _plugin.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;
    if (details == null ||
        !details.didNotificationLaunchApp ||
        response == null ||
        !_opensApp(response)) {
      return null;
    }
    return (payload: response.payload);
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
    final wanted = tz.TZDateTime(
      tz.local,
      at.year,
      at.month,
      at.day,
      at.hour,
      at.minute,
    );
    // A missed reminder of today keeps its own time in the plan.
    final soonest = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 1));
    await _plugin.zonedSchedule(
      id: notification.id,
      scheduledDate: wanted.isAfter(soonest) ? wanted : soonest,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          notification.channel.name,
          _channelNames[notification.channel]!,
          icon: _icon,
          color: _accent,
          actions: [
            for (final action in notification.actions)
              AndroidNotificationAction(
                action.name,
                _actionLabels[action]!,
                showsUserInterface: action == NotificationAction.view,
              ),
          ],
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
