import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/app/locale_resolver.dart';

const _all = [
  Locale('en'),
  Locale('vi'),
  Locale('zh'),
  Locale('zh', 'TW'),
  Locale('de'),
];

Locale _r(String? stored, Locale platform) =>
    resolveLocale(stored, platform, supported: _all);

void main() {
  test('the first supported language of the device list wins', () {
    Locale r(List<Locale> l) => resolveLocaleList(null, l, supported: _all);
    expect(r(const [Locale('ca'), Locale('vi')]), const Locale('vi'));
    expect(r(const [Locale('fr'), Locale('ca')]), const Locale('en'));
    expect(r(const []), const Locale('en'));
    expect(
      resolveLocaleList('de', const [Locale('vi')], supported: _all),
      const Locale('de'),
    );
  });

  test('a stored supported tag wins over the device', () {
    expect(_r('de', const Locale('vi')), const Locale('de'));
    expect(_r('zh_TW', const Locale('en')), const Locale('zh', 'TW'));
  });

  test('an unsupported or empty stored value follows the device', () {
    expect(_r('', const Locale('vi')), const Locale('vi'));
    expect(_r('xx', const Locale('de')), const Locale('de'));
    expect(_r(null, const Locale('fr')), const Locale('en'));
  });

  test('Chinese maps by script and region', () {
    expect(_r(null, const Locale('zh')), const Locale('zh'));
    expect(_r(null, const Locale('zh', 'CN')), const Locale('zh'));
    expect(_r(null, const Locale('zh', 'TW')), const Locale('zh', 'TW'));
    expect(_r(null, const Locale('zh', 'HK')), const Locale('zh', 'TW'));
    expect(
      _r(
        null,
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      const Locale('zh', 'TW'),
    );
  });

  test('tags round-trip', () {
    for (final t in appLocaleTags) {
      expect(localeTag(localeFromTag(t)), t);
    }
  });
}
