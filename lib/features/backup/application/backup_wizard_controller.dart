import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/entitlements/feature_gate.dart';
import '../../../core/utils/result.dart';
import '../../attachments/providers.dart';
import '../../entitlements/providers.dart';
import '../../reminders/providers.dart';
import '../domain/backup.dart';
import '../providers.dart';
import 'finish_backup.dart';

enum BackupStage { content, password, save }

enum SavePhase { working, picking, notSaved, done, failed }

class BackupWizardState {
  const BackupWizardState({
    this.stage = BackupStage.content,
    this.full,
    this.estimate,
    this.thumbBytes,
    this.bareBytes,
    this.thumbnailsOnly = false,
    this.password = '',
    this.confirm = '',
    this.acknowledged = false,
    this.phase,
    this.progress,
    this.failure,
    this.saved,
  });

  final BackupStage stage;

  /// Null while the gate is being asked; true when attachments may be saved.
  final bool? full;

  /// Everything, attachment files at full size.
  final BackupEstimate? estimate;

  /// Size with thumbnails only (Premium) and without any files (Free).
  final int? thumbBytes;
  final int? bareBytes;
  final bool thumbnailsOnly;
  final String password;
  final String confirm;
  final bool acknowledged;
  final SavePhase? phase;
  final BackupProgress? progress;
  final AppFailure? failure;

  /// The finished file, once it is saved.
  final BackupReady? saved;

  bool get loading => full == null || estimate == null;
  bool get passwordLongEnough => checkBackupPassword(password) == null;
  bool get passwordsMatch => password == confirm;
  bool get canLeavePassword =>
      passwordLongEnough && passwordsMatch && acknowledged;
  bool get busy => phase == SavePhase.working || phase == SavePhase.picking;

  /// Size of the backup the current options will make; null when unknown.
  int? get bytes => !(full ?? false)
      ? bareBytes
      : thumbnailsOnly
      ? thumbBytes ?? estimate!.bytes
      : estimate!.bytes;

  /// Receipts keep their originals, so thumbnails alone may not be enough.
  bool get exceedsSoftLimit => (bytes ?? 0) > backupSoftLimitBytes;

  BackupWizardState copyWith({
    BackupStage? stage,
    bool? full,
    BackupEstimate? estimate,
    int? thumbBytes,
    int? bareBytes,
    bool? thumbnailsOnly,
    String? password,
    String? confirm,
    bool? acknowledged,
    SavePhase? phase,
    bool clearPhase = false,
    BackupProgress? progress,
    AppFailure? failure,
    bool clearFailure = false,
    BackupReady? saved,
  }) => BackupWizardState(
    stage: stage ?? this.stage,
    full: full ?? this.full,
    estimate: estimate ?? this.estimate,
    thumbBytes: thumbBytes ?? this.thumbBytes,
    bareBytes: bareBytes ?? this.bareBytes,
    thumbnailsOnly: thumbnailsOnly ?? this.thumbnailsOnly,
    password: password ?? this.password,
    confirm: confirm ?? this.confirm,
    acknowledged: acknowledged ?? this.acknowledged,
    phase: clearPhase ? null : phase ?? this.phase,
    progress: progress ?? this.progress,
    failure: clearFailure ? null : failure ?? this.failure,
    saved: saved ?? this.saved,
  );
}

final backupWizardProvider =
    NotifierProvider.autoDispose<BackupWizardController, BackupWizardState>(
      BackupWizardController.new,
    );

class BackupWizardController extends Notifier<BackupWizardState> {
  BackupJob? _job;
  StreamSubscription<BackupEvent>? _events;
  BackupReady? _ready;
  late FinishBackup _finish;

  @override
  BackupWizardState build() {
    _finish = ref.read(finishBackupProvider);
    ref.onDispose(_release);
    Future.microtask(_load);
    return const BackupWizardState();
  }

