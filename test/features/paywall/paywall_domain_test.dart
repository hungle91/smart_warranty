import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/features/paywall/domain/benefits.dart';
import 'package:smart_warranty/features/paywall/domain/savings.dart';

PremiumPackage _pkg(PremiumPlan plan, double amount) => PremiumPackage(
  plan: plan,
  priceText: '$amount',
  priceAmount: amount,
  hasTrial: false,
);

void main() {
  group('benefitsFor', () {
    test('no reason gives the default order', () {
      expect(benefitsFor(null), [
        Benefit.pdfReport,
        Benefit.items,
        Benefit.autoBackup,
        Benefit.appLock,
        Benefit.ocr,
      ]);
    });

    test('the reason comes first and is not repeated', () {
      final list = benefitsFor(BlockReason.ocrLimit);
      expect(list.first, Benefit.ocr);
      expect(list.where((b) => b == Benefit.ocr), hasLength(1));
      expect(list, hasLength(5));
    });

    test('reasons without a default line add one in front', () {
      expect(benefitsFor(BlockReason.attachmentsLimit), hasLength(6));
      expect(
        benefitsFor(BlockReason.attachmentsLimit).first,
        Benefit.attachments,
      );
      expect(benefitsFor(BlockReason.csvExport).first, Benefit.csv);
      // Full backups left the default list to automatic ones.
      expect(benefitsFor(BlockReason.backupFull), hasLength(6));
      expect(benefitsFor(BlockReason.backupFull).first, Benefit.backup);
      expect(benefitsFor(BlockReason.autoBackup), hasLength(5));
      expect(benefitsFor(BlockReason.autoBackup).first, Benefit.autoBackup);
      expect(benefitsFor(BlockReason.valueBreakdown).first, Benefit.breakdown);
      expect(benefitsFor(BlockReason.ownership).first, Benefit.ownership);
    });
  });

  test('every reason code maps back to its reason; unknown ones do not', () {
    for (final r in BlockReason.values) {
      expect(BlockReason.fromCode(r.code), r);
    }
    expect(BlockReason.fromCode('nope'), isNull);
    expect(BlockReason.fromCode(null), isNull);
  });

  group('yearlySavingsPercent', () {
    test('compares the yearly price with twelve months', () {
      expect(
        yearlySavingsPercent([
          _pkg(PremiumPlan.monthly, 10),
          _pkg(PremiumPlan.yearly, 72),
        ]),
        40,
      );
    });

    test('needs both plans', () {
      expect(yearlySavingsPercent([_pkg(PremiumPlan.yearly, 72)]), isNull);
      expect(yearlySavingsPercent([_pkg(PremiumPlan.monthly, 10)]), isNull);
    });

    test('hides a saving that rounds below 1%', () {
      expect(
        yearlySavingsPercent([
          _pkg(PremiumPlan.monthly, 10),
          _pkg(PremiumPlan.yearly, 120),
        ]),
        isNull,
      );
      expect(
        yearlySavingsPercent([
          _pkg(PremiumPlan.monthly, 10),
          _pkg(PremiumPlan.yearly, 130),
        ]),
        isNull,
      );
    });
  });
}
