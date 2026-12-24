import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/discard_dialog.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../reminders/presentation/notification_primer.dart';
import '../application/item_form_state.dart';
import '../application/same_receipt_controller.dart';
import '../domain/item.dart';
import '../domain/item_validation.dart';
import 'item_detail_widgets.dart';
import 'item_error_text.dart';
import 'loaded_item.dart';

/// The other items of a receipt: a name and a price, then the next one (#275).
class SameReceiptPage extends StatelessWidget {
  const SameReceiptPage({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context) => LoadedItem(
    itemId: itemId,
    builder: (item) => _SameReceiptBody(source: item),
  );
}

class _SameReceiptBody extends ConsumerStatefulWidget {
  const _SameReceiptBody({required this.source});

  final Item source;

  @override
  ConsumerState<_SameReceiptBody> createState() => _SameReceiptBodyState();
}

class _SameReceiptBodyState extends ConsumerState<_SameReceiptBody> {
  static const _itemFields = [
    ItemField.purchaseDate,
    ItemField.name,
    ItemField.price,
    ItemField.warrantyMonths,
  ];

  SameReceiptArgs? _args;
  final _sourcePrice = TextEditingController();
  final _sourcePriceKey = GlobalKey();
  final _sourcePriceFocus = FocusNode();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _months = TextEditingController();
  final _keys = {for (final f in _itemFields) f: GlobalKey()};
  final _focus = {for (final f in _itemFields) f: FocusNode()};
  var _finishing = false;

