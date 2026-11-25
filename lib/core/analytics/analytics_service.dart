import '../entitlements/feature_gate.dart';
import '../entitlements/purchases_gateway.dart';

enum ItemSource { manual, ocr, barcode, share, csv }

enum AnalyticsResult { success, failure, cancelled }

enum ReminderKind { warrantyAuto, repairWarranty, maintenance, custom }

enum ItemsBucket {
  one('1'),
  few('2-10'),
  many('11-50'),
  huge('51+');

  const ItemsBucket(this.code);
  final String code;

  factory ItemsBucket.from(int count) => count <= 1
      ? one
      : count <= 10
      ? few
      : count <= 50
      ? many
      : huge;
}

/// Parameters are enums, ints and bools only, so no item name, serial, price
/// or note can reach an event.
abstract interface class AnalyticsService {
  void appOpen();
  void onboardingCompleted();
  void itemAdded(ItemSource source);
  void itemDeleted();
  void ocrUsed(int fieldsFilled);
  void barcodeScanned(bool match);
  void reminderCreated(ReminderKind type);
  void reminderDone();
  void reminderSnoozed();
  void pdfExported(ItemsBucket bucket);
  void backupCreated();
  void backupRestored(AnalyticsResult result);
  void csvImported(AnalyticsResult result);
  void paywallShown(BlockReason reason);
  void purchaseCompleted(PremiumPlan product);
  void appLockToggled();
  void themeChanged();
  void comfortViewToggled();
}

class NoopAnalytics implements AnalyticsService {
  const NoopAnalytics();

  @override
  void appOpen() {}
  @override
  void onboardingCompleted() {}
  @override
  void itemAdded(ItemSource source) {}
  @override
  void itemDeleted() {}
  @override
  void ocrUsed(int fieldsFilled) {}
  @override
  void barcodeScanned(bool match) {}
  @override
  void reminderCreated(ReminderKind type) {}
  @override
  void reminderDone() {}
  @override
  void reminderSnoozed() {}
  @override
  void pdfExported(ItemsBucket bucket) {}
  @override
  void backupCreated() {}
  @override
  void backupRestored(AnalyticsResult result) {}
  @override
  void csvImported(AnalyticsResult result) {}
  @override
  void paywallShown(BlockReason reason) {}
  @override
  void purchaseCompleted(PremiumPlan product) {}
  @override
  void appLockToggled() {}
  @override
  void themeChanged() {}
  @override
  void comfortViewToggled() {}
}
