import 'package:uuid/uuid.dart';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item_repository.dart';
import '../../taxonomy/domain/classifier.dart';
import '../../taxonomy/domain/classifier_repository.dart';
import '../domain/csv_header_map.dart';
import '../domain/csv_row_parser.dart';

class CsvImportResult {
  const CsvImportResult({
    required this.imported,
    required this.duplicates,
    required this.overLimit,
    required this.invalid,
  });

  final int imported;
  final int duplicates;

  /// Valid new rows left out because [CsvImportService.import] was given
  /// room for fewer items.
  final int overLimit;
  final List<CsvInvalidRow> invalid;
}

class _Abort implements Exception {
  const _Abort(this.failure);

  final AppFailure failure;
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

class CsvImportService {
  CsvImportService({
    required this.db,
    required this.items,
    required this.categories,
    required this.rooms,
    required this.crypto,
    required this.clock,
  });

  final AppDatabase db;
  final ItemRepository items;
  final ClassifierRepository categories;
  final ClassifierRepository rooms;
  final Result<CryptoService> crypto;
  final Clock clock;

  /// Adds the rows of [analysis] in one transaction; nothing is written if any
  /// step fails. [maxItems] is how many items may still be added, null for no
  /// limit. [displayName] is how a built-in category or room is named to the
  /// user, which is what the file's names are matched against.
  Future<Result<CsvImportResult>> import(
    CsvAnalysis analysis, {
    CsvMapping? mapping,
    required String fallbackCurrency,
    required String Function(Classifier) displayName,
    int? maxItems,
  }) async {
    final c = crypto;
    if (c is! Ok<CryptoService>) return Err((c as Err<CryptoService>).failure);
    final today = dateOnly(clock());
    final map = mapping ?? analysis.mapping;

    final invalid = <CsvInvalidRow>[];
    final drafts = <(CsvDraft, String?)>[];
    for (final (i, cells) in analysis.rows.indexed) {
      final outcome = parseCsvRow(
        cells,
        i + 2,
        map,
        fallbackCurrency: fallbackCurrency,
        today: today,
      );
      switch (outcome) {
        case null:
          break;
        case CsvInvalidRow():
          invalid.add(outcome);
        case CsvDraft(:final id):
          drafts.add((outcome, id != null && _uuid.hasMatch(id) ? id : null));
      }
    }

    final knownIds = {
      for (final row in await (db.selectOnly(
        db.items,
      )..addColumns([db.items.id])).get())
        row.read(db.items.id)!,
    };
    final knownKeys = {
      for (final item in await items.watchAll().first)
        await _key(
          c.value,
          item.name,
          item.serial,
          item.purchaseDate,
          item.price?.minor,
        ),
    };

    final accepted = <CsvDraft>[];
    final acceptedIds = <CsvDraft, String>{};
    var duplicates = 0;
    var overLimit = 0;
    for (final (draft, id) in drafts) {
      final item = draft.item;
      final String? key;
      if (id != null) {
        key = null;
        if (knownIds.contains(id)) {
          duplicates++;
          continue;
        }
      } else {
        key = await _key(
          c.value,
          item.name,
          item.serial,
          item.purchaseDate,
          item.price?.minor,
        );
        if (knownKeys.contains(key)) {
          duplicates++;
          continue;
        }
      }
      if (maxItems != null && accepted.length >= maxItems) {
        overLimit++;
        continue;
      }
      if (id != null) knownIds.add(id);
      if (key != null) knownKeys.add(key);
      accepted.add(draft);
      acceptedIds[draft] = id ?? const Uuid().v4();
    }

    try {
      await db.transaction(() async {
        final categoryIds = await _resolve(categories, [
          for (final d in accepted) d.categoryName,
        ], displayName);
        final roomIds = await _resolve(rooms, [
          for (final d in accepted) d.roomName,
        ], displayName);
        final result = await items.createMany([
          for (final d in accepted)
            d.item.copyWith(
              id: acceptedIds[d]!,
              categoryId: categoryIds[d.categoryName?.toLowerCase()],
              roomId: roomIds[d.roomName?.toLowerCase()],
            ),
        ]);
        if (result is Err<void>) throw _Abort(result.failure);
      });
    } on _Abort catch (e) {
      return Err(e.failure);
    }

    return Ok(
      CsvImportResult(
        imported: accepted.length,
        duplicates: duplicates,
        overLimit: overLimit,
        invalid: invalid,
      ),
    );
  }

  /// Lower-cased name to id, creating the names nobody has yet.
  Future<Map<String, String>> _resolve(
    ClassifierRepository repo,
    List<String?> names,
    String Function(Classifier) displayName,
  ) async {
    final ids = {
      for (final c in await repo.list(includeHidden: true))
        displayName(c).trim().toLowerCase(): c.id,
    };
    for (final name in names) {
      if (name == null) continue;
      final key = name.toLowerCase();
      if (ids.containsKey(key)) continue;
      switch (await repo.create(name)) {
        case Ok(:final value):
          ids[key] = value.id;
        case Err(:final failure):
          throw _Abort(failure);
      }
    }
    return ids;
  }

  Future<String> _key(
    CryptoService crypto,
    String name,
    String? serial,
    DateTime? purchase,
    int? minor,
  ) async {
    final hash = serial == null || serial.isEmpty
        ? ''
        : await crypto.serialHash(serial);
    return '${name.trim().toLowerCase()}|$hash|'
        '${purchase == null ? '' : toEpochDay(purchase)}|${minor ?? ''}';
  }
}
