import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/domain/maintenance_record.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';
import 'package:smart_warranty/features/service_history/domain/service_timeline.dart';

void main() {
  Repair repair(String id, DateTime date, {int createdHour = 0}) => Repair(
    id: id,
    itemId: 'i1',
    date: date,
    description: 'Thay bo nguồn',
    createdAt: DateTime.utc(2026, 12, 24, createdHour),
    updatedAt: DateTime.utc(2026, 12, 24),
  );

  Claim claim(String id, ClaimStatus status, DateTime date) => Claim(
    id: id,
    itemId: 'i1',
    date: date,
    status: status,
    createdAt: DateTime.utc(2026, 12, 24),
    updatedAt: DateTime.utc(2026, 12, 24),
  );

  String idOf(ServiceEntry e) => switch (e) {
    RepairEntry(:final repair) => repair.id,
    ClaimEntry(:final claim) => claim.id,
    MaintenanceEntry(:final record) => record.id,
  };

  test('repairs and closed claims mix by day, newest first', () {
    final entries = serviceTimeline(
      [
        repair('r1', DateTime.utc(2026, 3, 1)),
        repair('r2', DateTime.utc(2026, 9, 1)),
      ],
      [
        claim('c1', ClaimStatus.resolved, DateTime.utc(2026, 6, 1)),
        claim('c2', ClaimStatus.rejected, DateTime.utc(2025, 1, 1)),
      ],
    );
    expect(entries.map(idOf), ['r2', 'c1', 'r1', 'c2']);
    expect(entries.first.date, DateTime.utc(2026, 9, 1));
  });

  test('finished maintenance joins the list', () {
    final entries = serviceTimeline(
      [repair('r1', DateTime.utc(2026, 3, 1))],
      const [],
      [
        MaintenanceRecord(
          id: 'm1',
          itemId: 'i1',
          title: 'Clean',
          date: DateTime.utc(2026, 4, 1),
          createdAt: DateTime.utc(2026, 12, 24),
          updatedAt: DateTime.utc(2026, 12, 24),
        ),
      ],
    );
    expect(entries.map(idOf), ['m1', 'r1']);
  });

  test('open claims stay out', () {
    final entries = serviceTimeline(const [], [
      claim('c1', ClaimStatus.draft, DateTime.utc(2026, 6, 1)),
      claim('c2', ClaimStatus.submitted, DateTime.utc(2026, 6, 2)),
    ]);
    expect(entries, isEmpty);
  });

  test('on the same day the one recorded last comes first', () {
    final day = DateTime.utc(2026, 6, 1);
    final entries = serviceTimeline([
      repair('early', day, createdHour: 8),
      repair('late', day, createdHour: 15),
    ], const []);
    expect(entries.map(idOf), ['late', 'early']);
  });

  test('Free keeps one bill a repair, Premium five', () {
    expect(repairBillLimit(isPremium: false), 1);
    expect(repairBillLimit(isPremium: true), 5);
  });
}
