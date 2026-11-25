import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/utils/result.dart';
import '../../items/application/home_query.dart';
import '../../items/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../domain/csv_fields.dart';
import '../domain/csv_file_picker.dart';
import '../domain/csv_header_map.dart';
import '../providers.dart';
import 'csv_import_service.dart';

enum CsvImportStage { pick, map, result }

/// The fields a column can be matched to; `status` is only exported.
final csvMappableFields = [
  for (final f in CsvField.values)
    if (f != CsvField.status) f,
];

class CsvImportState {
  const CsvImportState({
    this.stage = CsvImportStage.pick,
    this.fileName,
    this.analysis,
    this.assignments = const {},
    this.fileError,
    this.busy = false,
    this.result,
    this.failed = false,
  });

  final CsvImportStage stage;
  final String? fileName;
  final CsvAnalysis? analysis;

  /// Column index to the field it is matched to; absent means skipped.
  final Map<int, CsvField> assignments;
  final CsvFileError? fileError;
  final bool busy;
  final CsvImportResult? result;
  final bool failed;

  bool get nameMatched => assignments.containsValue(CsvField.name);

  CsvMapping get mapping => CsvMapping({
    for (final e in assignments.entries) e.value: e.key,
  }, headerCurrency: analysis?.mapping.headerCurrency);

  CsvImportState copyWith({
    CsvImportStage? stage,
    String? fileName,
    CsvAnalysis? analysis,
    Map<int, CsvField>? assignments,
    CsvFileError? fileError,
    bool clearFileError = false,
    bool? busy,
    CsvImportResult? result,
    bool? failed,
  }) => CsvImportState(
    stage: stage ?? this.stage,
    fileName: fileName ?? this.fileName,
    analysis: analysis ?? this.analysis,
    assignments: assignments ?? this.assignments,
    fileError: clearFileError ? null : fileError ?? this.fileError,
    busy: busy ?? this.busy,
    result: result ?? this.result,
    failed: failed ?? this.failed,
  );
}

final csvImportProvider =
    NotifierProvider.autoDispose<CsvImportController, CsvImportState>(
      CsvImportController.new,
    );

class CsvImportController extends Notifier<CsvImportState> {
  @override
  CsvImportState build() => const CsvImportState();

  Future<void> pickFile() async {
    final picked = await ref.read(csvFilePickerProvider).pick();
    if (!ref.mounted) return;
    switch (picked) {
      case Err(:final failure):
        state = state.copyWith(fileError: _fileError(failure));
      case Ok(value: null):
        break;
      case Ok(:final value?):
        _open(value);
    }
  }

  CsvFileError _fileError(AppFailure failure) =>
      failure is ValidationFailure && failure.errors.firstOrNull is CsvFileError
      ? failure.errors.first as CsvFileError
      : CsvFileError.unreadable;

  void _open(CsvPicked file) {
    final analysis = analyzeCsv(file.bytes);
    if (analysis.rows.every((r) => r.every((c) => c.trim().isEmpty))) {
      state = state.copyWith(fileError: CsvFileError.empty);
      return;
    }
    state = state.copyWith(
      stage: CsvImportStage.map,
      fileName: file.name,
      analysis: analysis,
      assignments: {
        for (final e in analysis.mapping.columns.entries)
          if (e.key != CsvField.status) e.value: e.key,
      },
      clearFileError: true,
    );
  }

  /// A field belongs to one column, so choosing it again frees the old one.
  void assign(int column, CsvField? field) {
    final next = {...state.assignments}
      ..removeWhere((c, f) => c == column || f == field);
    if (field != null) next[column] = field;
    state = state.copyWith(assignments: next);
  }

  /// Free items still allowed, null for Premium.
  Future<int?> room() async {
    if (ref.read(entitlementProvider) == Entitlement.premium) return null;
    final used = await ref.read(itemRepositoryProvider).countLive();
    final left = FreeLimits.items - used;
    return left < 0 ? 0 : left;
  }

  Future<void> run(String Function(Classifier) displayName) async {
    final analysis = state.analysis;
    if (analysis == null || !state.nameMatched || state.busy) return;
    state = state.copyWith(busy: true, failed: false);
    final maxItems = await room();
    final result = await ref
        .read(csvImporterProvider)
        .import(
          analysis,
          mapping: state.mapping,
          fallbackCurrency: ref.read(primaryCurrencyProvider),
          displayName: displayName,
          maxItems: maxItems,
        );
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        busy: false,
        stage: CsvImportStage.result,
        result: value,
      ),
      Err() => state.copyWith(busy: false, failed: true),
    };
  }
}
