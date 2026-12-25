import 'dart:async';

import 'package:smart_warranty/features/household/domain/household_member.dart';
import 'package:smart_warranty/features/household/domain/member_repository.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_draft_store.dart';
import 'package:smart_warranty/features/items/application/item_form_state.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_health.dart';
import 'package:smart_warranty/core/utils/text_fold.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_choice.dart';
import 'package:smart_warranty/features/items/domain/item_repository.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_repository.dart';
import 'package:smart_warranty/features/taxonomy/domain/default_classifiers.dart';

class FakeItemRepo implements ItemRepository {
  FakeItemRepo({
    this.existing,
    List<Item> items = const [],
    this.failSoftDelete = false,
    this.failRestore = false,
  }) : _items = [...items];

  bool failSoftDelete;
  bool failRestore;

  final Item? existing;
  final List<Item> _items;
  final created = <Item>[];
  final updated = <Item>[];
  final _changes = StreamController<void>.broadcast();

  List<Item> get live => _items.where((i) => i.deletedAt == null).toList();

  @override
  Future<Result<Item>> create(Item item) async {
    created.add(item);
    _items.add(item);
    _changes.add(null);
    return Ok(item);
  }

  @override
  Future<Result<void>> createMany(List<Item> items) async {
    for (final i in items) {
      await create(i);
    }
    return const Ok(null);
  }

  @override
  Future<Set<String>> allIds() async => {for (final i in _items) i.id};

