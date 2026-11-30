import 'dart:async' show scheduleMicrotask;

import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/theme/status_colors.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/default_currency.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../attachments/application/attachment_strip_controller.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/presentation/attachment_strip.dart';
import '../../entitlements/providers.dart';
import '../../reminders/presentation/notification_primer.dart';
import '../../reminders/presentation/offsets_sheet.dart';
import '../../reminders/providers.dart';
import '../../scan/application/scan_handoff.dart';
import '../../scan/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/domain/classifier_choice.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/presentation/classifier_picker.dart';
import '../../taxonomy/providers.dart';
import '../application/item_form_controller.dart';
import '../application/item_form_state.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../providers.dart';
import 'item_error_text.dart';

class ItemFormPage extends ConsumerWidget {
  const ItemFormPage({super.key, this.itemId, this.fromScan = false});

  final String? itemId;
  final bool fromScan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = itemId;
    if (id == null) return _NewItemGate(fromScan: fromScan);
    final l = AppLocalizations.of(context);
    return ref
        .watch(itemProvider(id))
        .when(
          loading: () => Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => _LoadError(message: l.errGeneric),
          data: (result) => switch (result) {
            Ok(:final value) => ItemFormBody(base: value),
            Err(:final failure) => _LoadError(
              message: switch (failure) {
                CryptoFailure() => l.loadErrCrypto,
                NotFoundFailure() => l.loadErrNotFound,
                _ => l.errGeneric,
              },
            ),
          },
        );
  }
}

/// Checks the Free item limit once, when the form opens. Past the limit the
/// form is not built, so nothing can be typed.
class _NewItemGate extends ConsumerStatefulWidget {
  const _NewItemGate({required this.fromScan});

  final bool fromScan;

  @override
  ConsumerState<_NewItemGate> createState() => _NewItemGateState();
}

class _NewItemGateState extends ConsumerState<_NewItemGate> {
  late Future<GateResult> _gate = _check();
  late final ScanHandoff _handoff;
  var _blocked = false;

  Future<GateResult> _check() => ref.read(featureGateProvider)(const AddItem());

  @override
  void initState() {
    super.initState();
    _handoff = ref.read(scanHandoffProvider.notifier);
  }

  @override
  void dispose() {
    // A blocked scan never reached the form; drop what it captured.
    if (widget.fromScan && _blocked) scheduleMicrotask(_handoff.take);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<GateResult>(
    future: _gate,
    builder: (context, snapshot) {
      final gate = snapshot.data;
      _blocked = gate is Blocked;
      if (gate is Allowed || snapshot.hasError) {
        return ItemFormBody(base: null, fromScan: widget.fromScan);
      }
      return Scaffold(
        appBar: AppBar(),
        body: gate is Blocked
            ? Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: PaywallCard(
                    reason: gate.reason,
                    title: AppLocalizations.of(context)
                        .itemsLimitTitle(FreeLimits.items),
                    body: AppLocalizations.of(context).itemsLimitBody,
                    onResult: (premium) {
                      if (!premium) return;
                      final next = _check();
                      setState(() {
                        _gate = next;
                      });
                    },
                  ),
                ),
              )
            : const Center(child: CircularProgressIndicator()),
      );
    },
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: Padding(padding: const EdgeInsets.all(24), child: Text(message)),
    ),
  );
}

class ItemFormBody extends ConsumerStatefulWidget {
  const ItemFormBody({super.key, required this.base, this.fromScan = false});

  final Item? base;
  final bool fromScan;

  @override
  ConsumerState<ItemFormBody> createState() => _ItemFormBodyState();
}

