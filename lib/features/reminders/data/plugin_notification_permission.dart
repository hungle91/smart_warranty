import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/notification_permission.dart';

/// Anything that goes wrong reads as "enabled", so a broken platform call
/// never nags the user with a banner or a prompt.
class PluginNotificationPermission implements NotificationPermission {
  AndroidFlutterLocalNotificationsPlugin? get _android =>
      FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  @override
  Future<bool> isEnabled() async {
    try {
      return await _android?.areNotificationsEnabled() ?? true;
    } on Object {
      return true;
    }
  }

  @override
  Future<bool> request() async {
    try {
      return await _android?.requestNotificationsPermission() ?? true;
    } on Object {
      return true;
    }
  }

  @override
  Future<void> openSettings() async {
    try {
      await _android?.openAppNotificationSettings();
    } on Object {
      // Nothing else to try; the user can open system settings by hand.
    }
  }
}
