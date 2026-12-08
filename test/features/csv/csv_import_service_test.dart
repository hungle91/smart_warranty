import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/csv/application/csv_import_service.dart';
import 'package:smart_warranty/features/csv/domain/csv_exporter.dart';
import 'package:smart_warranty/features/csv/domain/csv_header_map.dart';
import 'package:smart_warranty/features/csv/domain/csv_row_parser.dart';
import 'package:smart_warranty/features/household/data/drift_member_repository.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_repository.dart';
import 'package:smart_warranty/features/items/domain/item_validation.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_sync.dart';
import 'package:smart_warranty/features/taxonomy/data/drift_classifier_repository.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';

class _Sync implements ReminderSync {
  final synced = <String>[];
  var notified = 0;

  @override
  Future<void> syncAll() async {}

  @override
  Future<void> syncItem(String itemId) async => synced.add(itemId);

  @override
  Future<void> notifyChanged() async => notified++;
}

String _name(Classifier c) => c.name ?? c.id;

final _now = DateTime.utc(2026, 6, 15, 10);

const _id1 = '11111111-1111-4111-8111-111111111111';
const _id2 = '22222222-2222-4222-8222-222222222222';

class _Env {
  _Env(int seed) {
    db = AppDatabase(NativeDatabase.memory());
    crypto = CryptoService(Uint8List.fromList(List.filled(32, seed)));
    sync = _Sync();
    items = DriftItemRepository(db, Ok(crypto), () => _now, sync);
    categories = DriftClassifierRepository(
      db,
      ClassifierKind.category,
      () => _now,
    );
    rooms = DriftClassifierRepository(db, ClassifierKind.room, () => _now);
    members = DriftMemberRepository(db, () => _now);
    service = CsvImportService(
      db: db,
      items: items,
      categories: categories,
      rooms: rooms,
      members: members,
      crypto: Ok(crypto),
      reminders: sync,
      clock: () => _now,
    );
  }

  late final AppDatabase db;
  late final CryptoService crypto;
  late final _Sync sync;
  late final DriftItemRepository items;
  late final DriftClassifierRepository categories;
  late final DriftClassifierRepository rooms;
  late final DriftMemberRepository members;
  late final CsvImportService service;

  Future<CsvImportResult> import(String csv, {int? maxItems}) async {
    final result = await service.import(
      analyzeCsv(utf8.encode(csv)),
      fallbackCurrency: 'VND',
      displayName: _name,
      maxItems: maxItems,
    );
    return (result as Ok<CsvImportResult>).value;
  }

  Future<List<Item>> live() => items.watchAll().first;
}

