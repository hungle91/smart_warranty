import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';

const _folder = BackupFolderInfo(
  token: 'content://tree/1',
  name: 'Backups',
  place: BackupPlace.removable,
);
const _on = AutoBackupConfig(
  enabled: true,
  folder: _folder,
  installTag: 'k3x9',
);

BackupFolderFile _file(String name, [int? bytes = 100]) =>
    BackupFolderFile(name: name, bytes: bytes);

void main() {
  group('config', () {
    test('nothing kept means off, with the defaults', () {
      final config = AutoBackupConfig.fromMap(const {});

      expect(config.enabled, isFalse);
      expect(config.folder, isNull);
      expect(config.frequency, AutoBackupFrequency.daily);
      expect(config.keep, 3);
      expect(config.thumbnailsOnly, isFalse);
      expect(config.installTag, '');
      expect(config.paused, isFalse);
    });

    test('what is written reads back the same', () {
      const config = AutoBackupConfig(
        enabled: true,
        folder: _folder,
        frequency: AutoBackupFrequency.weekly,
        keep: 10,
        thumbnailsOnly: true,
        installTag: 'k3x9',
        paused: true,
      );

      final back = AutoBackupConfig.fromMap(config.toMap());

      expect(back.enabled, isTrue);
      expect(back.folder!.token, 'content://tree/1');
      expect(back.folder!.name, 'Backups');
      expect(back.folder!.place, BackupPlace.removable);
      expect(back.frequency, AutoBackupFrequency.weekly);
      expect(back.keep, 10);
      expect(back.thumbnailsOnly, isTrue);
      expect(back.installTag, 'k3x9');
      expect(back.paused, isTrue);
      expect(
        AutoBackupConfig.fromMap(const AutoBackupConfig().toMap()).folder,
        isNull,
      );
    });

    test('values nobody offers fall back to the careful ones', () {
      final config = AutoBackupConfig.fromMap(const {
        AutoBackupConfig.folderTokenKey: 't',
        AutoBackupConfig.folderPlaceKey: 'the moon',
        AutoBackupConfig.frequencyKey: 'hourly',
        AutoBackupConfig.keepKey: '4',
      });

      expect(config.folder!.place, BackupPlace.device);
      expect(config.frequency, AutoBackupFrequency.daily);
      expect(config.keep, 3);
    });

    test('none of it travels in a backup', () {
      final keys = {
        ...const AutoBackupConfig().toMap().keys,
        ...const AutoBackupState().toMap().keys,
      };

      expect(keys.every((k) => k.startsWith('auto_backup_')), isTrue);
      expect(keys.intersection(backupSettingKeys.toSet()), isEmpty);
    });
  });

  group('state', () {
    final t0 = DateTime.utc(2026, 12, 25, 10);

    test('what is written reads back the same', () {
      final state = const AutoBackupState()
          .succeeded(at: t0, digest: 'abc', bytes: 1234, versions: 2)
          .failed(
            at: t0.add(const Duration(days: 1)),
            problem: AutoBackupProblem.folderLost,
            detail: 'access taken away',
          );

      final back = AutoBackupState.fromMap(state.toMap());

      expect(back.lastSuccessAt, t0);
      expect(back.lastDigest, 'abc');
      expect(back.lastBytes, 1234);
      expect(back.versions, 2);
      expect(back.failingSince, t0.add(const Duration(days: 1)));
      expect(back.problem, AutoBackupProblem.folderLost);
      expect(back.detail, 'access taken away');
    });

    test('nothing kept is a state with no backup and no failure', () {
      final state = AutoBackupState.fromMap(const {});

      expect(state.lastSuccessAt, isNull);
      expect(state.failingSince, isNull);
      expect(state.problem, isNull);
      expect(state.alertAt, isNull);
    });

    test('a problem with no failure time is no problem', () {
      final state = AutoBackupState.fromMap(const {
        AutoBackupState.problemKey: 'keyLost',
        AutoBackupState.detailKey: 'stale',
      });

      expect(state.problem, isNull);
      expect(state.detail, '');
    });

    test('an unknown problem counts as one that may pass', () {
      final state = AutoBackupState.fromMap({
        AutoBackupState.failingSinceKey: t0.toIso8601String(),
        AutoBackupState.problemKey: 'something new',
      });

      expect(state.problem, AutoBackupProblem.temporary);
    });

    test('failures keep the time of the first one', () {
      final later = t0.add(const Duration(hours: 30));
      final state = const AutoBackupState()
          .failed(at: t0, problem: AutoBackupProblem.temporary, detail: 'a')
          .failed(at: later, problem: AutoBackupProblem.keyLost, detail: 'b');

      expect(state.failingSince, t0);
      expect(state.problem, AutoBackupProblem.keyLost);
      expect(state.detail, 'b');
    });

    test('a success ends the failures', () {
      final state = const AutoBackupState()
          .failed(at: t0, problem: AutoBackupProblem.folderLost)
          .succeeded(at: t0, digest: 'd', bytes: 9, versions: 1);

      expect(state.failingSince, isNull);
      expect(state.problem, isNull);
      expect(state.alertAt, isNull);
      expect(state.lastDigest, 'd');
    });

    test('failures can end without a new backup', () {
      final state = const AutoBackupState()
          .succeeded(at: t0, digest: 'd', bytes: 9, versions: 2)
          .failed(at: t0, problem: AutoBackupProblem.temporary, detail: 'x')
          .recovered();

      expect(state.failingSince, isNull);
      expect(state.problem, isNull);
      expect(state.detail, '');
      expect(
        (
          state.lastSuccessAt,
          state.lastDigest,
          state.lastBytes,
          state.versions,
        ),
        (t0, 'd', 9, 2),
      );
    });

    test('a failure keeps what the last success left', () {
      final state = const AutoBackupState()
          .succeeded(at: t0, digest: 'd', bytes: 9, versions: 3)
          .failed(at: t0, problem: AutoBackupProblem.temporary);

      expect(state.lastSuccessAt, t0);
      expect(state.lastDigest, 'd');
      expect(state.lastBytes, 9);
      expect(state.versions, 3);
    });
  });

  group('when to tell the user', () {
    final t0 = DateTime.utc(2026, 12, 25, 10);

    test('at once when they have to act', () {
      for (final problem in [
        AutoBackupProblem.folderLost,
        AutoBackupProblem.keyLost,
      ]) {
        final state = const AutoBackupState().failed(at: t0, problem: problem);

        expect(problem.needsAction, isTrue);
        expect(state.alertAt, t0);
      }
    });

    test('after three days when it may pass', () {
      final state = const AutoBackupState().failed(
        at: t0,
        problem: AutoBackupProblem.temporary,
      );

      expect(AutoBackupProblem.temporary.needsAction, isFalse);
      expect(state.alertAt, t0.add(const Duration(days: 3)));
    });

    test('at the same moment for as long as the failures go on', () {
      final first = const AutoBackupState().failed(
        at: t0,
        problem: AutoBackupProblem.temporary,
      );
      final later = first.failed(
        at: t0.add(const Duration(days: 9)),
        problem: AutoBackupProblem.temporary,
        detail: 'still down',
      );

      expect(later.alertAt, first.alertAt);
    });

    test('a failure that turns out to need them is told at once', () {
      final state = const AutoBackupState()
          .failed(at: t0, problem: AutoBackupProblem.temporary)
          .failed(
            at: t0.add(const Duration(days: 1)),
            problem: AutoBackupProblem.folderLost,
          );

      expect(state.alertAt, t0);
    });
  });

  group('due', () {
    bool due(DateTime now, DateTime? last, AutoBackupFrequency frequency) =>
        autoBackupDue(now: now, lastSuccessAt: last, frequency: frequency);

    test('with no backup yet', () {
      expect(
        due(DateTime(2026, 12, 25), null, AutoBackupFrequency.weekly),
        isTrue,
      );
    });

    test('daily goes by the calendar day, not by 24 hours', () {
      final last = DateTime(2026, 12, 25, 23, 50);

      expect(
        due(DateTime(2026, 12, 25, 23, 59), last, AutoBackupFrequency.daily),
        isFalse,
      );
      expect(
        due(DateTime(2026, 12, 26, 0, 5), last, AutoBackupFrequency.daily),
        isTrue,
      );
    });

    test('weekly waits seven calendar days', () {
      final last = DateTime(2026, 12, 25, 9);

      expect(
        due(DateTime(2026, 12, 31, 23), last, AutoBackupFrequency.weekly),
        isFalse,
      );
      expect(
        due(DateTime(2027, 1, 1, 0, 1), last, AutoBackupFrequency.weekly),
        isTrue,
      );
    });

    test('a last backup in the future is a clock set back, so it is due', () {
      expect(
        due(
          DateTime(2026, 12, 25),
          DateTime(2031, 1, 1),
          AutoBackupFrequency.weekly,
        ),
        isTrue,
      );
    });

    test('the time is read where the phone is', () {
      final last = DateTime(2026, 12, 25, 12).toUtc();

      expect(
        due(DateTime(2026, 12, 25, 22), last, AutoBackupFrequency.daily),
        isFalse,
      );
      expect(
        due(DateTime(2026, 12, 26, 1), last, AutoBackupFrequency.daily),
        isTrue,
      );
    });
  });

  group('whether a run goes on to read the data', () {
    final now = DateTime(2026, 12, 25, 10);
    final today = const AutoBackupState().succeeded(
      at: DateTime(2026, 12, 25, 8),
      digest: 'd',
      bytes: 1,
      versions: 1,
    );

    test('not when it is off', () {
      expect(
        autoBackupSkip(const AutoBackupConfig(), const AutoBackupState(), now),
        AutoBackupSkip.off,
      );
    });

    test('not while it is paused, even when asked for', () {
      const paused = AutoBackupConfig(
        enabled: true,
        folder: _folder,
        installTag: 'k3x9',
        paused: true,
      );

      expect(
        autoBackupSkip(paused, const AutoBackupState(), now, asked: true),
        AutoBackupSkip.paused,
      );
    });

    test('not without a folder or without the install tag', () {
      const noFolder = AutoBackupConfig(enabled: true, installTag: 'k3x9');
      const noTag = AutoBackupConfig(enabled: true, folder: _folder);

      for (final config in [noFolder, noTag]) {
        expect(
          autoBackupSkip(config, const AutoBackupState(), now, asked: true),
          AutoBackupSkip.noFolder,
        );
      }
    });

    test('not twice a day, unless asked for', () {
      expect(autoBackupSkip(_on, today, now), AutoBackupSkip.notDue);
      expect(autoBackupSkip(_on, today, now, asked: true), isNull);
    });

    test('when it is due', () {
      expect(autoBackupSkip(_on, const AutoBackupState(), now), isNull);
      expect(
        autoBackupSkip(_on, today, now.add(const Duration(days: 1))),
        isNull,
      );
    });
  });

  group('file names', () {
    test('carry the install and the local time, and sort by age', () {
      final names = [
        autoBackupFileName('k3x9', DateTime(2026, 12, 25, 9, 5, 7)),
        autoBackupFileName('k3x9', DateTime(2026, 12, 25, 10)),
        autoBackupFileName('k3x9', DateTime(2027, 1, 2, 0, 0, 1)),
      ];

      expect(names.first, 'SmartWarranty-auto-k3x9-20261225-090507.swbackup');
      expect([...names]..sort(), names);
    });

    test('an install tag is four plain characters', () {
      final tags = {for (var i = 0; i < 50; i++) newInstallTag(Random(i))};

      expect(tags.length, greaterThan(40));
      for (final tag in tags) {
        expect(tag, matches(RegExp(r'^[a-z0-9]{4}$')));
      }
    });
  });

  group('what to remove from the folder', () {
    String mine(int day) => autoBackupFileName('k3x9', DateTime(2026, 12, day));

    test('its own backups beyond the newest kept, oldest first', () {
      final sweep = autoBackupSweep(
        [
          for (final day in [3, 1, 5, 2, 4]) _file(mine(day)),
        ],
        installTag: 'k3x9',
        keep: 3,
      );

      expect(sweep.old, [mine(1), mine(2)]);
      expect(sweep.leftovers, isEmpty);
      expect(sweep.kept, 3);
    });

    test('nothing while there are no more than it keeps', () {
      final sweep = autoBackupSweep(
        [_file(mine(1)), _file(mine(2))],
        installTag: 'k3x9',
        keep: 2,
      );

      expect(sweep.old, isEmpty);
    });

    test('never what something else wrote', () {
      final others = [
        _file('SmartWarranty-20261201-101500-123456.swbackup'),
        _file(autoBackupFileName('zz00', DateTime(2026, 11, 1))),
        _file('${autoBackupFileName('zz00', DateTime(2026, 11, 2))}.part'),
        _file('SmartWarranty-auto-k3x9-notes.txt'),
        _file('SmartWarranty-auto-k3x9-20261201-101500.swbackup (1)'),
        _file('holiday.jpg'),
      ];

      final sweep = autoBackupSweep(
        [...others, for (var day = 1; day <= 4; day++) _file(mine(day))],
        installTag: 'k3x9',
        keep: 2,
      );

      expect(sweep.old, [mine(1), mine(2)]);
      expect(sweep.leftovers, isEmpty);
    });

    test('what an interrupted run left behind', () {
      final sweep = autoBackupSweep(
        [
          _file(mine(1)),
          _file('${mine(2)}.part', 40),
          _file(mine(3), 0),
          _file(mine(4), null),
        ],
        installTag: 'k3x9',
        keep: 5,
      );

      expect(sweep.old, isEmpty);
      expect(sweep.leftovers, ['${mine(2)}.part', mine(3)]);
    });

    test('an empty file does not push a real backup out', () {
      final sweep = autoBackupSweep(
        [_file(mine(1)), _file(mine(2)), _file(mine(3), 0)],
        installTag: 'k3x9',
        keep: 2,
      );

      expect(sweep.old, isEmpty);
      expect(sweep.leftovers, [mine(3)]);
      expect(sweep.kept, 2);
    });

    test('the newest is never named, whatever it is told to keep', () {
      for (final keep in [0, -3]) {
        final sweep = autoBackupSweep(
          [_file(mine(1)), _file(mine(2))],
          installTag: 'k3x9',
          keep: keep,
        );

        expect(sweep.old, [mine(1)]);
      }
    });
  });

  test('a copy is whole only under its name and with every byte', () {
    const name = 'SmartWarranty-auto-k3x9-20261225-100000.swbackup';

    expect(autoBackupIsWhole(_file(name, 500), name: name, bytes: 500), isTrue);
    expect(autoBackupIsWhole(_file(name, 0), name: name, bytes: 500), isFalse);
    expect(
      autoBackupIsWhole(_file(name, null), name: name, bytes: 500),
      isFalse,
    );
    expect(
      autoBackupIsWhole(_file('$name (1)', 500), name: name, bytes: 500),
      isFalse,
    );
  });

  test('a lost folder needs the user, anything else may pass', () {
    expect(
      folderProblemOf(const PermissionDeniedFailure()),
      AutoBackupProblem.folderLost,
    );
    expect(
      folderProblemOf(const NotFoundFailure()),
      AutoBackupProblem.folderLost,
    );
    for (final failure in const [
      StorageFullFailure(),
      UnknownFailure(),
      CryptoFailure(),
    ]) {
      expect(folderProblemOf(failure), AutoBackupProblem.temporary);
    }
  });

  test('a key that is gone needs the user, a silent keystore may pass', () {
    expect(keyProblemOf(const KeyMissingFailure()), AutoBackupProblem.keyLost);
    expect(keyProblemOf(const CryptoFailure()), AutoBackupProblem.temporary);
  });

  test('a backup on the phone itself does not quiet the reminders', () {
    expect(countsAsBackup(BackupPlace.device), isFalse);
    expect(countsAsBackup(BackupPlace.removable), isTrue);
    expect(countsAsBackup(BackupPlace.app), isTrue);
  });

  test('a changed config keeps what was not named', () {
    final changed = _on.copyWith(keep: 5, paused: true);

    expect((changed.keep, changed.paused), (5, true));
    expect(changed.toMap(), {
      ..._on.toMap(),
      'auto_backup_keep': '5',
      'auto_backup_paused': 'true',
    });

    const other = BackupFolderInfo(
      token: 'content://tree/2',
      name: 'Card',
      place: BackupPlace.removable,
    );
    final moved = _on.copyWith(
      enabled: false,
      folder: other,
      frequency: AutoBackupFrequency.weekly,
      thumbnailsOnly: true,
      installTag: 'zzzz',
    );
    expect(moved.folder!.token, other.token);
    expect(
      (moved.enabled, moved.frequency, moved.thumbnailsOnly, moved.installTag),
      (false, AutoBackupFrequency.weekly, true, 'zzzz'),
    );
  });

  group('what stands in the way of the next backup', () {
    final now = DateTime.utc(2026, 12, 25, 10);
    AutoBackupState failing(AutoBackupProblem problem, {int daysAgo = 0}) =>
        const AutoBackupState().failed(
          at: now.subtract(Duration(days: daysAgo)),
          problem: problem,
        );
    AutoBackupHalt? halt(
      AutoBackupConfig config,
      AutoBackupState state, {
      bool allowed = true,
    }) => autoBackupHalt(config, state, now, allowed: allowed);

    test('nothing while they are off or run well', () {
      expect(
        halt(
          const AutoBackupConfig(paused: true),
          failing(AutoBackupProblem.folderLost),
          allowed: false,
        ),
        isNull,
      );
      expect(halt(_on, const AutoBackupState()), isNull);
    });

    test('a pause comes before an ended Premium and before a failure', () {
      final paused = _on.copyWith(paused: true);
      final lost = failing(AutoBackupProblem.folderLost);

      expect(halt(paused, lost, allowed: false), AutoBackupHalt.paused);
      expect(halt(_on, lost, allowed: false), AutoBackupHalt.noPremium);
      expect(halt(_on, lost), AutoBackupHalt.folderLost);
    });

    test('what needs the user counts at once', () {
      expect(
        halt(_on, failing(AutoBackupProblem.folderLost)),
        AutoBackupHalt.folderLost,
      );
      expect(
        halt(_on, failing(AutoBackupProblem.keyLost)),
        AutoBackupHalt.keyLost,
      );
    });

    test('what may pass counts only once it has lasted', () {
      final days = autoBackupAlertAfter.inDays;

      expect(
        halt(_on, failing(AutoBackupProblem.temporary, daysAgo: days - 1)),
        isNull,
      );
      expect(
        halt(_on, failing(AutoBackupProblem.temporary, daysAgo: days)),
        AutoBackupHalt.failing,
      );
    });
  });
}
