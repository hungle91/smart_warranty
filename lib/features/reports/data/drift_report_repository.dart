import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../items/domain/dates.dart';
import '../domain/report.dart';

const reportMonths = 12;

class DriftReportRepository implements ReportRepository {
  DriftReportRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<ReportSnapshot> watch({required DateTime today}) => _db
      .customSelect('SELECT 1', readsFrom: {_db.items})
      .watch()
      .asyncMap((_) => _load(today));

  Future<ReportSnapshot> _load(DateTime today) async {
    final i = _db.items;
    final day = toEpochDay(today);

    final count = i.id.count();
    final active = i.id.count(filter: i.warrantyEnd.isBiggerOrEqualValue(day));
    final counts =
        await (_db.selectOnly(i)
              ..addColumns([count, active])
              ..where(i.deletedAt.isNull()))
            .getSingle();

    final sum = i.priceMinor.sum();
    final totals =
        await (_db.selectOnly(i)
              ..addColumns([i.currency, sum])
              ..where(
                i.deletedAt.isNull() &
                    i.priceMinor.isNotNull() &
                    i.currency.isNotNull(),
              )
              ..groupBy([i.currency])
              ..orderBy([OrderingTerm.desc(sum)]))
            .get();

    final first = DateTime.utc(today.year, today.month);
    final end = DateTime.utc(today.year, today.month + reportMonths);
    final ends =
        await (_db.selectOnly(i)
              ..addColumns([i.warrantyEnd])
              ..where(
                i.deletedAt.isNull() &
                    i.warrantyEnd.isBiggerOrEqualValue(toEpochDay(first)) &
                    i.warrantyEnd.isSmallerThanValue(toEpochDay(end)),
              ))
            .map((r) => r.read(i.warrantyEnd)!)
            .get();
    final perMonth = <int, int>{};
    for (final e in ends) {
      final d = fromEpochDay(e);
      final key = d.year * 12 + d.month - 1;
      perMonth[key] = (perMonth[key] ?? 0) + 1;
    }

    return ReportSnapshot(
      rooms: await _groups(i.roomId, _db.rooms, _db.rooms.id, _db.rooms.name),
      categories: await _groups(
        i.categoryId,
        _db.categories,
        _db.categories.id,
        _db.categories.name,
      ),
      itemCount: counts.read(count) ?? 0,
      activeCount: counts.read(active) ?? 0,
      totals: [
        for (final r in totals)
          CurrencyTotal(r.read(i.currency)!, r.read(sum) ?? 0),
      ],
      months: [
        for (var k = 0; k < reportMonths; k++)
          _month(DateTime.utc(today.year, today.month + k), perMonth),
      ],
    );
  }

  Future<List<GroupTotal>> _groups(
    GeneratedColumn<String> key,
    TableInfo<Table, Object?> table,
    GeneratedColumn<String> id,
    GeneratedColumn<String> name,
  ) async {
    final i = _db.items;
    final sum = i.priceMinor.sum();
    final count = i.id.count();
    final rows =
        await (_db.selectOnly(i).join([leftOuterJoin(table, id.equalsExp(key))])
              ..addColumns([key, name, i.currency, sum, count])
              ..where(
                i.deletedAt.isNull() &
                    i.priceMinor.isNotNull() &
                    i.currency.isNotNull(),
              )
              ..groupBy([key, i.currency]))
            .get();
    return [
      for (final r in rows)
        GroupTotal(
          id: r.read(key),
          name: r.read(name),
          currency: r.read(i.currency)!,
          minor: r.read(sum) ?? 0,
          count: r.read(count) ?? 0,
        ),
    ];
  }

  MonthCount _month(DateTime m, Map<int, int> perMonth) =>
      MonthCount(m.year, m.month, perMonth[m.year * 12 + m.month - 1] ?? 0);
}
