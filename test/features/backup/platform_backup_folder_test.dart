import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/data/platform_backup_folder.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';

const _channel = MethodChannel('com.xocami.smart_warranty/backup_folder');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const folder = PlatformBackupFolder();
  final calls = <MethodCall>[];

  void native(Future<Object?> Function(MethodCall) handler) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_channel, (call) {
      calls.add(call);
      return handler(call);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  }

  setUp(calls.clear);

  test('pick reads the folder the platform answers', () async {
    native(
      (_) async => {
        'token': 'content://tree/1',
        'name': 'Backups',
        'place': 'removable',
        'provider': 'com.android.externalstorage.documents',
      },
    );

    final picked = (await folder.pick() as Ok<BackupFolderInfo?>).value!;

    expect(picked.token, 'content://tree/1');
    expect(picked.name, 'Backups');
    expect(picked.place, BackupPlace.removable);
    expect(picked.provider, 'com.android.externalstorage.documents');
  });

  test('pick answers no folder when the user backs out', () async {
    native((_) async => null);

    expect((await folder.pick() as Ok<BackupFolderInfo?>).value, isNull);
  });

  test('a place the app does not know counts as the phone itself', () async {
    native((_) async => {'token': 't', 'name': 'n', 'place': 'elsewhere'});

    final described = await folder.describe('t') as Ok<BackupFolderInfo>;

    expect(described.value.place, BackupPlace.device);
    expect(described.value.provider, '');
  });

  test('copyIn names the file and reads back what was written', () async {
    native(
      (_) async => {'name': 'a.swbackup', 'bytes': 2048, 'modified': 1000},
    );

    final copied = await folder.copyIn(
      't',
      File('/tmp/a'),
      'a.swbackup',
    ) as Ok<BackupFolderFile>;

    expect(calls.single.method, 'copyIn');
    expect(calls.single.arguments, {
      'token': 't',
      'source': '/tmp/a',
      'name': 'a.swbackup',
    });
    expect(copied.value.name, 'a.swbackup');
    expect(copied.value.bytes, 2048);
    expect(copied.value.modifiedAt, DateTime.fromMillisecondsSinceEpoch(1000));
  });

  test('list keeps files whose size the folder does not tell', () async {
    native(
      (_) async => [
        {'name': 'a', 'bytes': 1, 'modified': null},
        {'name': 'b', 'bytes': null, 'modified': null},
      ],
    );

    final files = (await folder.list('t') as Ok<List<BackupFolderFile>>).value;

    expect([for (final f in files) f.name], ['a', 'b']);
    expect(files.last.bytes, isNull);
    expect(files.last.modifiedAt, isNull);
  });

  test('deleting a file that is not there is fine', () async {
    native((_) async => false);

    expect(await folder.delete('t', 'gone'), isA<Ok<void>>());
    expect(calls.single.arguments, {'token': 't', 'name': 'gone'});
  });

  test('each error code becomes its failure', () async {
    for (final (code, matcher) in [
      ('no_access', isA<PermissionDeniedFailure>()),
      ('not_found', isA<NotFoundFailure>()),
      ('no_space', isA<StorageFullFailure>()),
      ('failed', isA<UnknownFailure>()),
    ]) {
      native((_) async => throw PlatformException(code: code, message: 'why'));

      final listed = await folder.list('t') as Err<List<BackupFolderFile>>;

      expect(listed.failure, matcher, reason: code);
      expect(listed.failure.message, 'why');
    }
  });

  test('without the plugin every call fails and release stays quiet', () async {
    expect(
      (await folder.pick() as Err<BackupFolderInfo?>).failure,
      isA<UnknownFailure>(),
    );
    await folder.release('t');
  });

  test(
    'an answer that breaks the contract is a failure, not a crash',
    () async {
      native((_) async => null);

      expect(await folder.describe('t'), isA<Err<BackupFolderInfo>>());
    },
  );
}
