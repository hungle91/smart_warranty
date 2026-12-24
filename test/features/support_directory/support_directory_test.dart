import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/support_directory/domain/countries.dart';
import 'package:smart_warranty/features/support_directory/domain/support_directory.dart';

Map<String, Object?> entry([Map<String, Object?> overrides = const {}]) => {
  'brand_key': 'samsung',
  'aliases': ['Sam Sung'],
  'support_url': 'https://www.samsung.com/vn/support/',
  'phone': ['1800 588 889'],
  'email': 'support@samsung.com',
  'verified_on': '2026-11-01',
  ...overrides,
};

List<int> file({
  int format = 1,
  String country = 'VN',
  Object? version = 3,
  List<Object?>? entries,
}) => utf8.encode(
  jsonEncode({
    'format': format,
    'country': country,
    'version': version,
    'entries': entries ?? [entry()],
  }),
);

void main() {
  group('parseSupportDirectory', () {
    test('reads a valid file', () {
      final dir = parseSupportDirectory(file(), country: 'VN')!;
      expect(dir.version, 3);
      final c = dir.entries.single;
      expect(c.brandKey, 'samsung');
      expect(c.supportUrl, Uri.parse('https://www.samsung.com/vn/support/'));
      expect(c.phones, ['1800 588 889']);
      expect(c.email, 'support@samsung.com');
      expect(c.verifiedOn, DateTime.utc(2026, 11, 1));
    });

    test('reads the optional warranty lookup link', () {
      final dir = parseSupportDirectory(
        file(
          entries: [
            entry({'warranty_check_url': 'https://checkcoverage.apple.com/'}),
            entry({'brand_key': 'lg'}),
          ],
        ),
        country: 'VN',
      )!;
      expect(
        dir.entries.first.warrantyCheckUrl,
        Uri.parse('https://checkcoverage.apple.com/'),
      );
      expect(dir.entries.last.warrantyCheckUrl, isNull);
    });

    test('a bad warranty lookup link costs only the link', () {
      final dir = parseSupportDirectory(
        file(
          entries: [
            for (final (i, bad) in <Object?>[
              'http://example.com/check',
              'not a url',
              'https://',
              '',
              42,
              ['https://example.com'],
            ].indexed)
              entry({'brand_key': 'b$i', 'warranty_check_url': bad}),
          ],
        ),
        country: 'VN',
      )!;
      expect(dir.entries, hasLength(6));
      expect(dir.entries.map((e) => e.warrantyCheckUrl), everyElement(isNull));
      expect(dir.entries.first.phones, ['1800 588 889']);
    });

    test('refuses a file for another country', () {
      expect(parseSupportDirectory(file(country: 'US'), country: 'VN'), isNull);
    });

    test('refuses an unknown format, a bad version or broken JSON', () {
      expect(parseSupportDirectory(file(format: 2), country: 'VN'), isNull);
      expect(parseSupportDirectory(file(version: '3'), country: 'VN'), isNull);
      expect(parseSupportDirectory(utf8.encode('{'), country: 'VN'), isNull);
      expect(parseSupportDirectory(utf8.encode('[]'), country: 'VN'), isNull);
      expect(parseSupportDirectory([0xff, 0xfe], country: 'VN'), isNull);
    });

    test('drops only the bad entries', () {
      final dir = parseSupportDirectory(
        file(
          entries: [
            entry(),
            entry({'brand_key': 'lg', 'support_url': 'http://lg.com'}),
            entry({
              'brand_key': 'sony',
              'phone': ['call me'],
            }),
            entry({'brand_key': 'tcl', 'email': 'nope'}),
            entry({'brand_key': 'aqua', 'verified_on': '2026-13-40'}),
            entry({'brand_key': ''}),
            entry({'brand_key': 'daikin', 'aliases': 'x'}),
            'not an object',
          ],
        ),
        country: 'VN',
      )!;
      expect(dir.entries.map((e) => e.brandKey), ['samsung']);
    });

    test('email and aliases may be left out', () {
      final dir = parseSupportDirectory(
        file(
          entries: [
            {
              'brand_key': 'lg',
              'support_url': 'https://www.lg.com/vn/support',
              'phone': ['+84 28 3925 3456', '1800-1503', '(028) 3822 1234'],
              'email': '',
              'verified_on': '2026-10-02',
            },
          ],
        ),
        country: 'VN',
      )!;
      final c = dir.entries.single;
      expect(c.email, isNull);
      expect(c.aliases, isEmpty);
      expect(c.phones, ['+84 28 3925 3456', '1800-1503', '(028) 3822 1234']);
      expect(telUri(c.phones.last), Uri.parse('tel:02838221234'));
    });
  });

  group('match', () {
    final dir = parseSupportDirectory(
      file(
        entries: [
          entry(),
          entry({
            'brand_key': 'lg',
            'aliases': ['LG Electronics'],
          }),
          entry({'brand_key': 'điện máy xanh', 'aliases': <String>[]}),
        ],
      ),
      country: 'VN',
    )!;

    test('matches the key or an alias, folded', () {
      expect(dir.match('SAMSUNG')?.brandKey, 'samsung');
      expect(dir.match('  sam   sung ')?.brandKey, 'samsung');
      expect(dir.match('LG electronics')?.brandKey, 'lg');
      expect(dir.match('Dien May Xanh')?.brandKey, 'điện máy xanh');
    });

    test('does not match part of a name', () {
      expect(dir.match('LG Display'), isNull);
      expect(dir.match('Samsung Galaxy'), isNull);
      expect(dir.match('sam'), isNull);
      expect(dir.match(''), isNull);
      expect(dir.match(null), isNull);
    });
  });

  test('supportCountryOf reads the region of a locale tag', () {
    expect(supportCountryOf('vi_VN'), 'VN');
    expect(supportCountryOf('en-us'), 'US');
    expect(supportCountryOf('zh_Hant_TW'), 'TW');
    expect(supportCountryOf('en'), isNull);
    expect(supportCountryOf('es_419'), isNull);
    expect(supportCountryOf('en_ZZ'), isNull);
  });

  group('countries', () {
    test('codes are unique ISO-style pairs with names', () {
      final codes = supportCountries.map((c) => c.code).toList();
      expect(codes.toSet().length, codes.length);
      for (final c in supportCountries) {
        expect(c.code, matches(RegExp(r'^[A-Z]{2}$')));
        expect(c.english.trim(), isNotEmpty);
        expect(c.native.trim(), isNotEmpty);
      }
      for (final code in ['US', 'GB', 'DE', 'FR', 'VN']) {
        expect(supportCountryByCode(code), isNotNull, reason: code);
      }
    });

    test('search matches code, English or native name, accent-free', () {
      List<String> codes(String q) =>
          searchSupportCountries(q).map((c) => c.code).toList();
      expect(codes('de'), contains('DE'));
      expect(codes('germany'), ['DE']);
      expect(codes('deutsch'), ['DE']);
      expect(codes('viet nam'), ['VN']);
      expect(codes('osterreich'), ['AT']);
      expect(codes(''), hasLength(supportCountries.length));
      expect(codes('zzzz'), isEmpty);
    });
  });
}
