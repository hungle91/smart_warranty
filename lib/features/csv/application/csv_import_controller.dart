import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../items/application/home_query.dart';
import '../../items/domain/dates.dart';
import '../../items/providers.dart';
import '../../taxonomy/domain/classifier.dart';
import '../domain/csv_fields.dart';
import '../domain/csv_file_picker.dart';
import '../domain/csv_header_map.dart';
import '../domain/csv_row_parser.dart';
import '../providers.dart';
import 'csv_import_service.dart';

enum CsvImportStage { pick, map, result }

/// The fields a column can be matched to; `status` is only exported.
final csvMappableFields = [
  for (final f in CsvField.values)
    if (f != CsvField.status) f,
];

/// The first row with content, read the way the import will read it.
typedef CsvPreview = ({int row, List<String> cells, CsvRowOutcome outcome});

bool _hasContent(List<String> cells) => cells.any((c) => c.trim().isNotEmpty);

class CsvImportState {
  const CsvImportState({
    this.stage = CsvImportStage.pick,
    this.fileName,
    this.analysis,
    this.assignments = const {},
    this.preview,
    this.fileError,
    this.busy = false,
    this.result,
    this.failed = false,
    this.saved = false,
  });

  final CsvImportStage stage;
  final String? fileName;
  final CsvAnalysis? analysis;

  /// Column index to the field it is matched to; absent means skipped.
  final Map<int, CsvField> assignments;
  final CsvPreview? preview;
  final CsvFileError? fileError;
  final bool busy;
  final CsvImportResult? result;
  final bool failed;

  /// Until then [result] only says what saving would do.
  final bool saved;

  bool get unsaved => !saved && (result?.imported ?? 0) > 0;

  bool get nameMatched => assignments.containsValue(CsvField.name);

  /// Rows the import will read; empty ones are skipped.
  int get rowCount => analysis?.rows.where(_hasContent).length ?? 0;

  /// Only a column still matched to Price keeps the currency its header named.
  CsvMapping get mapping {
    final priceColumn = analysis?.mapping.columns[CsvField.price];
    final keepsHeaderCurrency =
        priceColumn != null && assignments[priceColumn] == CsvField.price;
    return CsvMapping(
      {for (final e in assignments.entries) e.value: e.key},
      headerCurrency: keepsHeaderCurrency
          ? analysis?.mapping.headerCurrency
          : null,
    );
  }

  bool isUnrecognised(int column) =>
      analysis!.unrecognized.contains(column) &&
      !assignments.containsKey(column);

  CsvImportState copyWith({
    CsvImportStage? stage,
    String? fileName,
    CsvAnalysis? analysis,
    Map<int, CsvField>? assignments,
    CsvPreview? preview,
    CsvFileError? fileError,
    bool clearFileError = false,
    bool? busy,
    CsvImportResult? result,
    bool? failed,
    bool? saved,
  }) => CsvImportState(
    stage: stage ?? this.stage,
    fileName: fileName ?? this.fileName,
    analysis: analysis ?? this.analysis,
    assignments: assignments ?? this.assignments,
    preview: preview ?? this.preview,
    fileError: clearFileError ? null : fileError ?? this.fileError,
    busy: busy ?? this.busy,
    result: result ?? this.result,
    failed: failed ?? this.failed,
    saved: saved ?? this.saved,
  );
}

final csvImportProvider =
    NotifierProvider.autoDispose<CsvImportController, CsvImportState>(
      CsvImportController.new,
    );

class CsvImportController extends Notifier<CsvImportState> {
  @override
  CsvImportState build() {
    // Buying Premium from the preview lifts the limit it was counted with.
    ref.listen(entitlementProvider, (_, _) {
      if (state.stage == CsvImportStage.result && !state.saved) {
        _import(dryRun: true);
      }
    });
    return const CsvImportState();
  }

  var _picking = false;
  late String Function(Classifier) _displayName;

  Future<void> pickFile() async {
    if (_picking) return;
    _picking = true;
    try {
      final picked = await ref.read(csvFilePickerProvider).pick();
      if (!ref.mounted) return;
      switch (picked) {
        case Err(:final failure):
          state = state.copyWith(fileError: _fileError(failure));
        case Ok(value: null):
          state = state.copyWith(clearFileError: true);
        case Ok(:final value?):
          await _open(value);
      }
    } finally {
      _picking = false;
    }
  }

  CsvFileError _fileError(AppFailure failure) =>
      failure is ValidationFailure && failure.errors.firstOrNull is CsvFileError
      ? failure.errors.first as CsvFileError
      : CsvFileError.unreadable;

  Future<void> _open(CsvPicked file) async {
    final bytes = file.bytes;
    CsvAnalysis? analysis;
    state = state.copyWith(busy: true);
    try {
      analysis = await Isolate.run(() => analyzeCsv(bytes));
    } on Object {
      analysis = null;
    }
    if (!ref.mounted) return;
    state = state.copyWith(busy: false);
    if (analysis == null) {
      state = state.copyWith(fileError: CsvFileError.unreadable);
      return;
    }
    if (!analysis.rows.any(_hasContent)) {
      state = state.copyWith(fileError: CsvFileError.empty);
      return;
    }
    state = _withPreview(
      state.copyWith(
        stage: CsvImportStage.map,
        fileName: file.name,
        analysis: analysis,
        assignments: {
          for (final e in analysis.mapping.columns.entries)
            if (csvMappableFields.contains(e.key)) e.value: e.key,
        },
        clearFileError: true,
      ),
    );
  }

  /// A field belongs to one column, so choosing it again frees the old one.
  void assign(int column, CsvField? field) {
    final next = {...state.assignments}
      ..removeWhere((c, f) => c == column || f == field);
    if (field != null) next[column] = field;
    state = _withPreview(state.copyWith(assignments: next, failed: false));
  }

  CsvImportState _withPreview(CsvImportState s) {
    final rows = s.analysis!.rows;
    final i = rows.indexWhere(_hasContent);
    final outcome = parseCsvRow(
      rows[i],
      i + 2,
      s.mapping,
      fallbackCurrency: ref.read(primaryCurrencyProvider),
      today: dateOnly(ref.read(clockProvider)()),
    )!;
    return s.copyWith(preview: (row: i + 2, cells: rows[i], outcome: outcome));
  }

  /// Free items still allowed, null for Premium.
  Future<int?> _remainingSlots() async {
    if (ref.read(entitlementProvider) == Entitlement.premium) return null;
    final used = await ref.read(itemRepositoryProvider).countLive();
    final left = FreeLimits.items - used;
    return left < 0 ? 0 : left;
  }

  /// Counts what saving would do; nothing is written.
  Future<void> preview(String Function(Classifier) displayName) async {
    if (state.analysis == null || !state.nameMatched) return;
    _displayName = displayName;
    await _import(dryRun: true);
  }

  Future<void> save() async {
    if (state.unsaved) await _import(dryRun: false);
  }

  Future<void> _import({required bool dryRun}) async {
    if (state.busy) return;
    state = state.copyWith(busy: true, failed: false);
    final maxItems = await _remainingSlots();
    if (!ref.mounted) return;
    final result = await ref
        .read(csvImporterProvider)
        .import(
          state.analysis!,
          mapping: state.mapping,
          fallbackCurrency: ref.read(primaryCurrencyProvider),
          displayName: _displayName,
          maxItems: maxItems,
          dryRun: dryRun,
        );
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        busy: false,
        stage: CsvImportStage.result,
        result: value,
        saved: !dryRun,
      ),
      Err() => state.copyWith(busy: false, failed: true),
    };
  }
}
