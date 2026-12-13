import 'package:flutter_test/flutter_test.dart';

import '../../../support/receipt_loader.dart';

final _today = DateTime(2026, 11, 23);

/// Per locale: a receipt line with one term, and two lines with different terms.
const _cases = <String, (List<String>, int, List<String>)>{
  'en': (
    ['Samsung TV', 'Warranty: 24 months'],
    24,
    ['Warranty 2 years', 'Battery warranty 6 months'],
  ),
  'vi': (
    ['Tivi Samsung', 'Bảo hành 24 tháng'],
    24,
    ['Bảo hành máy 24 tháng', 'Bảo hành pin 6 tháng'],
  ),
  'de': (
    ['Fernseher', 'Garantie: 2 Jahre'],
    24,
    ['Garantie 24 Monate', 'Garantie Akku 6 Monate'],
  ),
  'es': (
    ['Televisor', 'Garantía de 24 meses'],
    24,
    ['Garantía 2 años', 'Garantía batería 6 meses'],
  ),
  'fr': (
    ['Téléviseur', '2 ans de garantie'],
    24,
    ['Garantie 24 mois', 'Garantie batterie 6 mois'],
  ),
  'it': (
    ['Televisore', 'Garanzia 24 mesi'],
    24,
    ['Garanzia 2 anni', 'Garanzia batteria 6 mesi'],
  ),
  'pt': (
    ['Televisão', 'Garantia: 12 meses'],
    12,
    ['Garantia 1 ano', 'Garantia bateria 3 meses'],
  ),
  'nl': (
    ['Televisie', 'Garantie 2 jaar'],
    24,
    ['Garantie 24 maanden', 'Garantie accu 6 maanden'],
  ),
  'pl': (
    ['Telewizor', 'Gwarancja: 24 miesiące'],
    24,
    ['Gwarancja 2 lata', 'Gwarancja bateria 6 miesięcy'],
  ),
  'ru': (
    ['Телевизор', 'Гарантия 24 месяца'],
    24,
    ['Гарантия 2 года', 'Гарантия на батарею 6 месяцев'],
  ),
  'tr': (
    ['Televizyon', '24 ay garanti'],
    24,
    ['Garanti 2 yıl', 'Pil garanti 6 ay'],
  ),
  'id': (
    ['Televisi', 'Garansi 24 bulan'],
    24,
    ['Garansi 2 tahun', 'Garansi baterai 6 bulan'],
  ),
  'ms': (
    ['Televisyen', 'Waranti 12 bulan'],
    12,
    ['Waranti 1 tahun', 'Waranti bateri 6 bulan'],
  ),
  'ar': (
    ['تلفزيون', 'الضمان: 24 شهر'],
    24,
    ['ضمان 2 سنة', 'ضمان البطارية 6 أشهر'],
  ),
  'hi': (
    ['टीवी', 'वारंटी 24 महीने'],
    24,
    ['वारंटी 2 साल', 'वारंटी बैटरी 6 महीने'],
  ),
  'th': (
    ['ทีวี', 'รับประกัน 24 เดือน'],
    24,
    ['รับประกัน 2 ปี', 'ประกันแบตเตอรี่ 6 เดือน'],
  ),
  'ja': (['テレビ', '保証期間：24ヶ月'], 24, ['保証 2年', 'バッテリー保証 6ヶ月']),
  'ko': (['TV', '보증기간 24개월'], 24, ['무상보증 2년', '배터리 보증 6개월']),
  'zh': (['电视', '保修期：24个月'], 24, ['整机保修 2年', '电池保修 6个月']),
  'zh_TW': (['電視', '保固期：24個月'], 24, ['整機保固 2年', '電池保固 6個月']),
};

void main() {
  final parser = loadReceiptParser();

  int? months(String locale, List<String> lines) => parser
      .parse(
        lines: lines,
        locale: locale,
        today: _today,
        fallbackCurrency: 'USD',
      )
      .warranty
      ?.value;

  group('warranty term', () {
    _cases.forEach((locale, c) {
      test('$locale reads one term', () {
        expect(months(locale, c.$1), c.$2);
      });
      test('$locale gives nothing for two different terms', () {
        expect(months(locale, c.$3), isNull);
      });
    });
  });

  group('warranty term, edge cases', () {
    test('both orders and units', () {
      expect(months('en', ['2-year warranty']), 24);
      expect(months('en', ['Warranty 1 Year']), 12);
      expect(months('vi', ['24 tháng bảo hành']), 24);
      expect(months('vi', ['BH: 12 tháng']), 12);
    });

    test('the same term twice is one term', () {
      expect(months('en', ['Warranty 12 months', 'Guarantee: 1 year']), 12);
    });

    test('a date after the label is not a term', () {
      expect(months('vi', ['Bảo hành đến 12 tháng 3 năm 2027']), isNull);
      expect(months('zh', ['保修期至2027年12月']), isNull);
      expect(months('en', ['Warranty valid until 12 March 2027']), isNull);
    });

    test('a number without a warranty label is ignored', () {
      expect(months('en', ['Delivery in 24 months', 'Total 24 items']), isNull);
    });

    test('out of range and fractions are dropped', () {
      expect(months('en', ['Warranty 0 months']), isNull);
      expect(months('en', ['Warranty 200 months']), isNull);
      expect(months('en', ['Warranty 1.5 years']), isNull);
      expect(months('en', ['Warranty 10 years']), 120);
    });

    test('two different terms on one line give nothing', () {
      expect(months('vi', ['Bảo hành máy 24 tháng, pin 6 tháng']), isNull);
      expect(months('en', ['Warranty 2 years (24 months)']), 24);
    });

    test('the value on the next line is not read', () {
      expect(months('en', ['Warranty', '24 months']), isNull);
    });
  });

  group('category id', () {
    String? id(String locale, List<String> lines) => parser
        .parse(
          lines: lines,
          locale: locale,
          today: _today,
          fallbackCurrency: 'USD',
        )
        .categoryId
        ?.value;

    test('maps the label to a system category', () {
      expect(id('en', ['Samsung Smart TV 55 inch']), 'sys_cat_television');
      expect(id('en', ['Apple iPad Air tablet']), 'sys_cat_mobile');
      expect(id('en', ['Dell 27 monitor']), 'sys_cat_electrical');
      expect(id('vi', ['Máy lọc nước Karofi']), 'sys_cat_water_purifier');
      expect(id('de', ['Samsung Fernseher']), 'sys_cat_television');
    });

    test('no category in the text gives none', () {
      expect(id('en', ['Thank you for shopping']), isNull);
    });
  });
}
