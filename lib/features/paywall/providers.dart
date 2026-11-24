import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/entitlements/entitlement_service.dart';
import '../../core/entitlements/feature_gate.dart';
import '../../core/entitlements/providers.dart';
import '../../core/entitlements/purchases_gateway.dart';
import '../../core/env.dart';
import '../../core/utils/result.dart';

final termsUrlProvider = Provider<String>((ref) => Env.termsUrl);
final privacyUrlProvider = Provider<String>((ref) => Env.privacyUrl);

/// Null when the plans cannot be loaded or the store returned none.
final offeringsProvider = FutureProvider.autoDispose<List<PremiumPackage>?>((
  ref,
) async {
  final service = ref.watch(entitlementServiceProvider);
  if (service == null) return null;
  return switch (await service.offerings()) {
    Ok(:final value) when value.isNotEmpty => value,
    _ => null,
  };
});

/// What the user has, for Settings. Re-reads when the entitlement changes.
final premiumStatusProvider = FutureProvider.autoDispose<PremiumSnapshot?>((
  ref,
) async {
  ref.watch(entitlementProvider);
  return ref.watch(entitlementServiceProvider)?.cachedStatus();
});

enum RestoreResult { restored, none, failed }

final restorePremiumProvider = Provider<Future<RestoreResult> Function()>((
  ref,
) {
  return () async {
    final EntitlementService? service = ref.read(entitlementServiceProvider);
    if (service == null) return RestoreResult.failed;
    return switch (await service.restore()) {
      Ok(:final value) =>
        value == Entitlement.premium
            ? RestoreResult.restored
            : RestoreResult.none,
      Err() => RestoreResult.failed,
    };
  };
});
