import 'dart:io';

import 'package:flutter/services.dart';

/// PBKDF2-HMAC-SHA256 (256 bits), or null when it cannot run here so the
/// caller falls back to Dart.
typedef NativeKdf = Future<List<int>?> Function(
  String password,
  List<int> salt,
  int rounds,
);

const _channel = MethodChannel('com.xocami.smart_warranty/crypto');

/// Android's PBKDF2 in MainActivity, many times faster than pure Dart.
/// Call from a worker isolate only after [enableNativeKdf].
Future<List<int>?> nativePbkdf2(
  String password,
  List<int> salt,
  int rounds,
) async {
  try {
    return await _channel.invokeMethod<Uint8List>('pbkdf2Sha256', {
      'password': password,
      'salt': Uint8List.fromList(salt),
      'iterations': rounds,
    });
  } on Object {
    // No channel (tests, other platforms) or the provider failed.
    return null;
  }
}

/// Lets a worker isolate reach [nativePbkdf2]. Null when it cannot.
NativeKdf? enableNativeKdf(RootIsolateToken? token) {
  if (token == null) return null;
  try {
    BackgroundIsolateBinaryMessenger.ensureInitialized(token);
    return nativePbkdf2;
  } on Object {
    return null;
  }
}

/// What a worker isolate needs for [enableNativeKdf]; null off Android, where
/// the channel does not exist.
RootIsolateToken? nativeKdfToken() =>
    Platform.isAndroid ? RootIsolateToken.instance : null;
