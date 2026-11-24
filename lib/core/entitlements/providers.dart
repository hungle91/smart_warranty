import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'entitlement_service.dart';
import 'feature_gate.dart';
import 'ocr_quota_counter.dart';

/// Null in tests that do not exercise purchases: everything stays Free.
final entitlementServiceProvider = Provider<EntitlementService?>((ref) => null);

final entitlementProvider = NotifierProvider<EntitlementNotifier, Entitlement>(
  EntitlementNotifier.new,
);

class EntitlementNotifier extends Notifier<Entitlement> {
  @override
  Entitlement build() {
    final service = ref.watch(entitlementServiceProvider);
    if (service == null) return Entitlement.free;
    final sub = service.stream.listen((e) => state = e);
    ref.onDispose(sub.cancel);
    return service.current;
  }
}

final ocrQuotaCounterProvider = Provider<OcrQuotaCounter>(
  (ref) => OcrQuotaCounter(
    ref.watch(settingsStoreProvider),
    ref.watch(clockProvider),
  ),
);
