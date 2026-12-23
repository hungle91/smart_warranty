import 'dart:ui' show ImageFilter;

import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/default_currency.dart';
import '../../../core/files/attachment_processor.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/discard_dialog.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/application/attachment_strip_controller.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/presentation/attachment_strip.dart';
import '../../items/application/item_form_controller.dart';
import '../../items/application/item_form_state.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item_validation.dart';
import '../../items/domain/money.dart';
import '../../items/presentation/code_field_input.dart';
import '../../items/presentation/item_error_text.dart';
import '../../items/presentation/item_saved.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../taxonomy/providers.dart';
import '../application/scan_review_controller.dart';
import '../domain/form_merger.dart';
import '../../warranty/presentation/warranty_end_preview.dart';
import '../../warranty/providers.dart';
import '../providers.dart';
import 'capture_source.dart';

const _monthChips = [12, 24, 36];

class ScanReviewPage extends ConsumerStatefulWidget {
  const ScanReviewPage({super.key});

  @override
  ConsumerState<ScanReviewPage> createState() => _ScanReviewPageState();
}

class _ScanReviewPageState extends ConsumerState<ScanReviewPage> {
  /// On-screen order; the first error in it is the one revealed.
  static const _fields = [
    ItemField.name,
    ItemField.purchaseDate,
    ItemField.price,
    ItemField.brand,
    ItemField.model,
    ItemField.invoiceNo,
    ItemField.serial,
    ItemField.retailer,
  ];

