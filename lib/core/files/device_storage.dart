import 'package:flutter/services.dart';

abstract interface class DeviceStorage {
  /// Free bytes on the volume holding [path]; null when unknown.
  Future<int?> freeBytes(String path);

  /// Best-effort fsync of a directory so a rename survives power loss.
  Future<void> syncDirectory(String path);
}

class PlatformDeviceStorage implements DeviceStorage {
  const PlatformDeviceStorage();

  static const _channel = MethodChannel('com.xocami.smart_warranty/storage');

  @override
  Future<int?> freeBytes(String path) async {
    try {
      return await _channel.invokeMethod<int>('freeBytes', path);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> syncDirectory(String path) async {
    try {
      await _channel.invokeMethod<void>('syncDirectory', path);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }
}
