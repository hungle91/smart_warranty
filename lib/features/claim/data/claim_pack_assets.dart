import 'dart:typed_data';

import '../../../core/files/pdf_rasterizer.dart';
import '../../../core/utils/result.dart';
import '../../attachments/application/attachment_use_cases.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_repository.dart';
import '../../service_history/domain/claim.dart';
import '../domain/claim_pack.dart';

/// Reads what a claim file shows: the claim's fault photos and the item's
/// receipts and warranty cards. A PDF gives its first
/// [claimPackPagesPerFile] pages. Anything that cannot be read is counted,
/// not thrown.
class ClaimPackAssets {
  const ClaimPackAssets({
    required this.repository,
    required this.open,
    required this.rasterizer,
  });

  final AttachmentRepository repository;
  final OpenAttachment open;
  final PdfRasterizer rasterizer;

  Future<ClaimPackImages> load(Claim claim) async {
    var skipped = 0;

    Future<List<Uint8List>> pagesOf(Attachment a) async {
      final opened = await open(a.id);
      if (opened is! Ok<AttachmentContent>) {
        skipped++;
        return const [];
      }
      final bytes = switch (opened.value) {
        InMemoryContent(:final bytes) => bytes,
      };
      if (!a.isPdf) return [bytes];
      try {
        return [
          await for (final page
              in rasterizer
                  .pages(bytes, limit: claimPackPagesPerFile)
                  .take(claimPackPagesPerFile))
            page.png,
        ];
      } on Object {
        skipped++;
        return const [];
      }
    }

    Future<List<List<Uint8List>>> files(
      List<Attachment> all,
      AttachmentKind kind,
    ) async {
      final found = <List<Uint8List>>[];
      for (final a in all.where((a) => a.kind == kind)) {
        final pages = await pagesOf(a);
        if (pages.isNotEmpty) found.add(pages);
      }
      return found;
    }

    final ofItem = await repository.watchByItem(claim.itemId).first;
    final ofClaim = await repository.watchByEvent(claim.id).first;
    final faultPhotos = [
      for (final a in ofClaim.where((a) => !a.isPdf)) ...await pagesOf(a),
    ];
    final receipts = await files(ofItem, AttachmentKind.receipt);
    final warrantyCards = await files(ofItem, AttachmentKind.warrantyCard);
    return ClaimPackImages(
      faultPhotos: faultPhotos,
      receipts: receipts,
      warrantyCards: warrantyCards,
      skipped: skipped,
    );
  }
}