  final _text = <ItemField, TextEditingController>{};
  final _keys = {for (final f in _fields) f: GlobalKey()};
  final _focus = {for (final f in _fields) f: FocusNode()};
  ScanReviewArgs? _args;
  var _finishing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_args != null) return;
    final capture = ref.read(scanHandoffProvider);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(scanHandoffProvider.notifier).take(),
    );
    final input = capture?.input;
    if (input == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pushReplacement('/item/new');
      });
      return;
    }
    final locale = Localizations.localeOf(context).languageCode;
    final currency = ref.read(defaultCurrencyProvider);
    final initial = ItemFormValues(currency: currency);
    _args = (
      form: (base: null, initial: initial, locale: locale, fromScan: true),
      input: input,
    );
    _syncText(initial);
    if (capture!.more.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => attachMore(context, ref, null, capture.more),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  ItemFormController get _form =>
      ref.read(itemFormProvider(_args!.form).notifier);

  void _syncText(ItemFormValues v) {
    final values = {
      ItemField.name: v.name,
      ItemField.brand: v.brand,
      ItemField.model: v.model,
      ItemField.serial: v.serial,
      ItemField.invoiceNo: v.invoiceNo,
      ItemField.retailer: v.retailer,
      ItemField.price: v.priceText,
      ItemField.warrantyMonths: v.monthsText,
    };
    values.forEach((field, text) {
      final c = _text.putIfAbsent(field, TextEditingController.new);
      if (c.text != text) c.text = text;
    });
  }

  Future<void> _retake() async {
    final gate = ref.read(cameraPermissionGateProvider);
    final source = await chooseCaptureSource(context, gate);
    if (source == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    final picked = await ref.read(pickReceiptProvider)(source);
    ref.read(scanHandoffProvider.notifier).take();
    if (!mounted) return;
    switch (picked) {
      case Err(:final failure):
        showAppSnackBar(messenger, attachmentErrorText(l, failure));
      case Ok(value: final input?):
        await ref.read(scanReviewProvider(_args!).notifier).retake(input);
      case Ok():
        break;
    }
  }

  Future<void> _openForm() async {
    await _form.discardDraft();
    if (!mounted) return;
    final view = ref.read(itemFormProvider(_args!.form));
    final image = ref.read(scanReviewProvider(_args!)).image;
    ref.read(scanHandoffProvider.notifier).put(image, values: view.values);
    context.pushReplacement('/item/new?source=scan');
  }

  Future<void> _confirmDiscard() async {
    // Once saved, _save attaches the photo and closes the page itself.
    final view = ref.read(itemFormProvider(_args!.form));
    if (view.saving || view.saved) return;
    final title = AppLocalizations.of(context).scanDiscardTitle;
    if (await confirmDiscard(context, title: title)) {
      await _form.discardDraft();
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    if (_finishing) return;
    final outcome = await _form.submit();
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
            isNew: true,
            attach: () =>
                ref.read(attachmentStripProvider(null).notifier).apply(item.id),
          );
        } finally {
          _finishing = false;
        }
      case SubmitInvalid(:final firstField):
        final errors = _form.visibleErrors;
        final first = _fields.firstWhere(
          errors.containsKey,
          orElse: () => firstField,
        );
        final key = _keys[first];
        // After the rebuild that shows the error, so its line is measured too.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && key != null) revealField(context, key, _focus[first]);
        });
        final error = errors[first];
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

  void _blurPrice() {
    final v = ref.read(itemFormProvider(_args!.form)).values;
    final locale = _args!.form.locale;
    final minor = parseMinor(v.priceText, v.currency, locale);
    if (minor != null) {
      final text = formatMinor(minor, v.currency, locale);
      _text[ItemField.price]!.text = text;
      _form.update((x) => x.copyWith(priceText: text));
    }
    _form.touch(ItemField.price);
  }

  @override
  Widget build(BuildContext context) {
    final args = _args;
    if (args == null) return const Scaffold();
    final l = AppLocalizations.of(context);
    ref.listen(
      itemFormProvider(args.form),
      (_, next) => _syncText(next.values),
    );
    ref.listen(scanReviewProvider(args), (prev, next) {
      if (prev?.phase == ScanPhase.reading && next.phase != ScanPhase.reading) {
        SemanticsService.sendAnnouncement(
          View.of(context),
          next.phase == ScanPhase.empty
              ? l.scanNothingRead
              : l.scanFoundCount(next.filled.length),
          Directionality.of(context),
        );
      }
      final failure = next.stageFailure;
      if (failure != null && failure != prev?.stageFailure) {
        showAppSnackBar(
          ScaffoldMessenger.of(context),
          attachmentErrorText(l, failure),
        );
      }
    });
    final view = ref.watch(itemFormProvider(args.form));
    final review = ref.watch(scanReviewProvider(args));
    final strip = ref.watch(attachmentStripProvider(null));
    final errors = _form.visibleErrors;
    final reading = review.phase == ScanPhase.reading;

    // The page always holds a picked receipt, so leaving always asks. Save
    // leaves through Navigator.pop, which PopScope does not block.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.scanReviewTitle)),
        // Not a lazy ListView: revealField needs every field built.
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ReceiptImage(
                image: review.image,
                thumbnail: ref
                    .read(attachmentStripProvider(null).notifier)
                    .receipt
                    ?.thumbnail,
                reading: reading,
              ),
              const SizedBox(height: Space.md),
              AnimatedSwitcher(
                duration: motionDuration(context, Motion.base),
                child: reading
                    ? const _Skeleton(key: ValueKey('reading'))
                    : Column(
                        key: const ValueKey('result'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _body(l, view, review, errors),
                      ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: reading || review.phase == ScanPhase.empty
            ? null
            : PrimaryBar(
                docked: true,
                label: l.actionSave,
                saving: view.saving || strip.busy,
                onPressed: _save,
                secondaryLabel: l.scanMoreDetails,
                onSecondary: _openForm,
              ),
      ),
    );
  }

  List<Widget> _body(
    AppLocalizations l,
    ItemFormView view,
    ScanReviewState review,
    Map<ItemField, ItemError> errors,
  ) {
    if (review.phase == ScanPhase.empty) {
      return [
        Text(l.scanNothingRead, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: Space.lg),
        FilledButton(onPressed: _retake, child: Text(l.scanRetake)),
        const SizedBox(height: Space.sm),
        OutlinedButton(onPressed: _openForm, child: Text(l.quickAddManual)),
      ];
    }
    final v = view.values;
    final locale = _args!.form.locale;
    final form = _form;
    final today = dateOnly(ref.read(clockProvider)());
    final end = form.buildItem(v).warrantyEnd;
    final warrantyEnd =
        v.mode == WarrantyMode.months &&
            end != null &&
            (int.tryParse(v.monthsText.trim()) ?? 601) <= 600
        ? end
        : null;

    FieldProposal? proposalOf(ReceiptField f) {
      for (final p in review.proposals) {
        if (p.field == f) return p;
      }
      return null;
    }

    final warrantyProposal = proposalOf(ReceiptField.warranty);
    final hint = review.hint;
    final warrantyEmpty =
        v.mode == WarrantyMode.months && v.monthsText.trim().isEmpty;
    final controller = ref.read(scanReviewProvider(_args!).notifier);
    ({String text, VoidCallback onUse})? warrantyHint;
    if (warrantyProposal != null &&
        !(v.mode == WarrantyMode.months &&
            v.monthsText == '${warrantyProposal.fromReceipt}')) {
      warrantyHint = (
        text: l.scanReceiptSays(
          l.unitMonths(warrantyProposal.fromReceipt as int),
        ),
        onUse: () => controller.acceptProposal(warrantyProposal),
      );
    } else if (warrantyProposal == null && hint != null && warrantyEmpty) {
      final name = hint.byBrand
          ? hint.key
          : classifierNameOf(
              l,
              hint.key,
              ref
                  .watch(classifiersProvider((ClassifierKind.category, true)))
                  .value
                  ?.where((c) => c.id == hint.key)
                  .firstOrNull
                  ?.name,
            );
      warrantyHint = (
        text: l.scanWarrantyLastTime(l.unitMonths(hint.months), name),
        onUse: () => controller.acceptHint(hint),
      );
    }

    String show(FieldProposal p) => switch (p.fromReceipt) {
      final DateTime d => formatDate(d, locale),
      final Money m => formatMinor(m.minor, m.currency, locale),
      final o => '$o',
    };

    Widget row(ItemField f, Widget field, ReceiptField kind) {
      final p = proposalOf(kind);
      return KeyedSubtree(
        key: _keys[f],
        child: _FieldRow(
          found: review.filled[kind] == receiptValueOf(kind, v),
          proposalText: p == null ? null : l.scanReceiptSays(show(p)),
          onUse: p == null
              ? null
              : () => ref
                    .read(scanReviewProvider(_args!).notifier)
                    .acceptProposal(p),
          child: field,
        ),
      );
    }

    Widget text(
      ItemField field,
      ReceiptField kind,
      String label,
      ItemFormValues Function(ItemFormValues, String) apply, {
      bool required = false,
    }) {
      final e = errors[field];
      final code = codeCapitalization(field);
      return row(
        field,
        LabeledField(
          label: label,
          requiredHint: required ? l.requiredMark : null,
          child: TextField(
            controller: _text[field],
            focusNode: _focus[field],
            textInputAction: TextInputAction.next,
            textCapitalization: code ?? TextCapitalization.none,
            autocorrect: code == null,
            enableSuggestions: code == null,
            decoration: boxDecoration(context).copyWith(
              hintText: l.scanTapToEnter,
              errorText: e == null ? null : itemErrorText(l, e),
            ),
            onChanged: (t) => form.update((x) => apply(x, t)),
            onEditingComplete: () => form.touch(field),
          ),
        ),
        kind,
      );
    }

    Widget? err(ItemField f) {
      final e = errors[f];
      return e == null ? null : fieldError(context, itemErrorText(l, e));
    }

    const gap = SizedBox(height: Space.md);
    return [
      Text(
        l.scanFoundCount(review.filled.length),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      gap,
      text(
        ItemField.name,
        ReceiptField.name,
        l.fieldName,
        (x, t) => x.copyWith(name: t),
        required: true,
      ),
      gap,
      _FieldRow(
        found:
            review.filled[ReceiptField.warranty] ==
            receiptValueOf(ReceiptField.warranty, v),
        proposalText: warrantyHint?.text,
        onUse: warrantyHint?.onUse,
        child: LabeledField(
          label: l.sectionWarranty,
          mergeSemantics: false,
          child: Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final n in _monthChips)
                ChoiceChip(
                  label: Text(l.unitMonths(n)),
                  selected:
                      v.mode == WarrantyMode.months && v.monthsText == '$n',
                  onSelected: (selected) {
                    AppHaptics.select();
                    final months = selected ? '$n' : '';
                    _text[ItemField.warrantyMonths]!.text = months;
                    form.update(
                      (x) => x.copyWith(
                        mode: WarrantyMode.months,
                        monthsText: months,
                      ),
                    );
                    if (selected) form.touch(ItemField.purchaseDate);
                  },
                ),
            ],
          ),
        ),
      ),
      if (warrantyEnd != null) ...[
        const SizedBox(height: Space.sm),
        WarrantyEndPreview(
          end: warrantyEnd,
          today: today,
          locale: locale,
          expiringSoonDays: ref.watch(expiringSoonDaysProvider),
        ),
      ],
      gap,
      row(
        ItemField.purchaseDate,
        DateField(
          focusNode: _focus[ItemField.purchaseDate],
          label: l.fieldPurchaseDate,
          value: v.purchaseDate,
          locale: locale,
          lastDate: today,
          clearTooltip: l.clearDate,
          error: err(ItemField.purchaseDate),
          onChanged: (d) {
            form.update((x) => x.copyWith(purchaseDate: d));
            form.touch(ItemField.purchaseDate);
          },
        ),
        ReceiptField.purchaseDate,
      ),
      gap,
      row(
        ItemField.price,
        MoneyField(
          focusNode: _focus[ItemField.price],
          controller: _text[ItemField.price]!,
          label: l.fieldPrice,
          currency: v.currency,
          error: err(ItemField.price),
          onChanged: (t) => form.update((x) => x.copyWith(priceText: t)),
          onBlur: _blurPrice,
          onCurrencyChanged: (c) {
            form.update((x) => x.copyWith(currency: c));
            _blurPrice();
          },
        ),
        ReceiptField.price,
      ),
      gap,
      text(
        ItemField.brand,
        ReceiptField.brand,
        l.fieldBrand,
        (x, t) => x.copyWith(brand: t),
      ),
      gap,
      text(
        ItemField.model,
        ReceiptField.model,
        l.fieldModel,
        (x, t) => x.copyWith(model: t),
      ),
      gap,
      text(
        ItemField.invoiceNo,
        ReceiptField.invoiceNo,
        l.fieldInvoiceNo,
        (x, t) => x.copyWith(invoiceNo: t),
      ),
      gap,
      text(
        ItemField.serial,
        ReceiptField.serial,
        l.fieldSerial,
        (x, t) => x.copyWith(serial: t),
      ),
      gap,
      text(
        ItemField.retailer,
        ReceiptField.retailer,
        l.fieldRetailer,
        (x, t) => x.copyWith(retailer: t),
      ),
    ];
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.found,
    required this.child,
    this.proposalText,
    this.onUse,
  });

  final bool found;
  final Widget child;
  final String? proposalText;
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: found ? theme.colorScheme.primaryContainer : null,
            borderRadius: BorderRadius.circular(Radii.md),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Space.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (found)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.xs),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(AppIcons.sparkle, size: 16),
                        const SizedBox(width: Space.xs),
                        Flexible(
                          child: Text(
                            l.scanFromReceipt,
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                child,
              ],
            ),
          ),
        ),
        if (proposalText != null)
          Row(
            children: [
              Expanded(
                child: Text(proposalText!, style: theme.textTheme.bodySmall),
              ),
              TextButton(onPressed: onUse, child: Text(l.scanUseValue)),
            ],
          ),
      ],
    );
  }
}

