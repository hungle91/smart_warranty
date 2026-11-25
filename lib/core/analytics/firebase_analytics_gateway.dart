import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'analytics_gateway.dart';

class FirebaseAnalyticsGateway implements AnalyticsGateway {
  var _hooked = false;
  var _collecting = false;

  @override
  Future<bool> init() async {
    try {
      await Firebase.initializeApp();
    } on Object {
      return false;
    }
    if (!_hooked) {
      _hooked = true;
      // Only the error type and stack go out: messages can carry item data.
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        previous?.call(details);
        if (_collecting) {
          FirebaseCrashlytics.instance.recordError(
            details.exception.runtimeType.toString(),
            details.stack,
            fatal: true,
          );
        }
      };
      final previousPlatform = PlatformDispatcher.instance.onError;
      PlatformDispatcher.instance.onError = (error, stack) {
        if (_collecting) {
          FirebaseCrashlytics.instance.recordError(
            error.runtimeType.toString(),
            stack,
            fatal: true,
          );
        }
        return previousPlatform?.call(error, stack) ?? false;
      };
    }
    return true;
  }

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    _collecting = enabled;
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(enabled);
  }

  @override
  Future<void> logEvent(String name, Map<String, Object> params) =>
      FirebaseAnalytics.instance.logEvent(name: name, parameters: params);

  @override
  Future<void> setKey(String key, Object value) =>
      FirebaseCrashlytics.instance.setCustomKey(key, value);
}
