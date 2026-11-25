import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/legal_url.dart';

void main() {
  test('adds the language parameter', () {
    expect(
      legalUrl('https://smart-warranty.xocami.com/privacy/', 'vi'),
      'https://smart-warranty.xocami.com/privacy/?language=vi',
    );
  });

  test('keeps an empty base empty', () {
    expect(legalUrl('', 'en'), '');
  });

  test('replaces an existing language parameter', () {
    expect(
      legalUrl('https://a.b/c/?language=en&x=1', 'vi'),
      'https://a.b/c/?language=vi&x=1',
    );
  });
}
