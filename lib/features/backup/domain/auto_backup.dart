/// Automatic backups (design section 6.6): the rules, with nothing of the
/// platform in them. Everything kept in settings here belongs to this device;
/// none of its keys is in `backupSettingKeys`, so none goes into a `.swbackup`.
library;

import 'dart:math';

import '../../../core/crypto/backup_key.dart';
import '../../../core/utils/result.dart';
import 'backup_folder.dart';

const autoBackupPrefix = 'SmartWarranty-auto-';
const autoBackupKeepChoices = [2, 3, 5, 10];
const autoBackupDefaultKeep = 3;

/// A failure that may pass by itself is told once it has lasted this long.
const autoBackupAlertAfter = Duration(days: 3);

enum AutoBackupFrequency {
  daily(1),
  weekly(7);

  const AutoBackupFrequency(this.days);

  /// Calendar days from one backup to the next.
  final int days;
}

class AutoBackupConfig {
  const AutoBackupConfig({
    this.enabled = false,
    this.folder,
    this.frequency = AutoBackupFrequency.daily,
    this.keep = autoBackupDefaultKeep,
    this.thumbnailsOnly = false,
    this.installTag = '',
    this.paused = false,
  });

  static const enabledKey = 'auto_backup_enabled';
  static const folderTokenKey = 'auto_backup_folder';
  static const folderNameKey = 'auto_backup_folder_name';
  static const folderPlaceKey = 'auto_backup_folder_place';
  static const frequencyKey = 'auto_backup_frequency';
  static const keepKey = 'auto_backup_keep';
  static const thumbnailsOnlyKey = 'auto_backup_thumbnails_only';
  static const installTagKey = 'auto_backup_install_tag';
  static const pausedKey = 'auto_backup_paused';

  final bool enabled;
  final BackupFolderInfo? folder;
  final AutoBackupFrequency frequency;

  /// How many of its own backups the app leaves in the folder.
  final int keep;

  /// As `BackupOptions.thumbnailsOnly`. The files themselves are always in.
  final bool thumbnailsOnly;

  /// Marks the files this install wrote, so that two devices sharing a folder
  /// never remove each other's backups.
  final String installTag;

  /// Set when a key reset has dropped the attachments: backups made now
  /// would push the ones that still hold them out of the folder. The user
  /// lifts it.
  final bool paused;

  factory AutoBackupConfig.fromMap(Map<String, String> map) {
    final token = map[folderTokenKey] ?? '';
    final keep = int.tryParse(map[keepKey] ?? '');
    return AutoBackupConfig(
      enabled: map[enabledKey] == 'true',
      folder: token.isEmpty
          ? null
          : BackupFolderInfo(
              token: token,
              name: map[folderNameKey] ?? '',
              // An unknown place counts as the phone itself, the careful reading.
              place: BackupPlace.values.firstWhere(
                (p) => p.name == map[folderPlaceKey],
                orElse: () => BackupPlace.device,
              ),
            ),
      frequency: AutoBackupFrequency.values.firstWhere(
        (f) => f.name == map[frequencyKey],
        orElse: () => AutoBackupFrequency.daily,
      ),
      keep: autoBackupKeepChoices.contains(keep)
          ? keep!
          : autoBackupDefaultKeep,
      thumbnailsOnly: map[thumbnailsOnlyKey] == 'true',
      installTag: map[installTagKey] ?? '',
      paused: map[pausedKey] == 'true',
    );
  }

  /// [folder] can be replaced here, never dropped: turning backups off
  /// starts from a new config.
  AutoBackupConfig copyWith({
    bool? enabled,
    BackupFolderInfo? folder,
    AutoBackupFrequency? frequency,
    int? keep,
    bool? thumbnailsOnly,
    String? installTag,
    bool? paused,
  }) => AutoBackupConfig(
    enabled: enabled ?? this.enabled,
    folder: folder ?? this.folder,
    frequency: frequency ?? this.frequency,
    keep: keep ?? this.keep,
    thumbnailsOnly: thumbnailsOnly ?? this.thumbnailsOnly,
    installTag: installTag ?? this.installTag,
    paused: paused ?? this.paused,
  );

