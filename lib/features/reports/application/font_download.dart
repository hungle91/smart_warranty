import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/result.dart';
import '../domain/cjk_fonts.dart';
import '../providers.dart';

/// Fetches CJK fonts for a PDF. The state is the progress from 0 to 1, or
/// null while nothing is being fetched.
final fontDownloadProvider = NotifierProvider<FontDownload, double?>(
  FontDownload.new,
);

class FontDownload extends Notifier<double?> {
  Completer<void>? _cancel;

  @override
  double? build() => null;

  ReportFontStore get _fonts => ref.read(reportFontStoreProvider);

  bool get canDownload => _fonts.canDownload;

  /// Which of [packs] are on the device and which still have to be fetched.
  Future<({List<FontPack> have, List<FontPack> missing})> split(
    List<FontPack> packs,
  ) async {
    final have = <FontPack>[];
    final missing = <FontPack>[];
    for (final p in packs) {
      (await _fonts.has(p) ? have : missing).add(p);
    }
    return (have: have, missing: missing);
  }

  void cancel() {
    final cancel = _cancel;
    if (cancel != null && !cancel.isCompleted) cancel.complete();
  }

  /// Fetches [packs] one after another and stops at the first failure.
  Future<Result<void>> download(List<FontPack> packs) async {
    final total = fontBytes(packs);
    var done = 0;
    final cancel = _cancel = Completer<void>();
    state = 0;
    try {
      for (final p in packs) {
        final result = await _fonts.download(
          p,
          cancel: cancel.future,
          onProgress: (received) {
            if (ref.mounted) state = (done + received) / total;
          },
        );
        if (result is Err) return result;
        done += p.bytes;
      }
      return const Ok(null);
    } finally {
      _cancel = null;
      if (ref.mounted) state = null;
    }
  }
}
