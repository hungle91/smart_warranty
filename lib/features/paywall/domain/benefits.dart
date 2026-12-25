import '../../../core/entitlements/feature_gate.dart';

enum Benefit {
  items,
  pdfReport,
  backup,
  appLock,
  ocr,
  attachments,
  csv,
  breakdown,
  maintenance,
  autoBackup,
  ownership,
}

const _defaultBenefits = [
  Benefit.pdfReport,
  Benefit.items,
  Benefit.autoBackup,
  Benefit.appLock,
  Benefit.ocr,
];

Benefit _forReason(BlockReason reason) => switch (reason) {
  BlockReason.itemsLimit => Benefit.items,
  BlockReason.attachmentsLimit => Benefit.attachments,
  BlockReason.ocrLimit => Benefit.ocr,
  BlockReason.backupFull => Benefit.backup,
  BlockReason.pdfReport => Benefit.pdfReport,
  BlockReason.csvExport => Benefit.csv,
  BlockReason.appLock => Benefit.appLock,
  BlockReason.valueBreakdown => Benefit.breakdown,
  BlockReason.maintenanceLimit => Benefit.maintenance,
  BlockReason.autoBackup => Benefit.autoBackup,
  BlockReason.ownership => Benefit.ownership,
};

/// The benefit behind the reason that opened the paywall comes first.
List<Benefit> benefitsFor(BlockReason? reason) {
  if (reason == null) return _defaultBenefits;
  final first = _forReason(reason);
  return [first, ..._defaultBenefits.where((b) => b != first)];
}
