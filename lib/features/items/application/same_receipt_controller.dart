import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/default_currency.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../attachments/providers.dart';
import '../../entitlements/providers.dart';
import '../domain/dates.dart';
import '../domain/item.dart';
import '../domain/item_clone.dart';
import '../domain/item_repository.dart';
import '../domain/item_validation.dart';
import '../domain/money.dart';
import '../domain/warranty_period.dart';
import '../providers.dart';
import 'item_form_state.dart';
import 'item_use_cases.dart';

part 'same_receipt_controller.freezed.dart';

/// [source] is the saved item whose receipt lists the others.
typedef SameReceiptArgs = ({Item source, String locale});

@freezed
abstract class SameReceiptState with _$SameReceiptState {
  const SameReceiptState._();

  const factory SameReceiptState({
    required String currency,
    required String sourcePriceText,
    ItemError? sourcePriceError,
    @Default('') String name,
    @Default('') String priceText,
    @Default('') String monthsText,

    /// Asked only when the source has none; stays from item to item.
    DateTime? purchaseDate,
    @Default(<ItemField, ItemError>{}) Map<ItemField, ItemError> errors,
    @Default(false) bool saving,

    /// Null until the Free item limit is checked.
    GateResult? gate,

    /// Items added since the page opened.
    @Default(0) int added,
  }) = _SameReceiptState;

  /// Nothing entered for the next item.
  bool get blank =>
      name.trim().isEmpty &&
      priceText.trim().isEmpty &&
      monthsText.trim().isEmpty;
}

sealed class SameReceiptOutcome {
  const SameReceiptOutcome();
}

class SameReceiptSaved extends SameReceiptOutcome {
  const SameReceiptSaved(this.item, this.failedFiles);

  /// Null when there was no item to add.
  final Item? item;
  final int failedFiles;
}

class SameReceiptInvalid extends SameReceiptOutcome {
  const SameReceiptInvalid(this.first);

  /// The first error in the order of the page.
  final ItemError first;
}

class SameReceiptFailed extends SameReceiptOutcome {
  const SameReceiptFailed(this.failure);
  final AppFailure failure;
}

class SameReceiptBusy extends SameReceiptOutcome {
  const SameReceiptBusy();
}

final sameReceiptProvider = NotifierProvider.autoDispose
    .family<SameReceiptController, SameReceiptState, SameReceiptArgs>(
      SameReceiptController.new,
    );

/// Adds the other items of a receipt one after another (#275). Each is saved,
/// with its own copy of the receipt, before the next one starts.
class SameReceiptController extends Notifier<SameReceiptState> {
  SameReceiptController(this.args);

  final SameReceiptArgs args;

  /// What the source's price is known to be in the database.
  late Money? _storedPrice = args.source.price;

  /// The picked date the last added item took.
  DateTime? _usedDate;

  @override
  SameReceiptState build() {
    ref.listen(entitlementProvider, (_, _) => _checkLimit());
    Future.microtask(_checkLimit);
    final price = args.source.price;
    return SameReceiptState(
      currency: price?.currency ?? ref.read(defaultCurrencyProvider),
      sourcePriceText: price == null
          ? ''
          : formatMinor(price.minor, price.currency, args.locale),
    );
  }

  Future<void> _checkLimit() async {
    if (!ref.mounted) return;
    GateResult gate;
    try {
      gate = await ref.read(featureGateProvider)(const AddItem());
    } on Object {
      // Fails open, as the new-item form does.
      gate = const Allowed();
    }
    if (ref.mounted) state = state.copyWith(gate: gate);
  }

  void setSourcePrice(String text) =>
      state = state.copyWith(sourcePriceText: text, sourcePriceError: null);

  void setName(String text) =>
      state = state.copyWith(name: text, errors: _without(ItemField.name));

  void setPrice(String text) => state = state.copyWith(
    priceText: text,
    errors: _without(ItemField.price),
  );

  void setMonths(String text) => state = state.copyWith(
    monthsText: text,
    errors: _without(ItemField.warrantyMonths),
  );

  void setPurchaseDate(DateTime? date) => state = state.copyWith(
    purchaseDate: date,
    errors: _without(ItemField.purchaseDate),
  );

