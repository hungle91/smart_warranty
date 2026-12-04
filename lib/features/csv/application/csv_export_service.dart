import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../attachments/application/attachment_share_controller.dart';
import '../../household/domain/member_repository.dart';
import '../../items/domain/item_repository.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/domain/classifier_repository.dart';
import '../domain/csv_exporter.dart';

class CsvExportService {
  CsvExportService({
    required this.items,
    required this.categories,
    required this.rooms,
    required this.members,
    required this.exporter,
    required this.dir,
    required this.sharer,
    required this.clock,
    required this.expiringSoonDays,
  });

  final ItemRepository items;
  final ClassifierRepository categories;
  final ClassifierRepository rooms;
  final MemberRepository members;
  final CsvExporter exporter;
  final Directory dir;
  final FileSharer sharer;
  final Clock clock;
  final int Function() expiringSoonDays;

  /// Writes every live item to a file, opens the share sheet, then removes
  /// the file whatever the user did.
  Future<Result<void>> exportAndShare({
    required String delimiter,
    required String Function(Classifier) displayName,
  }) async {
    File? file;
    try {
      final now = clock();
      final all = await items.watchAll().first;
      final categoryNames = await _names(categories, displayName);
      final text = exporter.export(
        all,
        categoryNames: categoryNames,
        roomNames: await _names(rooms, displayName),
        memberNames: {for (final m in await members.list()) m.id: m.name},
        today: now,
        expiringSoonDays: expiringSoonDays(),
        delimiter: delimiter,
      );
      dir.createSync(recursive: true);
      final name = 'smart-warranty-${_stamp(now)}.csv';
      file = File(p.join(dir.path, name))..writeAsStringSync(text);
      await sharer(file, name: name, mimeType: 'text/csv');
      return const Ok(null);
    } on Object catch (e) {
      return Err(UnknownFailure('$e'));
    } finally {
      try {
        if (file != null && file.existsSync()) file.deleteSync();
      } on FileSystemException {
        // The folder is emptied on the next start.
      }
    }
  }

  Future<Map<String, String>> _names(
    ClassifierRepository repo,
    String Function(Classifier) displayName,
  ) async => {
    for (final c in await repo.list(includeHidden: true)) c.id: displayName(c),
  };

  String _stamp(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}${two(d.month)}${two(d.day)}';
  }
}
