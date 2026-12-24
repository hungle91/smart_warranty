import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../items/application/item_form_state.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item.dart';
import '../../items/domain/item_validation.dart';
import '../../items/domain/money.dart';
import '../../items/domain/warranty_period.dart';
import '../../items/presentation/code_field_input.dart';
import '../../items/presentation/item_error_text.dart';
import '../domain/form_merger.dart';
import '../domain/parsed_receipt.dart';
import '../domain/read_suggestions.dart';

sealed class ReadOutcome {
  const ReadOutcome();
}

class ReadRetake extends ReadOutcome {
  const ReadRetake();
}

class ReadConfirmed extends ReadOutcome {
  const ReadConfirmed(this.values);

  /// Never empty, and valid for the item.
  final Map<ReceiptField, Object> values;
}

/// Shows what [reading] finds for [item] and lets the user pick and correct
/// it. Null when the user closed the sheet.
Future<ReadOutcome?> showReadSheet(
  BuildContext context, {
  required Item item,
  required Future<ParsedReceipt> reading,
  bool canRetake = false,
}) => showAppSheet<ReadOutcome>(
  context: context,
  isScrollControlled: true,
  title: AppLocalizations.of(context).readSheetTitle,
  builder: (_) => FutureBuilder(
    future: reading,
    builder: (context, read) {
      if (read.connectionState != ConnectionState.done) {
        return Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: AppLocalizations.of(context).actionProcessing,
            ),
          ),
        );
      }
      final parsed = read.data ?? const ParsedReceipt();
      final suggestions = suggestionsFor(item, parsed);
      return suggestions.isEmpty
          ? _Nothing(read: hasReadableFields(parsed), canRetake: canRetake)
          : _Suggestions(item: item, suggestions: suggestions);
    },
  ),
);

class _Nothing extends StatelessWidget {
  const _Nothing({required this.read, required this.canRetake});

  /// Something was read, but the item has it already.
  final bool read;
  final bool canRetake;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              read ? l.readNothingNew : l.readNothing,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          if (canRetake) ...[
            const SizedBox(height: Space.lg),
            FilledButton(
              onPressed: () => Navigator.pop(context, const ReadRetake()),
              child: Text(l.scanRetake),
            ),
          ],
        ],
      ),
    );
  }
}

class _Suggestions extends ConsumerStatefulWidget {
  const _Suggestions({required this.item, required this.suggestions});

  final Item item;
  final List<ReadSuggestion> suggestions;

  @override
  ConsumerState<_Suggestions> createState() => _SuggestionsState();
}

class _SuggestionsState extends ConsumerState<_Suggestions> {
  final _selected = <ReceiptField>{};
  final _text = <ReceiptField, TextEditingController>{};
  DateTime? _date;
  var _errors = const <ItemField, ItemError>{};
  var _ready = false;

  String get _locale => Localizations.localeOf(context).languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    for (final s in widget.suggestions) {
      if (s.selected) _selected.add(s.field);
      switch (s.value) {
        case final DateTime date:
          _date = date;
        case final Money m:
          _text[s.field] = TextEditingController(
            text: formatMinor(m.minor, m.currency, _locale),
          );
        case final value:
          _text[s.field] = TextEditingController(text: '$value');
      }
    }
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// A corrected value is one the user wants.
  void _edited(ReceiptField field) => setState(() {
    _selected.add(field);
    _errors = const {};
  });

  /// Ticked but empty: there is nothing to apply.
  bool _blank(ReceiptField field) => field == ReceiptField.purchaseDate
      ? _date == null
      : _text[field]!.text.trim().isEmpty;

