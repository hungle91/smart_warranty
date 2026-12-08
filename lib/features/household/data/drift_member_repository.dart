import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/text_fold.dart';
import '../domain/household_member.dart';
import '../domain/member_repository.dart';

class DriftMemberRepository implements MemberRepository {
  DriftMemberRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  List<HouseholdMember> _sorted(List<MemberRow> rows) {
    final members = [
      for (final r in rows)
        HouseholdMember(id: r.id, name: r.name, role: r.role),
    ];
    return members
      ..sort((a, b) => foldForSearch(a.name).compareTo(foldForSearch(b.name)));
  }

  @override
  Future<List<HouseholdMember>> list() async =>
      _sorted(await _db.select(_db.householdMembers).get());

  @override
  Stream<List<HouseholdMember>> watchAll() =>
      _db.select(_db.householdMembers).watch().map(_sorted);

  @override
  Future<Result<HouseholdMember>> create(String name, String? role) =>
      _guard(() async {
        final member = HouseholdMember(
          id: const Uuid().v4(),
          name: name.trim(),
          role: _role(role),
        );
        await _db
            .into(_db.householdMembers)
            .insert(
              HouseholdMembersCompanion.insert(
                id: member.id,
                name: member.name,
                role: Value(member.role),
                createdAt: _clock().millisecondsSinceEpoch,
              ),
            );
        return Ok(member);
      });

  @override
  Future<Result<void>> update(String id, String name, String? role) =>
      _guard<void>(() async {
        final n =
            await (_db.update(
              _db.householdMembers,
            )..where((t) => t.id.equals(id))).write(
              HouseholdMembersCompanion(
                name: Value(name.trim()),
                role: Value(_role(role)),
              ),
            );
        return n == 0
            ? const Err(NotFoundFailure('not found'))
            : const Ok(null);
      });

  @override
  Future<int> countItems(String id) async {
    final count = _db.items.id.count();
    final query = _db.selectOnly(_db.items)
      ..addColumns([count])
      ..where(
        _db.items.responsibleMemberId.equals(id) & _db.items.deletedAt.isNull(),
      );
    return (await query.getSingle()).read(count)!;
  }

  @override
  Future<Result<void>> delete(String id) => _guard<void>(() async {
    final n = await (_db.delete(
      _db.householdMembers,
    )..where((t) => t.id.equals(id))).go();
    // The foreign key clears the items inside SQLite, which drift cannot see.
    _db.markTablesUpdated([_db.items]);
    return n == 0 ? const Err(NotFoundFailure('not found')) : const Ok(null);
  });

  String? _role(String? role) {
    final trimmed = role?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<Result<T>> _guard<T>(Future<Result<T>> Function() body) async {
    try {
      return await body();
    } on SqliteException catch (e) {
      if (e.extendedResultCode == 2067) {
        return const Err(ValidationFailure(null, [MemberError.nameDuplicate]));
      }
      return Err(
        e.resultCode == 13
            ? StorageFullFailure(e.message)
            : UnknownFailure(e.message),
      );
    }
  }
}