  Map<String, String> toMap() => {
    enabledKey: '$enabled',
    folderTokenKey: folder?.token ?? '',
    folderNameKey: folder?.name ?? '',
    folderPlaceKey: folder?.place.name ?? '',
    frequencyKey: frequency.name,
    keepKey: '$keep',
    thumbnailsOnlyKey: '$thumbnailsOnly',
    installTagKey: installTag,
    pausedKey: '$paused',
  };
}

enum AutoBackupProblem {
  /// Access to the folder was taken away, or the folder is gone.
  folderLost,

  /// The key kept on this device cannot be read any more.
  keyLost,

  /// Anything that may pass by itself: a folder that does not answer, no
  /// room, a run the system stopped.
  temporary;

  /// Whether nothing changes until the user does something.
  bool get needsAction => this != temporary;
}

/// What the last runs did.
class AutoBackupState {
  const AutoBackupState({
    this.lastSuccessAt,
    this.lastDigest = '',
    this.lastBytes = 0,
    this.versions = 0,
    this.failingSince,
    this.problem,
    this.detail = '',
  });

  static const lastSuccessAtKey = 'auto_backup_last_success_at';
  static const lastDigestKey = 'auto_backup_last_digest';
  static const lastBytesKey = 'auto_backup_last_bytes';
  static const versionsKey = 'auto_backup_versions';
  static const failingSinceKey = 'auto_backup_failing_since';
  static const problemKey = 'auto_backup_problem';
  static const detailKey = 'auto_backup_problem_detail';

  final DateTime? lastSuccessAt;

  /// Stands for what the last backup held. A run whose data gives the same
  /// one has nothing new to write.
  final String lastDigest;
  final int lastBytes;

  /// Backups of this install in the folder after the last run.
  final int versions;

  /// When the failures began that no success has ended yet.
  final DateTime? failingSince;
  final AutoBackupProblem? problem;

  /// For the diagnostics page. Never shown as it is.
  final String detail;

  factory AutoBackupState.fromMap(Map<String, String> map) {
    final failingSince = DateTime.tryParse(map[failingSinceKey] ?? '');
    return AutoBackupState(
      lastSuccessAt: DateTime.tryParse(map[lastSuccessAtKey] ?? ''),
      lastDigest: map[lastDigestKey] ?? '',
      lastBytes: int.tryParse(map[lastBytesKey] ?? '') ?? 0,
      versions: int.tryParse(map[versionsKey] ?? '') ?? 0,
      failingSince: failingSince,
      problem: failingSince == null
          ? null
          : AutoBackupProblem.values.firstWhere(
              (p) => p.name == map[problemKey],
              orElse: () => AutoBackupProblem.temporary,
            ),
      detail: failingSince == null ? '' : map[detailKey] ?? '',
    );
  }

  Map<String, String> toMap() => {
    lastSuccessAtKey: lastSuccessAt?.toUtc().toIso8601String() ?? '',
    lastDigestKey: lastDigest,
    lastBytesKey: '$lastBytes',
    versionsKey: '$versions',
    failingSinceKey: failingSince?.toUtc().toIso8601String() ?? '',
    problemKey: problem?.name ?? '',
    detailKey: detail,
  };

  /// A backup is in the folder: whatever was failing is over.
  AutoBackupState succeeded({
    required DateTime at,
    required String digest,
    required int bytes,
    required int versions,
  }) => AutoBackupState(
    lastSuccessAt: at,
    lastDigest: digest,
    lastBytes: bytes,
    versions: versions,
  );

  /// The failures that began earlier go on; the first one sets the time.
  AutoBackupState failed({
    required DateTime at,
    required AutoBackupProblem problem,
    String detail = '',
  }) => AutoBackupState(
    lastSuccessAt: lastSuccessAt,
    lastDigest: lastDigest,
    lastBytes: lastBytes,
    versions: versions,
    failingSince: failingSince ?? at,
    problem: problem,
    detail: detail,
  );

  /// The failures are over without a new backup: the last one already holds
  /// everything there is.
  AutoBackupState recovered() => AutoBackupState(
    lastSuccessAt: lastSuccessAt,
    lastDigest: lastDigest,
    lastBytes: lastBytes,
    versions: versions,
  );

