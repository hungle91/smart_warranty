import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_health.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_choice.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

final today = d(2026, 6, 15);

void main() {
  late AppDatabase db;
  late DriftItemRepository repo;
  late SaveItem save;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final crypto = CryptoService(Uint8List.fromList(List.filled(32, 7)));
    repo = DriftItemRepository(
      db,
      Ok(crypto),
      () => DateTime.utc(2026, 6, 15, 9),
    );
    save = SaveItem(repo, () => DateTime.utc(2026, 6, 15, 9));
    await db.customStatement(
      "INSERT INTO categories (id, name, icon_key, created_at) VALUES ('cat1','A','x',1),('cat2','B','x',1)",
    );
    await db.customStatement(
      "INSERT INTO rooms (id, name, icon_key, created_at) VALUES ('room1','R1','x',1),('room2','R2','x',1)",
    );
    await db.customStatement(
      "INSERT INTO household_members (id, name, created_at) VALUES ('mem1','Lan',1),('mem2','Minh',1)",
    );
  });
  tearDown(() => db.close());

  Future<Item> add(
    String name, {
    String? brand,
    String? model,
    String? retailer,
    String? serial,
    DateTime? warrantyEnd,
    DateTime? purchase,
    int? price,
    String currency = 'VND',
    String? category,
    String? room,
    String? responsible,
  }) async {
    final r = await save(
      Item(
        id: '',
        name: name,
        brand: brand,
        model: model,
        retailer: retailer,
        serial: serial,
        purchaseDate: purchase,
        price: price == null ? null : Money(price, currency),
        warranty: warrantyEnd == null ? null : WarrantyUntil(warrantyEnd),
        categoryId: category,
        roomId: room,
        responsibleMemberId: responsible,
      ),
    );
    return (r as Ok<Item>).value;
  }

  ItemQuery q({
    String text = '',
    StatusFilter status = StatusFilter.all,
    ClassifierChoice category = ClassifierChoice.any,
    ClassifierChoice room = ClassifierChoice.any,
    ClassifierChoice responsible = ClassifierChoice.any,
    MissingInfo? missing,
    SortMode sort = SortMode.name,
    int soonDays = 30,
    String primary = 'VND',
  }) => ItemQuery(
    today: today,
    expiringSoonDays: soonDays,
    primaryCurrency: primary,
    text: text,
    status: status,
    category: category,
    room: room,
    responsible: responsible,
    missing: missing,
    sort: sort,
  );

  Future<List<String>> names(ItemQuery query) async => [
    for (final i in await repo.watchList(query).first) i.name,
  ];

  group('missing information', () {
    Future<void> attach(
      Item item,
      AttachmentKind kind, {
      String mime = 'image/jpeg',
      bool deleted = false,
    }) => db
        .into(db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: '${item.id}-${kind.code}-$mime',
            itemId: item.id,
            kind: kind.code,
            mimeType: mime,
            fileName: 'f',
            blobPath: '${item.id}-${kind.code}-$mime',
            sizeBytes: 1,
            sha256: 'x',
            source: 'CAMERA',
            createdAt: 1,
            deletedAt: Value(deleted ? 1 : null),
          ),
        );

    test('each filter lists the items without that detail', () async {
      final full = await add('Full', serial: 'SN1', warrantyEnd: today);
      await attach(full, AttachmentKind.receipt);
      await attach(full, AttachmentKind.photo);
      final card = await add('Card', category: 'cat1');
      await attach(card, AttachmentKind.warrantyCard);
      await attach(card, AttachmentKind.receipt, deleted: true);
      await attach(card, AttachmentKind.photo, mime: 'application/pdf');

      for (final m in MissingInfo.values) {
        expect(await names(q(missing: m)), ['Card'], reason: m.name);
      }
      expect(
        await names(
          q(missing: .receipt, category: ClassifierChoice.only('cat2')),
        ),
        isEmpty,
      );
    });

    test('the counts match the filters and leave deleted items out', () async {
      final full = await add('Full', warrantyEnd: today);
      await attach(full, AttachmentKind.receipt);
      await attach(full, AttachmentKind.photo);
      await add('Bare');
      final gone = await add('Gone');
      await repo.softDelete(gone.id);

      final health = await repo.watchHealth().first;
      expect(health.total, 2);
      expect(health.incomplete, 1);
      expect(health.percent, 50);
      for (final m in MissingInfo.values) {
        expect(
          health.countOf(m),
          (await names(q(missing: m))).length,
          reason: m.name,
        );
      }
    });

    test('a new file updates the counts and the filtered list', () async {
      final item = await add('Bare');
      final counts = repo.watchHealth().map((h) => h.missingReceipt);
      final list = repo.watchList(q(missing: .receipt)).map((l) => l.length);
      final counted = expectLater(counts, emitsInOrder([1, 0]));
      final listed = expectLater(list, emitsInOrder([1, 0]));
      await pumpEventQueue();
      await attach(item, AttachmentKind.receipt);
      await Future.wait([counted, listed]);
    });
  });

  group('search', () {
    setUp(() async {
      await add(
        'Tủ lạnh',
        brand: 'LG',
        model: 'GN-D315',
        retailer: 'Điện Máy Xanh',
        serial: 'SN-ABC-1234',
      );
      await add(
        'Máy giặt',
        brand: 'Samsung',
        model: 'WW90',
        retailer: 'Nguyễn Kim',
      );
      await add('Quạt');
    });

    test('empty text lists everything', () async {
      expect(await names(q()), hasLength(3));
    });

    test('matches the name regardless of case and accents', () async {
      expect(await names(q(text: 'tu lanh')), ['Tủ lạnh']);
      expect(await names(q(text: 'TỦ LẠNH')), ['Tủ lạnh']);
      expect(await names(q(text: 'lạnh')), ['Tủ lạnh']);
    });

    test('matches brand, model and retailer', () async {
      expect(await names(q(text: 'samsung')), ['Máy giặt']);
      expect(await names(q(text: 'gn-d315')), ['Tủ lạnh']);
      expect(await names(q(text: 'nguyen kim')), ['Máy giặt']);
      expect(await names(q(text: 'dien may')), ['Tủ lạnh']);
    });

    test('every word has to match somewhere', () async {
      expect(await names(q(text: 'tu lg')), ['Tủ lạnh']);
      expect(await names(q(text: 'tu samsung')), isEmpty);
    });

    test('finds nothing for unrelated text', () async {
      expect(await names(q(text: 'xyz')), isEmpty);
    });

    test('percent and underscore are plain characters', () async {
      expect(await names(q(text: '%')), isEmpty);
      expect(await names(q(text: '_')), isEmpty);
    });

    test('an exact serial matches, whatever its case or spacing', () async {
      expect(await names(q(text: 'SN-ABC-1234')), ['Tủ lạnh']);
      expect(await names(q(text: ' sn-abc-1234 ')), ['Tủ lạnh']);
    });

    test('part of a serial does not match', () async {
      expect(await names(q(text: 'SN-ABC')), isEmpty);
      expect(await names(q(text: '1234')), isEmpty);
    });

    test('the notes are not searched', () async {
      await save(const Item(id: '', name: 'Bếp', notes: 'bí mật'));
      expect(await names(q(text: 'bi mat')), isEmpty);
    });
  });

  group('status filter', () {
    setUp(() async {
      await add('end today', warrantyEnd: d(2026, 6, 15));
      await add('day 30', warrantyEnd: d(2026, 7, 15));
      await add('day 31', warrantyEnd: d(2026, 7, 16));
      await add('yesterday', warrantyEnd: d(2026, 6, 14));
      await add('no warranty');
    });

    test('expiring soon includes the last day and the threshold day', () async {
      expect(await names(q(status: StatusFilter.expiringSoon)), [
        'day 30',
        'end today',
      ]);
    });

    test('active starts the day after the threshold day', () async {
      expect(await names(q(status: StatusFilter.active)), ['day 31']);
    });

    test('expired starts the day after the end', () async {
      expect(await names(q(status: StatusFilter.expired)), ['yesterday']);
    });

    test('the threshold is a parameter', () async {
      expect(await names(q(status: StatusFilter.expiringSoon, soonDays: 7)), [
        'end today',
      ]);
    });

    test('all keeps items without a warranty', () async {
      expect(await names(q()), hasLength(5));
    });
  });

  test('expiryGroupOf matches the groups of the expiry order', () {
    ExpiryGroup g(DateTime? end, [int soon = 30]) =>
        expiryGroupOf(end, today, soon);
    expect(g(null), ExpiryGroup.noDate);
    expect(g(d(2026, 7, 16)), ExpiryGroup.active);
    expect(g(d(2026, 7, 15)), ExpiryGroup.attention);
    expect(g(d(2026, 7, 15), 7), ExpiryGroup.active);
    expect(g(d(2026, 6, 15)), ExpiryGroup.attention);
    expect(g(d(2026, 5, 16)), ExpiryGroup.attention);
    expect(g(d(2026, 5, 15)), ExpiryGroup.expired);
  });

  group('expiry order', () {
    setUp(() async {
      await add('soon', warrantyEnd: d(2026, 6, 20));
      await add('threshold', warrantyEnd: d(2026, 7, 15));
      await add('beyond', warrantyEnd: d(2026, 7, 16));
      await add('just expired', warrantyEnd: d(2026, 6, 1));
      await add('grace edge', warrantyEnd: d(2026, 5, 16));
      await add('long expired', warrantyEnd: d(2026, 5, 15));
      await add('older expired', warrantyEnd: d(2024, 1, 1));
      await add('no warranty');
      await add('ends tomorrow', warrantyEnd: d(2026, 6, 16));
      await add('expired yesterday', warrantyEnd: d(2026, 6, 14));
    });

    test('needs attention, then in warranty, no date, long expired', () async {
      expect(await names(q(sort: SortMode.expiry)), [
        'ends tomorrow',
        'soon',
        'threshold',
        'expired yesterday',
        'just expired',
        'grace edge',
        'beyond',
        'no warranty',
        'long expired',
        'older expired',
      ]);
    });

    test('the expiring-soon threshold moves items between groups', () async {
      expect(await names(q(sort: SortMode.expiry, soonDays: 7)), [
        'ends tomorrow',
        'soon',
        'expired yesterday',
        'just expired',
        'grace edge',
        'threshold',
        'beyond',
        'no warranty',
        'long expired',
        'older expired',
      ]);
    });

    test('expired items list the latest first', () async {
      expect(
        await names(q(status: StatusFilter.expired, sort: SortMode.expiry)),
        [
          'expired yesterday',
          'just expired',
          'grace edge',
          'long expired',
          'older expired',
        ],
      );
    });

    test('a status filter keeps the order within its group', () async {
      expect(
        await names(
          q(status: StatusFilter.expiringSoon, sort: SortMode.expiry),
        ),
        ['ends tomorrow', 'soon', 'threshold'],
      );
      expect(
        await names(q(status: StatusFilter.active, sort: SortMode.expiry)),
        ['beyond'],
      );
    });

    test('the name order is untouched', () async {
      expect(await names(q(sort: SortMode.name)), [
        'beyond',
        'ends tomorrow',
        'expired yesterday',
        'grace edge',
        'just expired',
        'long expired',
        'no warranty',
        'older expired',
        'soon',
        'threshold',
      ]);
    });
  });

  group('category and room', () {
    setUp(() async {
      await add('a1', category: 'cat1', room: 'room1');
      await add('a2', category: 'cat1', room: 'room2');
      await add('b1', category: 'cat2');
      await add('none');
    });

    test('one category', () async {
      expect(await names(q(category: ClassifierChoice.only('cat1'))), [
        'a1',
        'a2',
      ]);
    });

    test('unassigned category', () async {
      expect(await names(q(category: ClassifierChoice.unassigned)), ['none']);
    });

    test('room and category together', () async {
      expect(
        await names(
          q(
            category: ClassifierChoice.only('cat1'),
            room: ClassifierChoice.only('room2'),
          ),
        ),
        ['a2'],
      );
    });

    test('unassigned room', () async {
      expect(await names(q(room: ClassifierChoice.unassigned)), ['b1', 'none']);
    });
  });

  group('responsible person', () {
    setUp(() async {
      await add('lan', responsible: 'mem1');
      await add('minh', responsible: 'mem2');
      await add('nobody');
    });

    test('one member', () async {
      final query = q(responsible: ClassifierChoice.only('mem1'));
      expect(await names(query), ['lan']);
      expect(query.isFiltered, isTrue);
    });

    test('no one assigned', () async {
      expect(await names(q(responsible: ClassifierChoice.unassigned)), [
        'nobody',
      ]);
    });
  });

  group('sorting', () {
    setUp(() async {
      await add(
        'Charlie',
        warrantyEnd: d(2027, 1, 1),
        purchase: d(2025, 1, 1),
        price: 500,
      );
      await add(
        'Alpha',
        warrantyEnd: d(2026, 7, 1),
        purchase: d(2026, 3, 1),
        price: 900,
      );
      await add('Đèn', purchase: d(2026, 5, 1));
      await add('Bravo', warrantyEnd: d(2026, 7, 1), price: 100);
    });

    test('by expiry, soonest first, no warranty last', () async {
      expect(await names(q(sort: SortMode.expiry)), [
        'Alpha',
        'Bravo',
        'Charlie',
        'Đèn',
      ]);
    });

    test('by name ignores accents', () async {
      expect(await names(q(sort: SortMode.name)), [
        'Alpha',
        'Bravo',
        'Charlie',
        'Đèn',
      ]);
    });

    test('by name only: brand, model and shop do not reorder names', () async {
      await add('Tủ', brand: 'Zebra');
      await add('Tủ lạnh', brand: 'Acme');
      final sorted = await names(q(sort: SortMode.name));
      expect(sorted.indexOf('Tủ'), lessThan(sorted.indexOf('Tủ lạnh')));
    });

    test('by purchase date, newest first, missing last', () async {
      expect(await names(q(sort: SortMode.purchaseDate)), [
        'Đèn',
        'Alpha',
        'Charlie',
        'Bravo',
      ]);
    });

    test(
      'by price keeps each currency together, the user\'s own first',
      () async {
        await add('v500', price: 500);
        await add('u900', price: 900, currency: 'USD');
        await add('v100', price: 100);
        await add('u50', price: 50, currency: 'USD');
        final vnd = await names(q(sort: SortMode.price));
        expect(vnd.take(6), [
          'Alpha',
          'Charlie',
          'v500',
          'Bravo',
          'v100',
          'u900',
        ]);
        final usd = await names(q(sort: SortMode.price, primary: 'USD'));
        expect(usd.take(2), ['u900', 'u50']);
      },
    );

    test('by price, highest first, missing last', () async {
      expect(await names(q(sort: SortMode.price)), [
        'Alpha',
        'Charlie',
        'Bravo',
        'Đèn',
      ]);
    });
  });

  test('deleted items never show up', () async {
    final gone = await add('Gone');
    await add('Kept');
    await repo.softDelete(gone.id);
    expect(await names(q()), ['Kept']);
    expect(await names(q(text: 'gone')), isEmpty);
  });

  test('the stream follows changes', () async {
    await add('First');
    final seen = <List<String>>[];
    final sub = repo
        .watchList(q())
        .listen((items) => seen.add([for (final i in items) i.name]));
    await pumpEventQueue();
    await add('Second');
    await pumpEventQueue();
    await sub.cancel();
    expect(seen.first, ['First']);
    expect(seen.last, ['First', 'Second']);
  });

  test('renaming an item updates what the search finds', () async {
    final item = await add('Old name');
    await save(item.copyWith(name: 'Brand new'));
    expect(await names(q(text: 'old')), isEmpty);
    expect(await names(q(text: 'brand')), ['Brand new']);
  });
  group('summary', () {
    Future<ItemSummary> summary({String primary = 'VND', int soonDays = 30}) =>
        repo
            .watchSummary(
              today: today,
              expiringSoonDays: soonDays,
              primaryCurrency: primary,
            )
            .first;

    List<(String, int, int)> totals(ItemSummary s) => [
      for (final t in s.values) (t.currency, t.count, t.minor),
    ];

    test('is all zero without items', () async {
      final s = await summary();
      expect((s.total, s.expiringSoon, s.expired), (0, 0, 0));
      expect(s.values, isEmpty);
    });

    test('counts items by warranty status', () async {
      await add('ends today', warrantyEnd: d(2026, 6, 15));
      await add('day 30', warrantyEnd: d(2026, 7, 15));
      await add('day 31', warrantyEnd: d(2026, 7, 16));
      await add('yesterday', warrantyEnd: d(2026, 6, 14));
      await add('old', warrantyEnd: d(2024, 1, 1));
      await add('none');
      final s = await summary();
      expect(s.total, 6);
      expect(s.active, 1);
      expect(s.expiringSoon, 2);
      expect(s.expired, 2);
    });

    test('the threshold moves the soon count', () async {
      await add('a', warrantyEnd: d(2026, 6, 20));
      await add('b', warrantyEnd: d(2026, 7, 10));
      expect((await summary(soonDays: 7)).expiringSoon, 1);
      expect((await summary(soonDays: 30)).expiringSoon, 2);
    });

    test('sums each currency, primary first, then by item count', () async {
      await add('v1', price: 5000000);
      await add('v2', price: 2500000, warrantyEnd: d(2020, 1, 1));
      await add('u1', price: 1000, currency: 'USD');
      await add('e1', price: 3000, currency: 'EUR');
      await add('e2', price: 4000, currency: 'EUR');
      await add('free');
      expect(totals(await summary()), [
        ('VND', 2, 7500000),
        ('EUR', 2, 7000),
        ('USD', 1, 1000),
      ]);
      expect(totals(await summary(primary: 'USD')), [
        ('USD', 1, 1000),
        ('EUR', 2, 7000),
        ('VND', 2, 7500000),
      ]);
    });

    test('a primary currency without prices is left out', () async {
      await add('u1', price: 1000, currency: 'USD');
      expect(totals(await summary()), [('USD', 1, 1000)]);
    });

    test('items without a price add nothing', () async {
      await add('free');
      expect((await summary()).values, isEmpty);
    });

    test('deleted items are not counted', () async {
      final gone = await add(
        'gone',
        price: 1000000,
        warrantyEnd: d(2026, 6, 20),
      );
      await add('kept', price: 500000);
      await repo.softDelete(gone.id);
      final s = await summary();
      expect((s.total, s.expiringSoon), (1, 0));
      expect(totals(s), [('VND', 1, 500000)]);
    });

    test('follows changes', () async {
      final seen = <int>[];
      final sub = repo
          .watchSummary(
            today: today,
            expiringSoonDays: 30,
            primaryCurrency: 'VND',
          )
          .listen((s) => seen.add(s.total));
      await pumpEventQueue();
      await add('first');
      await pumpEventQueue();
      await sub.cancel();
      expect(seen.first, 0);
      expect(seen.last, 1);
    });
  });
}