void main() {
  late _Env env;

  setUp(() => env = _Env(7));
  tearDown(() => env.db.close());

  test('a database that failed to open is refused before any write', () async {
    const failure = UnknownFailure('db open failed');
    final service = CsvImportService(
      db: env.db,
      items: env.items,
      categories: env.categories,
      rooms: env.rooms,
      members: env.members,
      crypto: Ok(env.crypto),
      reminders: env.sync,
      clock: () => _now,
      openFailure: failure,
    );

    final result = await service.import(
      analyzeCsv(utf8.encode('name\nKettle\n')),
      fallbackCurrency: 'VND',
      displayName: _name,
    );

    expect((result as Err<CsvImportResult>).failure, same(failure));
    expect(await env.live(), isEmpty);
  });

  test('responsible names reuse members and create the missing ones', () async {
    await env.members.create('Mum', 'Owner');

    final result = await env.import(
      "name,responsible\nTV,mum\nFan,Dad\nOven,dad\nRug,${'a' * 41}\n",
    );

    expect(result.imported, 3);
    expect(result.invalid.single.reasons, [CsvRowError.memberNameTooLong]);
    final members = await env.members.list();
    expect(members.map((m) => (m.name, m.role)), [
      ('Dad', null),
      ('Mum', 'Owner'),
    ]);
    final byId = {for (final m in members) m.id: m.name};
    expect(
      {for (final i in await env.live()) i.name: byId[i.responsibleMemberId]},
      {'TV': 'Mum', 'Fan': 'Dad', 'Oven': 'Dad'},
    );
  });

  test(
    'exports then imports into a fresh database with the same data',
    () async {
      final source = _Env(9);
      addTearDown(source.db.close);
      final cat =
          ((await source.categories.create('Gadgets')) as Ok<Classifier>).value;
      final room = ((await source.rooms.create('Den')) as Ok<Classifier>).value;
      final original = [
        Item(
          id: _id1,
          name: 'Laptop, "Pro"',
          categoryId: cat.id,
          roomId: room.id,
          brand: '=Dell',
          serial: 'SN-1',
          barcode: '123',
          purchaseDate: DateTime.utc(2025, 3, 4),
          price: const Money(129999, 'USD'),
          retailer: 'Shop',
          invoiceNo: 'INV-9',
          warranty: const WarrantyMonths(24),
          notes: 'line1\nline2',
        ),
        Item(
          id: _id2,
          name: 'Kettle',
          price: const Money(250000, 'VND'),
          purchaseDate: DateTime.utc(2025, 1, 31),
          warranty: WarrantyUntil(DateTime.utc(2026, 1, 31)),
        ),
      ];
      await source.items.createMany(original);

      final csv = const CsvExporter().export(
        await source.live(),
        categoryNames: {cat.id: 'Gadgets'},
        roomNames: {room.id: 'Den'},
        memberNames: const {},
        today: _now,
      );
      final result = await env.import(csv);

      expect(result.imported, 2);
      expect(result.invalid, isEmpty);
      final byId = {for (final i in await env.live()) i.id: i};
      expect(byId.keys, {_id1, _id2});
      final laptop = byId[_id1]!;
      expect(laptop.name, 'Laptop, "Pro"');
      expect(laptop.brand, '=Dell');
      expect(laptop.serial, 'SN-1');
      expect(laptop.invoiceNo, 'INV-9');
      expect(laptop.notes, 'line1\nline2');
      expect(laptop.price, const Money(129999, 'USD'));
      expect(laptop.purchaseDate, DateTime.utc(2025, 3, 4));
      expect(laptop.warranty, const WarrantyMonths(24));
      final categoryNames = {
        for (final c in await env.categories.list(includeHidden: true))
          c.id: c.name,
      };
      expect(categoryNames[laptop.categoryId], 'Gadgets');
      final roomNames = {
        for (final c in await env.rooms.list(includeHidden: true)) c.id: c.name,
      };
      expect(roomNames[laptop.roomId], 'Den');
      expect(byId[_id2]!.warranty, WarrantyUntil(DateTime.utc(2026, 1, 31)));
      expect(env.sync.synced.toSet(), {_id1, _id2});
      expect(env.sync.notified, 1);
    },
  );

  test('a dry run counts the rows and writes nothing', () async {
    final result = await env.service.import(
      analyzeCsv(utf8.encode('name,category\nTV,Garage things\nTV,\n')),
      fallbackCurrency: 'VND',
      displayName: _name,
      dryRun: true,
    );
    final counts = (result as Ok<CsvImportResult>).value;
    expect((counts.imported, counts.duplicates), (1, 1));
    expect(await env.live(), isEmpty);
    expect(
      (await env.categories.list(includeHidden: true)).map((c) => c.name),
      isNot(contains('Garage things')),
    );
  });

  test('importing the same file again skips every row by id', () async {
    const csv = 'id,name\n$_id1,TV\n$_id2,Fan\n';
    expect((await env.import(csv)).imported, 2);
    final again = await env.import(csv);
    expect((again.imported, again.duplicates), (0, 2));
    expect(await env.live(), hasLength(2));
  });

  test('an id written in capitals matches the stored one', () async {
    const id = 'abcdef12-1111-4111-8111-abcdefabcdef';
    expect((await env.import('id,name\n$id,TV\n')).imported, 1);
    final again = await env.import('id,name\n${id.toUpperCase()},TV\n');
    expect((again.imported, again.duplicates), (0, 1));
    expect(await env.live(), hasLength(1));
  });

  test(
    'rows without an id are matched on name, serial, date and price',
    () async {
      const csv =
          'name,serial,purchase_date,price,currency\n'
          'TV,SN1,2025-01-01,100,USD\n'
          'tv,SN1,2025-01-01,100,USD\n'
          'TV,SN2,2025-01-01,100,USD\n'
          'TV,SN1,2025-01-02,100,USD\n'
          'TV,SN1,2025-01-01,101,USD\n';
      final first = await env.import(csv);
      expect((first.imported, first.duplicates), (4, 1));
      final second = await env.import(csv);
      expect((second.imported, second.duplicates), (0, 5));
    },
  );

  test('a soft-deleted item does not block importing it again', () async {
    await env.import('name\nTV\n');
    final id = (await env.live()).single.id;
    await env.items.softDelete(id);
    expect((await env.import('name\nTV\n')).imported, 1);
  });

  test('a row that reuses the id of a deleted item is a duplicate', () async {
    await env.import('id,name\n$_id1,TV\n');
    await env.items.softDelete(_id1);
    final again = await env.import('id,name\n$_id1,TV\n');
    expect((again.imported, again.duplicates), (0, 1));
  });

  test('a non-UUID id gets a fresh id and is matched on the key', () async {
    final first = await env.import('id,name\n7,TV\n');
    expect(first.imported, 1);
    expect((await env.live()).single.id, isNot('7'));
    expect((await env.import('id,name\n7,TV\n')).duplicates, 1);
  });

  test('stops at the item limit and reports the rest', () async {
    final csv = StringBuffer('name\n');
    for (var i = 0; i < 30; i++) {
      csv.writeln('Item $i');
    }
    final result = await env.import(csv.toString(), maxItems: 25);
    expect((result.imported, result.overLimit), (25, 5));
    expect(await env.live(), hasLength(25));
  });

  test('duplicates do not use up the limit', () async {
    await env.import('name\nA\n');
    final result = await env.import('name\nA\nB\nC\n', maxItems: 1);
    expect((result.imported, result.duplicates, result.overLimit), (1, 1, 1));
  });

  test(
    'bad rows are reported with their row number and the rest still import',
    () async {
      final result = await env.import(
        'name,purchase_date\nTV,2025-01-01\nFan,31/02/2025\n\nLamp,\n,2025-01-01\n',
      );
      expect(result.imported, 2);
      expect(result.invalid.map((r) => r.row), [3, 6]);
      expect(result.invalid[0].reasons, [CsvRowError.dateInvalid]);
      expect(result.invalid[1].reasons, [ItemError.nameRequired]);
    },
  );

  test('matches categories and rooms by name, hidden ones included', () async {
    final hidden =
        ((await env.categories.create('Hidden Cat')) as Ok<Classifier>).value;
    await env.categories.setHidden(hidden.id, hidden: true);
    final before = (await env.categories.list(includeHidden: true)).length;

    final result = await env.import(
      'name,category,room\n'
      'A,hidden cat,Attic\n'
      'B,HIDDEN CAT,attic\n'
      'C,Brand New,\n',
    );
    expect(result.imported, 3);

    final categories = await env.categories.list(includeHidden: true);
    expect(categories.length, before + 1);
    expect(categories.firstWhere((c) => c.id == hidden.id).isHidden, isTrue);
    final items = {for (final i in await env.live()) i.name: i};
    expect(items['A']!.categoryId, hidden.id);
    expect(items['B']!.categoryId, hidden.id);
    expect(items['A']!.roomId, items['B']!.roomId);
    expect(items['A']!.roomId, isNotNull);
    expect(items['C']!.roomId, isNull);
    expect(
      await env.rooms.list(),
      contains(predicate<Classifier>((c) => c.name == 'Attic')),
    );
  });

  test('a duplicate row does not create its new category', () async {
    await env.import('name\nTV\n');
    await env.import('name,category\nTV,Fresh\n');
    expect(
      (await env.categories.list(includeHidden: true))
          .where((c) => c.name == 'Fresh'),
      isEmpty,
    );
  });

  test('writes nothing when the database refuses the items', () async {
    final failing = CsvImportService(
      db: env.db,
      items: DriftItemRepository(
        env.db,
        const Err(CryptoFailure('locked')),
        () => _now,
      ),
      categories: env.categories,
      rooms: env.rooms,
      members: env.members,
      crypto: Ok(env.crypto),
      reminders: env.sync,
      clock: () => _now,
    );
    final before = (await env.categories.list(includeHidden: true)).length;
    final result = await failing.import(
      analyzeCsv(utf8.encode('name,category\nTV,Fresh\n')),
      fallbackCurrency: 'VND',
      displayName: _name,
    );
    expect(result, isA<Err<CsvImportResult>>());
    expect((await env.categories.list(includeHidden: true)).length, before);
  });

  test(
    'a row with a new id still blocks a later row with the same content',
    () async {
      final result = await env.import('id,name\n$_id1,TV\n,TV\n');
      expect((result.imported, result.duplicates), (1, 1));
    },
  );

  test('an unexpected failure comes back as an Err, not a throw', () async {
    final broken = CsvImportService(
      db: env.db,
      items: _Broken(),
      categories: env.categories,
      rooms: env.rooms,
      members: env.members,
      crypto: Ok(env.crypto),
      reminders: env.sync,
      clock: () => _now,
    );
    final result = await broken.import(
      analyzeCsv(utf8.encode('name\nTV\n')),
      fallbackCurrency: 'VND',
      displayName: _name,
    );
    expect(result, isA<Err<CsvImportResult>>());
  });
}

class _Broken extends Fake implements ItemRepository {
  @override
  Future<Set<String>> allIds() => throw StateError('disk gone');
}
