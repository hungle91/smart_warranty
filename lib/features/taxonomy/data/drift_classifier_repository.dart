import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../domain/classifier.dart';
import '../domain/classifier_repository.dart';
import '../domain/default_classifiers.dart';

/// Categories and rooms share one shape, so both kinds use this class with
/// fixed table/column names (never user input) instead of duplicated code.
class DriftClassifierRepository implements ClassifierRepository {
  DriftClassifierRepository(AppDatabase db, this.kind, this._clock)
    : _db = db,
      _table = kind == ClassifierKind.category ? 'categories' : 'rooms',
      _itemColumn = kind == ClassifierKind.category ? 'category_id' : 'room_id',
      _info = kind == ClassifierKind.category ? db.categories : db.rooms;

  final AppDatabase _db;
  final ClassifierKind kind;
  final Clock _clock;
  final String _table;
  final String _itemColumn;
  final TableInfo _info;

  static const _uuid = Uuid();

  String _selectSql({String where = ''}) =>
      'SELECT id, name, icon_key, is_system, is_hidden, sort_order '
      'FROM $_table $where ORDER BY sort_order, created_at';

  Classifier _map(QueryRow r) => Classifier(
    id: r.read<String>('id'),
    name: r.readNullable<String>('name'),
    iconKey: r.read<String>('icon_key'),
    isSystem: r.read<bool>('is_system'),
    isHidden: r.read<bool>('is_hidden'),
    sortOrder: r.read<int>('sort_order'),
  );

  String get _visibleWhere => 'WHERE is_hidden = 0';

  @override
  Future<List<Classifier>> list({bool includeHidden = false}) async {
    final rows = await _db
        .customSelect(
          _selectSql(where: includeHidden ? '' : _visibleWhere),
          readsFrom: {_info},
        )
        .get();
    return rows.map(_map).toList();
  }

  @override
  Stream<List<Classifier>> watchAll({bool includeHidden = false}) => _db
      .customSelect(
        _selectSql(where: includeHidden ? '' : _visibleWhere),
        readsFrom: {_info},
      )
      .watch()
      .map((rows) => rows.map(_map).toList());

  @override
  Future<Result<Classifier>> get(String id) async {
    final rows = await _db
        .customSelect(
          _selectSql(where: 'WHERE id = ?'),
          variables: [Variable(id)],
          readsFrom: {_info},
        )
        .get();
    if (rows.isEmpty) return const Err(NotFoundFailure('not found'));
    return Ok(_map(rows.first));
  }

  Future<Result<T>> _guard<T>(Future<Result<T>> Function() body) async {
    try {
      return await body();
    } on SqliteException catch (e) {
      if (e.extendedResultCode == 2067) {
        return const Err(
          ValidationFailure(null, [ClassifierError.nameDuplicate]),
        );
      }
      return Err(
        e.resultCode == 13
            ? StorageFullFailure(e.message)
            : UnknownFailure(e.message),
      );
    }
  }

  @override
  Future<Result<Classifier>> create(String name) => _guard(() async {
    final id = _uuid.v4();
    final iconKey = kind == ClassifierKind.category
        ? customCategoryIconKey
        : customRoomIconKey;
    await _db.customInsert(
      'INSERT INTO $_table (id, name, icon_key, is_system, is_hidden, sort_order, created_at) '
      'VALUES (?, ?, ?, 0, 0, '
      '(SELECT COALESCE(MAX(sort_order), 0) + 10 FROM $_table), ?)',
      variables: [
        Variable(id),
        Variable(name.trim()),
        Variable(iconKey),
        Variable(_clock().millisecondsSinceEpoch),
      ],
      updates: {_info},
    );
    return get(id);
  });

  @override
  Future<Result<void>> rename(String id, String name) => _update(
    'UPDATE $_table SET name = ? WHERE id = ?',
    [Variable(name.trim()), Variable(id)],
  );

  @override
  Future<Result<void>> setHidden(String id, {required bool hidden}) => _update(
    'UPDATE $_table SET is_hidden = ? WHERE id = ?',
    [Variable(hidden ? 1 : 0), Variable(id)],
  );

  Future<Result<void>> _update(String sql, List<Variable> vars) => _guard<void>(
    () async {
      final n = await _db.customUpdate(
        sql,
        variables: vars,
        updates: {_info},
        updateKind: UpdateKind.update,
      );
      return n == 0 ? const Err(NotFoundFailure('not found')) : const Ok(null);
    },
  );

  @override
  Future<int> countItems(String id) async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM items '
          'WHERE $_itemColumn = ? AND deleted_at IS NULL',
          variables: [Variable(id)],
          readsFrom: {_db.items},
        )
        .getSingle();
    return row.read<int>('c');
  }

  @override
  Future<Result<void>> delete(String id) => _guard<void>(() async {
    final current = await get(id);
    if (current is Err<Classifier>) return Err(current.failure);
    if ((current as Ok<Classifier>).value.isSystem) {
      return const Err(
        ValidationFailure('system item cannot be deleted', [
          ClassifierError.systemProtected,
        ]),
      );
    }
    await _db.customUpdate(
      'DELETE FROM $_table WHERE id = ?',
      variables: [Variable(id)],
      updates: {_info, _db.items},
      updateKind: UpdateKind.delete,
    );
    return const Ok(null);
  });
}
