import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_clone.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/serial_mask.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_meter.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

import '../../support/fakes.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  group('maskSerial', () {
    test('keeps only the last four characters behind six dots', () {
      expect(maskSerial('SN-ABC-1234'), '••••••1234');
      expect(maskSerial('12345'), '••••••2345');
    });

    test('hides short serials entirely, without revealing their length', () {
      expect(maskSerial('1234'), '••••••');
      expect(maskSerial('ab'), '••••••');
    });
  });

  group('warrantyMeterFraction', () {
    final today = d(2026, 6, 15);
    double of(DateTime? end, DateTime? purchase) =>
        warrantyMeterFraction(warrantyInfoOf(end, today), purchase);

    test('is the share of the warranty still left', () {
      expect(of(d(2027, 6, 15), d(2026, 6, 15)), closeTo(1, 0.001));
      expect(of(d(2026, 12, 15), d(2025, 12, 15)), closeTo(183 / 365, 0.002));
    });

    test(
      'is full without a purchase date',
      () => expect(of(d(2027, 1, 1), null), 1),
    );

    test('is empty once expired or without a warranty', () {
      expect(of(d(2026, 6, 14), d(2025, 6, 14)), 0);
      expect(of(null, d(2025, 6, 14)), 0);
    });

    test('is never above one when the purchase is after today', () {
      expect(of(d(2027, 6, 15), d(2026, 12, 1)), 1);
    });

    test('on the last day the ring is empty', () {
      expect(of(d(2026, 6, 15), d(2025, 6, 15)), 0);
    });
  });

  group('cloneItem', () {
    final original = Item(
      id: 'i1',
      name: 'Tivi',
      categoryId: 'c',
      roomId: 'r',
      brand: 'Samsung',
      model: 'Q60',
      serial: 'SECRET-1',
      barcode: '893',
      purchaseDate: d(2026, 1, 1),
      price: const Money(1000, 'VND'),
      retailer: 'DMX',
      invoiceNo: 'HD-1',
      warranty: const WarrantyMonths(24),
      notes: 'note',
      remindersEnabled: false,
      reminderOffsetsOverride: const [7],
      createdAt: d(2026, 1, 2),
      updatedAt: d(2026, 1, 3),
      deletedAt: null,
      rev: 4,
    );

    test('copies the data but not identity, serial or revision', () {
      final copy = cloneItem(original, 'Tivi (bản sao)');
      expect(copy.id, '');
      expect(copy.name, 'Tivi (bản sao)');
      expect(copy.serial, isNull);
      expect(copy.rev, 0);
      expect(copy.createdAt, isNull);
      expect(copy.brand, 'Samsung');
      expect(copy.invoiceNo, 'HD-1');
      expect(copy.price, original.price);
      expect(copy.warranty, original.warranty);
      expect(copy.remindersEnabled, isFalse);
      expect(copy.reminderOffsetsOverride, [7]);
    });

    test('another item on the same receipt takes only the purchase', () {
      final other = itemOnSameReceipt(original, name: 'Loa');
      expect(
        other,
        Item(
          id: '',
          name: 'Loa',
          purchaseDate: d(2026, 1, 1),
          retailer: 'DMX',
          invoiceNo: 'HD-1',
        ),
      );
    });

    test('DuplicateItem saves the copy as a new item', () async {
      final repo = FakeItemRepo();
      final saved = await DuplicateItem(
        SaveItem(repo, () => DateTime(2026, 6, 15)),
      )(original, 'Tivi (bản sao)');
      expect(saved, isA<Ok<Item>>());
      expect(repo.created.single.name, 'Tivi (bản sao)');
      expect(repo.created.single.serial, isNull);
      expect(repo.created.single.id, isNot('i1'));
    });
  });
}
