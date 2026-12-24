import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/backup/application/backup_row_validator.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';

const _id = '0b5c3a52-8c1e-4f7e-9d3a-2a1b6c7d8e9f';

Map<String, dynamic> _item([Map<String, dynamic> extra = const {}]) => {
  'id': _id,
  'name': 'Washer',
  'remindersEnabled': true,
  'createdAt': 1,
  'updatedAt': 1,
  'rev': 0,
  'searchKey': '',
  'nameKey': '',
  ...extra,
};

Map<String, dynamic> _reminder([Map<String, dynamic> extra = const {}]) => {
  'id': 'warranty:$_id:30',
  'itemId': _id,
  'type': 'WARRANTY_AUTO',
  'title': '',
  'dueDate': toEpochDay(DateTime.utc(2026, 6, 1)),
  'timeOfDay': 540,
  'repeatDays': 0,
  'status': 'OPEN',
  'notificationId': 12345,
  'createdAt': 1,
  'updatedAt': 1,
  ...extra,
};

List<Map<String, dynamic>> _distinct(
  List<Map<String, dynamic>> rows,
  Object sameId,
  String Function(int) idAt,
) => [
  for (final (i, r) in rows.indexed)
    if (r['id'] == sameId) {...r, 'id': idAt(i)} else r,
];

String _uuidAt(int i) =>
    '0b5c3a52-8c1e-4f7e-9d3a-${i.toString().padLeft(12, '0')}';

