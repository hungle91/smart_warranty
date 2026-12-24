import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/default_currency.dart';
import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/application/attachment_use_cases.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/providers.dart';
import '../../entitlements/providers.dart';
import '../../items/domain/item.dart';
import '../../items/presentation/item_error_text.dart';
import '../../items/providers.dart';
import '../../reminders/presentation/notification_primer.dart';
import '../application/ocr_service.dart';
import '../domain/form_merger.dart';
import '../domain/parsed_receipt.dart';
import '../providers.dart';
import 'capture_source.dart';
import 'read_sheet.dart';

final _log = Logger('ReadFlow');

/// Fails open: a broken counter must not stop a scan.
Future<GateResult> scanGate(WidgetRef ref) async {
  try {
    return await ref.read(featureGateProvider)(const ScanReceipt());
  } on Object catch (e) {
    _log.warning('scan gate failed, allowing the scan', e);
    return const Allowed();
  }
}

Future<bool> _mayScan(BuildContext context, WidgetRef ref) async {
  final gate = await scanGate(ref);
  if (!context.mounted) return false;
  if (gate is Blocked && !await openPaywall(context, gate.reason)) return false;
  return context.mounted;
}

/// Photographs a device label and returns what the user confirmed for [item],
/// or null. The photo is only read, never kept, so one that is lost because
/// the system closed the app is not recovered.
Future<Map<ReceiptField, Object>?> scanLabel(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final locale = Localizations.localeOf(context).languageCode;
  if (!await _mayScan(context, ref)) return null;
  while (true) {
    if (!context.mounted) return null;
    final asked = await _askSource(context);
    if (asked == null || !context.mounted) return null;
    final source = await resolveAttachmentSource(
      context,
      ref.read(cameraPermissionGateProvider),
      asked,
    );
    if (source == null || !context.mounted) return null;
    final picked = await ref.read(attachmentPickerProvider).pick(source);
    if (picked case Err(:final failure)) {
      showAppSnackBar(messenger, attachmentErrorText(l, failure));
      return null;
    }
    final photo = (picked as Ok<PickedInput?>).value;
    if (photo == null || !context.mounted) return null;
    final outcome = await showReadSheet(
      context,
      item: item,
      reading: _read(ref, (ocr) => ocr.readLabel(photo, locale: locale)),
      canRetake: true,
    );
    switch (outcome) {
      case null:
        return null;
      case ReadConfirmed(:final values):
        return values;
      case ReadRetake():
    }
  }
}

/// Reads a saved receipt or warranty card again and stores what the user
/// confirms in its item.
Future<void> rereadAttachment(
  BuildContext context,
  WidgetRef ref,
  Attachment attachment,
) async {
  if (!await _mayScan(context, ref) || !context.mounted) return;
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final locale = Localizations.localeOf(context).languageCode;
  final found = await ref.read(itemRepositoryProvider).get(attachment.itemId);
  if (!context.mounted) return;
  if (found is! Ok<Item>) {
    showAppSnackBar(messenger, l.errGeneric);
    return;
  }
  final item = found.value;
  final content = await ref.read(
    attachmentContentProvider(attachment.id).future,
  );
  if (!context.mounted) return;
  if (content case Ok(value: InMemoryContent(:final bytes))) {
    final input = PickedInput(
      name: attachment.fileName,
      bytes: bytes,
      source: attachment.source,
    );
    final today = ref.read(clockProvider)();
    final String usual = ref.read(defaultCurrencyProvider);
    final outcome = await showReadSheet(
      context,
      item: item,
      reading: _read(
        ref,
        (ocr) => ocr.read(
          input,
          locale: locale,
          fallbackCurrency: item.price?.currency ?? usual,
          today: today,
        ),
      ),
    );
    if (outcome is ReadConfirmed && context.mounted) {
      await storeReadValues(context, ref, item.id, outcome.values);
    }
  } else {
    showAppSnackBar(messenger, l.errGeneric);
  }
}

/// Stores confirmed values in a saved item and reports it.
Future<void> storeReadValues(
  BuildContext context,
  WidgetRef ref,
  String itemId,
  Map<ReceiptField, Object> values,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final saved = await ref.read(applyReadValuesProvider)(itemId, values);
  switch (saved) {
    case Ok(value: final item):
      AppHaptics.success();
      showAppSnackBar(messenger, l.savedNamed(item.name));
      // New dates can be the first ones worth a reminder.
      if (context.mounted &&
          (values.containsKey(ReceiptField.warranty) ||
              values.containsKey(ReceiptField.purchaseDate))) {
        await maybeShowNotificationPrimer(context, ref, item);
      }
    case Err(:final failure):
      showAppSnackBar(messenger, saveFailureText(l, failure));
  }
}

/// [OcrService] never throws, but loading its rules can.
Future<ParsedReceipt> _read(
  WidgetRef ref,
  Future<ParsedReceipt> Function(OcrService ocr) read,
) async {
  try {
    return await read(await ref.read(ocrServiceProvider.future));
  } on Object catch (e) {
    _log.warning('could not start reading', e);
    return const ParsedReceipt();
  }
}

Future<PickSource?> _askSource(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showAppSheet<PickSource>(
    context: context,
    title: l.scanLabelAction,
    builder: (sheet) => ListView(
      shrinkWrap: true,
      children: [
        for (final (icon, text, source) in [
          (AppIcons.camera, l.attachSourceCamera, PickSource.camera),
          (AppIcons.image, l.attachSourceGallery, PickSource.gallery),
        ])
          ListTile(
            leading: Icon(icon),
            title: Text(text),
            onTap: () => Navigator.pop(sheet, source),
          ),
      ],
    ),
  );
}
