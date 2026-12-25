const fullBackupGrace = Duration(days: 30);

abstract final class FreeLimits {
  static const items = 25;
  static const attachmentsPerItem = 3;
  static const ocrScansPerMonth = 10;

  /// Items with a maintenance plan, however many plans each has.
  static const maintainedItems = 3;
}

enum Entitlement { free, premium }

enum BlockReason {
  itemsLimit('items_limit'),
  attachmentsLimit('attachments_limit'),
  ocrLimit('ocr_limit'),
  backupFull('backup_full'),
  pdfReport('pdf_report'),
  csvExport('csv_export'),
  appLock('app_lock'),
  valueBreakdown('value_breakdown'),
  maintenanceLimit('maintenance_limit'),
  autoBackup('auto_backup'),
  ownership('ownership_insights');

  const BlockReason(this.code);
  final String code;

  static BlockReason? fromCode(String? code) {
    for (final r in values) {
      if (r.code == code) return r;
    }
    return null;
  }
}

sealed class Feature {
  const Feature();
}

class AddItem extends Feature {
  const AddItem();
}

class AttachFile extends Feature {
  const AttachFile({required this.isReceipt});
  final bool isReceipt;
}

class ScanReceipt extends Feature {
  const ScanReceipt();
}

class FullBackup extends Feature {
  const FullBackup();
}

/// Backups written by themselves into a folder the user picked (#283).
class AutoBackup extends Feature {
  const AutoBackup();
}

class PdfReport extends Feature {
  const PdfReport();
}

class CsvExport extends Feature {
  const CsvExport();
}

/// Value per room or category on the Reports tab (FR-19).
class ValueBreakdown extends Feature {
  const ValueBreakdown();
}

/// What items have cost over time (#284).
class OwnershipInsights extends Feature {
  const OwnershipInsights();
}

/// Adds a maintenance plan to an item (#281).
class AddMaintenance extends Feature {
  const AddMaintenance();
}

class EnableAppLock extends Feature {
  const EnableAppLock();
}

class DisableAppLock extends Feature {
  const DisableAppLock();
}

class FeatureGateContext {
  const FeatureGateContext({
    required this.isPremium,
    this.itemCount = 0,
    this.attachmentCount = 0,
    this.hasReceipt = false,
    this.ocrUsesThisMonth = 0,
    this.otherMaintainedItems = 0,
    this.alreadyMaintained = false,
    this.appLockEnabled = false,
    this.premiumEndedAt,
    this.now,
  });

  final bool isPremium;
  final int itemCount;
  final int attachmentCount;
  final bool hasReceipt;
  final int ocrUsesThisMonth;

  /// Live items with an open plan, without the one the plan is for.
  final int otherMaintainedItems;

  /// Whether that item already has an open plan.
  final bool alreadyMaintained;
  final bool appLockEnabled;
  final DateTime? premiumEndedAt;
  final DateTime? now;
}

sealed class GateResult {
  const GateResult();
}

class Allowed extends GateResult {
  const Allowed();
}

class Blocked extends GateResult {
  const Blocked(this.reason);
  final BlockReason reason;
}

/// Decides whether an action is allowed. Over-limit data is never touched:
/// only new actions are blocked.
class FeatureGate {
  const FeatureGate();

  GateResult check(Feature feature, FeatureGateContext c) {
    if (c.isPremium) return const Allowed();
    return switch (feature) {
      AddItem() =>
        c.itemCount >= FreeLimits.items
            ? const Blocked(BlockReason.itemsLimit)
            : const Allowed(),
      AttachFile(:final isReceipt) =>
        _attachmentAllowed(c, isReceipt)
            ? const Allowed()
            : const Blocked(BlockReason.attachmentsLimit),
      ScanReceipt() =>
        c.ocrUsesThisMonth >= FreeLimits.ocrScansPerMonth
            ? const Blocked(BlockReason.ocrLimit)
            : const Allowed(),
      FullBackup() =>
        _lapsedRecently(c)
            ? const Allowed()
            : const Blocked(BlockReason.backupFull),
      // Goes on for as long as full backups do, so a lapse does not end it
      // from one day to the next.
      AutoBackup() =>
        _lapsedRecently(c)
            ? const Allowed()
            : const Blocked(BlockReason.autoBackup),
      PdfReport() => const Blocked(BlockReason.pdfReport),
      CsvExport() => const Blocked(BlockReason.csvExport),
      ValueBreakdown() => const Blocked(BlockReason.valueBreakdown),
      OwnershipInsights() => const Blocked(BlockReason.ownership),
      AddMaintenance() =>
        !c.alreadyMaintained &&
                c.otherMaintainedItems >= FreeLimits.maintainedItems
            ? const Blocked(BlockReason.maintenanceLimit)
            : const Allowed(),
      EnableAppLock() =>
        c.appLockEnabled ? const Allowed() : const Blocked(BlockReason.appLock),
      DisableAppLock() => const Allowed(),
    };
  }

  bool _lapsedRecently(FeatureGateContext c) {
    final ended = c.premiumEndedAt;
    final now = c.now;
    return ended != null &&
        now != null &&
        now.difference(ended) <= fullBackupGrace;
  }

  bool _attachmentAllowed(FeatureGateContext c, bool isReceipt) {
    if (isReceipt && !c.hasReceipt) return true;
    final counted = c.attachmentCount - (c.hasReceipt ? 1 : 0);
    return counted < FreeLimits.attachmentsPerItem;
  }
}