  Future<void> _load() async {
    final gate = await ref.read(featureGateProvider)(const FullBackup());
    final full = gate is Allowed;
    final writer = ref.read(backupWriterProvider);
    // Free needs the file count too, for the "not included" warning.
    final estimate = await writer.estimate(const BackupOptions());
    // The other option's size, shown before the user picks it.
    final other = await writer.estimate(
      full
          ? const BackupOptions(thumbnailsOnly: true)
          : const BackupOptions(includeFiles: false),
    );
    if (!ref.mounted) return;
    final otherBytes = switch (other) {
      Ok(:final value) => value.bytes,
      Err() => null,
    };
    state = switch (estimate) {
      Ok(:final value) => state.copyWith(
        full: full,
        estimate: value,
        thumbBytes: full ? otherBytes : null,
        bareBytes: full ? null : otherBytes,
      ),
      Err(:final failure) => state.copyWith(
        full: full,
        phase: SavePhase.failed,
        failure: failure,
      ),
    };
  }

  void setThumbnailsOnly(bool value) =>
      state = state.copyWith(thumbnailsOnly: value);

  void setPassword(String v) => state = state.copyWith(password: v);
  void setConfirm(String v) => state = state.copyWith(confirm: v);
  void setAcknowledged(bool v) => state = state.copyWith(acknowledged: v);

  void next() {
    switch (state.stage) {
      case BackupStage.content:
        if (!state.loading) state = state.copyWith(stage: BackupStage.password);
      case BackupStage.password:
        if (state.canLeavePassword) {
          state = state.copyWith(stage: BackupStage.save);
          _start();
        }
      case BackupStage.save:
        break;
    }
  }

  void back() {
    if (state.busy) return;
    state = switch (state.stage) {
      BackupStage.password => state.copyWith(stage: BackupStage.content),
      BackupStage.save => state.copyWith(
        stage: BackupStage.password,
        clearPhase: true,
        clearFailure: true,
      ),
      BackupStage.content => state,
    };
  }

  void _start() {
    state = state.copyWith(phase: SavePhase.working, clearFailure: true);
    final job = ref
        .read(backupWriterProvider)
        .start(
          state.password,
          BackupOptions(
            includeFiles: state.full ?? false,
            thumbnailsOnly: (state.full ?? false) && state.thumbnailsOnly,
          ),
        );
    _job = job;
    _events = job.events.listen(_onEvent);
  }

  Future<void> _onEvent(BackupEvent e) async {
    if (!ref.mounted) return;
    switch (e) {
      case BackupProgress():
        state = state.copyWith(progress: e);
      case BackupReady():
        _ready = e;
        await saveToPicker();
      case BackupFailed(:final failure):
        state = state.copyWith(phase: SavePhase.failed, failure: failure);
    }
  }

  Future<void> saveToPicker() async {
    final ready = _ready;
    if (ready == null) return;
    state = state.copyWith(phase: SavePhase.picking, clearFailure: true);
    final result = await _finish(ready);
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value) when value != null:
        ref.invalidate(lastBackupAtProvider);
        // Moves the backup notification; the next scheduler run covers a miss.
        unawaited(
          ref.read(rescheduleNotificationsProvider)().catchError((_) {}),
        );
        state = state.copyWith(
          phase: SavePhase.done,
          password: '',
          confirm: '',
          saved: ready,
        );
      case Ok():
        state = state.copyWith(phase: SavePhase.notSaved);
      case Err(:final failure):
        state = state.copyWith(phase: SavePhase.notSaved, failure: failure);
    }
  }

  Future<void> cancel() async {
    final job = _job;
    _job = null;
    unawaited(_events?.cancel());
    await job?.cancel();
    if (!ref.mounted) return;
    state = state.copyWith(
      stage: BackupStage.password,
      clearPhase: true,
      clearFailure: true,
    );
  }

  /// Opens the share sheet for the saved file. False when it could not.
  Future<bool> share() async {
    final ready = state.saved;
    if (ready == null) return false;
    try {
      await ref.read(fileSharerProvider)(
        File(ready.path),
        name: p.basename(ready.path),
        mimeType: 'application/octet-stream',
      );
      return true;
    } on Exception {
      return false;
    }
  }

  void _release() {
    _events?.cancel();
    _job?.cancel();
    // Kept after a save for sharing, so it goes only when the wizard closes.
    if (_ready case final ready?) unawaited(_finish.discard(ready));
  }
}
