import 'dart:isolate';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/entitlements/feature_gate.dart';
import '../../core/entitlements/providers.dart';
import '../attachments/providers.dart';
import '../items/providers.dart';

import 'package:material_ui/material_ui.dart' show Widget;

import 'application/apply_read_values.dart';
import 'application/camera_permission_gate.dart';
import 'application/pick_receipt.dart';
import 'application/scan_handoff.dart';
import 'application/ocr_service.dart';
import 'application/ocr_usage_reporter.dart';
import 'data/mlkit_ocr_gateway.dart';
import 'data/mobile_camera_view.dart';
import 'data/system_camera_permission_gateway.dart';
import 'domain/brand_catalog.dart';
import 'domain/receipt_locales.dart';
import 'domain/receipt_parser.dart';
import 'domain/receipt_rules.dart';

final cameraPermissionGatewayProvider = Provider<CameraPermissionGateway>(
  (ref) => const SystemCameraPermissionGateway(),
);

final cameraPermissionGateProvider = Provider<CameraPermissionGate>(
  (ref) => CameraPermissionGate(ref.watch(cameraPermissionGatewayProvider)),
);

final scanHandoffProvider = NotifierProvider<ScanHandoff, ScanCapture?>(
  ScanHandoff.new,
);

final pickReceiptProvider = Provider<PickReceipt>(
  (ref) => PickReceipt(
    ref.watch(attachmentPickerProvider),
    ref.watch(pendingCaptureStoreProvider),
    ref.watch(scanHandoffProvider.notifier),
  ),
);

final receiptParserProvider = FutureProvider<ReceiptParser>((ref) async {
  Future<Map<String, dynamic>> json(String path) async =>
      jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;
  final rules = {
    for (final code in receiptLocales)
      code: ReceiptRules.fromJson(await json('assets/ocr/rules_$code.json')),
  };
  return ReceiptParser(
    rules: rules,
    brands: BrandCatalog.fromJson(await json('assets/brands.json')),
  );
});

final ocrGatewayProvider = Provider<OcrGateway>(
  (ref) => const MlKitOcrGateway(),
);

/// Widget tests override this with an inline runner: a real isolate never
/// finishes under the test binding's fake clock.
final ocrParseRunnerProvider = Provider<ParseRunner>((ref) => Isolate.run);

final ocrServiceProvider = FutureProvider<OcrService>(
  (ref) async => OcrService(
    gateway: ref.watch(ocrGatewayProvider),
    rasterizer: ref.watch(pdfRasterizerProvider),
    parser: await ref.watch(receiptParserProvider.future),
    runParse: ref.watch(ocrParseRunnerProvider),
  ),
);

final ocrUsageReporterProvider = Provider<OcrUsageReporter>(
  (ref) => QuotaOcrUsageReporter(
    ref.watch(ocrQuotaCounterProvider),
    () => ref.read(entitlementProvider) == Entitlement.premium,
  ),
);

final applyReadValuesProvider = Provider<ApplyReadValues>(
  (ref) => ApplyReadValues(
    ref.watch(itemRepositoryProvider),
    ref.watch(saveItemProvider),
    ref.watch(ocrUsageReporterProvider),
  ),
);

/// Free scans left this month; null for Premium, which has no limit.
final ocrFreeLeftProvider = FutureProvider.autoDispose<int?>((ref) async {
  if (ref.watch(entitlementProvider) == Entitlement.premium) return null;
  final used = await ref.watch(ocrQuotaCounterProvider).used();
  return (FreeLimits.ocrScansPerMonth - used).clamp(
    0,
    FreeLimits.ocrScansPerMonth,
  );
});

typedef CodeCameraBuilder = Widget Function(void Function(String code) onCode);

/// Tests replace this so no camera is needed.
final codeCameraBuilderProvider = Provider<CodeCameraBuilder>(
  (ref) =>
      (onCode) => MobileCameraView(onCode: onCode),
);
