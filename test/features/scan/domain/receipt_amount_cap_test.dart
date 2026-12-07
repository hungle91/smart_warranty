import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/scan/domain/receipt_text.dart';

void main() {
  test('parseAmountMinor rejects amounts over the price cap', () {
    expect(parseAmountMinor('99999999999999999', 2), isNull);
    expect(parseAmountMinor('10000000000,00', 2), 1000000000000);
    expect(parseAmountMinor('10000000001,00', 2), isNull);
  });
}