class _ReceiptImage extends StatelessWidget {
  const _ReceiptImage({
    required this.image,
    required this.thumbnail,
    required this.reading,
  });

  final PickedInput image;
  final Uint8List? thumbnail;
  final bool reading;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bytes = isPdf(image.bytes) ? thumbnail : image.bytes;
    Widget picture = bytes == null
        ? const Center(child: Icon(AppIcons.filePdf, size: 48))
        : Image.memory(
            bytes,
            fit: BoxFit.cover,
            width: double.infinity,
            cacheWidth: 1000,
          );
    if (reading) {
      picture = Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: picture,
          ),
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface
                    .withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(Radii.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: Space.sm),
                    Text(
                      l.scanReading,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Semantics(
      button: !reading && bytes != null,
      label: l.scanZoomReceipt,
      child: InkWell(
        onTap: reading || bytes == null
            ? null
            : () => showDialog<void>(
                context: context,
                builder: (_) => Dialog.fullscreen(
                  child: Stack(
                    children: [
                      InteractiveViewer(
                        maxScale: 5,
                        child: Center(
                          child: Image.memory(bytes, cacheWidth: 2400),
                        ),
                      ),
                      PositionedDirectional(
                        top: Space.sm,
                        end: Space.sm,
                        child: AppIconButton(
                          label: l.closeTooltip,
                          icon: AppIcons.x,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.md),
          child: SizedBox(height: 180, width: double.infinity, child: picture),
        ),
      ),
    );
  }
}

class _Skeleton extends StatefulWidget {
  const _Skeleton({super.key});

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    lowerBound: 0.5,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _pulse.stop();
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(
        reverse: true,
        period: motionDuration(context, const Duration(milliseconds: 1200)),
      );
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _pulse,
        child: Column(
          children: [
            for (var i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.md),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(Radii.md),
                  ),
                  child: const SizedBox(height: 56, width: double.infinity),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