  /// From when the user is told of the failures: at once when they have to
  /// act, after [autoBackupAlertAfter] when it may pass. Null while all is
  /// well. It stays the same for as long as the failures and their kind do,
  /// which is what lets a notice be shown once and no more.
  DateTime? get alertAt {
    final since = failingSince;
    if (since == null) return null;
    return problem?.needsAction ?? false
        ? since
        : since.add(autoBackupAlertAfter);
  }
}

/// Why no automatic backup is being made although they are turned on.
enum AutoBackupHalt {
  /// Held back after a key reset, until the user lets them go on.
  paused,

  /// Premium ended, longer ago than backups go on for.
  noPremium,
  folderLost,
  keyLost,

  /// Failures that might have passed by themselves and did not.
  failing,
}

/// What stands in the way of the next backup at [now], the one the user has
/// to deal with first; null when backups are off or run as they should. A
/// failure counts from the moment the user is to be told of it.
AutoBackupHalt? autoBackupHalt(
  AutoBackupConfig config,
  AutoBackupState state,
  DateTime now, {
  required bool allowed,
}) {
  if (!config.enabled) return null;
  if (config.paused) return AutoBackupHalt.paused;
  if (!allowed) return AutoBackupHalt.noPremium;
  final alertAt = state.alertAt;
  if (alertAt == null || now.isBefore(alertAt)) return null;
  return switch (state.problem) {
    AutoBackupProblem.folderLost => AutoBackupHalt.folderLost,
    AutoBackupProblem.keyLost => AutoBackupHalt.keyLost,
    _ => AutoBackupHalt.failing,
  };
}

/// Why a run writes nothing. [busy] is another run, or a backup or restore
/// the user started; [unchanged] is data that the last backup already holds.
enum AutoBackupSkip {
  off,
  paused,
  noFolder,
  notDue,
  noPremium,
  busy,
  unchanged,
}

sealed class AutoBackupOutcome {
  const AutoBackupOutcome();
}

class AutoBackupWritten extends AutoBackupOutcome {
  const AutoBackupWritten({
    required this.name,
    required this.bytes,
    required this.versions,
  });

  final String name;
  final int bytes;
  final int versions;
}

class AutoBackupSkipped extends AutoBackupOutcome {
  const AutoBackupSkipped(this.reason);

  final AutoBackupSkip reason;
}

class AutoBackupFailed extends AutoBackupOutcome {
  const AutoBackupFailed(this.problem, this.failure);

  final AutoBackupProblem problem;
  final AppFailure failure;
}

/// What can be said before the data is read. Null when the run has to read
/// it, to see whether anything changed. [asked] is the user asking for a
/// backup now, which the frequency does not hold back.
AutoBackupSkip? autoBackupSkip(
  AutoBackupConfig config,
  AutoBackupState state,
  DateTime now, {
  bool asked = false,
}) {
  if (!config.enabled) return AutoBackupSkip.off;
  if (config.paused) return AutoBackupSkip.paused;
  if (config.folder == null || config.installTag.isEmpty) {
    return AutoBackupSkip.noFolder;
  }
  final due = autoBackupDue(
    now: now,
    lastSuccessAt: state.lastSuccessAt,
    frequency: config.frequency,
  );
  return asked || due ? null : AutoBackupSkip.notDue;
}

/// At most one backup a day, or a week, by the calendar of where the phone
/// is. A last backup that lies ahead of [now] is a clock that was set back:
/// waiting for that day could mean no backup for years.
bool autoBackupDue({
  required DateTime now,
  required DateTime? lastSuccessAt,
  required AutoBackupFrequency frequency,
}) {
  if (lastSuccessAt == null || now.isBefore(lastSuccessAt)) return true;
  return _day(now) - _day(lastSuccessAt) >= frequency.days;
}

