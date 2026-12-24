import '../../../app/l10n/app_localizations.dart';
import '../../../core/files/attachment_processor.dart';
import '../../../core/utils/result.dart';
import '../domain/attachment.dart';

String attachmentKindLabel(AppLocalizations l, AttachmentKind kind) =>
    switch (kind) {
      AttachmentKind.photo => l.kindPhoto,
      AttachmentKind.receipt => l.kindReceipt,
      AttachmentKind.warrantyCard => l.kindWarrantyCard,
      AttachmentKind.manual => l.kindManual,
      AttachmentKind.serviceBill => l.kindServiceBill,
      AttachmentKind.faultPhoto => l.kindFaultPhoto,
      AttachmentKind.other => l.kindOther,
    };

String attachmentErrorText(AppLocalizations l, AppFailure f) => switch (f) {
  StorageFullFailure() => l.attachErrStorageFull,
  ValidationFailure(:final errors)
      when errors.contains(AttachmentError.tooLarge) =>
    l.attachErrTooLarge,
  ValidationFailure(:final errors)
      when errors.contains(AttachmentError.unsupportedType) =>
    l.attachErrUnsupported,
  ValidationFailure(:final errors)
      when errors.contains(AttachmentError.corrupt) =>
    l.attachErrCorrupt,
  _ => l.errGeneric,
};