class _ItemFormBodyState extends ConsumerState<ItemFormBody>
    with WidgetsBindingObserver {
  static const _monthChips = [6, 12, 24, 36];

  late final ItemFormArgs _args;
  var _initialized = false;
  final _text = <ItemField, TextEditingController>{};
  final _keys = {for (final f in ItemField.values) f: GlobalKey()};
  final _focus = {
    for (final f in ItemField.values)
      if (f != ItemField.category && f != ItemField.room) f: FocusNode(),
  };
  final _scroll = ScrollController();
  var _detailsOpen = false;
  var _invoiceOpen = false;
  var _finishing = false;

  String get _locale => _args.locale;

  ItemFormController get _ctrl => ref.read(itemFormProvider(_args).notifier);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final locale = Localizations.localeOf(context).languageCode;
    final currency = ref.read(defaultCurrencyProvider);
    final base = widget.base;
    final initial = base == null
        ? ItemFormValues(currency: currency)
        : ItemFormValues.fromItem(base, locale, currency);
    _args = (base: base, initial: initial, locale: locale);
    _syncText(initial);
    _openSectionsWithContent(initial);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerDraft());
    if (widget.fromScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _attachScanned());
    }
  }

  Future<void> _attachScanned() async {
    final capture = ref.read(scanHandoffProvider.notifier).take();
    if (capture == null) return;
    final values = capture.values;
    if (values != null) {
      _ctrl.restore(values);
      setState(() {
        _syncText(values);
        _openSectionsWithContent(values);
      });
    }
    final suggested = capture.suggestedSerial;
    if (suggested != null) await _offerSerial(suggested);
    final input = capture.input;
    // The review page already staged the photo in this same strip.
    if (input == null || values != null) return;
    final failure = await ref
        .read(attachmentStripProvider(widget.base?.id).notifier)
        .addPicked(input, AttachmentKind.receipt);
    if (failure == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          attachmentErrorText(AppLocalizations.of(context), failure),
        ),
      ),
    );
  }

  Future<void> _offerSerial(String serial) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final use = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.codeUseAsSerial),
        content: Text(l.codeUseAsSerialBody(serial)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.codeNotSerial),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.scanUseValue),
          ),
        ],
      ),
    );
    if (use != true || !mounted) return;
    _ctrl.update((v) => v.copyWith(serial: serial));
    setState(() {
      _text[ItemField.serial]!.text = serial;
      _detailsOpen = true;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final c in _text.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _ctrl.flushDraft();
  }

  void _syncText(ItemFormValues v) {
    final values = {
      ItemField.name: v.name,
      ItemField.price: v.priceText,
      ItemField.retailer: v.retailer,
      ItemField.warrantyMonths: v.monthsText,
      ItemField.brand: v.brand,
      ItemField.model: v.model,
      ItemField.serial: v.serial,
      ItemField.barcode: v.barcode,
      ItemField.invoiceNo: v.invoiceNo,
      ItemField.notes: v.notes,
    };
    values.forEach((field, text) {
      final c = _text.putIfAbsent(field, TextEditingController.new);
      if (c.text != text) c.text = text;
    });
  }

  void _openSectionsWithContent(ItemFormValues v) {
    if ([v.brand, v.model, v.serial, v.barcode].any((s) => s.isNotEmpty)) {
      _detailsOpen = true;
    }
    if ([v.invoiceNo, v.notes].any((s) => s.isNotEmpty)) _invoiceOpen = true;
  }

  Future<void> _offerDraft() async {
    // A scan fills the form itself; a draft dialog would stack on its prompts.
    if (widget.fromScan) return;
    final draft = await ref
        .read(draftStoreProvider)
        .load(_ctrl.draftKey, _locale);
    if (!mounted || draft == null || draft == _args.initial) return;
    if (ref.read(itemFormProvider(_args)).dirty) return;
    final l = AppLocalizations.of(context);
    final restore = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(l.draftFoundTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.discardConfirm),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.draftRestore),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (restore == true) {
      _ctrl.restore(draft);
      setState(() {
        _syncText(draft);
        _openSectionsWithContent(draft);
      });
    } else {
      await _ctrl.discardDraft();
    }
  }

  Future<void> _confirmDiscard() async {
    // Once saved, _save attaches the photos and closes the page itself.
    final view = ref.read(itemFormProvider(_args));
    if (view.saving || view.saved) return;
    final l = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.discardTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.discardConfirm),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.discardKeepEditing),
          ),
        ],
      ),
    );
    if (discard == true) {
      await _ctrl.discardDraft();
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    if (_finishing) return;
    final outcome = await _ctrl.submit();
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    switch (outcome) {
      case SubmitDone(:final item):
        _finishing = true;
        final messenger = ScaffoldMessenger.of(context);
        final navigator = Navigator.of(context);
        final int failed;
        try {
          failed = await ref
              .read(attachmentStripProvider(widget.base?.id).notifier)
              .apply(item.id);
        } finally {
          _finishing = false;
        }
        if (mounted) {
          HapticFeedback.mediumImpact();
          await maybeShowNotificationPrimer(context, ref, item);
        }
        if (mounted) navigator.pop();
        if (failed > 0) {
          messenger.showSnackBar(
            SnackBar(content: Text(l.attachPartialFail(failed))),
          );
        }
      case SubmitInvalid(:final firstField):
        _reveal(firstField);
        final error = _ctrl.visibleErrors[firstField];
        if (error != null) {
          SemanticsService.sendAnnouncement(
            View.of(context),
            itemErrorText(l, error),
            Directionality.of(context),
          );
        }
      case SubmitFailed(:final failure):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(saveFailureText(l, failure))));
      case SubmitBusy():
        break;
    }
  }

  void _reveal(ItemField field) {
    setState(() {
      if (detailsFields.contains(field)) _detailsOpen = true;
      if (invoiceFields.contains(field)) _invoiceOpen = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) revealField(context, _keys[field]!, _focus[field]);
    });
  }

  void _blurPrice() {
    final v = ref.read(itemFormProvider(_args)).values;
    final minor = parseMinor(v.priceText, v.currency, _locale);
    if (minor != null) {
      final text = formatMinor(minor, v.currency, _locale);
      _text[ItemField.price]!.text = text;
      _ctrl.update((x) => x.copyWith(priceText: text));
    }
    _ctrl.touch(ItemField.price);
  }

  Widget _textField(
    ItemField field,
    String label,
    ItemFormValues Function(ItemFormValues v, String text) apply, {
    required Widget? error,
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
    bool last = false,
    bool required = false,
    bool large = false,
    String? suffix,
    void Function(String text)? onTyped,
  }) {
    final l = AppLocalizations.of(context);
    return LabeledField(
      label: label,
      large: large,
      requiredHint: required ? l.requiredMark : null,
      child: KeyedSubtree(
        key: _keys[field],
        child: Focus(
          onFocusChange: (focused) {
            if (!focused) _ctrl.touch(field);
          },
          child: TextField(
            controller: _text[field],
            focusNode: _focus[field],
            keyboardType: keyboardType,
            inputFormatters: formatters,
            minLines: maxLines > 1 ? maxLines : null,
            maxLines: maxLines,
            textInputAction: last || maxLines > 1
                ? TextInputAction.newline
                : TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            decoration: boxDecoration(
              context,
              large: large,
              error: error,
              suffixText: suffix,
            ),
            onChanged: (t) {
              _ctrl.update((v) => apply(v, t));
              onTyped?.call(t);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(itemFormProvider(_args));
    final strip = ref.watch(attachmentStripProvider(widget.base?.id));
    final ctrl = _ctrl;
    final errors = ctrl.visibleErrors;
    Widget? err(ItemField f) {
      final e = errors[f];
      return e == null ? null : fieldError(context, itemErrorText(l, e));
    }

    final v = view.values;
    final today = dateOnly(ref.read(clockProvider)());
    final lastPurchase = DateTime(today.year, today.month, today.day);
    final end = ctrl.buildItem(v).warrantyEnd;
    final months = int.tryParse(v.monthsText.trim());
    final showPreview =
        v.mode == WarrantyMode.months &&
        end != null &&
        months != null &&
        months <= 600;
    const gap = SizedBox(height: 16);
    final scheme = Theme.of(context).colorScheme;
    final expiryColor =
        Theme.of(context).extension<StatusColors>()?.active.fg ??
        scheme.primary;

    return PopScope(
      canPop: !view.saved && !view.dirty && !strip.hasChanges && !view.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: isComfort(context) ? 80 : null,
          leading: AppIconButton(
            label: l.closeTooltip,
            icon: AppIcons.x,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(
            widget.base == null ? l.itemFormNewTitle : l.itemFormEditTitle,
          ),
        ),
        // Not a lazy ListView: an error far off screen must still have a
        // context for revealField to scroll to.
        body: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AttachmentStrip(itemId: widget.base?.id),
              gap,
              _textField(
                ItemField.name,
                l.fieldName,
                (x, t) => x.copyWith(name: t),
                error: err(ItemField.name),
                required: true,
                large: true,
              ),
              gap,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: KeyedSubtree(
                      key: _keys[ItemField.category],
                      child: _ClassifierField(
                        kind: ClassifierKind.category,
                        label: l.fieldCategory,
                        selectedId: v.categoryId,
                        onPicked: (id) =>
                            ctrl.update((x) => x.copyWith(categoryId: id)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: KeyedSubtree(
                      key: _keys[ItemField.room],
                      child: _ClassifierField(
                        kind: ClassifierKind.room,
                        label: l.fieldRoom,
                        selectedId: v.roomId,
                        onPicked: (id) =>
                            ctrl.update((x) => x.copyWith(roomId: id)),
                      ),
                    ),
                  ),
                ],
              ),
              gap,
              FormCard(
                title: l.sectionPurchase,
                children: [
                  KeyedSubtree(
                    key: _keys[ItemField.purchaseDate],
                    child: DateField(
                      focusNode: _focus[ItemField.purchaseDate],
                      boxed: true,
                      label: l.fieldPurchaseDate,
                      value: v.purchaseDate,
                      locale: _locale,
                      lastDate: lastPurchase,
                      clearTooltip: l.clearDate,
                      error: err(ItemField.purchaseDate),
                      onChanged: (d) {
                        ctrl.update((x) => x.copyWith(purchaseDate: d));
                        ctrl.touch(ItemField.purchaseDate);
                      },
                    ),
                  ),
                  KeyedSubtree(
                    key: _keys[ItemField.price],
                    child: MoneyField(
                      focusNode: _focus[ItemField.price],
                      boxed: true,
                      controller: _text[ItemField.price]!,
                      label: l.fieldPrice,
                      currencyLabel: l.currencyPickerTitle,
                      currency: v.currency,
                      error: err(ItemField.price),
                      onChanged: (t) =>
                          ctrl.update((x) => x.copyWith(priceText: t)),
                      onBlur: _blurPrice,
                      onCurrencyChanged: (c) {
                        ctrl.update((x) => x.copyWith(currency: c));
                        _blurPrice();
                      },
                    ),
                  ),
                  _textField(
                    ItemField.retailer,
                    l.fieldRetailer,
                    (x, t) => x.copyWith(retailer: t),
                    error: err(ItemField.retailer),
                  ),
                ],
              ),
              gap,
              FormCard(
                title: l.sectionWarranty,
                children: [
                  SegmentedButton<WarrantyMode>(
                    expandedInsets: EdgeInsets.zero,
                    style:
                        SegmentedButton.styleFrom(
                          selectedBackgroundColor: scheme.primaryContainer,
                          selectedForegroundColor: scheme.onPrimaryContainer,
                          side: BorderSide(color: scheme.outline),
                        ).copyWith(
                          minimumSize: const WidgetStatePropertyAll(
                            Size.fromHeight(44),
                          ),
                        ),
                    segments: [
                      ButtonSegment(
                        value: WarrantyMode.months,
                        label: Text(l.modeMonths),
                      ),
                      ButtonSegment(
                        value: WarrantyMode.until,
                        label: Text(l.modeUntil),
                      ),
                    ],
                    selected: {v.mode},
                    onSelectionChanged: (s) =>
                        ctrl.update((x) => x.copyWith(mode: s.first)),
                  ),
                  if (v.mode == WarrantyMode.months) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final n in _monthChips)
                          _MonthChip(
                            months: n,
                            selected: v.monthsText == '$n',
                            onTap: () {
                              HapticFeedback.lightImpact();
                              final select = v.monthsText != '$n';
                              final text = select ? '$n' : '';
                              _text[ItemField.warrantyMonths]!.text = text;
                              ctrl.update((x) => x.copyWith(monthsText: text));
                              if (select) ctrl.touch(ItemField.purchaseDate);
                            },
                          ),
                      ],
                    ),
                    _textField(
                      ItemField.warrantyMonths,
                      l.fieldMonths,
                      (x, t) => x.copyWith(monthsText: t),
                      error: err(ItemField.warrantyMonths),
                      keyboardType: TextInputType.number,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      suffix: l.monthsSuffix,
                      onTyped: (t) {
                        if (t.isNotEmpty) ctrl.touch(ItemField.purchaseDate);
                      },
                    ),
                    if (showPreview)
                      Row(
                        children: [
                          Icon(
                            AppIcons.shieldCheck,
                            size: 16,
                            color: expiryColor,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l.warrantyExpires(formatDate(end, _locale)),
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: expiryColor),
                            ),
                          ),
                        ],
                      ),
                  ] else
                    KeyedSubtree(
                      key: _keys[ItemField.warrantyEnd],
                      child: DateField(
                        focusNode: _focus[ItemField.warrantyEnd],
                        boxed: true,
                        label: l.fieldExpiryDate,
                        value: v.untilDate,
                        locale: _locale,
                        clearTooltip: l.clearDate,
                        error: err(ItemField.warrantyEnd),
                        onChanged: (d) {
                          ctrl.update((x) => x.copyWith(untilDate: d));
                          ctrl.touch(ItemField.warrantyEnd);
                        },
                      ),
                    ),
                ],
              ),
              gap,
              FormCard(
                title: l.formRemSection,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.formRemSwitch),
                    value: v.remindersEnabled,
                    onChanged: (on) =>
                        ctrl.update((x) => x.copyWith(remindersEnabled: on)),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    enabled: v.remindersEnabled,
                    title: Text(
                      l.formRemOffsets(
                        ([
                          ...(v.reminderOffsets ??
                              ref.watch(reminderSettingsProvider).offsets),
                        ]..sort((a, b) => b.compareTo(a))).join(', '),
                      ),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    trailing: const Icon(AppIcons.pencilSimple),
                    onTap: () async {
                      final defaults = ref
                          .read(reminderSettingsProvider)
                          .offsets;
                      final choice = await showOffsetsSheet(
                        context,
                        title: l.formRemSection,
                        current: v.reminderOffsets ?? defaults,
                        defaults: defaults,
                        usesDefault: v.reminderOffsets == null,
                      );
                      if (choice != null) {
                        ctrl.update(
                          (x) => x.copyWith(reminderOffsets: choice.offsets),
                        );
                      }
                    },
                  ),
                ],
              ),
              gap,
              CollapsibleSection(
                title: l.sectionProduct,
                expanded: _detailsOpen,
                onToggle: () => setState(() => _detailsOpen = !_detailsOpen),
                children: [
                  _textField(
                    ItemField.brand,
                    l.fieldBrand,
                    (x, t) => x.copyWith(brand: t),
                    error: err(ItemField.brand),
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    ItemField.model,
                    l.fieldModel,
                    (x, t) => x.copyWith(model: t),
                    error: err(ItemField.model),
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    ItemField.serial,
                    l.fieldSerial,
                    (x, t) => x.copyWith(serial: t),
                    error: err(ItemField.serial),
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    ItemField.barcode,
                    l.fieldBarcode,
                    (x, t) => x.copyWith(barcode: t),
                    error: err(ItemField.barcode),
                  ),
                ],
              ),
              CollapsibleSection(
                title: l.sectionInvoice,
                expanded: _invoiceOpen,
                onToggle: () => setState(() => _invoiceOpen = !_invoiceOpen),
                children: [
                  _textField(
                    ItemField.invoiceNo,
                    l.fieldInvoiceNo,
                    (x, t) => x.copyWith(invoiceNo: t),
                    error: err(ItemField.invoiceNo),
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    ItemField.notes,
                    l.fieldNotes,
                    (x, t) => x.copyWith(notes: t),
                    error: err(ItemField.notes),
                    maxLines: 3,
                    last: true,
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: PrimaryBar(
          docked: true,
          label: l.actionSave,
          saving: view.saving || strip.busy,
          onPressed: _save,
        ),
      ),
    );
  }
}

