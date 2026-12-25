import 'package:workmanager/workmanager.dart';

import '../domain/auto_backup.dart';

const autoBackupTaskName = 'smart_warranty.auto_backup';

/// Long enough that a trip to the camera or the share sheet, which also
/// leaves the app, does not start a backup in the middle of an edit. The
/// system adds its own delay on top (about 14 minutes on a stock Android 17
/// emulator), so this is the earliest moment, not the moment.
const autoBackupDelay = Duration(minutes: 10);

class WorkmanagerAutoBackupTrigger implements AutoBackupTrigger {
  const WorkmanagerAutoBackupTrigger({this.delay = autoBackupDelay});

  final Duration delay;

  /// `keep`, not `replace`: replacing would stop a backup that is running.
  @override
  Future<void> request() => Workmanager().registerOneOffTask(
    autoBackupTaskName,
    autoBackupTaskName,
    initialDelay: delay,
    constraints: Constraints(requiresBatteryNotLow: true),
    existingWorkPolicy: ExistingWorkPolicy.keep,
  );

  @override
  Future<void> cancel() => Workmanager().cancelByUniqueName(autoBackupTaskName);
}
