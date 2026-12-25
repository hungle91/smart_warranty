import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';

void main() {
  const gate = FeatureGate();

  FeatureGateContext free({
    int items = 0,
    int files = 0,
    bool invoice = false,
    int ocr = 0,
    bool lock = false,
  }) => FeatureGateContext(
    isPremium: false,
    itemCount: items,
    attachmentCount: files,
    hasReceipt: invoice,
    ocrUsesThisMonth: ocr,
    appLockEnabled: lock,
  );

  void blocked(Feature f, FeatureGateContext c, BlockReason reason) {
    final r = gate.check(f, c);
    expect(r, isA<Blocked>());
    expect((r as Blocked).reason, reason);
  }

  void allowed(Feature f, FeatureGateContext c) =>
      expect(gate.check(f, c), isA<Allowed>());

  group('items', () {
    test('24 live items may add one more', () {
      allowed(const AddItem(), free(items: 24));
    });

    test('25 live items block with items_limit', () {
      blocked(const AddItem(), free(items: 25), BlockReason.itemsLimit);
    });

    test('over the limit after downgrade blocks adding only', () {
      blocked(const AddItem(), free(items: 40), BlockReason.itemsLimit);
    });

    test('Premium ignores the item count', () {
      allowed(
        const AddItem(),
        const FeatureGateContext(
          isPremium: true,
          itemCount: 40,
          attachmentCount: 0,
          hasReceipt: false,
          ocrUsesThisMonth: 0,
          appLockEnabled: false,
        ),
      );
    });
  });

  test('over the item limit only adding an item is blocked', () {
    final c = free(items: 40);
    blocked(const AddItem(), c, BlockReason.itemsLimit);
    allowed(const ScanReceipt(), c);
    allowed(const AttachFile(isReceipt: false), c);
    allowed(const DisableAppLock(), c);
  });

  group('attachments', () {
    test('3 photos and no invoice still accepts the first invoice', () {
      allowed(
        const AttachFile(isReceipt: true),
        free(files: 3, invoice: false),
      );
    });

    test('3 photos and no invoice block another photo', () {
      blocked(
        const AttachFile(isReceipt: false),
        free(files: 3),
        BlockReason.attachmentsLimit,
      );
    });

    test('3 photos plus an invoice block a second invoice', () {
      blocked(
        const AttachFile(isReceipt: true),
        free(files: 4, invoice: true),
        BlockReason.attachmentsLimit,
      );
    });

    test('the invoice does not use a slot', () {
      allowed(
        const AttachFile(isReceipt: false),
        free(files: 3, invoice: true),
      );
    });

    test('3 files beyond the invoice block a photo', () {
      blocked(
        const AttachFile(isReceipt: false),
        free(files: 4, invoice: true),
        BlockReason.attachmentsLimit,
      );
    });
  });

  group('maintenance', () {
    FeatureGateContext items(int others, {bool planned = false}) =>
        FeatureGateContext(
          isPremium: false,
          otherMaintainedItems: others,
          alreadyMaintained: planned,
        );

    test('Free plans for 3 items, not for a fourth', () {
      allowed(const AddMaintenance(), items(2));
      blocked(const AddMaintenance(), items(3), BlockReason.maintenanceLimit);
    });

    test('an item with a plan takes more, even after a downgrade', () {
      allowed(const AddMaintenance(), items(2, planned: true));
      allowed(const AddMaintenance(), items(9, planned: true));
    });
  });

  group('ocr', () {
    test(
      '9 uses allow a scan',
      () => allowed(const ScanReceipt(), free(ocr: 9)),
    );

    test('10 uses block with ocr_limit', () {
      blocked(const ScanReceipt(), free(ocr: 10), BlockReason.ocrLimit);
    });
  });

  group('premium-only features', () {
    test('Free is blocked', () {
      blocked(const FullBackup(), free(), BlockReason.backupFull);
      blocked(const AutoBackup(), free(), BlockReason.autoBackup);
      blocked(const PdfReport(), free(), BlockReason.pdfReport);
      blocked(const CsvExport(), free(), BlockReason.csvExport);
      blocked(const ValueBreakdown(), free(), BlockReason.valueBreakdown);
      blocked(const OwnershipInsights(), free(), BlockReason.ownership);
    });

    test('a lapsed Premium keeps full backup for 30 days', () {
      final now = DateTime.utc(2026, 6, 15);
      FeatureGateContext lapsed(int days) => FeatureGateContext(
        isPremium: false,
        now: now,
        premiumEndedAt: now.subtract(Duration(days: days)),
      );
      allowed(const FullBackup(), lapsed(10));
      allowed(const FullBackup(), lapsed(30));
      blocked(const FullBackup(), lapsed(40), BlockReason.backupFull);
      // Automatic backups go on for as long, so they do not stop overnight.
      allowed(const AutoBackup(), lapsed(30));
      blocked(const AutoBackup(), lapsed(40), BlockReason.autoBackup);
      blocked(const PdfReport(), lapsed(10), BlockReason.pdfReport);
      blocked(const ValueBreakdown(), lapsed(10), BlockReason.valueBreakdown);
      blocked(const FullBackup(), free(), BlockReason.backupFull);
    });

    test('Premium may use everything', () {
      const premium = FeatureGateContext(
        isPremium: true,
        itemCount: 99,
        attachmentCount: 99,
        hasReceipt: true,
        ocrUsesThisMonth: 99,
        otherMaintainedItems: 99,
        appLockEnabled: false,
      );
      for (final f in const <Feature>[
        AddItem(),
        AttachFile(isReceipt: false),
        ScanReceipt(),
        FullBackup(),
        AutoBackup(),
        PdfReport(),
        CsvExport(),
        ValueBreakdown(),
        AddMaintenance(),
        EnableAppLock(),
        DisableAppLock(),
      ]) {
        allowed(f, premium);
      }
    });
  });

  group('app lock', () {
    test('Free cannot turn it on', () {
      blocked(const EnableAppLock(), free(), BlockReason.appLock);
    });

    test('Free keeps an active lock and may turn it off', () {
      allowed(const EnableAppLock(), free(lock: true));
      allowed(const DisableAppLock(), free(lock: true));
    });
  });

  test('entitlements domain has no Flutter import', () {
    final files = Directory('lib/core/entitlements')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('feature_gate.dart'));
    expect(files, isNotEmpty);
    for (final f in files) {
      expect(f.readAsStringSync(), isNot(contains('package:flutter')));
    }
  });
}
