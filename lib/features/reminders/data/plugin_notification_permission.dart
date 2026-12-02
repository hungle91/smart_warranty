import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/notification_permission.dart';

class PluginNotificationPermission implements NotificationPermission {
  AndroidFlutterLocalNotificationsPlugin? get _android =>
      FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  @override
  Future<bool?> isEnabled() async {
    try {
      return await _android?.areNotificationsEnabled();
    } on Object {
      return null;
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
