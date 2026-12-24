import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/application/attachment_gate.dart';
import '../../attachments/application/item_attachment_adder.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/presentation/attachment_strip.dart';
import '../../attachments/providers.dart';
import '../../scan/presentation/capture_source.dart';
import '../../scan/providers.dart';

/// Asks for a kind and a source, then adds the file to a saved item. [kind]
/// is the one offered first.
Future<void> addItemFile(
  BuildContext context,
  WidgetRef ref,
  String itemId,
  AttachmentKind kind,
) async {
  final choice = await showAddAttachmentSheet(context, kind);
  if (choice == null || !context.mounted) return;
  final saved =
      ref.read(itemAttachmentsProvider(itemId)).value ?? const <Attachment>[];
  final gate = checkAttach(ref.read(entitlementProvider), [
    for (final a in saved) a.kind,
    for (var i = 0; i < ref.read(itemAttachmentAdderProvider(itemId)); i++)
      AttachmentKind.photo,
  ], choice.$1);
  if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
  if (!context.mounted) return;
  final source = await resolveAttachmentSource(
    context,
    ref.read(cameraPermissionGateProvider),
    choice.$2,
  );
  if (source == null || !context.mounted) return;
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final failure = await ref
      .read(itemAttachmentAdderProvider(itemId).notifier)
      .add(source, choice.$1);
  if (failure != null) {
    showAppSnackBar(messenger, attachmentErrorText(l, failure));
  }
}
