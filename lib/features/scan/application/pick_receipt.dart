import '../../../core/utils/result.dart';
import '../../attachments/application/pending_capture_store.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_picker.dart';
import 'scan_handoff.dart';

/// Picks a receipt photo or PDF and leaves it in [ScanHandoff] for the new-item
/// form. The marker lets a photo survive the process being killed while the
/// camera is open.
class PickReceipt {
  const PickReceipt(this._picker, this._captures, this._handoff);

  final AttachmentPicker _picker;
  final PendingCaptureStore _captures;
  final ScanHandoff _handoff;

  Future<Result<PickedInput?>> call(PickSource source) async {
    final camera = source == PickSource.camera;
    if (camera) {
      await _captures.save(
        const PendingCapture(formKey: 'new', kind: AttachmentKind.receipt),
      );
    }
    final picked = await _picker.pick(source);
    if (camera) await _captures.clear();
    if (picked case Ok(:final value?)) _handoff.put(value);
    return picked;
  }
}
