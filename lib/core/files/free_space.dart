import 'package:flutter/services.dart';

abstract interface class FreeSpace {
  /// Free bytes on the volume holding [path]; null when unknown.
  Future<int?> freeBytes(String path);
}

class PlatformFreeSpace implements FreeSpace {
  const PlatformFreeSpace();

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
}
