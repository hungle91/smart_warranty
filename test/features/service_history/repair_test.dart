import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';

void main() {
  final today = DateTime.utc(2026, 12, 24);

  Repair repair({
    DateTime? date,
    String description = 'Thay bo nguồn',
    String? provider,
    Money? cost,
    DateTime? warrantyEnd,
  }) => Repair(
    id: 'r1',
    itemId: 'i1',
    date: date ?? today,
    description: description,
    provider: provider,
    cost: cost,
    warrantyEnd: warrantyEnd,
    createdAt: today,
    updatedAt: today,
  );

  test('a date and a line of text are enough', () {
    expect(validateRepair(repair(), today: today), isEmpty);
  });

  test('every limit is accepted at its edge', () {
    expect(
      validateRepair(
        repair(
          description: 'a' * repairDescriptionMax,
          provider: 'b' * repairProviderMax,
          cost: const Money(1000000000000, 'VND'),
          warrantyEnd: today,
        ),
        today: today,
      ),
      isEmpty,
    );
    expect(
      validateRepair(repair(cost: const Money(0, 'VND')), today: today),
      isEmpty,
    );
  });

  test('each rule reports its own error', () {
    List<RepairError> check(Repair r) => validateRepair(r, today: today);
    expect(check(repair(description: '  ')), [RepairError.descriptionEmpty]);
    expect(check(repair(description: 'a' * (repairDescriptionMax + 1))), [
      RepairError.descriptionTooLong,
    ]);
    expect(check(repair(provider: 'b' * (repairProviderMax + 1))), [
      RepairError.providerTooLong,
    ]);
    expect(check(repair(date: today.add(const Duration(days: 1)))), [
      RepairError.dateInFuture,
    ]);
    expect(check(repair(cost: const Money(-1, 'VND'))), [
      RepairError.costOutOfRange,
    ]);
    expect(check(repair(cost: const Money(1000000000001, 'VND'))), [
      RepairError.costOutOfRange,
    ]);
    expect(
      check(repair(warrantyEnd: today.subtract(const Duration(days: 1)))),
      [RepairError.warrantyBeforeRepair],
    );
  });
}
