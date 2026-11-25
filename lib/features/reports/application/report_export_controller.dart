import '../../../core/analytics/analytics_service.dart';
import '../../../core/analytics/providers.dart';

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../attachments/providers.dart';
import '../../items/application/home_query.dart';
import '../../items/domain/item.dart';
import '../../items/domain/item_query.dart';
import '../../taxonomy/domain/classifier_choice.dart';
import '../../warranty/providers.dart';
import '../../items/providers.dart';
import '../domain/insurance_report.dart';
import '../providers.dart';

const reportOwnerNameKey = 'report_owner_name';
const reportOwnerNameMaxLength = 80;
const _previewDelay = Duration(milliseconds: 400);

enum ScopeKind { all, room, category, status }

class ReportExportState {
  const ReportExportState({
    this.scopeKind = ScopeKind.all,
    this.scopeId,
    this.status = StatusFilter.expiringSoon,
    this.includePhotos = true,
    this.includeReceipts = false,
    this.maskSerial = true,
    this.ownerName = '',
    this.preview,
    this.previewLoading = true,
    this.previewFailed = false,
    this.itemCount,
    this.progress,
  });

  final ScopeKind scopeKind;

  /// Room or category id; null until one is picked, which means no filter.
  final String? scopeId;
  final StatusFilter status;
  final bool includePhotos;
  final bool includeReceipts;
  final bool maskSerial;
  final String ownerName;
  final Uint8List? preview;
  final bool previewLoading;
  final bool previewFailed;

  /// Items in the chosen scope; null until the first preview is done.
  final int? itemCount;

  /// Set while the PDF is being made.
  final ReportProgress? progress;

  ReportExportState copyWith({
    ScopeKind? scopeKind,
    String? scopeId,
    bool clearScopeId = false,
    StatusFilter? status,
    bool? includePhotos,
    bool? includeReceipts,
    bool? maskSerial,
    String? ownerName,
    Uint8List? preview,
    bool clearPreview = false,
    bool? previewLoading,
    bool? previewFailed,
    int? itemCount,
    ReportProgress? progress,
    bool clearProgress = false,
  }) => ReportExportState(
    scopeKind: scopeKind ?? this.scopeKind,
    scopeId: clearScopeId ? null : scopeId ?? this.scopeId,
    status: status ?? this.status,
    includePhotos: includePhotos ?? this.includePhotos,
    includeReceipts: includeReceipts ?? this.includeReceipts,
    maskSerial: maskSerial ?? this.maskSerial,
    ownerName: ownerName ?? this.ownerName,
    preview: clearPreview ? null : preview ?? this.preview,
    previewLoading: previewLoading ?? this.previewLoading,
    previewFailed: previewFailed ?? this.previewFailed,
    itemCount: itemCount ?? this.itemCount,
    progress: clearProgress ? null : progress ?? this.progress,
  );
}

sealed class ExportResult {
  const ExportResult();
}

class ExportReady extends ExportResult {
  const ExportReady(this.path, this.skippedImages);

  final String path;
  final int skippedImages;
}

class ExportFailed extends ExportResult {
  const ExportFailed(this.failure);

  final AppFailure failure;
}

class ExportCancelled extends ExportResult {
  const ExportCancelled();
}

final reportExportProvider =
    NotifierProvider.autoDispose<ReportExportController, ReportExportState>(
      ReportExportController.new,
    );

class ReportExportController extends Notifier<ReportExportState> {
  Timer? _debounce;
  ReportStrings? _strings;
  var _locale = 'en';
  var _generation = 0;
  ReportJob? _job;
  var _cancelRequested = false;

