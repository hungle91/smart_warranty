import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/files/device_storage.dart';
import '../../core/providers.dart';
import '../attachments/providers.dart';
import '../items/application/home_query.dart';
import 'application/insurance_report_builder.dart';
import 'data/attachment_report_assets.dart';
import 'data/drift_report_repository.dart';
import 'domain/insurance_report.dart';
import 'domain/report.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => DriftReportRepository(ref.watch(appDatabaseProvider)),
);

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

Future<ReportFonts> _loadFonts() async {
  final regular = await rootBundle.load(
    'assets/fonts/BeVietnamPro-Regular.ttf',
  );
  final bold = await rootBundle.load('assets/fonts/BeVietnamPro-Bold.ttf');
  return ReportFonts(
    regular: regular.buffer.asUint8List(
      regular.offsetInBytes,
      regular.lengthInBytes,
    ),
    bold: bold.buffer.asUint8List(bold.offsetInBytes, bold.lengthInBytes),
  );
}

final reportBuilderProvider = Provider<ReportBuilder>(
  (ref) => InsuranceReportBuilder(
    exportsDir: ref.watch(reportExportsDirProvider),
    assets: AttachmentReportAssets(
      repository: ref.watch(attachmentRepositoryProvider),
      open: ref.watch(openAttachmentProvider),
      rasterizer: ref.watch(pdfRasterizerProvider),
    ),
    loadFonts: _loadFonts,
    storage: const PlatformDeviceStorage(),
    rasterizer: ref.watch(pdfRasterizerProvider),
    clock: ref.watch(clockProvider),
  ),
);
