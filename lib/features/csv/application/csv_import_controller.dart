import '../../../core/analytics/analytics_service.dart';
import '../../../core/analytics/providers.dart';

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

  var _picking = false;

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
          _open(value);
      }
    } finally {
      _picking = false;
    }
  }

  CsvFileError _fileError(AppFailure failure) =>
      failure is ValidationFailure && failure.errors.firstOrNull is CsvFileError
      ? failure.errors.first as CsvFileError
      : CsvFileError.unreadable;

  void _open(CsvPicked file) {
    final CsvAnalysis analysis;
    try {
      analysis = analyzeCsv(file.bytes);
    } on Object {
      state = state.copyWith(fileError: CsvFileError.unreadable);
      return;
    }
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
          if (csvMappableFields.contains(e.key)) e.value: e.key,
      },
      clearFileError: true,
    );
  }

  /// A field belongs to one column, so choosing it again frees the old one.
  void assign(int column, CsvField? field) {
    final next = {...state.assignments}
      ..removeWhere((c, f) => c == column || f == field);
    if (field != null) next[column] = field;
    state = state.copyWith(assignments: next, failed: false);
  }

  /// Free items still allowed, null for Premium.
  Future<int?> _remainingSlots() async {
    if (ref.read(entitlementProvider) == Entitlement.premium) return null;
    final used = await ref.read(itemRepositoryProvider).countLive();
    final left = FreeLimits.items - used;
    return left < 0 ? 0 : left;
  }

  /// [onFull] runs when a Free list has no room left; it resolves to true
  /// only if the user became Premium, and the import then goes ahead.
  Future<void> run(
    String Function(Classifier) displayName, {
    required Future<bool> Function() onFull,
  }) async {
    final analysis = state.analysis;
    if (analysis == null || !state.nameMatched || state.busy) return;
    state = state.copyWith(busy: true, failed: false);
    var maxItems = await _remainingSlots();
    if (maxItems == 0) {
      final upgraded = await onFull();
      if (!ref.mounted) return;
      if (!upgraded) {
        state = state.copyWith(busy: false);
        return;
      }
      maxItems = await _remainingSlots();
    }
    final result = await ref
        .read(csvImporterProvider)
        .import(
          analysis,
          mapping: state.mapping,
          fallbackCurrency: ref.read(primaryCurrencyProvider),
          displayName: displayName,
          maxItems: maxItems,
        );
    if (result is Ok<CsvImportResult> && result.value.imported > 0) {
      ref.read(analyticsProvider).itemAdded(ItemSource.csv);
    }
    ref
        .read(analyticsProvider)
        .csvImported(
          result is Ok ? AnalyticsResult.success : AnalyticsResult.failure,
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
