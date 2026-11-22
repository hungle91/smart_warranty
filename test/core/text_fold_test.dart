import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/text_fold.dart';

void main() {
  group('foldForSearch', () {
    test('lowercases and strips Vietnamese diacritics', () {
      expect(foldForSearch('Tủ Lạnh Đẹp'), 'tu lanh dep');
      expect(foldForSearch('MÁY GIẶT ĐIỆN MÁY XANH'), 'may giat dien may xanh');
      expect(foldForSearch('Điều hòa'), 'dieu hoa');
      expect(foldForSearch('ươ ềế ỹỵ ỏơ'), 'uo ee yy oo');
    });

    test('folds other common Latin accents', () {
      expect(foldForSearch('Café Müller Niño'), 'cafe muller nino');
    });

    test('strips combining accents typed as separate characters', () {
      expect(foldForSearch('Tu\u0309 la\u0323nh'), 'tu lanh');
    });

    test('collapses whitespace and trims', () {
      expect(foldForSearch('  a   b\tc \n'), 'a b c');
    });

    test('keeps digits and symbols', () {
      expect(foldForSearch('QA55Q60D-1'), 'qa55q60d-1');
    });
  });

  group('searchTokens', () {
    test('splits the folded query into words', () {
      expect(searchTokens(' Tủ  LẠNH lg '), ['tu', 'lanh', 'lg']);
    });

    test('is empty for blank input', () => expect(searchTokens('  '), isEmpty));
  });

  group('buildSearchKey', () {
    test('joins the searchable fields and skips empty ones', () {
      expect(
        buildSearchKey('Tủ lạnh', 'LG', null, 'Điện Máy Xanh'),
        'tu lanh lg dien may xanh',
      );
      expect(buildSearchKey('Quạt', '', null, null), 'quat');
    });
  });
}
