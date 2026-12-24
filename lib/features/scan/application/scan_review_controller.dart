import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/money_format.dart';
import '../../attachments/application/attachment_strip_controller.dart';
import '../../attachments/application/attachment_use_cases.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../items/application/item_form_controller.dart';
import '../../items/application/item_form_state.dart';
import '../../items/providers.dart';
import '../../items/domain/item.dart';
import '../../items/domain/money.dart';
import '../domain/form_merger.dart';
import '../domain/parsed_receipt.dart';
import '../providers.dart';

enum ScanPhase { reading, found, empty }

/// A past term offered when the receipt shows none. [key] is the brand, or
/// the category id when [byBrand] is false.
class WarrantyHint {
  const WarrantyHint(this.months, this.key, {required this.byBrand});

  final int months;
  final String key;
  final bool byBrand;
}

class ScanReviewState {
  const ScanReviewState({
    required this.image,
    this.phase = ScanPhase.reading,
    this.filled = const {},
    this.proposals = const [],
    this.hint,
    this.stageFailure,
  });

  final PickedInput image;
  final AppFailure? stageFailure;
  final ScanPhase phase;

  /// What each receipt field held right after it was filled; the "from
  /// receipt" mark shows only while the form still holds that value.
  final Map<ReceiptField, Object> filled;
  final List<FieldProposal> proposals;
  final WarrantyHint? hint;

  ScanReviewState copyWith({
    PickedInput? image,
    ScanPhase? phase,
    Map<ReceiptField, Object>? filled,
    List<FieldProposal>? proposals,
    WarrantyHint? hint,
    bool clearHint = false,
    AppFailure? stageFailure,
  }) => ScanReviewState(
    image: image ?? this.image,
    phase: phase ?? this.phase,
    filled: filled ?? this.filled,
    proposals: proposals ?? this.proposals,
    hint: clearHint ? null : hint ?? this.hint,
    stageFailure: stageFailure ?? this.stageFailure,
  );
}

typedef ScanReviewArgs = ({ItemFormArgs form, PickedInput input});

final scanReviewProvider = NotifierProvider.autoDispose
    .family<ScanReviewController, ScanReviewState, ScanReviewArgs>(
      ScanReviewController.new,
    );

class ScanReviewController extends Notifier<ScanReviewState> {
  ScanReviewController(this.args);

  final ScanReviewArgs args;
  var _generation = 0;
  var _charged = false;

  ItemFormController get _form =>
      ref.read(itemFormProvider(args.form).notifier);
  AttachmentStripController get _strip =>
      ref.read(attachmentStripProvider(null).notifier);

  @override
  ScanReviewState build() {
    final drafts = ref.read(draftStoreProvider);
    ref.onDispose(() => drafts.clear(scanDraftKey));
    Future.microtask(() => _scan(args.input, replacing: null));
    return ScanReviewState(image: args.input);
  }

  /// Swaps the receipt photo and reads it again. Values the user already has
  /// are never overwritten: a different reading becomes a proposal.
  Future<void> retake(PickedInput input) async {
    final old = _strip.receipt;
    state = state.copyWith(
      image: input,
      phase: ScanPhase.reading,
      proposals: const [],
    );
    await _scan(input, replacing: old);
  }

  Future<void> _scan(
    PickedInput input, {
    required StagedAttachment? replacing,
  }) async {
    if (!ref.mounted) return;
    final generation = ++_generation;
    if (replacing != null) await _strip.removeStaged(replacing.id);
    if (!ref.mounted) return;
    final staging = _strip.addPicked(input, AttachmentKind.receipt);
    var parsed = const ParsedReceipt();
    try {
      final service = await ref.read(ocrServiceProvider.future);
      final values = ref.read(itemFormProvider(args.form)).values;
      parsed = await service.read(
        input,
        locale: args.form.locale,
        fallbackCurrency: values.currency,
        today: ref.read(clockProvider)(),
      );
    } catch (_) {
      parsed = const ParsedReceipt();
    }
    AppFailure? failure;
    try {
      failure = await staging;
    } catch (_) {
      failure = const UnknownFailure('stage');
    }
    if (!ref.mounted || generation != _generation) return;

    final values = ref.read(itemFormProvider(args.form)).values;
    final merge = const FormMerger().merge(_form.buildItem(values), parsed);
    final hint = merge.proposals.any((p) => p.field == ReceiptField.warranty)
        ? null
        : await _historyHint(merge.merged);
    if (!ref.mounted || generation != _generation) return;

    _form.update((v) => _fill(v, merge));
    if (!_charged) {
      _charged = merge.filled.isNotEmpty;
      ref
          .read(ocrUsageReporterProvider)
          .report(filled: merge.filled.isNotEmpty);
    }
    final filled = {...state.filled, ..._valuesOf(merge.filled)};
    state = state.copyWith(
      hint: hint,
      clearHint: hint == null,
      phase: filled.isEmpty && merge.proposals.isEmpty
          ? ScanPhase.empty
          : ScanPhase.found,
      filled: filled,
      proposals: merge.proposals,
      stageFailure: failure,
    );
  }

