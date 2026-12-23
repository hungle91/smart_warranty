import 'dart:async' show scheduleMicrotask;

import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/default_currency.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/discard_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/application/attachment_strip_controller.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/presentation/attachment_strip.dart';
import '../../entitlements/providers.dart';
import '../../reminders/presentation/offsets_sheet.dart';
import '../../reminders/providers.dart';
import '../../scan/application/scan_handoff.dart';
import '../../scan/providers.dart';
import '../../household/presentation/member_picker.dart';
import '../../household/providers.dart';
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
import 'code_field_input.dart';
import 'coverage_form_section.dart';
import 'item_error_text.dart';
import 'item_saved.dart';
import '../../warranty/providers.dart';
import '../../warranty/presentation/warranty_end_preview.dart';
import '../../../core/widgets/step_progress.dart';
import '../../scan/domain/serial_from_code.dart';
import '../../scan/presentation/code_flow.dart';

class ItemFormPage extends ConsumerWidget {
  const ItemFormPage({
    super.key,
    this.itemId,
    this.fromScan = false,
    this.focus,
  });

  final String? itemId;
  final bool fromScan;

  /// The field to scroll to and focus once the form is up.
  final ItemField? focus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = itemId;
    if (id == null) return _NewItemGate(fromScan: fromScan);
    final l = AppLocalizations.of(context);
    return ref
        .watch(itemProvider(id))
        .when(
          loading: () =>
              Scaffold(appBar: AppBar(), body: const DelayedProgress()),
          error: (_, _) => _LoadError(
            child: ErrorState(onRetry: () => ref.invalidate(itemProvider(id))),
          ),
          data: (result) => switch (result) {
            Ok(:final value) => ItemFormBody(base: value, focus: focus),
            Err(:final failure) => _LoadError(
              child: switch (failure) {
                CryptoFailure() => DeadEndState(message: l.loadErrCrypto),
                NotFoundFailure() => DeadEndState(message: l.loadErrNotFound),
                _ => ErrorState(
                  onRetry: () => ref.invalidate(itemProvider(id)),
                ),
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
            : const DelayedProgress(),
      );
    },
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(), body: child);
}

class ItemFormBody extends ConsumerStatefulWidget {
  const ItemFormBody({
    super.key,
    required this.base,
    this.fromScan = false,
    this.focus,
  });

  final Item? base;
  final bool fromScan;
  final ItemField? focus;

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
  var _finishing = false;
  var _scanning = false;
  var _asking = false;
  var _step = 0;

