/// Times `ReceiptParser.parse` on a 300-line receipt. Run with
/// `flutter test --tags perf --run-skipped`.
@Tags(['perf'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../../../support/receipt_loader.dart';

void main() {
  test('parse 300 lines', skip: 'benchmark', () {
    final parser = loadReceiptParser();
    final lines = [
      'Cửa hàng ABC',
      for (var i = 0; i < 298; i++) 'Sản phẩm $i  ${i * 1000}  12 tháng 3 2024',
      'Tổng cộng 1.234.000',
    ];
    Duration run() {
      final sw = Stopwatch()..start();
      parser.parse(
        lines: lines,
        locale: 'vi',
        today: DateTime(2025),
        fallbackCurrency: 'VND',
      );
      return sw.elapsed;
    }

    run();
    // ignore: avoid_print
    print('parse 300 lines: ${run().inMilliseconds} ms');
  });
}
