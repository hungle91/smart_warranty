import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/backup/application/backup_digest.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';

BackupData _data(Map<String, List<String>> tables, {int schema = 10}) =>
    BackupData(schemaVersion: schema, tables: tables, files: const []);

Future<String> _digest(
  BackupData data, {
  bool thumbnailsOnly = false,
  String keyMark = 'k1',
}) => backupDigest(data, thumbnailsOnly: thumbnailsOnly, keyMark: keyMark);

void main() {
  final base = _data({
    'items': ['{"id":"a"}', '{"id":"b"}'],
    'rooms': ['{"id":"r"}'],
  });

  test('the same data gives the same digest, in any order', () async {
    final shuffled = _data({
      'rooms': ['{"id":"r"}'],
      'items': ['{"id":"b"}', '{"id":"a"}'],
    });

    expect(await _digest(base), hasLength(64));
    expect(await _digest(shuffled), await _digest(base));
  });

  test('any change to the data gives another', () async {
    final others = [
      _data({
        'items': ['{"id":"a"}', '{"id":"b","name":"x"}'],
        'rooms': ['{"id":"r"}'],
      }),
      _data({
        'items': ['{"id":"a"}'],
        'rooms': ['{"id":"r"}'],
      }),
      // The same line under another table is not the same data.
      _data({
        'items': ['{"id":"a"}', '{"id":"b"}', '{"id":"r"}'],
        'rooms': <String>[],
      }),
      _data({
        'items': ['{"id":"a"}', '{"id":"b"}'],
        'rooms': ['{"id":"r"}'],
      }, schema: 11),
    ];

    final digests = {await _digest(base)};
    for (final other in others) {
      digests.add(await _digest(other));
    }
    expect(digests, hasLength(others.length + 1));
  });

  test('so do other options and another key', () async {
    expect(
      await _digest(base, thumbnailsOnly: true),
      isNot(await _digest(base)),
    );
    expect(await _digest(base, keyMark: 'k2'), isNot(await _digest(base)));
  });
}