  /// Adding is split into steps; editing stays one page.
  bool get _wizard => widget.base == null;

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
    _args = (
      base: base,
      initial: initial,
      locale: locale,
      fromScan: widget.fromScan,
    );
    _syncText(initial);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerDraft());
    final focus = widget.focus;
    if (focus != null) _reveal(focus);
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
      setState(() => _syncText(values));
    }
    final input = capture.input;
    // The review page already staged the photo in this same strip.
    if (input == null || values != null) return;
    final failure = await ref
        .read(attachmentStripProvider(widget.base?.id).notifier)
        .addPicked(input, AttachmentKind.receipt);
    if (!mounted) return;
    if (failure != null) {
      showAppSnackBar(
        ScaffoldMessenger.of(context),
        attachmentErrorText(AppLocalizations.of(context), failure),
      );
    }
    await attachMore(context, ref, widget.base?.id, capture.more);
  }

  /// A second tap would push a second scanner.
  Future<void> _scanCode() async {
    if (_scanning) return;
    _scanning = true;
    try {
      await _scanIntoForm();
    } finally {
      _scanning = false;
    }
  }

  Future<void> _scanIntoForm() async {
    final scanned = await context.push<String>('/item/scan-code');
    if (scanned == null || !mounted) return;
    final code = await resolveScannedCode(
      context,
      ref,
      scanned,
      selfId: widget.base?.id,
      beforeLeaving: _ctrl.flushDraft,
    );
    if (code == null || !mounted) return;
    _ctrl.update((v) => v.copyWith(barcode: code));
    setState(() => _text[ItemField.barcode]!.text = code);
    final serial = serialFromCode(code);
    if (serial != null) await _offerSerial(serial);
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
    setState(() => _text[ItemField.serial]!.text = serial);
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
      setState(() => _syncText(draft));
    } else {
      await _ctrl.discardDraft();
    }
  }

  Future<void> _confirmDiscard() async {
    // Once saved, _save attaches the photos and closes the page itself.
    final view = ref.read(itemFormProvider(_args));
    if (view.saving || view.saved) return;
    final title = AppLocalizations.of(context).discardTitle;
    if (await confirmDiscard(context, title: title)) {
      await _ctrl.discardDraft();
      if (mounted) Navigator.of(context).pop();
    }
  }

  /// A new item without a warranty gets no reminder, so say so once. Only
  /// asked when nothing else blocks the save.
  Future<bool> _confirmNoWarranty() async {
    final values = ref.read(itemFormProvider(_args)).values;
    if (!_wizard ||
        _ctrl.buildItem(values).warranty != null ||
        _ctrl.errorsOf(values).isNotEmpty) {
      return true;
    }
    final l = AppLocalizations.of(context);
    final save = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.noWarrantyTitle),
        content: Text(l.noWarrantyBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.addWarrantyInfo),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l.noWarrantySave),
          ),
        ],
      ),
    );
    if (save == false && mounted) _goStep(0);
    return save == true;
  }

  Future<void> _save() async {
    if (_finishing || _asking) return;
    _asking = true;
    final bool go;
    try {
      go = await _confirmNoWarranty();
    } finally {
      _asking = false;
    }
    if (!go || !mounted) return;
    final outcome = await _ctrl.submit();
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    switch (outcome) {
      case SubmitDone(:final item):
        _finishing = true;
        try {
          await finishItemSave(
            context,
            ref,
            item,
            isNew: widget.base == null,
            attach: () => ref
                .read(attachmentStripProvider(widget.base?.id).notifier)
                .apply(item.id),
          );
        } finally {
          _finishing = false;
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
        showAppSnackBar(
          ScaffoldMessenger.of(context),
          saveFailureText(l, failure),
        );
      case SubmitBusy():
        break;
    }
  }

  void _goStep(int step) {
    if (step == _step) return;
    // The field leaves the tree; unfocus first so its blur still runs.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _reveal(ItemField field) {
    if (_wizard) _goStep(stepOf(field));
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
    final code = codeCapitalization(field);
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
            textCapitalization: code ?? TextCapitalization.sentences,
            autocorrect: code == null,
            enableSuggestions: code == null,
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

  /// Side by side, large text leaves each half too narrow for its value.
  Widget _classifierPair(Widget category, Widget room) =>
      textScaleAtLeast(context, 1.3)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [category, const SizedBox(height: 12), room],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: category),
            const SizedBox(width: 12),
            Expanded(child: room),
          ],
        );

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
    final attachments = AttachmentStrip(itemId: widget.base?.id);
    final name = _textField(
      ItemField.name,
      l.fieldName,
      (x, t) => x.copyWith(name: t),
      error: err(ItemField.name),
      required: true,
      large: true,
    );
    final classify = <Widget>[
      _classifierPair(
        KeyedSubtree(
          key: _keys[ItemField.category],
          child: _ClassifierField(
            kind: ClassifierKind.category,
            label: l.fieldCategory,
            selectedId: v.categoryId,
            onPicked: (id) => ctrl.update((x) => x.copyWith(categoryId: id)),
          ),
        ),
        KeyedSubtree(
          key: _keys[ItemField.room],
          child: _ClassifierField(
            kind: ClassifierKind.room,
            label: l.fieldRoom,
            selectedId: v.roomId,
            onPicked: (id) => ctrl.update((x) => x.copyWith(roomId: id)),
          ),
        ),
      ),
      _MemberField(
        selectedId: v.responsibleMemberId,
        onPicked: (id) =>
            ctrl.update((x) => x.copyWith(responsibleMemberId: id)),
      ),
    ];
    final optional = _wizard ? l.wizardOptionalHint : null;
    final purchase = FormCard(
      title: l.sectionPurchase,
      icon: AppIcons.receipt,
      hint: optional,
      children: [
        KeyedSubtree(
          key: _keys[ItemField.price],
          child: MoneyField(
            focusNode: _focus[ItemField.price],
            controller: _text[ItemField.price]!,
            label: l.fieldPrice,
            currency: v.currency,
            error: err(ItemField.price),
            onChanged: (t) => ctrl.update((x) => x.copyWith(priceText: t)),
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
        _textField(
          ItemField.invoiceNo,
          l.fieldInvoiceNo,
          (x, t) => x.copyWith(invoiceNo: t),
          error: err(ItemField.invoiceNo),
        ),
      ],
    );
    final warranty = FormCard(
      title: l.sectionWarranty,
      icon: AppIcons.shieldCheck,
      children: [
        KeyedSubtree(
          key: _keys[ItemField.purchaseDate],
          child: DateField(
            focusNode: _focus[ItemField.purchaseDate],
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
        SegmentedButton<WarrantyMode>(
          expandedInsets: EdgeInsets.zero,
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: scheme.primaryContainer,
            selectedForegroundColor: scheme.onPrimaryContainer,
            side: BorderSide(color: scheme.outline),
          ),
          segments: [
            ButtonSegment(
              value: WarrantyMode.months,
              label: Text(l.modeMonths),
            ),
            ButtonSegment(value: WarrantyMode.until, label: Text(l.modeUntil)),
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
                    AppHaptics.select();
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
            WarrantyEndPreview(
              end: end,
              today: today,
              locale: _locale,
              expiringSoonDays: ref.watch(expiringSoonDaysProvider),
            ),
        ] else
          KeyedSubtree(
            key: _keys[ItemField.warrantyEnd],
            child: DateField(
              focusNode: _focus[ItemField.warrantyEnd],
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
        KeyedSubtree(
          key: _keys[ItemField.coverages],
          child: CoverageFormSection(
            coverages: v.coverages,
            purchaseDate: v.purchaseDate,
            warrantyEnd: end,
            today: today,
            currency: v.currency,
            locale: _locale,
            error: err(ItemField.coverages),
            onChanged: (list) {
              ctrl.update((x) => x.copyWith(coverages: list));
              ctrl.touch(ItemField.coverages);
            },
          ),
        ),
      ],
    );
    final reminders = FormCard(
      title: l.formRemSection,
      icon: AppIcons.bell,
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
            final defaults = ref.read(reminderSettingsProvider).offsets;
            final choice = await showOffsetsSheet(
              context,
              title: l.formRemSection,
              current: v.reminderOffsets ?? defaults,
              defaults: defaults,
              usesDefault: v.reminderOffsets == null,
            );
            if (choice != null) {
              ctrl.update((x) => x.copyWith(reminderOffsets: choice.offsets));
            }
          },
        ),
      ],
    );
    final details = <Widget>[
      FilledButton.tonalIcon(
        onPressed: _scanCode,
        icon: const Icon(AppIcons.barcode),
        label: Text(l.quickAddScanCode),
      ),
      _textField(
        ItemField.brand,
        l.fieldBrand,
        (x, t) => x.copyWith(brand: t),
        error: err(ItemField.brand),
      ),
      _textField(
        ItemField.model,
        l.fieldModel,
        (x, t) => x.copyWith(model: t),
        error: err(ItemField.model),
      ),
      _textField(
        ItemField.serial,
        l.fieldSerial,
        (x, t) => x.copyWith(serial: t),
        error: err(ItemField.serial),
      ),
      _textField(
        ItemField.barcode,
        l.fieldBarcode,
        (x, t) => x.copyWith(barcode: t),
        error: err(ItemField.barcode),
      ),
      _textField(
        ItemField.notes,
        l.fieldNotes,
        (x, t) => x.copyWith(notes: t),
        error: err(ItemField.notes),
        maxLines: 3,
        last: true,
      ),
    ];
    // What a reminder needs comes first, so step 1 alone is a complete item.
    // Editing shows the same cards in the same order on one page.
    final steps = [
      [
        FormCard(
          title: l.detailSectionProduct,
          icon: AppIcons.package,
          hint: _wizard ? l.wizardBasicHint : null,
          children: [name],
        ),
        gap,
        FormCard(
          title: l.attachStripLabel,
          icon: AppIcons.camera,
          hint: _wizard ? l.wizardAttachHint : null,
          children: [attachments],
        ),
        gap,
        warranty,
      ],
      [
        purchase,
        gap,
        FormCard(
          title: l.categoriesAndRooms,
          icon: AppIcons.tag,
          children: classify,
        ),
      ],
      [
        FormCard(
          title: l.sectionProduct,
          icon: AppIcons.barcode,
          hint: optional,
          children: details,
        ),
        gap,
        reminders,
      ],
    ];
    final stepNames = [l.wizardStepBasic, l.sectionPurchase, l.sectionProduct];
    final lastStep = stepNames.length - 1;
    final saving = view.saving || strip.busy;
    final next = _wizard && _step < lastStep;

    return PopScope(
      canPop:
          _step == 0 &&
          !view.saved &&
          !view.dirty &&
          !strip.hasChanges &&
          !view.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_step == 0) {
          _confirmDiscard();
        } else if (!view.saving && !view.saved) {
          _goStep(_step - 1);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leadingWidth: isComfort(context) ? 80 : null,
          leading: _step > 0
              ? AppIconButton(
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: AppIcons.arrowLeft,
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : AppIconButton(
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
              if (_wizard) ...[
                StepProgress(
                  current: _step + 1,
                  total: stepNames.length,
                  label: stepNames[_step],
                  stepLabels: stepNames,
                  onStep: (i) => _goStep(i - 1),
                ),
                gap,
                ...steps[_step],
              ] else
                for (final (i, step) in steps.indexed) ...[
                  if (i > 0) gap,
                  ...step,
                ],
            ],
          ),
        ),
        bottomNavigationBar: PrimaryBar(
          docked: true,
          label: next ? l.wizardNext : l.actionSave,
          // Moving between steps does not wait for photos to be processed.
          saving: next ? view.saving : saving,
          onPressed: next ? () => _goStep(_step + 1) : _save,
          secondaryLabel: next ? l.actionSave : null,
          onSecondary: saving ? null : _save,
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
        ? unassignedLabel(l, kind)
        : classifierDisplayName(l, match);
    return _PickerBox(
      label: label,
      text: text,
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
    );
  }
}

class _MemberField extends ConsumerWidget {
  const _MemberField({required this.selectedId, required this.onPicked});

  final String? selectedId;
  final ValueChanged<String?> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(membersProvider).value ?? const [];
    final match = all.where((m) => m.id == selectedId).firstOrNull;
    return _PickerBox(
      label: l.fieldResponsible,
      text: match?.name ?? l.noResponsible,
      onTap: () async {
        final pick = await showMemberPicker(
          context,
          selected: selectedId == null
              ? ClassifierChoice.unassigned
              : ClassifierChoice.only(selectedId!),
        );
        if (pick != null) onPicked(pick.id);
      },
    );
  }
}

class _PickerBox extends StatelessWidget {
  const _PickerBox({
    required this.label,
    required this.text,
    required this.onTap,
  });

  final String label;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      large: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: onTap,
        // Half a card is narrow: a suffixIcon would reserve 48 dp of it, so
        // the caret sits in the row and a long name wraps instead of clipping.
        child: InputDecorator(
          decoration: boxDecoration(context, large: true).copyWith(
            contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 16, 8, 16),
          ),
          child: Row(
            children: [
              Expanded(child: Text(text)),
              const SizedBox(width: Space.xs),
              const Icon(AppIcons.caretDown, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
