import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/attachments/domain/attachment.dart';
import '../../features/attachments/providers.dart';
import '../../features/items/providers.dart';
import '../providers.dart';
import 'feature_gate.dart';
import 'ocr_quota_counter.dart';

const appLockEnabledKey = 'app_lock_enabled';

/// Always Free until RevenueCat is wired in.
final entitlementProvider = Provider<Entitlement>((ref) => Entitlement.free);

final featureGateProvider = Provider<FeatureGate>((ref) => const FeatureGate());

final ocrQuotaCounterProvider = Provider<OcrQuotaCounter>(
  (ref) => OcrQuotaCounter(
    ref.watch(settingsStoreProvider),
    ref.watch(clockProvider),
  ),
);

typedef GateCheck = Future<GateResult> Function(
  Feature feature, {
  String? itemId,
});

final gateCheckProvider = Provider<GateCheck>((ref) {
  final gate = ref.watch(featureGateProvider);
  return (feature, {itemId}) async {
    final premium = ref.read(entitlementProvider) == Entitlement.premium;
    if (premium) {
      return gate.check(feature, const FeatureGateContext(isPremium: true));
    }
    final settings = ref.read(settingsStoreProvider);
    final files = feature is AttachFile && itemId != null
        ? await ref.read(attachmentRepositoryProvider).watchByItem(itemId).first
        : const <Attachment>[];
    return gate.check(
      feature,
      FeatureGateContext(
        isPremium: false,
        itemCount: feature is AddItem
            ? await ref.read(itemRepositoryProvider).countLive()
            : 0,
        attachmentCount: files.length,
        hasReceipt: files.any((a) => a.kind == AttachmentKind.receipt),
        ocrUsesThisMonth: feature is ScanReceipt
            ? await ref.read(ocrQuotaCounterProvider).used()
            : 0,
        appLockEnabled:
            feature is EnableAppLock &&
            await settings.read(appLockEnabledKey) == 'true',
      ),
    );
  };
});
