import '../entitlements/feature_gate.dart';
import '../entitlements/purchases_gateway.dart';
import 'analytics_gateway.dart';
import 'analytics_service.dart';

class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService(this._gateway);

  final AnalyticsGateway _gateway;

  void _log(String name, [Map<String, Object> params = const {}]) {
    _gateway.logEvent(name, params).catchError((_) {});
  }

  @override
  void appOpen() => _log('app_open');
  @override
  void onboardingCompleted() => _log('onboarding_completed');
  @override
  void itemAdded(ItemSource source) =>
      _log('item_added', {'source': source.name});
  @override
  void itemDeleted() => _log('item_deleted');
  @override
  void ocrUsed(int fieldsFilled) =>
      _log('ocr_used', {'fields_filled': fieldsFilled});
  @override
  void barcodeScanned(bool match) =>
      _log('barcode_scanned', {'match': match ? 1 : 0});
  @override
  void reminderCreated(ReminderKind type) =>
      _log('reminder_created', {'type': type.name});
  @override
  void reminderDone() => _log('reminder_done');
  @override
  void reminderSnoozed() => _log('reminder_snoozed');
  @override
  void pdfExported(ItemsBucket bucket) =>
      _log('pdf_exported', {'items_bucket': bucket.code});
  @override
  void backupCreated() => _log('backup_created');
  @override
  void backupRestored(AnalyticsResult result) =>
      _log('backup_restored', {'result': result.name});
  @override
  void csvImported(AnalyticsResult result) =>
      _log('csv_imported', {'result': result.name});
  @override
  void paywallShown(BlockReason reason) =>
      _log('paywall_shown', {'reason': reason.code});
  @override
  void purchaseCompleted(PremiumPlan product) =>
      _log('purchase_completed', {'product': product.name});
  @override
  void appLockToggled() => _log('app_lock_toggled');
  @override
  void themeChanged() => _log('theme_changed');
  @override
  void comfortViewToggled() => _log('comfort_view_toggled');
}
