import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_domain_coverage.dart';
import '../../tool/check_manifest.dart';

void main() {
  group('domain coverage', () {
    const lcov = r'''
SF:lib/features/items/domain/item.dart
LF:10
LH:9
end_of_record
SF:lib\features\items\domain\money.dart
LF:10
LH:10
end_of_record
SF:lib/features/items/domain/item.freezed.dart
LF:100
LH:0
end_of_record
SF:lib/features/items/presentation/home_page.dart
LF:100
LH:0
end_of_record
''';

    test('counts domain lines only, without generated or other layers', () {
      final files = <String>{};
      final c = domainCoverage(lcov, files: files);
      expect(c.found, 20);
      expect(c.hit, 19);
      expect(c.percent, 95);
      expect(files, {
        'lib/features/items/domain/item.dart',
        'lib/features/items/domain/money.dart',
      });
    });

    test('nothing measured is 0 percent', () {
      expect(domainCoverage('').percent, 0);
    });
  });

  group('manifest check', () {
    const manifest = '''
<manifest>
  <uses-permission android:name="android.permission.INTERNET"/>
  <uses-permission android:name="android.permission.CAMERA" />
  <application android:allowBackup="false" android:label="x"></application>
</manifest>''';
    final allowed = readAllowlist('''
# reviewed
android.permission.INTERNET
android.permission.CAMERA
''');

    test('passes when permissions match and backup is off', () {
      expect(manifestProblems(manifest, allowed), isEmpty);
    });

    test('flags a new permission, a removed one and backup on', () {
      final problems = manifestProblems(
        manifest
            .replaceAll('allowBackup="false"', 'allowBackup="true"')
            .replaceAll('CAMERA', 'RECORD_AUDIO'),
        allowed,
      );
      expect(problems, [
        'permission not in the allowlist: android.permission.INTERNET'
            .replaceFirst('INTERNET', 'RECORD_AUDIO'),
        'allowlisted permission is gone: android.permission.CAMERA',
        'android:allowBackup is not "false"',
      ]);
    });
  });
}
