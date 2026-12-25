import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item_query.dart' as items show CurrencyTotal;
import '../../items/domain/item_query.dart' show orderCurrencyTotals;
import '../../items/domain/money.dart';
import '../../service_history/domain/maintenance_record.dart';
import '../../service_history/domain/repair.dart';
import '../domain/ownership.dart';
import '../domain/report.dart';

const reportMonths = 12;

class DriftReportRepository implements ReportRepository {
  DriftReportRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<ReportSnapshot> watch({
    required DateTime today,
    required String primaryCurrency,
  }) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.items, _db.rooms, _db.categories, _db.serviceEvents},
      )
      .watch()
      .asyncMap((_) => _load(today, primaryCurrency));

  Future<ReportSnapshot> _load(DateTime today, String primaryCurrency) async {
    final i = _db.items;
    final day = toEpochDay(today);

    final count = i.id.count();
    final active = i.id.count(filter: i.coverageEnd.isBiggerOrEqualValue(day));
    final counts =
        await (_db.selectOnly(i)
              ..addColumns([count, active])
              ..where(i.deletedAt.isNull()))
            .getSingle();

    final sum = i.priceMinor.sum();
    final totals =
        await (_db.selectOnly(i)
              ..addColumns([i.currency, i.id.count(), sum])
              ..where(
                i.deletedAt.isNull() &
                    i.priceMinor.isNotNull() &
                    i.currency.isNotNull(),
              )
              ..groupBy([i.currency]))
            .get();

    final end = DateTime.utc(today.year, today.month + reportMonths);
    final ends =
        await (_db.selectOnly(i)
              ..addColumns([i.coverageEnd])
              ..where(
                i.deletedAt.isNull() &
                    i.coverageEnd.isBiggerOrEqualValue(day) &
                    i.coverageEnd.isSmallerThanValue(toEpochDay(end)),
              ))
            .map((r) => r.read(i.coverageEnd)!)
            .get();
    final perMonth = <int, int>{};
    for (final e in ends) {
      final d = fromEpochDay(e);
      final key = d.year * 12 + d.month - 1;
      perMonth[key] = (perMonth[key] ?? 0) + 1;
    }

    return ReportSnapshot(
      owned: await _owned(),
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
        for (final t in orderCurrencyTotals([
          for (final r in totals)
            items.CurrencyTotal(
              r.read(i.currency)!,
              r.read(i.id.count()) ?? 0,
              r.read(sum) ?? 0,
            ),
        ], primaryCurrency))
          CurrencyTotal(t.currency, t.minor),
      ],
      months: [
        for (var k = 0; k < reportMonths; k++)
          _month(DateTime.utc(today.year, today.month + k), perMonth),
      ],
    );
  }

  Future<List<OwnedItem>> _owned() async {
    final e = _db.serviceEvents;
    final events =
        await (_db.select(e)..where(
              (e) =>
                  e.deletedAt.isNull() &
                  e.type.isIn([repairEventType, maintenanceEventType]) &
                  e.costMinor.isNotNull() &
                  e.currency.isNotNull(),
            ))
            .get();
    final costs = <String, List<ServiceCost>>{};
    for (final r in events) {
      (costs[r.itemId] ??= []).add(
        ServiceCost(
          date: fromEpochDay(r.eventDate),
          cost: Money(r.costMinor!, r.currency!),
          isRepair: r.type == repairEventType,
        ),
      );
    }

    final i = _db.items;
    final c = _db.categories;
    final rows =
        await (_db.selectOnly(i).join([
                leftOuterJoin(c, c.id.equalsExp(i.categoryId)),
              ])
              ..addColumns([
                i.id,
                i.name,
                i.categoryId,
                c.name,
                i.purchaseDate,
                i.priceMinor,
                i.currency,
                i.coverageEnd,
              ])
              ..where(i.deletedAt.isNull()))
            .get();
    DateTime? day(int? d) => d == null ? null : fromEpochDay(d);
    return [
      for (final r in rows)
        if (costs.containsKey(r.read(i.id)) ||
            (r.read(i.priceMinor) != null && r.read(i.currency) != null))
          OwnedItem(
            id: r.read(i.id)!,
            name: r.read(i.name)!,
            categoryId: r.read(i.categoryId),
            categoryName: r.read(c.name),
            purchaseDate: day(r.read(i.purchaseDate)),
            price: switch ((r.read(i.priceMinor), r.read(i.currency))) {
              (final minor?, final currency?) => Money(minor, currency),
              _ => null,
            },
            coverageEnd: day(r.read(i.coverageEnd)),
            costs: costs[r.read(i.id)] ?? const [],
          ),
    ];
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
