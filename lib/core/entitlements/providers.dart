import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'feature_gate.dart';
import 'ocr_quota_counter.dart';

/// Always Free until RevenueCat is wired in.
final entitlementProvider = Provider<Entitlement>((ref) => Entitlement.free);

final ocrQuotaCounterProvider = Provider<OcrQuotaCounter>(
  (ref) => OcrQuotaCounter(
    ref.watch(settingsStoreProvider),
    ref.watch(clockProvider),
  ),
);