  SameReceiptController get _ctrl =>
      ref.read(sameReceiptProvider(_args!).notifier);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_args != null) return;
    _args = (
      source: widget.source,
      locale: Localizations.localeOf(context).languageCode,
    );
    _sourcePrice.text = ref.read(sameReceiptProvider(_args!)).sourcePriceText;
  }

  @override
  void dispose() {
    for (final c in [_sourcePrice, _name, _price, _months]) {
      c.dispose();
    }
    _sourcePriceFocus.dispose();
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  /// The outcome when everything entered is stored, else null with the reason
  /// on screen.
  Future<SameReceiptSaved?> _save({required bool finishing}) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await _ctrl.save(finishing: finishing);
    if (!mounted) return null;
    switch (outcome) {
      case final SameReceiptSaved saved:
        if (saved.item case final item?) {
          if (saved.failedFiles == 0) AppHaptics.success();
          await maybeShowNotificationPrimer(context, ref, item);
        }
        return saved;
      case SameReceiptInvalid(:final first):
        await _showError(first);
      case SameReceiptFailed(:final failure):
        showAppSnackBar(messenger, saveFailureText(l, failure));
      case SameReceiptBusy():
        break;
    }
    return null;
  }

  Future<void> _showError(ItemError error) async {
    final text = itemErrorText(AppLocalizations.of(context), error);
    final onSource =
        ref.read(sameReceiptProvider(_args!)).sourcePriceError != null;
    final key = onSource ? _sourcePriceKey : _keys[fieldOf(error)];
    if (key?.currentContext == null) {
      // Wrong in the source itself, which this page does not edit.
      showAppSnackBar(ScaffoldMessenger.of(context), text);
      return;
    }
    SemanticsService.sendAnnouncement(
      View.of(context),
      text,
      Directionality.of(context),
    );
    await revealField(
      context,
      key!,
      onSource ? _sourcePriceFocus : _focus[fieldOf(error)],
    );
  }

  Future<void> _next() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await _save(finishing: false);
    if (saved == null || !mounted) return;
    showSavedSnackBar(messenger, [
      if (saved.item case final item?) l.savedNamed(item.name),
      if (saved.failedFiles > 0) l.attachPartialFail(saved.failedFiles),
    ]);
    _focus[ItemField.name]!.requestFocus();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    try {
      final l = AppLocalizations.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final view = ref.read(sameReceiptProvider(_args!));
      // Typed before the limit was reached; it can no longer be added.
      if (view.gate is Blocked &&
          !view.blank &&
          !await confirmDiscard(context, title: l.discardTitle)) {
        return;
      }
      final priceChanged = _ctrl.sourcePriceChanged;
      final saved = await _save(finishing: true);
      if (saved == null || !mounted) return;
      final added = ref.read(sameReceiptProvider(_args!)).added;
      Navigator.of(context).pop();
      if (added == 0 && !priceChanged) return;
      showSavedSnackBar(messenger, [
        added > 0 ? l.sweepAdded(added) : l.savedNamed(widget.source.name),
        if (saved.failedFiles > 0) l.attachPartialFail(saved.failedFiles),
      ]);
    } finally {
      _finishing = false;
    }
  }

  Future<void> _onBack() async {
    if (ref.read(sameReceiptProvider(_args!)).saving) return;
    final title = AppLocalizations.of(context).discardTitle;
    if (await confirmDiscard(context, title: title) && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _formatPrice(
    TextEditingController controller,
    String currency,
    ValueChanged<String> onChanged,
  ) {
    final minor = parseMinor(controller.text, currency, _args!.locale);
    if (minor == null) return;
    final text = formatMinor(minor, currency, _args!.locale);
    if (text == controller.text) return;
    controller.text = text;
    onChanged(text);
  }

  Widget _priceField({
    required GlobalKey key,
    required FocusNode focus,
    required TextEditingController controller,
    required String label,
    required SameReceiptState view,
    required ItemError? error,
    required ValueChanged<String> onChanged,
  }) => KeyedSubtree(
    key: key,
    child: MoneyField(
      controller: controller,
      focusNode: focus,
      label: label,
      currency: view.currency,
      onCurrencyChanged: null,
      readOnly: view.saving,
      error: error == null
          ? null
          : fieldError(
              context,
              itemErrorText(AppLocalizations.of(context), error),
            ),
      onChanged: onChanged,
      onBlur: () => _formatPrice(controller, view.currency, onChanged),
    ),
  );

  Widget _field({
    required GlobalKey key,
    required FocusNode focus,
    required TextEditingController controller,
    required String label,
    required SameReceiptState view,
    required ItemError? error,
    required ValueChanged<String> onChanged,
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
    String? suffix,
    bool required = false,
    bool last = false,
  }) {
    final l = AppLocalizations.of(context);
    return LabeledField(
      label: label,
      large: required,
      requiredHint: required ? l.requiredMark : null,
      child: KeyedSubtree(
        key: key,
        child: TextField(
          controller: controller,
          focusNode: focus,
          // Saving clears the fields for the next item.
          readOnly: view.saving,
          keyboardType: keyboardType,
          inputFormatters: formatters,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: last ? TextInputAction.done : TextInputAction.next,
          decoration: boxDecoration(
            context,
            large: required,
            suffixText: suffix,
            error: error == null
                ? null
                : fieldError(context, itemErrorText(l, error)),
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final provider = sameReceiptProvider(_args!);
    final view = ref.watch(provider);
    ref.listen(provider, (_, next) {
      void sync(TextEditingController c, String text) {
        if (c.text != text) c.text = text;
      }

      sync(_name, next.name);
      sync(_price, next.priceText);
      sync(_months, next.monthsText);
    });
    final gate = view.gate;
    final blocked = gate is Blocked;

    return PopScope(
      canPop: !view.saving && !_ctrl.hasInput,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: isComfort(context) ? 80 : null,
          leading: AppIconButton(
            label: l.closeTooltip,
            icon: AppIcons.x,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(l.sameReceiptTitle),
        ),
        body: gate == null
            ? const DelayedProgress()
            // Not a lazy ListView: revealField needs every field built.
            : SingleChildScrollView(
                padding: const EdgeInsets.all(Space.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.lg,
                  children: [
                    _receiptCard(l, view),
                    if (gate is Blocked)
                      PaywallCard(
                        reason: gate.reason,
                        title: l.itemsLimitTitle(FreeLimits.items),
                        body: l.itemsLimitBody,
                      )
                    else
                      _itemCard(l, view),
                  ],
                ),
              ),
        bottomNavigationBar: gate == null
            ? null
            : blocked
            ? PrimaryBar(
                docked: true,
                label: l.csvDone,
                saving: view.saving,
                onPressed: _finish,
              )
            : PrimaryBar(
                docked: true,
                label: l.sweepNext,
                saving: view.saving,
                onPressed: _next,
                secondaryLabel: l.csvDone,
                onSecondary: view.saving ? null : _finish,
              ),
      ),
    );
  }

  Widget _receiptCard(AppLocalizations l, SameReceiptState view) {
    final source = widget.source;
    final date = source.purchaseDate;
    final rows = [
      if (date != null) (l.fieldPurchaseDate, formatDate(date, _args!.locale)),
      if (source.retailer case final retailer?) (l.fieldRetailer, retailer),
      if (source.invoiceNo case final no?) (l.fieldInvoiceNo, no),
    ];
    return FormCard(
      title: l.sectionPurchase,
      icon: AppIcons.receipt,
      children: [
        for (final (label, value) in rows)
          DetailInfoRow(label: label, value: value),
        _priceField(
          key: _sourcePriceKey,
          focus: _sourcePriceFocus,
          controller: _sourcePrice,
          label: l.sameReceiptPriceOf(source.name),
          view: view,
          error: view.sourcePriceError,
          onChanged: _ctrl.setSourcePrice,
        ),
        Text(
          l.sameReceiptPriceHint,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _itemCard(AppLocalizations l, SameReceiptState view) {
    final now = ref.read(clockProvider)();
    return FormCard(
      title: l.detailSectionProduct,
      icon: AppIcons.package,
      children: [
        if (widget.source.purchaseDate == null)
          KeyedSubtree(
            key: _keys[ItemField.purchaseDate],
            child: DateField(
              focusNode: _focus[ItemField.purchaseDate],
              label: l.fieldPurchaseDate,
              value: view.purchaseDate,
              locale: _args!.locale,
              lastDate: DateTime(now.year, now.month, now.day),
              clearTooltip: l.clearDate,
              error: switch (view.errors[ItemField.purchaseDate]) {
                null => null,
                final e => fieldError(context, itemErrorText(l, e)),
              },
              onChanged: _ctrl.setPurchaseDate,
            ),
          ),
        _field(
          key: _keys[ItemField.name]!,
          focus: _focus[ItemField.name]!,
          controller: _name,
          label: l.fieldName,
          view: view,
          error: view.errors[ItemField.name],
          onChanged: _ctrl.setName,
          required: true,
        ),
        _priceField(
          key: _keys[ItemField.price]!,
          focus: _focus[ItemField.price]!,
          controller: _price,
          label: l.fieldPrice,
          view: view,
          error: view.errors[ItemField.price],
          onChanged: _ctrl.setPrice,
        ),
        _field(
          key: _keys[ItemField.warrantyMonths]!,
          focus: _focus[ItemField.warrantyMonths]!,
          controller: _months,
          label: l.csvFieldWarrantyMonths,
          view: view,
          error: view.errors[ItemField.warrantyMonths],
          onChanged: _ctrl.setMonths,
          keyboardType: TextInputType.number,
          formatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          suffix: l.monthsSuffix,
          last: true,
        ),
      ],
    );
  }
}
