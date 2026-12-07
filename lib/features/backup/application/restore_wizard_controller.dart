import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../onboarding/providers.dart';
import '../domain/restore.dart';
import 'key_reset_notice.dart';
import '../providers.dart';

enum RestoreStage { pick, password, preview, working, done }

/// What a failed restore lets the user do next; nothing is run again by itself.
enum RestoreRecovery {
  /// Ask for the password again with the same file.
  retry,

  /// The file is damaged: choose another.
  chooseOther,

  /// The database did not open; only closing helps (Home offers a restart).
  none,
}

class RestoreWizardState {
  const RestoreWizardState({
    this.stage = RestoreStage.pick,
    this.fileName,
    this.opening = false,
    this.wrongPassword = false,
    this.fileError,
    this.preview,
    this.replaceIfNewer = false,
    this.summary,
    this.failure,
    this.progress,
    this.recovery,
    this.finishedOnboarding = false,
  });

  final RestoreStage stage;
  final String? fileName;
  final bool opening;
  final bool wrongPassword;

  /// Why the chosen file cannot be used; the user goes back to choose another.
  final RestoreError? fileError;
  final RestorePreview? preview;
  final bool replaceIfNewer;
  final RestoreSummary? summary;
  final AppFailure? failure;

  /// Files restored so far while [stage] is working.
  final ({int done, int total})? progress;

  /// Set with [failure] when a restore failed at the done step.
  final RestoreRecovery? recovery;

  /// This restore completed onboarding, so leaving goes Home, not back to it.
  final bool finishedOnboarding;

  RestoreWizardState copyWith({
    RestoreStage? stage,
    String? fileName,
    bool? opening,
    bool? wrongPassword,
    RestoreError? fileError,
    bool clearFileError = false,
    RestorePreview? preview,
    bool? replaceIfNewer,
    RestoreSummary? summary,
    AppFailure? failure,
    bool clearFailure = false,
    ({int done, int total})? progress,
    bool clearProgress = false,
    RestoreRecovery? recovery,
    bool clearRecovery = false,
    bool? finishedOnboarding,
  }) => RestoreWizardState(
    stage: stage ?? this.stage,
    fileName: fileName ?? this.fileName,
    opening: opening ?? this.opening,
    wrongPassword: wrongPassword ?? this.wrongPassword,
    fileError: clearFileError ? null : fileError ?? this.fileError,
    preview: preview ?? this.preview,
    replaceIfNewer: replaceIfNewer ?? this.replaceIfNewer,
    summary: summary ?? this.summary,
    failure: clearFailure ? null : failure ?? this.failure,
    progress: clearProgress ? null : progress ?? this.progress,
    recovery: clearRecovery ? null : recovery ?? this.recovery,
    finishedOnboarding: finishedOnboarding ?? this.finishedOnboarding,
  );
}

final restoreWizardProvider =
    NotifierProvider.autoDispose<RestoreWizardController, RestoreWizardState>(
      RestoreWizardController.new,
    );

class RestoreWizardController extends Notifier<RestoreWizardState> {
  File? _file;
  RestoreSession? _session;
  late BackupFilePicker _picker;

  @override
  RestoreWizardState build() {
    _picker = ref.read(backupFilePickerProvider);
    ref.onDispose(() {
      _session?.dispose();
      _dropFile();
    });
    return const RestoreWizardState();
  }

  void _dropFile() {
    final file = _file;
    _file = null;
    if (file != null) unawaited(_picker.discard(file));
  }

  Future<void> pickFile() async {
    final picked = await _picker.pick();
    if (!ref.mounted) return;
    switch (picked) {
      case Ok(:final value) when value != null:
        _dropFile();
        _file = value;
        state = state.copyWith(
          stage: RestoreStage.password,
          fileName: p.basename(value.path),
          wrongPassword: false,
          clearFileError: true,
          clearFailure: true,
        );
      case Ok():
        break;
      case Err(:final failure):
        state = state.copyWith(failure: failure);
    }
  }

  Future<void> open(String password) async {
    final file = _file;
    if (file == null || state.opening) return;
    state = state.copyWith(opening: true, wrongPassword: false);
    final result = await ref.read(backupReaderProvider).open(file, password);
    if (!ref.mounted) {
      if (result case Ok(:final value)) await value.dispose();
      return;
    }
    switch (result) {
      case Ok(:final value):
        _session = value;
        state = state.copyWith(
          stage: RestoreStage.preview,
          opening: false,
          preview: value.preview,
          clearFailure: true,
        );
      case Err(:final failure):
        final error = failure is ValidationFailure
            ? failure.errors.whereType<RestoreError>().firstOrNull
            : null;
        if (error == RestoreError.wrongPassword) {
          state = state.copyWith(opening: false, wrongPassword: true);
        } else if (failure is StorageFullFailure) {
          // The file is fine: once space is freed the same password works.
          state = state.copyWith(opening: false, failure: failure);
        } else {
          _dropFile();
          state = state.copyWith(
            stage: RestoreStage.pick,
            opening: false,
            fileError: error,
            failure: error == null ? failure : null,
            clearFailure: error != null,
          );
        }
    }
  }

  void setReplaceIfNewer(bool value) =>
      state = state.copyWith(replaceIfNewer: value);

  Future<void> apply() async {
    final session = _session;
    if (session == null) return;
    _session = null;
    state = state.copyWith(stage: RestoreStage.working, clearProgress: true);
    final result = await ref.read(restoreServiceProvider).apply(
      session,
      RestoreOptions(replaceIfNewer: state.replaceIfNewer),
      (done, total) {
        if (ref.mounted) {
          state = state.copyWith(progress: (done: done, total: total));
        }
      },
    );
    if (!ref.mounted) return;
    var finishedOnboarding = false;
    if (result is Ok) {
      ref.invalidate(keyResetNoticeProvider);
      if (!ref.read(onboardingDoneProvider)) {
        await ref.read(onboardingDoneProvider.notifier).complete();
        if (!ref.mounted) return;
        finishedOnboarding = true;
      }
    }
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        stage: RestoreStage.done,
        summary: value,
        finishedOnboarding: finishedOnboarding,
      ),
      Err(:final failure) => state.copyWith(
        stage: RestoreStage.done,
        failure: failure,
        fileError: failure is ValidationFailure
            ? failure.errors.whereType<RestoreError>().firstOrNull
            : null,
        recovery: ref.read(openFailureProvider) != null
            ? RestoreRecovery.none
            : failure is ValidationFailure
            ? RestoreRecovery.chooseOther
            : RestoreRecovery.retry,
      ),
    };
  }

  /// Back to the password with the same file. The decrypted copy is gone, so
  /// the backup is opened again; the failure stays to explain why.
  void retry() => state = state.copyWith(
    stage: RestoreStage.password,
    wrongPassword: false,
    clearRecovery: true,
    clearProgress: true,
  );

  /// One step back, dropping what the step being left holds.
  Future<void> back() async {
    switch (state.stage) {
      case RestoreStage.preview:
        final session = _session;
        _session = null;
        state = RestoreWizardState(
          stage: RestoreStage.password,
          fileName: state.fileName,
        );
        await session?.dispose();
      case RestoreStage.password:
        chooseOther();
      case RestoreStage.pick || RestoreStage.working || RestoreStage.done:
        break;
    }
  }

  void chooseOther() {
    _dropFile();
    state = const RestoreWizardState();
  }
}
