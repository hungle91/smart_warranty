import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/utils/result.dart';
import '../domain/restore.dart';
import 'key_reset_notice.dart';
import '../providers.dart';

enum RestoreStage { pick, password, preview, working, done }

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
  );
}

final restoreWizardProvider =
    NotifierProvider.autoDispose<RestoreWizardController, RestoreWizardState>(
      RestoreWizardController.new,
    );

class RestoreWizardController extends Notifier<RestoreWizardState> {
  File? _file;
  RestoreSession? _session;

  @override
  RestoreWizardState build() {
    ref.onDispose(() => _session?.dispose());
    return const RestoreWizardState();
  }

  Future<void> pickFile() async {
    final picked = await ref.read(backupFilePickerProvider).pick();
    if (!ref.mounted) return;
    switch (picked) {
      case Ok(:final value) when value != null:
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
        );
      case Err(:final failure):
        final error = failure is ValidationFailure
            ? failure.errors.whereType<RestoreError>().firstOrNull
            : null;
        if (error == RestoreError.wrongPassword) {
          state = state.copyWith(opening: false, wrongPassword: true);
        } else {
          _file = null;
          state = state.copyWith(
            stage: RestoreStage.pick,
            opening: false,
            fileError: error,
            failure: error == null ? failure : null,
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
    if (result is Ok) ref.invalidate(keyResetNoticeProvider);
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        stage: RestoreStage.done,
        summary: value,
      ),
      Err(:final failure) => state.copyWith(
        stage: RestoreStage.done,
        failure: failure,
      ),
    };
  }
}
