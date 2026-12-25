import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/entitlements/feature_gate.dart';
import '../../core/entitlements/providers.dart';
import '../../core/providers.dart';
import '../../core/settings_store.dart';
import '../attachments/attachment_repository_provider.dart';
import '../attachments/domain/attachment.dart';
import '../items/providers.dart';
import '../reminders/domain/reminder.dart';
import '../reminders/providers.dart';

/// Read on every build, so it needs no async context.
final valueBreakdownAllowedProvider = Provider<bool>(
  (ref) => const FeatureGate().check(
    const ValueBreakdown(),
    FeatureGateContext(
      isPremium: ref.watch(entitlementProvider) == Entitlement.premium,
    ),
  ) is Allowed,
);

final ownershipAllowedProvider = Provider<bool>(
  (ref) => const FeatureGate().check(
    const OwnershipInsights(),
    FeatureGateContext(
      isPremium: ref.watch(entitlementProvider) == Entitlement.premium,
    ),
  ) is Allowed,
);

typedef GateCheck = Future<GateResult> Function(
  Feature feature, {
  String? itemId,
});

final featureGateProvider = Provider<GateCheck>((ref) {
  const gate = FeatureGate();
  return (feature, {itemId}) async {
    if (ref.read(entitlementProvider) == Entitlement.premium) {
      return gate.check(feature, const FeatureGateContext(isPremium: true));
    }
    final files = feature is AttachFile && itemId != null
        ? await ref.read(attachmentRepositoryProvider).watchByItem(itemId).first
        : const <Attachment>[];
    final maintained = feature is AddMaintenance
        ? {
            for (final s
                in await ref.read(reminderStoreProvider).watchReminders().first)
              if (s.reminder.isOpen &&
                  s.reminder.type == ReminderType.maintenance)
                s.reminder.itemId,
          }
        : const <String?>{};
    return gate.check(
      feature,
      FeatureGateContext(
        isPremium: false,
        otherMaintainedItems: maintained.where((id) => id != itemId).length,
        alreadyMaintained: maintained.contains(itemId),
        itemCount: feature is AddItem
            ? await ref.read(itemRepositoryProvider).countLive()
            : 0,
        attachmentCount: files.length,
        hasReceipt: files.any((a) => a.kind == AttachmentKind.receipt),
        ocrUsesThisMonth: feature is ScanReceipt
            ? await ref.read(ocrQuotaCounterProvider).used()
            : 0,
        premiumEndedAt: feature is FullBackup || feature is AutoBackup
            ? await ref.read(entitlementServiceProvider)?.premiumEndedAt()
            : null,
        now: ref.read(clockProvider)(),
        appLockEnabled:
            feature is EnableAppLock &&
            await ref.read(settingsStoreProvider).read(appLockEnabledKey) ==
                'true',
      ),
    );
  };
});
