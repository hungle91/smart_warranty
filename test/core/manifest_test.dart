import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('source manifest declares no storage or camera permission (NFR-08)', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final permissions = RegExp(r'<uses-permission[^>]*android:name="([^"]+)"')
        .allMatches(manifest)
        .map((m) => m.group(1)!)
        .toList();
    expect(
      permissions,
      isNot(
        anyElement(
          matches(
            RegExp(
              r'EXTERNAL_STORAGE|READ_MEDIA_|android\.permission\.CAMERA$',
            ),
          ),
        ),
      ),
    );
  });
}