  Future<WarrantyHint?> _historyHint(Item merged) async {
    if (merged.warranty != null) return null;
    final found = await ref
        .read(itemRepositoryProvider)
        .lastWarrantyMonths(brand: merged.brand, categoryId: merged.categoryId);
    if (found == null) return null;
    final key = found.byBrand ? merged.brand!.trim() : merged.categoryId!;
    return WarrantyHint(found.months, key, byBrand: found.byBrand);
  }

  ItemFormValues _fill(ItemFormValues v, MergeResult merge) {
    final m = merge.merged;
    var out = v;
    for (final field in merge.filled) {
      out = switch (field) {
        ReceiptField.name => out.copyWith(name: m.name),
        ReceiptField.brand => out.copyWith(brand: m.brand ?? ''),
        ReceiptField.model => out.copyWith(model: m.model ?? ''),
        ReceiptField.serial => out.copyWith(serial: m.serial ?? ''),
        ReceiptField.invoiceNo => out.copyWith(invoiceNo: m.invoiceNo ?? ''),
        ReceiptField.retailer => out.copyWith(retailer: m.retailer ?? ''),
        ReceiptField.purchaseDate => out.copyWith(purchaseDate: m.purchaseDate),
        ReceiptField.price => withReceiptValue(
          out,
          field,
          m.price!,
          args.form.locale,
        ),
        ReceiptField.warranty => out,
      };
    }
    // Not in `filled`: the review screen has no category field to mark.
    if (out.categoryId == null && m.categoryId != null) {
      out = out.copyWith(categoryId: m.categoryId);
    }
    return out;
  }

  Map<ReceiptField, Object> _valuesOf(Iterable<ReceiptField> fields) {
    final v = ref.read(itemFormProvider(args.form)).values;
    return {for (final f in fields) f: receiptValueOf(f, v)};
  }

  void acceptHint(WarrantyHint hint) {
    _form.update(
      (v) => withReceiptValue(
        v,
        ReceiptField.warranty,
        hint.months,
        args.form.locale,
      ),
    );
    state = state.copyWith(clearHint: true);
  }

  void acceptProposal(FieldProposal proposal) {
    _form.update(
      (v) => withReceiptValue(
        v,
        proposal.field,
        proposal.fromReceipt,
        args.form.locale,
      ),
    );
    state = state.copyWith(
      proposals: [
        for (final p in state.proposals)
          if (p != proposal) p,
      ],
      filled: {
        ...state.filled,
        ..._valuesOf([proposal.field]),
      },
    );
  }
}

/// The form's current value for [field], comparable with `==`.
Object receiptValueOf(ReceiptField field, ItemFormValues v) => switch (field) {
  ReceiptField.name => v.name,
  ReceiptField.brand => v.brand,
  ReceiptField.model => v.model,
  ReceiptField.serial => v.serial,
  ReceiptField.invoiceNo => v.invoiceNo,
  ReceiptField.retailer => v.retailer,
  ReceiptField.purchaseDate => v.purchaseDate ?? '',
  ReceiptField.price => (v.priceText, v.currency),
  ReceiptField.warranty =>
    v.mode == WarrantyMode.until ? 'until' : v.monthsText,
};

/// [v] with [value] typed into [field].
ItemFormValues withReceiptValue(
  ItemFormValues v,
  ReceiptField field,
  Object value,
  String locale,
) => switch (field) {
  ReceiptField.name => v.copyWith(name: value as String),
  ReceiptField.brand => v.copyWith(brand: value as String),
  ReceiptField.model => v.copyWith(model: value as String),
  ReceiptField.serial => v.copyWith(serial: value as String),
  ReceiptField.invoiceNo => v.copyWith(invoiceNo: value as String),
  ReceiptField.retailer => v.copyWith(retailer: value as String),
  ReceiptField.purchaseDate => v.copyWith(purchaseDate: value as DateTime),
  ReceiptField.price => switch (value as Money) {
    final price => v.copyWith(
      priceText: formatMinor(price.minor, price.currency, locale),
      currency: price.currency,
    ),
  },
  ReceiptField.warranty => v.copyWith(
    mode: WarrantyMode.months,
    monthsText: '${value as int}',
  ),
};
