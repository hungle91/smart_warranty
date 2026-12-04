import 'package:uuid/uuid.dart';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../household/domain/member_repository.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item.dart';
import '../../items/domain/item_repository.dart';
import '../../reminders/domain/reminder_sync.dart';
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

abstract interface class CsvImporter {
  Future<Result<CsvImportResult>> import(
    CsvAnalysis analysis, {
    CsvMapping? mapping,
    required String fallbackCurrency,
    required String Function(Classifier) displayName,
    int? maxItems,
    bool dryRun,
  });
}

class CsvImportService implements CsvImporter {
  CsvImportService({
    required this.db,
    required this.items,
    required this.categories,
    required this.rooms,
    required this.members,
    required this.crypto,
    required this.reminders,
    required this.clock,
    this.openFailure,
  });

  final AppDatabase db;
  final ItemRepository items;
  final ClassifierRepository categories;
  final ClassifierRepository rooms;
  final MemberRepository members;
  final Result<CryptoService> crypto;
  final ReminderSync reminders;
  final Clock clock;

  /// Set when the database or the keystore failed to open: rows could go
  /// into an in-memory stand-in and vanish on the next launch.
  final AppFailure? openFailure;

  /// Adds the rows of [analysis] in one transaction; nothing is written if any
  /// step fails. [maxItems] is how many items may still be added, null for no
  /// limit. [displayName] is how a built-in category or room is named to the
  /// user, which is what the file's names are matched against. [dryRun] counts
  /// what an import would do and writes nothing.
  @override
  Future<Result<CsvImportResult>> import(
    CsvAnalysis analysis, {
    CsvMapping? mapping,
    required String fallbackCurrency,
    required String Function(Classifier) displayName,
    int? maxItems,
    bool dryRun = false,
  }) async {
    if (openFailure case final failure?) return Err(failure);
    final c = crypto;
    if (c is! Ok<CryptoService>) return Err((c as Err<CryptoService>).failure);
    try {
      final parsed = _parse(
        analysis,
        mapping ?? analysis.mapping,
        fallbackCurrency,
      );
      final plan = await _dedupe(c.value, parsed.drafts, maxItems);
      final counts = CsvImportResult(
        imported: plan.accepted.length,
        duplicates: plan.duplicates,
        overLimit: plan.overLimit,
        invalid: parsed.invalid,
      );
      if (dryRun) return Ok(counts);
      await db.transaction(() async {
        final categoryIds = await _resolve(categories, [
          for (final d in plan.accepted) d.draft.categoryName,
        ], displayName);
        final roomIds = await _resolve(rooms, [
          for (final d in plan.accepted) d.draft.roomName,
        ], displayName);
        final memberIds = await _resolveMembers([
          for (final d in plan.accepted) d.draft.memberName,
        ]);
        final result = await items.createMany([
          for (final (:draft, :id) in plan.accepted)
            draft.item.copyWith(
              id: id,
              categoryId: categoryIds[draft.categoryName?.toLowerCase()],
              roomId: roomIds[draft.roomName?.toLowerCase()],
              responsibleMemberId: memberIds[draft.memberName?.toLowerCase()],
            ),
        ]);
        if (result is Err<void>) throw _Abort(result.failure);
      });
      await reminders.notifyChanged();
      return Ok(counts);
    } on _Abort catch (e) {
      return Err(e.failure);
    } on Object catch (e) {
      return Err(UnknownFailure('$e'));
    }
  }

  ({List<CsvInvalidRow> invalid, List<({CsvDraft draft, String? id})> drafts})
  _parse(CsvAnalysis analysis, CsvMapping mapping, String fallbackCurrency) {
    final today = dateOnly(clock());
    final invalid = <CsvInvalidRow>[];
    final drafts = <({CsvDraft draft, String? id})>[];
    for (final (i, cells) in analysis.rows.indexed) {
      final outcome = parseCsvRow(
        cells,
        i + 2,
        mapping,
        fallbackCurrency: fallbackCurrency,
        today: today,
      );
      switch (outcome) {
        case null:
          break;
        case CsvInvalidRow():
          invalid.add(outcome);
        case CsvDraft(:final id):
          final usable = id != null && _uuid.hasMatch(id) ? id : null;
          drafts.add((draft: outcome, id: usable));
      }
    }
    return (invalid: invalid, drafts: drafts);
  }

  Future<
    ({
      List<({CsvDraft draft, String id})> accepted,
      int duplicates,
      int overLimit,
    })
  >
  _dedupe(
    CryptoService crypto,
    List<({CsvDraft draft, String? id})> drafts,
    int? maxItems,
  ) async {
    // Deleted items count too: inserting their id again would hit the key.
    final knownIds = await items.allIds();
    final knownKeys = {
      for (final item in await items.watchAll().first)
        await _dedupeKey(crypto, item),
    };
    final accepted = <({CsvDraft draft, String id})>[];
    var duplicates = 0;
    var overLimit = 0;
    for (final (:draft, :id) in drafts) {
      final key = await _dedupeKey(crypto, draft.item);
      if (id != null ? knownIds.contains(id) : knownKeys.contains(key)) {
        duplicates++;
      } else if (maxItems != null && accepted.length >= maxItems) {
        overLimit++;
      } else {
        knownKeys.add(key);
        final newId = id ?? const Uuid().v4();
        knownIds.add(newId);
        accepted.add((draft: draft, id: newId));
      }
    }
    return (accepted: accepted, duplicates: duplicates, overLimit: overLimit);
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

  Future<Map<String, String>> _resolveMembers(List<String?> names) async {
    final ids = {
      for (final m in await members.list()) m.name.toLowerCase(): m.id,
    };
    for (final name in names) {
      if (name == null) continue;
      final key = name.toLowerCase();
      if (ids.containsKey(key)) continue;
      switch (await members.create(name, null)) {
        case Ok(:final value):
          ids[key] = value.id;
        case Err(:final failure):
          throw _Abort(failure);
      }
    }
    return ids;
  }

  Future<String> _dedupeKey(CryptoService crypto, Item item) async {
    final serial = item.serial;
    final hash = serial == null || serial.isEmpty
        ? ''
        : await crypto.serialHash(serial);
    final purchase = item.purchaseDate;
    return '${item.name.trim().toLowerCase()}|$hash|'
        '${purchase == null ? '' : toEpochDay(purchase)}|'
        '${item.price?.minor ?? ''}';
  }
}