/// Days since the epoch of the local date, free of daylight saving shifts.
int _day(DateTime time) {
  final local = time.toLocal();
  return DateTime.utc(
        local.year,
        local.month,
        local.day,
      ).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

const _tagLetters = 'abcdefghijklmnopqrstuvwxyz0123456789';

String newInstallTag(Random random) => [
  for (var i = 0; i < 4; i++) _tagLetters[random.nextInt(_tagLetters.length)],
].join();

/// The time is in the name, so the names of one install sort by age.
String autoBackupFileName(String installTag, DateTime now) {
  String two(int n) => n.toString().padLeft(2, '0');
  final t = now.toLocal();
  return '$autoBackupPrefix$installTag-'
      '${t.year.toString().padLeft(4, '0')}${two(t.month)}${two(t.day)}-'
      '${two(t.hour)}${two(t.minute)}${two(t.second)}.swbackup';
}

/// Whether the folder holds all of a backup under the name it was given: a
/// folder that does not tell the size cannot confirm it.
bool autoBackupIsWhole(
  BackupFolderFile written, {
  required String name,
  required int bytes,
}) => written.name == name && written.bytes == bytes;

/// What to remove from the folder once a new backup is in it: [old] are this
/// install's backups beyond the newest [keep], and [leftovers] what an
/// interrupted run left behind. Nothing else in the folder is ever named,
/// not a manual backup and not another install's. [kept] counts the backups
/// that stay.
({List<String> old, List<String> leftovers, int kept}) autoBackupSweep(
  List<BackupFolderFile> files, {
  required String installTag,
  required int keep,
}) {
  final own = '$autoBackupPrefix$installTag-';
  final whole = RegExp('^${RegExp.escape(own)}\\d{8}-\\d{6}\\.swbackup\$');
  final backups = <String>[];
  final leftovers = <String>[];
  for (final file in files) {
    if (!file.name.startsWith(own)) continue;
    if (file.name.endsWith('.swbackup.part')) {
      leftovers.add(file.name);
    } else if (whole.hasMatch(file.name)) {
      // An empty file is no backup, and must not count as one of the kept.
      (file.bytes == 0 ? leftovers : backups).add(file.name);
    }
  }
  backups.sort();
  final old = backups.sublist(0, max(0, backups.length - max(keep, 1)));
  return (old: old, leftovers: leftovers, kept: backups.length - old.length);
}

/// What a failure of the backup folder means for the next runs.
AutoBackupProblem folderProblemOf(AppFailure failure) => switch (failure) {
  PermissionDeniedFailure() ||
  NotFoundFailure() => AutoBackupProblem.folderLost,
  _ => AutoBackupProblem.temporary,
};

/// What a failure to read the kept key means: a keystore that did not answer
/// may do so after a restart, a key that is gone will not come back.
AutoBackupProblem keyProblemOf(AppFailure failure) =>
    failure is KeyMissingFailure
    ? AutoBackupProblem.keyLost
    : AutoBackupProblem.temporary;

/// Whether a backup in such a place may quiet the reminders to back up: one
/// on the phone itself is lost with the phone.
bool countsAsBackup(BackupPlace place) => place != BackupPlace.device;

/// Keeps the key of automatic backups on this device, as safely as the key
/// that encrypts the data.
abstract interface class BackupKeyVault {
  /// Null when none is kept. A [KeyMissingFailure] when what is kept cannot
  /// be used, another [CryptoFailure] when the keystore did not answer.
  Future<Result<BackupKey?>> read();

  Future<Result<void>> write(BackupKey key);

  Future<Result<void>> delete();
}

/// Where the config and the state are kept.
abstract interface class AutoBackupStore {
  Future<({AutoBackupConfig config, AutoBackupState state})> read();

  Future<void> writeConfig(AutoBackupConfig config);

  Future<void> writeState(AutoBackupState state);

  /// Notes a backup that may quiet the reminders to back up.
  Future<void> markBackedUp(DateTime at);
}

/// Lets one run through at a time, whether the app or a background job
/// starts it.
abstract interface class AutoBackupLock {
  /// False while another run holds it.
  Future<bool> take();

  Future<void> release();
}

/// Asks the platform for a run in the background, some time after the app
/// was left. How long it waits is the platform's to say: the request only
/// sets the earliest moment.
abstract interface class AutoBackupTrigger {
  /// A request that is still waiting is left as it is.
  Future<void> request();

  Future<void> cancel();
}