class _MonthChip extends StatelessWidget {
  const _MonthChip({
    required this.months,
    required this.selected,
    required this.onTap,
  });

  final int months;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 48,
            minHeight: isComfort(context) ? comfortTouchTarget : 48,
          ),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? scheme.primaryContainer : null,
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outline,
                ),
                borderRadius: BorderRadius.circular(Radii.md),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 40),
                child: Center(
                  widthFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      '$months',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClassifierField extends ConsumerWidget {
  const _ClassifierField({
    required this.kind,
    required this.label,
    required this.selectedId,
    required this.onPicked,
  });

  final ClassifierKind kind;
  final String label;
  final String? selectedId;
  final ValueChanged<String?> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(classifiersProvider((kind, true))).value ?? const [];
    final match = all.where((c) => c.id == selectedId).firstOrNull;
    final text = match == null
        ? l.uncategorized
        : classifierDisplayName(l, match);
    return LabeledField(
      label: label,
      large: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: () async {
          final pick = await showClassifierPicker(
            context,
            kind: kind,
            selected: selectedId == null
                ? ClassifierChoice.unassigned
                : ClassifierChoice.only(selectedId!),
          );
          if (pick != null) onPicked(pick.id);
        },
        child: InputDecorator(
          decoration: boxDecoration(
            context,
            large: true,
            suffixIcon: const Icon(AppIcons.caretDown, size: 20),
          ),
          child: Text(text, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}
