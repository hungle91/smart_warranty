import 'dart:async';

import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';

class FakeGateway implements PurchasesGateway {
  final configured = <String>[];
  final _live = StreamController<PremiumSnapshot>.broadcast();
  Object? configureError;
  Object? restoreError;
  Object? offeringError;
  Completer<void>? offeringGate;
  PremiumSnapshot restoreResult = const PremiumSnapshot(isPremium: false);
  List<PremiumPackage> packages = const [];
  PurchaseOutcome purchaseResult = const PurchaseCancelled();
  Object? purchaseError;
  final purchased = <PremiumPlan>[];
  Completer<void>? purchaseGate;
  Completer<void>? restoreGate;

  void emit(PremiumSnapshot s) => _live.add(s);

  @override
  Future<void> configure(String apiKey) async {
    configured.add(apiKey);
    if (configureError != null) throw configureError!;
  }

  @override
  Stream<PremiumSnapshot> get customerInfo => _live.stream;

  @override
  Future<PremiumSnapshot> restore() async {
    await restoreGate?.future;
    if (restoreError != null) throw restoreError!;
    return restoreResult;
  }

  @override
  Future<List<PremiumPackage>> currentOffering() async {
    await offeringGate?.future;
    if (offeringError != null) throw offeringError!;
    return packages;
  }

  @override
  Future<PurchaseOutcome> purchase(PremiumPlan plan) async {
    purchased.add(plan);
    await purchaseGate?.future;
    if (purchaseError != null) throw purchaseError!;
    return purchaseResult;
  }
}