  @override
  ReportExportState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const ReportExportState();
  }

  /// Called once by the page: the controller has no `BuildContext`, so the
  /// translated text and locale come from outside.
  Future<void> init(ReportStrings strings, String locale) async {
    _strings = strings;
    _locale = locale;
    try {
      final saved = await ref
          .read(settingsStoreProvider)
          .read(reportOwnerNameKey);
      if (!ref.mounted) return;
      if (saved != null && state.ownerName.isEmpty) {
        state = state.copyWith(ownerName: saved);
      }
    } on Object {
      // The name just starts empty.
    }
    if (ref.mounted) _schedulePreview(immediately: true);
  }

  void setScopeKind(ScopeKind kind) {
    state = state.copyWith(scopeKind: kind, clearScopeId: true);
    _schedulePreview();
  }

  void setScopeId(String? id) {
    state = id == null
        ? state.copyWith(clearScopeId: true)
        : state.copyWith(scopeId: id);
    _schedulePreview();
  }

  void setStatus(StatusFilter status) {
    state = state.copyWith(status: status);
    _schedulePreview();
  }

  void setIncludePhotos(bool value) {
    state = state.copyWith(includePhotos: value);
    _schedulePreview();
  }

  void setIncludeReceipts(bool value) {
    state = state.copyWith(includeReceipts: value);
    _schedulePreview();
  }

  void setMaskSerial(bool value) {
    state = state.copyWith(maskSerial: value);
    _schedulePreview();
  }

  void setOwnerName(String value) {
    state = state.copyWith(ownerName: value);
    _schedulePreview();
  }

  ReportScope get _scope => switch (state.scopeKind) {
    ScopeKind.all => const ReportScope(),
    ScopeKind.room => ReportScope(
      room: state.scopeId == null
          ? ClassifierChoice.any
          : ClassifierChoice.only(state.scopeId!),
    ),
    ScopeKind.category => ReportScope(
      category: state.scopeId == null
          ? ClassifierChoice.any
          : ClassifierChoice.only(state.scopeId!),
    ),
    ScopeKind.status => ReportScope(status: state.status),
  };

  ReportOptions get _options => ReportOptions(
    today: ref.read(clockProvider)(),
    locale: _locale,
    includePhotos: state.includePhotos,
    includeReceipts: state.includeReceipts,
    maskSerial: state.maskSerial,
    ownerName: state.ownerName.trim().isEmpty ? null : state.ownerName.trim(),
    expiringSoonDays: ref.read(expiringSoonDaysProvider),
  );

  Future<List<Item>> _items() => ref
      .read(itemRepositoryProvider)
      .watchList(
        _scope.toQuery(
          today: ref.read(todayProvider),
          expiringSoonDays: ref.read(expiringSoonDaysProvider),
          primaryCurrency: ref.read(primaryCurrencyProvider),
        ),
      )
      .first;

  void _schedulePreview({bool immediately = false}) {
    _debounce?.cancel();
    state = state.copyWith(previewLoading: true, previewFailed: false);
    if (immediately) {
      _renderPreview();
    } else {
      _debounce = Timer(_previewDelay, _renderPreview);
    }
  }

  Future<void> _renderPreview() async {
    final strings = _strings;
    if (strings == null) return;
    final generation = ++_generation;
    try {
      final items = await _items();
      final png = items.isEmpty
          ? null
          : await ref
                .read(reportBuilderProvider)
                .renderFirstPage(items, _options, strings);
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        preview: png,
        clearPreview: png == null,
        previewLoading: false,
        previewFailed: items.isNotEmpty && png == null,
        itemCount: items.length,
      );
    } on Object {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(previewLoading: false, previewFailed: true);
    }
  }

  /// Makes the PDF and resolves when it is ready, failed or cancelled.
  Future<ExportResult> export() async {
    final strings = _strings;
    if (strings == null) {
      return const ExportFailed(UnknownFailure('not initialised'));
    }
    _cancelRequested = false;
    final owner = state.ownerName.trim();
    try {
      await ref.read(settingsStoreProvider).write(reportOwnerNameKey, owner);
    } on Object {
      // The name still applies to this report if it cannot be remembered.
    }
    final List<Item> items;
    try {
      items = await _items();
    } on Object catch (e) {
      return ExportFailed(UnknownFailure(e.toString()));
    }
    if (_cancelRequested) return const ExportCancelled();
    final job = ref.read(reportBuilderProvider).start(items, _options, strings);
    _job = job;
    state = state.copyWith(progress: ReportProgress(0, items.length));
    ExportResult result = const ExportCancelled();
    await for (final event in job.events) {
      switch (event) {
        case ReportProgress():
          if (ref.mounted) state = state.copyWith(progress: event);
        case ReportDone(:final path, :final skippedImages):
          result = ExportReady(path, skippedImages);
          ref
              .read(analyticsProvider)
              .pdfExported(ItemsBucket.from(items.length));
        case ReportFailed(:final failure):
          result = ExportFailed(failure);
      }
    }
    _job = null;
    if (ref.mounted) state = state.copyWith(clearProgress: true);
    return result;
  }

  Future<void> cancelExport() async {
    _cancelRequested = true;
    await _job?.cancel();
  }

  /// Opens the share sheet, then removes the file whatever the user did.
  Future<void> share(ExportReady ready) async {
    final file = File(ready.path);
    try {
      await ref.read(fileSharerProvider)(
        file,
        name: p.basename(ready.path),
        mimeType: 'application/pdf',
      );
    } finally {
      try {
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        // The folder is emptied on the next start.
      }
    }
  }
}
