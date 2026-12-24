import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/item_health.dart';

void main() {
  test('an empty home is complete', () {
    expect(const ItemHealth().percent, 100);
    expect(const ItemHealth().next, isNull);
  });

  test('a missing serial does not lower the score', () {
    const health = ItemHealth(total: 4, missingSerial: 4);
    expect(health.percent, 100);
    expect(health.next, isNull);
    expect(health.countOf(MissingInfo.serial), 4);
  });

  test('the score is rounded down, never up to 100', () {
    const health = ItemHealth(total: 200, missingPhoto: 1, incomplete: 1);
    expect(health.percent, 99);
  });

  test('asks for the warranty, then the receipt, then the photo', () {
    expect(
      const ItemHealth(
        total: 3,
        missingWarranty: 1,
        missingReceipt: 3,
        missingPhoto: 3,
      ).next,
      MissingInfo.warranty,
    );
    expect(
      const ItemHealth(total: 3, missingReceipt: 1, missingPhoto: 3).next,
      MissingInfo.receipt,
    );
    expect(const ItemHealth(total: 3, missingPhoto: 1).next, MissingInfo.photo);
  });
}