  Map<ItemField, ItemError> _without(ItemField field) => {
    for (final e in state.errors.entries)
      if (e.key != field) e.key: e.value,
  };

  Money? _money(String text) {
    final minor = parseMinor(text, state.currency, args.locale);
    return minor == null ? null : Money(minor, state.currency);
  }

  bool get sourcePriceChanged {
    final text = state.sourcePriceText.trim();
    final price = _money(text);
    return price != _storedPrice || (price == null && text.isNotEmpty);
  }

  /// Something would be lost by leaving now.
  bool get hasInput =>
      !state.blank || sourcePriceChanged || state.purchaseDate != _usedDate;

  Item _buildItem() {
    final source = args.source;
    final months = int.tryParse(state.monthsText.trim());
    return itemOnSameReceipt(
      source.copyWith(purchaseDate: source.purchaseDate ?? state.purchaseDate),
      name: state.name,
      price: _money(state.priceText),
      warranty: months == null ? null : WarrantyMonths(months),
    );
  }

  Map<ItemField, ItemError> _errorsOf(Item item, String priceText) {
    final today = dateOnly(ref.read(clockProvider)());
    final errors = <ItemField, ItemError>{};
    for (final e in [
      ...validateItem(item, today),
      if (item.price == null && priceText.trim().isNotEmpty)
        ItemError.priceInvalid,
    ]) {
      errors.putIfAbsent(fieldOf(e), () => e);
    }
    return errors;
  }

  /// Stores the corrected price of the source, then the entered item. With
  /// [finishing], an item with nothing entered is left out.
  Future<SameReceiptOutcome> save({bool finishing = false}) async {
    if (state.saving) return const SameReceiptBusy();
    final adding = state.gate is! Blocked && !(finishing && state.blank);

    final price = _money(state.sourcePriceText);
    final priceChanged = sourcePriceChanged;
    final sourceError = priceChanged
        ? _errorsOf(
            args.source.copyWith(price: price),
            state.sourcePriceText,
          )[ItemField.price]
        : null;
    final item = _buildItem();
    final errors = adding
        ? _errorsOf(item, state.priceText)
        : const <ItemField, ItemError>{};
    state = state.copyWith(sourcePriceError: sourceError, errors: errors);
    final first =
        sourceError ??
        [
          for (final f in [
            ItemField.purchaseDate,
            ItemField.name,
            ItemField.price,
            ItemField.warrantyMonths,
          ])
            ?errors[f],
          ...errors.values,
        ].firstOrNull;
    if (first != null) return SameReceiptInvalid(first);

    // Read before the first await: the work goes on if the page is closed.
    final items = ref.read(itemRepositoryProvider);
    final saveItem = ref.read(saveItemProvider);
    final copyReceipts = ref.read(copyReceiptsProvider);
    state = state.copyWith(saving: true);
    try {
      if (priceChanged) {
        final failure = await _storeSourcePrice(items, saveItem, price);
        if (failure != null) return SameReceiptFailed(failure);
        _storedPrice = price;
      }
      if (!adding) return const SameReceiptSaved(null, 0);
      switch (await saveItem(item)) {
        case Err(:final failure):
          return SameReceiptFailed(failure);
        case Ok(value: final saved):
          var failedFiles = 0;
          try {
            failedFiles = await copyReceipts(args.source.id, saved.id);
          } on Object {
            // The item is saved; only its receipt is missing.
            failedFiles = 1;
          }
          await _checkLimit();
          if (ref.mounted) {
            _usedDate = state.purchaseDate;
            state = state.copyWith(
              name: '',
              priceText: '',
              monthsText: '',
              added: state.added + 1,
            );
          }
          return SameReceiptSaved(saved, failedFiles);
      }
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }

  /// Reads the item again first, so an edit made elsewhere is not undone.
  Future<AppFailure?> _storeSourcePrice(
    ItemRepository items,
    SaveItem save,
    Money? price,
  ) async {
    final current = await items.get(args.source.id);
    if (current is Err<Item>) return current.failure;
    final saved = await save(
      (current as Ok<Item>).value.copyWith(price: price),
    );
    return saved is Err<Item> ? saved.failure : null;
  }
}
