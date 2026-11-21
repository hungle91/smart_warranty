import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/taxonomy/application/manage_classifier.dart';
import 'package:smart_warranty/features/taxonomy/data/drift_classifier_repository.dart';
import 'package:smart_warranty/features/taxonomy/data/seed_defaults.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/domain/default_classifiers.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftClassifierRepository categories;
  late DriftClassifierRepository rooms;
  late ManageClassifier manage;
  late SaveItem saveItem;

  DateTime clock() => now;
  String nameOf(Classifier c) => c.name ?? c.id;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 6, 15);
    await seedDefaults(db, clock);
    categories = DriftClassifierRepository(db, ClassifierKind.category, clock);
    rooms = DriftClassifierRepository(db, ClassifierKind.room, clock);
    manage = ManageClassifier(categories);
    saveItem = SaveItem(
      DriftItemRepository(
        db,
        Ok(CryptoService(Uint8List.fromList(List.filled(32, 3)))),
        clock,
      ),
      clock,
    );
  });
  tearDown(() => db.close());

  T ok<T>(Result<T> r) => (r as Ok<T>).value;

  Future<Item> newItem({String? categoryId, String? roomId}) async => ok(
    await saveItem(
      Item(id: '', name: 'Đồ', categoryId: categoryId, roomId: roomId),
    ),
  );

  test(
    'seed creates defaults once and does not duplicate on second run',
    () async {
      await seedDefaults(db, clock);
      final cats = await categories.list();
      final rms = await rooms.list();
      expect(cats, hasLength(defaultCategories.length));
      expect(rms, hasLength(defaultRooms.length));
      expect(cats.every((c) => c.isSystem && c.name == null), isTrue);
      expect(cats.first.id, 'sys_cat_television');
    },
  );

  test('seed does not resurrect after user changes', () async {
    ok(await categories.setHidden('sys_cat_other', hidden: true));
    await seedDefaults(db, clock);
    expect(await categories.list(), hasLength(defaultCategories.length - 1));
  });

  test('deleting a system item is rejected', () async {
    final r = await categories.delete('sys_cat_television');
    final failure = (r as Err<void>).failure as ValidationFailure;
    expect(failure.errors, [ClassifierError.systemProtected]);
    expect(ok(await categories.get('sys_cat_television')).isSystem, isTrue);
  });

  test(
    'deleting a custom item nulls the item category and counts correctly',
    () async {
      final custom = ok(await manage.create('Đồ cổ', nameOf));
      final a = await newItem(categoryId: custom.id);
      await newItem(categoryId: custom.id);
      final other = await newItem(categoryId: 'sys_cat_laptop');
      final deleted = await newItem(categoryId: custom.id);
      ok(
        await DeleteItem(
          DriftItemRepository(
            db,
            Ok(CryptoService(Uint8List.fromList(List.filled(32, 3)))),
            clock,
          ),
        )(deleted.id),
      );

      expect(await manage.countAffectedItems(custom.id), 2);

      ok(await manage.delete(custom.id));
      final rows = await db.select(db.items).get();
      expect(rows.firstWhere((r) => r.id == a.id).categoryId, isNull);
      expect(
        rows.firstWhere((r) => r.id == other.id).categoryId,
        'sys_cat_laptop',
      );
      expect(
        await categories.list(includeHidden: true),
        hasLength(defaultCategories.length),
      );
    },
  );

  test('count and delete work for rooms independently of categories', () async {
    final room = ok(
      await DriftClassifierRepository(
        db,
        ClassifierKind.room,
        clock,
      ).create('Hầm'),
    );
    await newItem(roomId: room.id, categoryId: 'sys_cat_laptop');
    expect(await rooms.countItems(room.id), 1);
    expect(await categories.countItems('sys_cat_laptop'), 1);
    ok(await rooms.delete(room.id));
    final item = (await db.select(db.items).get()).single;
    expect(item.roomId, isNull);
    expect(item.categoryId, 'sys_cat_laptop');
  });

  test(
    'hidden item leaves the picker list but is still resolvable for items',
    () async {
      final custom = ok(await manage.create('Ẩn thử', nameOf));
      final item = await newItem(categoryId: custom.id);
      ok(await manage.setHidden(custom.id, hidden: true));

      expect(
        (await categories.list()).map((c) => c.id),
        isNot(contains(custom.id)),
      );
      expect(
        (await categories.list(includeHidden: true)).map((c) => c.id),
        contains(custom.id),
      );
      final resolved = ok(await categories.get(custom.id));
      expect(resolved.name, 'Ẩn thử');
      expect(
        (await db.select(db.items).get()).single.categoryId,
        custom.id,
        reason: 'item keeps its category while hidden (item ${item.id})',
      );

      ok(await manage.setHidden(custom.id, hidden: false));
      expect((await categories.list()).map((c) => c.id), contains(custom.id));
    },
  );

  test('rename works for system and custom items', () async {
    ok(await manage.rename('sys_cat_other', 'Linh tinh', nameOf));
    expect(ok(await categories.get('sys_cat_other')).name, 'Linh tinh');
  });

  test('name validation: required, length, duplicate (incl. default display names)', () async {
    String display(Classifier c) => c.name ?? 'Default ${c.id}';
    ok(await manage.create('Mới', display));

    Future<List<Enum>> errorsOf(Future<Result<Object?>> f) async =>
        (((await f) as Err).failure as ValidationFailure).errors;

    expect(await errorsOf(manage.create('   ', display)), [
      ClassifierError.nameRequired,
    ]);
    expect(await errorsOf(manage.create('a' * 41, display)), [
      ClassifierError.nameTooLong,
    ]);
    expect(await errorsOf(manage.create(' mới ', display)), [
      ClassifierError.nameDuplicate,
    ]);
    expect(await errorsOf(manage.create('default sys_cat_laptop', display)), [
      ClassifierError.nameDuplicate,
    ]);
    ok(
      await manage.rename('sys_cat_laptop', 'Default sys_cat_laptop', display),
    );
  });

  test('new items are appended after existing sort order', () async {
    final a = ok(await manage.create('A', nameOf));
    final b = ok(await manage.create('B', nameOf));
    expect(a.sortOrder, (defaultCategories.length - 1) * 10 + 10);
    expect(b.sortOrder, a.sortOrder + 10);
    expect((await categories.list()).last.id, b.id);
  });

  test('missing id returns notFound', () async {
    expect(
      ((await categories.rename('nope', 'x')) as Err).failure,
      isA<NotFoundFailure>(),
    );
    expect(
      ((await categories.delete('nope')) as Err).failure,
      isA<NotFoundFailure>(),
    );
  });

  test(
    'database rejects duplicate names even when the use case is bypassed',
    () async {
      ok(await categories.create('Trùng'));
      final r = await categories.create('trùng');
      final failure = (r as Err).failure as ValidationFailure;
      expect(failure.errors, [ClassifierError.nameDuplicate]);
      expect(
        (await categories.list()).where((c) => c.name != null),
        hasLength(1),
      );
      ok(await rooms.create('Trùng'));
    },
  );
}
