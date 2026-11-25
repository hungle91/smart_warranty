import '../../../core/analytics/analytics_service.dart';
import '../../../core/analytics/providers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/default_currency.dart';
import '../../../core/utils/result.dart';
import '../../items/application/item_form_state.dart';
import '../../items/domain/item.dart';
import '../../items/presentation/item_error_text.dart';
import '../../items/providers.dart';
import '../domain/serial_from_code.dart';
import '../providers.dart';

enum _MatchAction { open, addNew }

/// Looks the code up and takes the user to the matching item, or to a new-item
/// form with the code filled in. Returns false when nothing was opened, so the
/// caller can keep scanning.
Future<bool> handleCode(
  BuildContext context,
  WidgetRef ref,
  String code,
) async {
  final trimmed = code.trim();
  if (trimmed.isEmpty) return false;
  final l = AppLocalizations.of(context);
  final found = await ref.read(itemRepositoryProvider).findByBarcode(trimmed);
  if (!context.mounted) return false;
  if (found is Ok) {
    ref
        .read(analyticsProvider)
        .barcodeScanned((found as Ok<Item?>).value != null);
  }
  switch (found) {
    case Err(:final failure):
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(saveFailureText(l, failure))));
      return false;
    case Ok(value: final Item item):
      final action = await showModalBottomSheet<_MatchAction>(
        context: context,
        builder: (_) => _MatchSheet(item: item),
      );
      if (!context.mounted) return false;
      switch (action) {
        case null:
          return false;
        case _MatchAction.open:
          context.pushReplacement('/item/${item.id}');
        case _MatchAction.addNew:
          _openNewItem(context, ref, trimmed);
      }
      return true;
    case Ok():
      _openNewItem(context, ref, trimmed);
      return true;
  }
}

void _openNewItem(BuildContext context, WidgetRef ref, String code) {
  final currency = ref.read(defaultCurrencyProvider);
  ref.read(pendingItemSourceProvider.notifier).set(ItemSource.barcode);
  ref
      .read(scanHandoffProvider.notifier)
      .putCode(
        ItemFormValues(currency: currency, barcode: code),
        suggestedSerial: serialFromCode(code),
      );
  context.pushReplacement('/item/new?source=scan');
}

class _MatchSheet extends StatelessWidget {
  const _MatchSheet({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.codeMatchTitle(item.name),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_MatchAction.open),
              child: Text(l.codeOpen),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(_MatchAction.addNew),
              child: Text(l.codeAddNew),
            ),
          ],
        ),
      ),
    );
  }
}
