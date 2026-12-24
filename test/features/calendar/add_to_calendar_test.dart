import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/calendar/application/add_to_calendar.dart';
import 'package:smart_warranty/features/calendar/domain/calendar_gateway.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';

class _Gateway implements CalendarGateway {
  _Gateway(this.opens);

  final bool opens;
  final events = <(String, DateTime)>[];

  @override
  Future<bool> insertAllDayEvent({
    required String title,
    required DateTime day,
  }) async {
    events.add((title, day));
    return opens;
  }
}

void main() {
  const id = '0f8fad5b-d9cb-469f-a165-70867728950e';
  late Directory dir;
  final shared = <(String, String, String)>[];

  setUp(() {
    dir = Directory.systemTemp.createTempSync('calendar');
    shared.clear();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  AddToCalendar useCase(_Gateway gateway) => AddToCalendar(
    gateway,
    (file, {required name, required mimeType}) async =>
        shared.add((file.readAsStringSync(), name, mimeType)),
    () => Directory('${dir.path}/exports'),
    () => DateTime.utc(2026, 12, 24),
  );

  Item item({List<int>? offsets, bool covered = true}) => Item(
    id: id,
    name: 'Fridge',
    purchaseDate: covered ? DateTime(2026, 1, 15) : null,
    warranty: covered ? const WarrantyMonths(24) : null,
    reminderOffsetsOverride: offsets,
  );

  test('the calendar app gets the last day of cover', () async {
    final gateway = _Gateway(true);
    await useCase(gateway)(
      item(),
      title: 'Fridge: warranty ends',
      defaultOffsets: const [30, 7, 0],
    );
    expect(gateway.events, [('Fridge: warranty ends', item().coverageEnd!)]);
    expect(shared, isEmpty);
  });

  test('with no calendar app an .ics file is shared', () async {
    await useCase(_Gateway(false))(
      item(),
      title: 'Fridge: warranty ends',
      defaultOffsets: const [30, 7, 0],
    );
    final (ics, name, mimeType) = shared.single;
    expect(name, 'warranty.ics');
    expect(mimeType, 'text/calendar');
    expect(ics, contains('SUMMARY:Fridge: warranty ends'));
    expect(ics, contains('TRIGGER:-P30D'));
  });

  test('the item\'s own reminder days win over the settings', () async {
    await useCase(_Gateway(false))(
      item(offsets: const [14, 3]),
      title: 'Fridge',
      defaultOffsets: const [30, 7, 0],
    );
    expect(shared.single.$1, contains('TRIGGER:-P14D'));
  });

  test('an item without cover adds nothing', () async {
    final gateway = _Gateway(false);
    await useCase(gateway)(
      item(covered: false),
      title: 'Fridge',
      defaultOffsets: const [30],
    );
    expect(gateway.events, isEmpty);
    expect(shared, isEmpty);
  });
}
