import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/item_validation.dart';
import '../domain/money.dart';
import '../domain/warranty_period.dart';
import '../providers.dart';
import 'item_form_state.dart';

typedef ItemFormArgs = ({
  Item? base,
  ItemFormValues initial,
  String locale,
  bool fromScan,
});

const newItemDraftKey = 'new';
const scanDraftKey = 'scan';

sealed class SubmitOutcome {
  const SubmitOutcome();
}

class SubmitInvalid extends SubmitOutcome {
  const SubmitInvalid(this.firstField);
  final ItemField firstField;
}

class SubmitFailed extends SubmitOutcome {
  const SubmitFailed(this.failure);
  final AppFailure failure;
}

class SubmitDone extends SubmitOutcome {
  const SubmitDone(this.item);
  final Item item;
}

class SubmitBusy extends SubmitOutcome {
  const SubmitBusy();
}

final itemFormProvider = NotifierProvider.autoDispose
    .family<ItemFormController, ItemFormView, ItemFormArgs>(
      ItemFormController.new,
    );

class ItemFormController extends Notifier<ItemFormView> {
  ItemFormController(this.args);

  final ItemFormArgs args;
  Timer? _draftTimer;

  String get draftKey =>
      args.base?.id ?? (args.fromScan ? scanDraftKey : newItemDraftKey);

  @override
  ItemFormView build() {
    ref.onDispose(() => _draftTimer?.cancel());
    return ItemFormView(values: args.initial, initial: args.initial);
  }

  void update(ItemFormValues Function(ItemFormValues) change) {
    state = state.copyWith(values: change(state.values));
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(seconds: 1), _writeDraft);
  }

  void touch(ItemField field) =>
      state = state.copyWith(touched: {...state.touched, field});

  void restore(ItemFormValues values) =>
      state = state.copyWith(values: values, touched: const {});

  Future<void> discardDraft() {
    _draftTimer?.cancel();
    return ref.read(draftStoreProvider).clear(draftKey);
  }

  Future<void> flushDraft() async {
    _draftTimer?.cancel();
    await _writeDraft();
  }

  Future<void> _writeDraft() async {
    // Saving ends by discarding the draft; a write now would only race it.
    if (state.saving || state.saved) return;
    final store = ref.read(draftStoreProvider);
    if (state.dirty) {
      await store.save(draftKey, state.values, args.locale);
    } else {
      await store.clear(draftKey);
    }
  }

  Item buildItem(ItemFormValues v) {
    String? text(String s) => s.trim().isEmpty ? null : s.trim();
    final minor = parseMinor(v.priceText, v.currency, args.locale);
    final months = int.tryParse(v.monthsText.trim());
    final WarrantyPeriod? warranty = switch (v.mode) {
      WarrantyMode.months => months == null ? null : WarrantyMonths(months),
      WarrantyMode.until =>
        v.untilDate == null ? null : WarrantyUntil(v.untilDate!),
    };
    return (args.base ?? const Item(id: '', name: '')).copyWith(
      name: v.name,
      categoryId: v.categoryId,
      roomId: v.roomId,
      responsibleMemberId: v.responsibleMemberId,
      purchaseDate: v.purchaseDate,
      price: minor == null ? null : Money(minor, v.currency),
      retailer: text(v.retailer),
      warranty: warranty,
      coverages: v.coverages,
      brand: text(v.brand),
      model: text(v.model),
      serial: text(v.serial),
      barcode: text(v.barcode),
      invoiceNo: text(v.invoiceNo),
      notes: text(v.notes),
      remindersEnabled: v.remindersEnabled,
      reminderOffsetsOverride: v.reminderOffsets,
    );
  }

  Map<ItemField, ItemError> errorsOf(ItemFormValues v) {
    final today = dateOnly(ref.read(clockProvider)());
    final errors = <ItemError>[
      ...validateItem(buildItem(v), today),
      if (v.priceText.trim().isNotEmpty &&
          parseMinor(v.priceText, v.currency, args.locale) == null)
        ItemError.priceInvalid,
    ];
    final byField = <ItemField, ItemError>{};
    for (final e in errors) {
      byField.putIfAbsent(fieldOf(e), () => e);
    }
    return byField;
  }

  Map<ItemField, ItemError> get visibleErrors => {
    for (final e in errorsOf(state.values).entries)
      if (state.submitted || state.touched.contains(e.key)) e.key: e.value,
  };

  Future<SubmitOutcome> submit() async {
    if (state.saving) return const SubmitBusy();
    state = state.copyWith(submitted: true);
    final errors = errorsOf(state.values);
    if (errors.isNotEmpty) {
      final first = errors.keys.reduce((a, b) => a.index < b.index ? a : b);
      return SubmitInvalid(first);
    }
    _draftTimer?.cancel();
    final drafts = ref.read(draftStoreProvider);
    state = state.copyWith(saving: true);
    final result = await ref.read(saveItemProvider)(buildItem(state.values));
    if (!ref.mounted) {
      // The form closed mid-save, but the item is saved: drop its draft too.
      if (result is Ok<Item>) await drafts.clear(draftKey);
      return const SubmitBusy();
    }
    switch (result) {
      case Ok(:final value):
        await discardDraft();
        if (ref.mounted) state = state.copyWith(saving: false, saved: true);
        return SubmitDone(value);
      case Err(:final failure):
        state = state.copyWith(saving: false);
        // The pending draft write was cancelled when saving started.
        await _writeDraft().catchError((_) {});
        return SubmitFailed(failure);
    }
  }
}
