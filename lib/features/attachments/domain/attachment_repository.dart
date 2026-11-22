import '../../../core/utils/result.dart';
import 'attachment.dart';

abstract interface class AttachmentRepository {
  Future<Result<Attachment>> insert(Attachment attachment);

  /// Returns soft-deleted rows too; callers decide what to do with them.
  Future<Result<Attachment>> get(String id);

  /// Live attachments of an item, oldest first.
  Stream<List<Attachment>> watchByItem(String itemId);

  Future<Result<Attachment>> changeKind(String id, AttachmentKind kind);
  Future<Result<void>> softDelete(String id);
  Future<Result<void>> restore(String id);

  /// Blob and thumbnail paths of every row, soft-deleted ones included.
  Future<Set<String>> knownFilePaths();
}
