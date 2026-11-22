import '../domain/attachment.dart';

/// Remembers which form is waiting for a camera result, so a photo taken just
/// before the process was killed can be attached to the right form.
class PendingCapture {
  const PendingCapture({required this.formKey, required this.kind});

  final String formKey;
  final AttachmentKind kind;
}

abstract interface class PendingCaptureStore {
  Future<PendingCapture?> load();
  Future<void> save(PendingCapture capture);
  Future<void> clear();
}
