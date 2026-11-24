import 'dart:async';
import 'dart:typed_data';

import 'package:smart_warranty/features/scan/application/camera_permission_gate.dart';
import 'package:smart_warranty/features/scan/application/ocr_service.dart';
import 'package:smart_warranty/features/scan/application/ocr_usage_reporter.dart';
import 'package:smart_warranty/features/scan/domain/ocr_script.dart';

class FakeCameraPermissionGateway implements CameraPermissionGateway {
  CameraPermission state = CameraPermission.denied;
  CameraPermission onRequest = CameraPermission.granted;
  var requests = 0;
  var settingsOpened = 0;

  @override
  Future<CameraPermission> status() async => state;

  @override
  Future<CameraPermission> request() async {
    requests++;
    state = onRequest;
    return onRequest;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

class FakeOcrGateway implements OcrGateway {
  List<String> lines = const [];
  var reads = 0;
  Completer<void>? gate;

  @override
  Future<List<String>> recognize(Uint8List image, OcrScript script) async {
    reads++;
    await gate?.future;
    return lines;
  }
}

class FakeUsageReporter implements OcrUsageReporter {
  final reports = <bool>[];

  @override
  void report({required bool filled}) => reports.add(filled);
}
