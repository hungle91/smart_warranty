import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/analytics/analytics_hub.dart';
import 'package:smart_warranty/core/analytics/analytics_service.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';

import '../../support/fake_analytics_gateway.dart';

void main() {
  late FakeAnalyticsGateway gateway;
  late AnalyticsHub hub;

  setUp(() {
    gateway = FakeAnalyticsGateway();
    hub = AnalyticsHub(gateway: gateway, schemaVersion: 7);
  });

  test('default is Noop and never touches Firebase', () async {
    hub.itemDeleted();
    hub.paywallShown(BlockReason.itemsLimit);
    await hub.setOptIn(false);
    expect(hub.enabled, isFalse);
    expect(gateway.initCalls, 0);
    expect(gateway.events, isEmpty);
    expect(gateway.collectionCalls, isEmpty);
  });

  test('opt-in initialises Firebase and forwards events', () async {
    await hub.setOptIn(true);
    hub.itemAdded(ItemSource.ocr);
    hub.purchaseCompleted(PremiumPlan.yearly);
    hub.pdfExported(ItemsBucket.from(12));
    hub.backupRestored(AnalyticsResult.failure);
    expect(hub.enabled, isTrue);
    expect(gateway.initCalls, 1);
    expect(gateway.collectionCalls, [true]);
    expect(gateway.keys, {'schemaVersion': 7, 'isPremium': false});
    expect(gateway.events.map((e) => '${e.$1} ${e.$2}'), [
      'item_added {source: ocr}',
      'purchase_completed {product: yearly}',
      'pdf_exported {items_bucket: 11-50}',
      'backup_restored {result: failure}',
    ]);
  });

  test('opt-out switches back to Noop and disables collection', () async {
    await hub.setOptIn(true);
    await hub.setOptIn(false);
    hub.itemDeleted();
    expect(hub.enabled, isFalse);
    expect(gateway.collectionCalls, [true, false]);
    expect(gateway.events, isEmpty);
  });

  test('init failure keeps Noop', () async {
    gateway.initOk = false;
    await hub.setOptIn(true);
    hub.itemDeleted();
    expect(hub.enabled, isFalse);
    expect(gateway.events, isEmpty);
  });

  test('premium state updates the Crashlytics key', () async {
    await hub.setOptIn(true);
    hub.setPremium(true);
    expect(gateway.keys['isPremium'], true);
  });

  test('premium set before opt-in is applied on opt-in', () async {
    hub.setPremium(true);
    await hub.setOptIn(true);
    expect(gateway.keys['isPremium'], true);
  });

  test('items bucket boundaries', () {
    expect(ItemsBucket.from(1).code, '1');
    expect(ItemsBucket.from(2).code, '2-10');
    expect(ItemsBucket.from(10).code, '2-10');
    expect(ItemsBucket.from(11).code, '11-50');
    expect(ItemsBucket.from(50).code, '11-50');
    expect(ItemsBucket.from(51).code, '51+');
  });
}
