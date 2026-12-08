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
import '../domain/cjk_fonts.dart';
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
    this.missingFonts = const [],
    this.fontProgress,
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

  /// Fonts the preview lacks; they are fetched on export.
  final List<FontPack> missingFonts;

  /// 0 to 1 while fonts are being fetched.
  final double? fontProgress;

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
    List<FontPack>? missingFonts,
    double? fontProgress,
    bool clearFontProgress = false,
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
    missingFonts: missingFonts ?? this.missingFonts,
    fontProgress: clearFontProgress ? null : fontProgress ?? this.fontProgress,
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

typedef ReportLabels = ({ReportStrings strings, String locale});

typedef _FontPlan = ({
  List<FontPack> have,
  List<FontPack> missing,
  ReportLabels labels,
});

final reportExportProvider =
    NotifierProvider.autoDispose<ReportExportController, ReportExportState>(
      ReportExportController.new,
    );

class ReportExportController extends Notifier<ReportExportState> {
  Timer? _debounce;
  ReportStrings? _strings;
  var _locale = 'en';
  ReportLabels? _cjkLabels;
  Completer<void>? _fontCancel;
  var _generation = 0;
  ReportJob? _job;
  var _cancelRequested = false;

  @override
  ReportExportState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const ReportExportState();
  }

  /// Called once by the page: the controller has no `BuildContext`, so the
  /// translated text and locale come from outside. [cjk] are the labels of a
  /// CJK locale, used once its font is on the device; [strings] otherwise.
  Future<void> init(
    ReportStrings strings,
    String locale, {
    ReportLabels? cjk,
  }) async {
    _strings = strings;
    _locale = locale;
    _cjkLabels = cjk;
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

  ReportOptions _options(_FontPlan plan) => ReportOptions(
    today: ref.read(clockProvider)(),
    locale: plan.labels.locale,
    cjkFonts: plan.have,
    includePhotos: state.includePhotos,
    includeReceipts: state.includeReceipts,
    maskSerial: state.maskSerial,
    ownerName: state.ownerName.trim().isEmpty ? null : state.ownerName.trim(),
    expiringSoonDays: ref.read(expiringSoonDaysProvider),
    primaryCurrency: ref.read(primaryCurrencyProvider),
  );

  ReportFontStore get _fonts => ref.read(reportFontStoreProvider);

  bool get canDownloadFonts => _fonts.canDownload;

  void cancelFontDownload() {
    final cancel = _fontCancel;
    if (cancel != null && !cancel.isCompleted) cancel.complete();
  }

  Future<_FontPlan> _fontPlan(List<Item> items) async {
    final texts = [
      state.ownerName,
      for (final i in items) ...[i.name, ?i.brand, ?i.model, ?i.serial],
    ];
    final have = <FontPack>[];
    final missing = <FontPack>[];
    for (final p in cjkFontsFor(texts, _cjkLabels?.locale ?? _locale)) {
      (await _fonts.has(p) ? have : missing).add(p);
    }
    final cjk = _cjkLabels;
    return (
      have: have,
      missing: missing,
      labels: cjk != null && have.contains(labelFontOf(cjk.locale))
          ? cjk
          : (strings: _strings!, locale: _locale),
    );
  }

  /// CJK fonts the export needs that are not on the device yet. A finished
  /// preview already worked this out for the current choices.
  Future<List<FontPack>> fontsToDownload() async {
    if (!state.previewLoading && !state.previewFailed) {
      return state.missingFonts;
    }
    try {
      return (await _fontPlan(await _items())).missing;
    } on Object {
      return const [];
    }
  }

  /// Fetches [packs] one after another and stops at the first failure.
  Future<Result<void>> downloadFonts(List<FontPack> packs) async {
    final total = fontBytes(packs);
    var done = 0;
    final cancel = _fontCancel = Completer<void>();
    state = state.copyWith(fontProgress: 0);
    try {
      for (final p in packs) {
        final result = await _fonts.download(
          p,
          cancel: cancel.future,
          onProgress: (received) {
            if (ref.mounted) {
              state = state.copyWith(fontProgress: (done + received) / total);
            }
          },
        );
        if (result is Err) return result;
        done += p.bytes;
      }
      return const Ok(null);
    } finally {
      _fontCancel = null;
      if (ref.mounted) {
        state = state.copyWith(clearFontProgress: true);
        _schedulePreview(immediately: true);
      }
    }
  }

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

  void retryPreview() => _schedulePreview(immediately: true);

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
      final plan = await _fontPlan(items);
      final png = items.isEmpty
          ? null
          : await ref
                .read(reportBuilderProvider)
                .renderFirstPage(items, _options(plan), plan.labels.strings);
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        missingFonts: plan.missing,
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
    final _FontPlan plan;
    try {
      items = await _items();
      plan = await _fontPlan(items);
    } on Object catch (e) {
      return ExportFailed(UnknownFailure(e.toString()));
    }
    if (_cancelRequested) return const ExportCancelled();
    final job = ref
        .read(reportBuilderProvider)
        .start(items, _options(plan), plan.labels.strings);
    _job = job;
    state = state.copyWith(progress: ReportProgress(0, items.length));
    ExportResult result = const ExportCancelled();
    await for (final event in job.events) {
      switch (event) {
        case ReportProgress():
          if (ref.mounted) state = state.copyWith(progress: event);
        case ReportDone(:final path, :final skippedImages):
          result = ExportReady(path, skippedImages);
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
