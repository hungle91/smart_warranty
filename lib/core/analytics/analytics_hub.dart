import '../entitlements/feature_gate.dart';
import '../entitlements/purchases_gateway.dart';
import 'analytics_gateway.dart';
import 'analytics_service.dart';
import 'firebase_analytics_service.dart';

/// Forwards to [NoopAnalytics] until the user opts in, then to Firebase.
/// Firebase is only initialised on the first opt-in.
class AnalyticsHub implements AnalyticsService {
  AnalyticsHub({required this._gateway, required this._schemaVersion});

  final AnalyticsGateway _gateway;
  final int _schemaVersion;
  AnalyticsService _inner = const NoopAnalytics();
  bool _premium = false;
  bool _initialised = false;

  bool get enabled => _inner is! NoopAnalytics;

  Future<void> setOptIn(bool on) async {
    if (on == enabled) return;
    if (!on) {
      _inner = const NoopAnalytics();
      await _guard(() => _gateway.setCollectionEnabled(false));
      return;
    }
    if (!_initialised) {
      try {
        _initialised = await _gateway.init();
      } on Object {
        _initialised = false;
      }
      if (!_initialised) return;
    }
    await _guard(() => _gateway.setCollectionEnabled(true));
    await _guard(() => _gateway.setKey('schemaVersion', _schemaVersion));
    await _guard(() => _gateway.setKey('isPremium', _premium));
    _inner = FirebaseAnalyticsService(_gateway);
  }

  void setPremium(bool premium) {
    _premium = premium;
    if (enabled) _guard(() => _gateway.setKey('isPremium', premium));
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // Telemetry must never break the app.
    }
  }

  @override
  void appOpen() => _inner.appOpen();
  @override
  void onboardingCompleted() => _inner.onboardingCompleted();
  @override
  void itemAdded(ItemSource source) => _inner.itemAdded(source);
  @override
  void itemDeleted() => _inner.itemDeleted();
  @override
  void ocrUsed(int fieldsFilled) => _inner.ocrUsed(fieldsFilled);
  @override
  void barcodeScanned(bool match) => _inner.barcodeScanned(match);
  @override
  void reminderCreated(ReminderKind type) => _inner.reminderCreated(type);
  @override
  void reminderDone() => _inner.reminderDone();
  @override
  void reminderSnoozed() => _inner.reminderSnoozed();
  @override
  void pdfExported(ItemsBucket bucket) => _inner.pdfExported(bucket);
  @override
  void backupCreated() => _inner.backupCreated();
  @override
  void backupRestored(AnalyticsResult result) => _inner.backupRestored(result);
  @override
  void csvImported(AnalyticsResult result) => _inner.csvImported(result);
  @override
  void paywallShown(BlockReason reason) => _inner.paywallShown(reason);
  @override
  void purchaseCompleted(PremiumPlan product) =>
      _inner.purchaseCompleted(product);
  @override
  void appLockToggled() => _inner.appLockToggled();
  @override
  void themeChanged() => _inner.themeChanged();
  @override
  void comfortViewToggled() => _inner.comfortViewToggled();
}