  void _apply() {
    final values = <ReceiptField, Object>{};
    final errors = <ItemField, ItemError>{};
    for (final s in widget.suggestions) {
      if (!_selected.contains(s.field) || _blank(s.field)) continue;
      final text = _text[s.field]?.text.trim() ?? '';
      switch (s.value) {
        case DateTime():
          values[s.field] = _date!;
        case Money(:final currency):
          final minor = parseMinor(text, currency, _locale);
          minor == null
              ? errors[ItemField.price] = ItemError.priceInvalid
              : values[s.field] = Money(minor, currency);
        case int():
          final months = int.tryParse(text);
          months == null
              ? errors[ItemField.warrantyMonths] = ItemError.monthsOutOfRange
              : values[s.field] = months;
        default:
          values[s.field] = text;
      }
    }
    final today = dateOnly(ref.read(clockProvider)());
    // An unfinished form has errors of its own; those are not about these
    // values.
    final before = validateItem(widget.item, today).toSet();
    for (final e in validateItem(withReadValues(widget.item, values), today)) {
      if (!before.contains(e)) errors.putIfAbsent(fieldOf(e), () => e);
    }
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    Navigator.pop(context, ReadConfirmed(values));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final shown = {for (final s in widget.suggestions) _itemField(s.field)};
    final canApply = _selected.any((f) => !_blank(f));
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, 0, Space.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: Space.md),
            child: Text(l.readCheckHint, style: muted),
          ),
          for (final s in widget.suggestions) ...[
            const SizedBox(height: Space.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  // Level with the box, below its label.
                  padding: const EdgeInsets.only(top: Space.lg),
                  child: Checkbox(
                    value: _selected.contains(s.field),
                    semanticLabel: _label(l, s.field),
                    onChanged: (on) => setState(() {
                      on! ? _selected.add(s.field) : _selected.remove(s.field);
                      _errors = const {};
                    }),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _field(l, s),
                      if (s.current case final current?)
                        Padding(
                          padding: const EdgeInsets.only(top: Space.xs),
                          child: Text(
                            l.readCurrentValue(_show(l, current)),
                            style: muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          for (final e in _errors.entries)
            if (!shown.contains(e.key))
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: Space.md,
                  top: Space.md,
                ),
                child: fieldError(context, itemErrorText(l, e.value)),
              ),
          const SizedBox(height: Space.lg),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: Space.md),
            child: FilledButton(
              onPressed: canApply ? _apply : null,
              child: Text(l.readApply),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(AppLocalizations l, ReadSuggestion s) {
    final label = _label(l, s.field);
    final itemField = _itemField(s.field);
    final e = _errors[itemField];
    final error = e == null ? null : fieldError(context, itemErrorText(l, e));
    switch (s.value) {
      case DateTime():
        return DateField(
          label: label,
          value: _date,
          locale: _locale,
          lastDate: dateOnly(ref.read(clockProvider)()),
          clearTooltip: l.clearDate,
          error: error,
          onChanged: (d) {
            _date = d;
            _edited(s.field);
          },
        );
      case Money(:final currency):
        return MoneyField(
          controller: _text[s.field]!,
          label: label,
          currency: currency,
          onCurrencyChanged: null,
          onChanged: (_) => _edited(s.field),
          onBlur: () {},
          error: error,
        );
      default:
        final months = s.value is int;
        final code = codeCapitalization(itemField);
        return LabeledField(
          label: label,
          child: TextField(
            controller: _text[s.field],
            keyboardType: months ? TextInputType.number : null,
            inputFormatters: [
              if (months) FilteringTextInputFormatter.digitsOnly,
            ],
            textCapitalization: code ?? TextCapitalization.none,
            autocorrect: code == null,
            enableSuggestions: code == null,
            decoration: boxDecoration(
              context,
              error: error,
              suffixText: months ? l.monthsSuffix : null,
            ),
            onChanged: (_) => _edited(s.field),
          ),
        );
    }
  }

  String _show(AppLocalizations l, Object value) => switch (value) {
    final DateTime d => formatDate(d, _locale),
    final Money m => formatPrice(m.minor, m.currency, _locale),
    WarrantyMonths(:final months) => l.unitMonths(months),
    WarrantyUntil(:final end) => formatDate(end, _locale),
    _ => '$value',
  };

  String _label(AppLocalizations l, ReceiptField field) => switch (field) {
    ReceiptField.name => l.fieldName,
    ReceiptField.brand => l.fieldBrand,
    ReceiptField.model => l.fieldModel,
    ReceiptField.serial => l.fieldSerial,
    ReceiptField.invoiceNo => l.fieldInvoiceNo,
    ReceiptField.purchaseDate => l.fieldPurchaseDate,
    ReceiptField.price => l.readReceiptTotal,
    ReceiptField.retailer => l.fieldRetailer,
    ReceiptField.warranty => l.sectionWarranty,
  };

  ItemField _itemField(ReceiptField field) => switch (field) {
    ReceiptField.name => ItemField.name,
    ReceiptField.brand => ItemField.brand,
    ReceiptField.model => ItemField.model,
    ReceiptField.serial => ItemField.serial,
    ReceiptField.invoiceNo => ItemField.invoiceNo,
    ReceiptField.purchaseDate => ItemField.purchaseDate,
    ReceiptField.price => ItemField.price,
    ReceiptField.retailer => ItemField.retailer,
    ReceiptField.warranty => ItemField.warrantyMonths,
  };
}
