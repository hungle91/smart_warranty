import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/claim/domain/claim_cover.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

void main() {
  final today = DateTime.utc(2026, 12, 24);

  Coverage cover(String id, CoverageKind kind, DateTime start, DateTime end) =>
      Coverage(id: id, kind: kind, start: start, end: end);

  Item item({DateTime? warrantyEnd, List<Coverage> coverages = const []}) =>
      Item(
        id: 'i1',
        name: 'Tivi',
        warranty: warrantyEnd == null ? null : WarrantyUntil(warrantyEnd),
        coverages: coverages,
      );

  test('its own warranty covers up to and on the last day', () {
    expect(ownWarrantyCovers(item(warrantyEnd: today), today), isTrue);
    expect(
      ownWarrantyCovers(item(warrantyEnd: DateTime.utc(2026, 12, 23)), today),
      isFalse,
    );
    expect(ownWarrantyCovers(item(), today), isFalse);
  });

  test('the active coverage of a kind is the one that ends last', () {
    final i = item(
      coverages: [
        cover(
          'ended',
          CoverageKind.extendedWarranty,
          DateTime.utc(2025),
          DateTime.utc(2026, 12, 23),
        ),
        cover(
          'short',
          CoverageKind.extendedWarranty,
          DateTime.utc(2026),
          DateTime.utc(2027, 1, 1),
        ),
        cover(
          'long',
          CoverageKind.extendedWarranty,
          DateTime.utc(2026),
          DateTime.utc(2028),
        ),
        cover(
          'later',
          CoverageKind.extendedWarranty,
          DateTime.utc(2026, 12, 25),
          DateTime.utc(2030),
        ),
        cover('return', CoverageKind.returnWindow, today, today),
      ],
    );
    expect(
      activeCoverageOf(i, CoverageKind.extendedWarranty, today)?.id,
      'long',
    );
    expect(activeCoverageOf(i, CoverageKind.returnWindow, today)?.id, 'return');
    expect(
      activeCoverageOf(
        i,
        CoverageKind.returnWindow,
        DateTime.utc(2026, 12, 25),
      ),
      isNull,
    );
  });
}
