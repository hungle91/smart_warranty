import 'package:flutter/services.dart';

import '../application/lock_ports.dart';

class PlatformSecureWindow implements SecureWindow {
  const PlatformSecureWindow();

  static const _channel = MethodChannel('com.xocami.smart_warranty/window');

  @override
  Future<void> setSecure(bool on) async {
    try {
      await _channel.invokeMethod<void>('setSecure', on);
    } on Object {
      // Without the flag the lock still works; only screenshots stay possible.
    }
  }

  @override
  Future<void> openSecuritySettings() async {
    try {
      await _channel.invokeMethod<void>('openSecuritySettings');
    } on Object {
      // No settings screen to open: the explanation already tells the user.
    }
  }
}
