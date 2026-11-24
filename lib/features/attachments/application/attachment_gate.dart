import '../../../core/entitlements/feature_gate.dart';
import '../domain/attachment.dart';

/// [held] is every file the item will have, saved, staged or in flight.
GateResult checkAttach(
  Entitlement entitlement,
  Iterable<AttachmentKind> held,
  AttachmentKind adding,
) {
  final kinds = held.toList();
  return const FeatureGate().check(
    AttachFile(isReceipt: adding == AttachmentKind.receipt),
    FeatureGateContext(
      isPremium: entitlement == Entitlement.premium,
      attachmentCount: kinds.length,
      hasReceipt: kinds.contains(AttachmentKind.receipt),
    ),
  );
}
