import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../attachments/domain/attachment_picker.dart';
import '../attachments/providers.dart';
import 'application/camera_permission_gate.dart';
import 'application/pick_receipt.dart';
import 'application/scan_handoff.dart';
import 'data/system_camera_permission_gateway.dart';

final cameraPermissionGatewayProvider = Provider<CameraPermissionGateway>(
  (ref) => const SystemCameraPermissionGateway(),
);

final cameraPermissionGateProvider = Provider<CameraPermissionGate>(
  (ref) => CameraPermissionGate(ref.watch(cameraPermissionGatewayProvider)),
);

final scanHandoffProvider = NotifierProvider<ScanHandoff, PickedInput?>(
  ScanHandoff.new,
);

final pickReceiptProvider = Provider<PickReceipt>(
  (ref) => PickReceipt(
    ref.watch(attachmentPickerProvider),
    ref.watch(pendingCaptureStoreProvider),
    ref.watch(scanHandoffProvider.notifier),
  ),
);