void main() {
  test('a sound item stays and one whose offsets do not parse is dropped', () {
    final result = dropDamagedRows({
      'items': [
        _item(),
        _item({'reminderOffsetsOverride': 'x'}),
      ],
    });
    expect(result.tables['items'], [_item()]);
    expect(result.damaged, 1);
  });

  test('items with a day or time outside the years 0000..9999 are dropped', () {
    int day(int y, int m, int d) => toEpochDay(DateTime.utc(y, m, d));
    int ms(int y, int m, int d) => DateTime.utc(y, m, d).millisecondsSinceEpoch;
    final kept = [
      _item({'purchaseDate': day(0, 1, 1)}),
      _item({'warrantyEnd': day(9999, 12, 31)}),
      _item({'purchaseDate': day(9999, 12, 31), 'warrantyMonths': 600}),
      _item({'createdAt': ms(0, 1, 1), 'updatedAt': ms(9999, 12, 31)}),
    ];
    final dropped = [
      _item({'purchaseDate': day(-1, 12, 31)}),
      _item({'warrantyEnd': day(10000, 1, 1)}),
      _item({'purchaseDate': 1000000000}),
      _item({'createdAt': 9000000000000000}),
      _item({'updatedAt': ms(10000, 1, 1)}),
      _item({'deletedAt': ms(-1, 12, 31)}),
      _item({'createdAt': 1.5}),
    ];
    final rows = _distinct([...kept, ...dropped], _id, _uuidAt);
    final result = dropDamagedRows({'items': rows});
    expect(result.tables['items'], rows.take(kept.length));
    expect(result.damaged, dropped.length);
  });

  test('items that break the item rules or a table check are dropped, '
      'but a purchase after this phone\'s today stays', () {
    final day2020 = toEpochDay(DateTime.utc(2020));
    final kept = [
      _item({'purchaseDate': toEpochDay(DateTime.utc(2190))}),
      _item({'name': ' ${'a' * 158} '}),
      _item({
        'priceMinor': 1000,
        'currency': 'VND',
        'purchaseDate': day2020,
        'warrantyMonths': 600,
        'serial': 'S' * 64,
        'notes': 'n' * 2000,
      }),
    ];
    final dropped = [
      _item({'id': 'i1'}),
      _item({'name': ''}),
      _item({'name': '   '}),
      _item({'name': ' ${'a' * 159} '}),
      _item({'name': '\u0000Washer'}),
      _item({'priceMinor': 1000, 'currency': 'usd'}),
      _item({'priceMinor': -1, 'currency': 'VND'}),
      _item({'purchaseDate': day2020, 'warrantyMonths': 601}),
      _item({'warrantyMonths': 12}),
      _item({'purchaseDate': day2020, 'warrantyEnd': day2020 - 1}),
      _item({'serial': 'S' * 65}),
      _item({'invoiceNo': 'I' * 65}),
      _item({'notes': 'n' * 2001}),
      _item({'serial': 42}),
    ];
    final rows = _distinct([...kept, ...dropped], _id, _uuidAt);
    final result = dropDamagedRows({'items': rows});
    expect(result.tables['items'], rows.take(kept.length));
    expect(result.damaged, dropped.length);
  });

  test('reminders of an unknown kind or with values out of range are '
      'dropped', () {
    final kept = [
      _reminder(),
      _reminder({
        'id': _id,
        'itemId': null,
        'type': 'CUSTOM',
        'title': 'Descale',
        'timeOfDay': 1439,
        'repeatDays': 36500,
        'status': 'DONE',
        'snoozedUntil': toEpochDay(DateTime.utc(2026, 6, 3)),
        'lastNotifiedOn': toEpochDay(DateTime.utc(2026, 6, 1)),
        'notificationId': 2147483647,
      }),
    ];
    final dropped = [
      _reminder({'type': 'SOMETHING'}),
      _reminder({'status': 'LATER'}),
      _reminder({'dueDate': 100000000}),
      _reminder({'snoozedUntil': toEpochDay(DateTime.utc(10000))}),
      _reminder({'lastNotifiedOn': toEpochDay(DateTime.utc(-1))}),
      _reminder({'createdAt': 9000000000000000}),
      _reminder({'timeOfDay': 1440}),
      _reminder({'timeOfDay': -1}),
      _reminder({'repeatDays': -1}),
      _reminder({'repeatDays': 36501}),
      _reminder({'notificationId': 2147483648}),
      _reminder({'title': 5}),
    ];
    final result = dropDamagedRows({
      'reminders': [...kept, ...dropped],
    });
    expect(result.tables['reminders'], kept);
    expect(result.damaged, dropped.length);
  });

  test('attachments with times out of range or wrong types are dropped; '
      'an unknown kind stays', () {
    // As a backup writes it: no blobPath or thumbPath.
    Map<String, dynamic> attachment([Map<String, dynamic> extra = const {}]) =>
        {
          'id': 'a1',
          'itemId': _id,
          'kind': 'PHOTO',
          'mimeType': 'image/jpeg',
          'fileName': 'a.jpg',
          'sizeBytes': 10,
          'sha256': 'abc',
          'source': 'GALLERY',
          'createdAt': 1,
          'rev': 0,
          ...extra,
        };
    final kept = [
      attachment(),
      attachment({'kind': 'HOLOGRAM'}),
    ];
    final dropped = [
      attachment({'createdAt': 9000000000000000}),
      attachment({'deletedAt': -62167219200001}),
      attachment({'id': 5}),
      attachment({'itemId': null}),
    ];
    final rows = _distinct([...kept, ...dropped], 'a1', (i) => 'a$i');
    final result = dropDamagedRows({'attachments': rows});
    expect(result.tables['attachments'], rows.take(kept.length));
    expect(result.damaged, dropped.length);
  });

  test('members need a name of 1 to 40 characters, without NUL', () {
    Map<String, dynamic> member(Object? name) => {
      'id': 'm1',
      'name': name,
      'createdAt': 1,
    };
    final result = dropDamagedRows({
      'household_members': [
        member('Mum'),
        member('m' * 40),
        member(''),
        member('m' * 41),
        member('Mum\u0000'),
        member(null),
      ],
    });
    expect(result.tables['household_members'], [
      member('Mum'),
      member('m' * 40),
    ]);
    expect(result.damaged, 4);
  });

  test('coverages that would break the table are dropped', () {
    Map<String, dynamic> coverage([Map<String, dynamic> extra = const {}]) => {
      'id': _uuidAt(1),
      'itemId': _id,
      'kind': 'EXTENDED_WARRANTY',
      'startDate': 10,
      'endDate': 20,
      'createdAt': 1,
      'updatedAt': 1,
      'rev': 0,
      ...extra,
    };
    final kept = [
      coverage(),
      coverage({'id': _uuidAt(2), 'kind': 'SOMETHING_NEWER', 'endDate': 10}),
    ];
    final result = dropDamagedRows({
      'coverages': [
        ...kept,
        coverage({'label': 'same id again'}),
        coverage({'id': 'not-a-uuid'}),
        coverage({'id': _uuidAt(3), 'endDate': 9}),
        coverage({'id': _uuidAt(4), 'kind': ''}),
        coverage({'id': _uuidAt(5), 'startDate': 'soon'}),
        coverage({'id': _uuidAt(6), 'endDate': 99999999}),
        coverage({'id': _uuidAt(7), 'costMinor': -1}),
      ],
    });
    expect(result.tables['coverages'], kept);
    expect(result.damaged, 7);
  });

  test('service events that would break the table are dropped', () {
    Map<String, dynamic> event([Map<String, dynamic> extra = const {}]) => {
      'id': _uuidAt(1),
      'itemId': _id,
      'type': 'CLAIM',
      'eventDate': 20000,
      'status': 'DRAFT',
      'description': 'Màn hình sọc',
      'reference': null,
      'followUpReminderId': null,
      'createdAt': 1,
      'updatedAt': 1,
      'deletedAt': null,
      'rev': 0,
      ...extra,
    };
    final kept = [
      event(),
      event({'id': _uuidAt(2), 'type': 'REPAIR', 'status': null}),
      event({'id': _uuidAt(3), 'status': 'SOMETHING_NEWER'}),
      event({
        'id': _uuidAt(9),
        'type': 'REPAIR',
        'status': null,
        'provider': 'Tiệm Ba',
        'costMinor': 350000,
        'currency': 'VND',
        'repairWarrantyEnd': 20090,
      }),
    ];
    final result = dropDamagedRows({
      'service_events': [
        ...kept,
        event({'reference': 'same id again'}),
        event({'id': 'not-a-uuid'}),
        event({'id': _uuidAt(4), 'type': ''}),
        event({'id': _uuidAt(5), 'eventDate': 'soon'}),
        event({'id': _uuidAt(6), 'eventDate': 99999999}),
        event({'id': _uuidAt(7), 'description': 7}),
        event({'id': _uuidAt(8), 'itemId': null}),
        event({'id': _uuidAt(10), 'provider': 7}),
        event({'id': _uuidAt(11), 'costMinor': -1}),
        event({'id': _uuidAt(12), 'costMinor': 1000000000001}),
        event({'id': _uuidAt(13), 'repairWarrantyEnd': 99999999}),
      ],
    });
    expect(result.tables['service_events'], kept);
    expect(result.damaged, 11);
  });

  test('of rows sharing a key the first sound one stays', () {
    final result = dropDamagedRows({
      'items': [
        _item({'name': ''}),
        _item({'name': 'A'}),
        _item({'name': 'B'}),
      ],
      'reminders': [
        _reminder(),
        _reminder({'title': 'again'}),
      ],
      'settings': [
        {'key': 'k', 'value': '1'},
        {'key': 'k', 'value': '2'},
        {'key': 'j', 'value': '3'},
      ],
    });
    expect(result.tables['items'], [
      _item({'name': 'A'}),
    ]);
    expect(result.tables['reminders'], [_reminder()]);
    expect(result.tables['settings'], [
      {'key': 'k', 'value': '1'},
      {'key': 'j', 'value': '3'},
    ]);
    expect(result.damaged, 4);
  });

  test('other tables pass through untouched', () {
    final tables = {
      'categories': [
        {'id': 'c', 'odd': true},
      ],
      'settings': [
        {'key': 'sort_mode', 'value': 'x'},
      ],
    };
    final result = dropDamagedRows(tables);
    expect(result.tables, tables);
    expect(result.damaged, 0);
  });
}
