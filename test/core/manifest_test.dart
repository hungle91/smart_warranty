import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();
  final permissions = RegExp(
    r'<uses-permission(?![^>]*tools:node="remove")[^>]*android:name="([^"]+)"',
  ).allMatches(manifest).map((m) => m.group(1)!).toList();

  test('declares no storage permission (NFR-08)', () {
    expect(
      permissions,
      isNot(anyElement(matches(RegExp(r'EXTERNAL_STORAGE|READ_MEDIA_')))),
    );
  });

  test('CAMERA is the only sensitive permission, asked only when scanning', () {
    expect(permissions, contains('android.permission.CAMERA'));
    expect(
      permissions.where(
        (p) =>
            RegExp(r'CAMERA|RECORD_AUDIO|LOCATION|CONTACTS|SMS|PHONE')
                .hasMatch(p),
      ),
      ['android.permission.CAMERA'],
    );
  });

  test('a device without a camera can still install the app', () {
    expect(
      manifest,
      matches(
        RegExp(
          r'<uses-feature[^>]*android:name="android\.hardware\.camera"[^>]*android:required="false"',
        ),
      ),
    );
  });
}