  @override
  Future<Result<Item>> update(Item item) async {
    if (!item.encryptedFieldsLoaded) return const Err(CryptoFailure());
    updated.add(item);
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i >= 0) {
      _items[i] = item;
      _changes.add(null);
    }
    return Ok(item);
  }

  @override
  Future<Result<Item?>> findByBarcode(
    String code, {
    String? excludingId,
  }) async => Ok(
    live
        .where((i) => i.barcode == code.trim() && i.id != excludingId)
        .lastOrNull,
  );

  @override
  Future<WarrantyHistory?> lastWarrantyMonths({
    String? brand,
    String? categoryId,
  }) async {
    int? newest(bool Function(Item) match) => live
        .where((i) => match(i) && i.warranty is WarrantyMonths)
        .map((i) => (i.warranty as WarrantyMonths).months)
        .lastOrNull;
    final b = foldForSearch(brand ?? '');
    final byBrand = b.isEmpty
        ? null
        : newest((i) => foldForSearch(i.brand ?? '') == b);
    if (byBrand != null) return (months: byBrand, byBrand: true);
    final byCategory = categoryId == null
        ? null
        : newest((i) => i.categoryId == categoryId);
    return byCategory == null ? null : (months: byCategory, byBrand: false);
  }

  @override
  Future<Result<Item>> get(String id) async {
    final found = existing ?? _items.where((i) => i.id == id).firstOrNull;
    return found == null ? const Err(NotFoundFailure()) : Ok(found);
  }

  @override
  Future<int> countLive() async => live.length;

  /// What the list streams of the real repository carry: no encrypted fields.
  static Item _listed(Item i) => i.copyWith(
    serial: null,
    invoiceNo: null,
    notes: null,
    encryptedFieldsLoaded: false,
  );

  Stream<T> _watch<T>(T Function() read) {
    late StreamController<T> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        sub = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  var listWatches = 0;

  @override
  Stream<List<Item>> watchAll() {
    listWatches++;
    return _watch(() => live.map(_listed).toList());
  }

  @override
  Stream<Item?> watchOne(String id) =>
      _watch(() => live.where((i) => i.id == id).firstOrNull);

  /// Read through a stream so that, like a database read, it is still pending
  /// after one pump: the export tests act while it runs.
  @override
  Future<List<Item>> loadFull([ItemQuery? query]) =>
      _watch(() => query == null ? live : _select(query)).first;

  @override
  Stream<List<Item>> watchDeleted() => _watch(
    () =>
        _items.where((i) => i.deletedAt != null).map(_listed).toList()
          ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!)),
  );

  final queries = <ItemQuery>[];

  @override
  Stream<List<Item>> watchList(ItemQuery q) {
    queries.add(q);
    listWatches++;
    return _watch(() => _select(q).map(_listed).toList());
  }

  /// A simplified stand-in for the SQL query, enough for widget tests.
  List<Item> _select(ItemQuery q) {
    final tokens = searchTokens(q.text);
    bool matches(Item i) {
      final key = buildSearchKey(i.name, i.brand, i.model, i.retailer);
      if (!tokens.every(key.contains)) return false;
      final info = warrantyInfoOf(
        i.coverageEnd,
        q.today,
        expiringSoonDays: q.expiringSoonDays,
      );
      final statusOk = switch (q.status) {
        StatusFilter.all => true,
        StatusFilter.active => info.status == WarrantyStatus.active,
        StatusFilter.expiringSoon => info.status == WarrantyStatus.expiringSoon,
        StatusFilter.expired => info.status == WarrantyStatus.expired,
      };
      bool classifierOk(ClassifierChoice f, String? id) =>
          !f.narrows || f.id == id;
      return statusOk &&
          classifierOk(q.category, i.categoryId) &&
          classifierOk(q.room, i.roomId) &&
          classifierOk(q.responsible, i.responsibleMemberId) &&
          (q.missing == null || _lacks(i, q.missing!));
    }

    final found = live.where(matches).toList();
    if (q.sort == SortMode.expiry) {
      ExpiryGroup group(Item i) =>
          expiryGroupOf(i.coverageEnd, q.today, q.expiringSoonDays);
      // Soonest end first; once expired, the latest first.
      int key(Item i) {
        final days = toEpochDay(i.coverageEnd!) - toEpochDay(q.today);
        return days >= 0 ? days : 100000 - days;
      }

      found.sort((a, b) {
        final g = group(a).index - group(b).index;
        if (g != 0 || a.coverageEnd == null) return g;
        return key(a) - key(b);
      });
    }
    return found;
  }

  @override
  Stream<ItemSummary> watchSummary({
    required DateTime today,
    required int expiringSoonDays,
    required String primaryCurrency,
  }) => _watch(() {
    final items = live;
    var active = 0;
    var soon = 0;
    var expired = 0;
    final totals = <String, CurrencyTotal>{};
    for (final i in items) {
      switch (warrantyInfoOf(
        i.coverageEnd,
        today,
        expiringSoonDays: expiringSoonDays,
      ).status) {
        case WarrantyStatus.expiringSoon:
          soon++;
        case WarrantyStatus.expired:
          expired++;
        case WarrantyStatus.active:
          active++;
        case WarrantyStatus.none:
          break;
      }
      final price = i.price;
      if (price == null) continue;
      final t = totals[price.currency];
      totals[price.currency] = CurrencyTotal(
        price.currency,
        (t?.count ?? 0) + 1,
        (t?.minor ?? 0) + price.minor,
      );
    }
    return ItemSummary(
      total: items.length,
      active: active,
      expiringSoon: soon,
      expired: expired,
      values: orderCurrencyTotals(totals.values, primaryCurrency),
    );
  });

  /// Kinds of the files each item has, by item id.
  final fileKinds = <String, Set<AttachmentKind>>{};

  bool _lacks(Item i, MissingInfo info) => switch (info) {
    MissingInfo.warranty => i.coverageEnd == null,
    MissingInfo.serial => i.serial == null,
    MissingInfo.receipt =>
      !(fileKinds[i.id]?.contains(AttachmentKind.receipt) ?? false),
    MissingInfo.photo =>
      !(fileKinds[i.id]?.contains(AttachmentKind.photo) ?? false),
  };

  @override
  Stream<ItemHealth> watchHealth() => _watch(() {
    int count(MissingInfo info) => live.where((i) => _lacks(i, info)).length;
    return ItemHealth(
      total: live.length,
      missingWarranty: count(MissingInfo.warranty),
      missingReceipt: count(MissingInfo.receipt),
      missingPhoto: count(MissingInfo.photo),
      missingSerial: count(MissingInfo.serial),
      incomplete: live
          .where(
            (i) =>
                _lacks(i, MissingInfo.warranty) ||
                _lacks(i, MissingInfo.receipt) ||
                _lacks(i, MissingInfo.photo),
          )
          .length,
    );
  });

  Result<void> _mark(String id, DateTime? deletedAt) {
    final i = _items.indexWhere((x) => x.id == id);
    if (i < 0) return const Err(NotFoundFailure());
    _items[i] = _items[i].copyWith(deletedAt: deletedAt);
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> softDelete(String id) async => failSoftDelete
      ? const Err(UnknownFailure())
      : _mark(id, DateTime.utc(2026, 6, 15, 12));

  @override
  Future<Result<void>> setRemindersEnabled(String id, bool enabled) async {
    final index = _items.indexWhere((i) => i.id == id);
    if (index < 0) return const Err(NotFoundFailure('item not found'));
    _items[index] = _items[index].copyWith(remindersEnabled: enabled);
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> restore(String id) async =>
      failRestore ? const Err(UnknownFailure()) : _mark(id, null);

  @override
  Future<PurgedItems> purgeDeletedBefore(DateTime cutoff) =>
      throw UnimplementedError();
}

class FakeSettingsStore implements SettingsStore {
  final written = <String, String>{};

  @override
  Future<String?> read(String key) async => written[key];

  @override
  Future<void> write(String key, String value) async => written[key] = value;

  @override
  Future<Map<String, String>> readAll() async => Map.of(written);

  @override
  Future<void> writeAll(Map<String, String> values) async =>
      written.addAll(values);
}

class FakeDraftStore implements ItemDraftStore {
  final drafts = <String, ItemFormValues>{};
  Completer<void>? gate;

  @override
  Future<ItemFormValues?> load(String key, String locale) async {
    await gate?.future;
    return drafts[key];
  }

  @override
  Future<void> save(String key, ItemFormValues values, String locale) async =>
      drafts[key] = values;

  @override
  Future<void> clear(String key) async => drafts.remove(key);
}

/// The categories or rooms a new install starts with.
List<Classifier> systemClassifiers(ClassifierKind kind) => [
  for (final (i, d)
      in (kind == ClassifierKind.room ? defaultRooms : defaultCategories)
          .indexed)
    Classifier(
      id: d.id,
      name: null,
      iconKey: d.iconKey,
      isSystem: true,
      isHidden: false,
      sortOrder: i,
    ),
];

class FakeClassifierRepo implements ClassifierRepository {
  FakeClassifierRepo([this.items = const []]);

  final List<Classifier> items;

  @override
  Stream<List<Classifier>> watchAll({bool includeHidden = false}) =>
      Stream.value(items);

  @override
  Future<List<Classifier>> list({bool includeHidden = false}) async => items;

  @override
  Future<int> countItems(String id) async => 0;

  @override
  Future<Result<void>> delete(String id) => throw UnimplementedError();

  @override
  Future<Result<Classifier>> get(String id) => throw UnimplementedError();

  @override
  Future<Result<Classifier>> create(String name) => throw UnimplementedError();

  @override
  Future<Result<void>> rename(String id, String name) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> setHidden(String id, {required bool hidden}) =>
      throw UnimplementedError();
}

class FakeMemberRepo implements MemberRepository {
  FakeMemberRepo({this.affected = 0});

  final int affected;
  final _members = <HouseholdMember>[];
  final _changes = StreamController<List<HouseholdMember>>.broadcast();
  var _next = 0;

  void _emit() => _changes.add([..._members]);

  @override
  Future<List<HouseholdMember>> list() async => [..._members];

  @override
  Stream<List<HouseholdMember>> watchAll() async* {
    yield [..._members];
    yield* _changes.stream;
  }

  @override
  Future<Result<HouseholdMember>> create(String name, String? role) async {
    final m = HouseholdMember(id: 'm${_next++}', name: name, role: role);
    _members.add(m);
    _emit();
    return Ok(m);
  }

  @override
  Future<Result<void>> update(String id, String name, String? role) async {
    final i = _members.indexWhere((m) => m.id == id);
    _members[i] = HouseholdMember(id: id, name: name, role: role);
    _emit();
    return const Ok(null);
  }

  @override
  Future<int> countItems(String id) async => affected;

  @override
  Future<Result<void>> delete(String id) async {
    _members.removeWhere((m) => m.id == id);
    _emit();
    return const Ok(null);
  }
}
