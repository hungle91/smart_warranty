import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/reports/domain/cjk_fonts.dart';

void main() {
  group('cjkFontsFor', () {
    test('Latin data in a Latin locale needs no CJK font', () {
      expect(cjkFontsFor(['Máy giặt', 'Samsung', '₩1,000'], 'vi'), isEmpty);
    });

    test('kana needs Japanese, Hangul needs Korean', () {
      expect(cjkFontsFor(['れいぞうこ'], 'en'), [FontPack.jp]);
      expect(cjkFontsFor(['냉장고'], 'en'), [FontPack.kr]);
      expect(cjkFontsFor(['冷蔵庫 ハイアール', '냉장고'], 'vi'), [
        FontPack.jp,
        FontPack.kr,
      ]);
    });

    test('Han alone follows the locale, Simplified elsewhere', () {
      expect(cjkFontsFor(['冰箱'], 'ja'), [FontPack.jp]);
      expect(cjkFontsFor(['冰箱'], 'ko'), [FontPack.kr]);
      expect(cjkFontsFor(['冰箱'], 'zh_TW'), [FontPack.tc]);
      expect(cjkFontsFor(['冰箱'], 'zh'), [FontPack.sc]);
      expect(cjkFontsFor(['冰箱'], 'vi'), [FontPack.sc]);
      expect(cjkFontsFor(['냉장고 冰箱 「㈜」'], 'vi'), [FontPack.kr]);
    });

    test('Han beside kana uses the Japanese font only', () {
      expect(cjkFontsFor(['冷蔵庫です'], 'zh'), [FontPack.sc, FontPack.jp]);
      expect(cjkFontsFor(['冷蔵庫です'], 'vi'), [FontPack.jp]);
    });

    test('CJK punctuation and full-width signs count as Han', () {
      expect(cjkFontsFor(['「テレビ」'], 'en'), [FontPack.jp]);
      expect(cjkFontsFor(['、'], 'en'), [FontPack.sc]);
      expect(cjkFontsFor(['￥1,000'], 'en'), [FontPack.sc]);
    });

    test('a CJK locale needs its font for the labels, listed first', () {
      expect(cjkFontsFor(['Samsung'], 'ja'), [FontPack.jp]);
      expect(cjkFontsFor(['Samsung'], 'zh_TW'), [FontPack.tc]);
      expect(cjkFontsFor(['れいぞうこ'], 'ko'), [FontPack.kr, FontPack.jp]);
    });

    test('labelFontOf maps only CJK locales', () {
      expect(labelFontOf('ja'), FontPack.jp);
      expect(labelFontOf('ko'), FontPack.kr);
      expect(labelFontOf('zh'), FontPack.sc);
      expect(labelFontOf('zh_TW'), FontPack.tc);
      expect(labelFontOf('vi'), isNull);
      expect(labelFontOf('hi'), isNull);
    });
  });
}
