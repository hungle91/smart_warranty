import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/env.dart';
import '../../core/files/device_storage.dart';
import '../../core/providers.dart';
import '../attachments/providers.dart';
import '../items/application/home_query.dart';
import 'application/insurance_report_builder.dart';
import 'data/attachment_report_assets.dart';
import 'data/drift_report_repository.dart';
import 'data/pdf_font_store.dart';
import 'data/report_fonts.dart';
import 'domain/cjk_fonts.dart';
import 'domain/insurance_report.dart';
import 'domain/ownership.dart';
import 'domain/report.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => DriftReportRepository(ref.watch(appDatabaseProvider)),
);

/// The lifetimes the user chose for the estimated value, by category id.
final ownershipLifetimesProvider =
    AsyncNotifierProvider.autoDispose<OwnershipLifetimes, Map<String, int>>(
      OwnershipLifetimes.new,
    );

class OwnershipLifetimes extends AsyncNotifier<Map<String, int>> {
  @override
  Future<Map<String, int>> build() async => parseLifetimes(
    await ref.watch(settingsStoreProvider).read(ownershipLifetimesKey),
  );

  Future<void> choose(String? categoryId, int years) async {
    final next = {...await future, categoryId ?? '': years};
    state = AsyncData(next);
    await ref
        .read(settingsStoreProvider)
        .write(ownershipLifetimesKey, encodeLifetimes(next));
  }
}

final reportProvider = StreamProvider.autoDispose<ReportSnapshot>(
  (ref) => ref
      .watch(reportRepositoryProvider)
      .watch(
        today: ref.watch(todayProvider),
        primaryCurrency: ref.watch(primaryCurrencyProvider),
      ),
);

/// `cache/exports/`; set in bootstrap, where the cache path is known.
final reportExportsDirProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('reportExportsDirProvider'),
);

final reportFontStoreProvider = Provider<ReportFontStore>(
  (ref) => PdfFontStore(
    base: Env.supportCdnBase,
    dir: () async =>
        Directory('${(await getApplicationSupportDirectory()).path}/fonts/v1'),
  ),
);

/// Loads the fonts a PDF embeds, with the given downloaded CJK fonts.
final reportFontLoaderProvider =
    Provider<Future<ReportFonts> Function(List<FontPack> cjk)>((ref) {
      final store = ref.watch(reportFontStoreProvider);
      return (packs) async => loadReportFonts(
        (asset) async => Uint8List.sublistView(await rootBundle.load(asset)),
        cjk: [for (final p in packs) ?await store.read(p)],
      );
    });

final reportBuilderProvider = Provider<ReportBuilder>((ref) {
  return InsuranceReportBuilder(
    exportsDir: ref.watch(reportExportsDirProvider),
    assets: AttachmentReportAssets(
      repository: ref.watch(attachmentRepositoryProvider),
      open: ref.watch(openAttachmentProvider),
      rasterizer: ref.watch(pdfRasterizerProvider),
    ),
    loadFonts: ref.watch(reportFontLoaderProvider),
    storage: const PlatformDeviceStorage(),
    rasterizer: ref.watch(pdfRasterizerProvider),
    clock: ref.watch(clockProvider),
  );
});
