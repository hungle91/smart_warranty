import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/scan/domain/ocr_rows.dart';

import '../../../support/receipt_loader.dart';

OcrFragment _at(String text, double left, double top) =>
    (text: text, left: left, top: top, bottom: top + 40);

void main() {
  // Block order from a two-column receipt: the whole left column, then the
  // right one, a few pixels off level.
  final fragments = [
    _at('TỔNG CỘNG', 70, 500),
    _at('Tiền khách đưa', 70, 580),
    _at('Tiền thừa', 70, 640),
    _at('14.990.000 đ', 700, 506),
    _at('15.000.000 đ', 700, 585),
    _at('10.000 đ', 760, 644),
  ];

  test('fragments on one row are joined left to right', () {
    expect(joinOcrRows(fragments), [
      'TỔNG CỘNG 14.990.000 đ',
      'Tiền khách đưa 15.000.000 đ',
      'Tiền thừa 10.000 đ',
    ]);
  });

  test('the total of a two-column receipt is read', () {
    final parsed = loadReceiptParser().parse(
      lines: joinOcrRows(fragments),
      locale: 'vi',
      today: DateTime(2026, 12, 3),
      fallbackCurrency: 'VND',
    );
    expect(parsed.total?.value, 14990000);
  });

  test('stacked lines stay apart', () {
    expect(joinOcrRows([_at('a', 0, 0), _at('b', 0, 38)]), ['a', 'b']);
  });
}
