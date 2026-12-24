import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/files/attachment_processor.dart';
import '../../../core/files/attachment_store.dart';
import '../../../core/settings_store.dart';
import '../../../core/utils/result.dart';
import '../../reminders/domain/reminder_sync.dart';
import '../../service_history/data/drift_claim_repository.dart';
import '../../service_history/data/drift_repair_repository.dart';
import '../../service_history/domain/claim.dart';
import '../data/zip_entry_reader.dart';
import '../domain/backup.dart';
import '../domain/restore.dart';

const _sqliteConstraint = 19;

class RestoreService {
  RestoreService({
    required this.db,
    required this.crypto,
    required this.store,
    required this.processor,
    required this.reminders,
    this.openFailure,
  });

  final AppDatabase db;
  final Result<CryptoService> crypto;
  final Result<AttachmentStore> store;
  final AttachmentProcessor processor;
  final ReminderSync reminders;

  /// Set when the database or the keystore failed to open: [db] may be a
  /// throwaway in-memory one, and a restore into it would vanish.
  final AppFailure? openFailure;

  /// Merges the backup into this phone's data and disposes [session].
  /// [onProgress] hears how many of the planned files are handled so far.
  Future<Result<RestoreSummary>> apply(
    RestoreSession session, [
    RestoreOptions options = const RestoreOptions(),
    void Function(int done, int total)? onProgress,
  ]) async {
    final written = <String>[];
    final storeValue = switch (store) {
      Ok(:final value) => value,
      Err() => null,
    };
    ZipEntryReader? zip;
    try {
      if (openFailure case final failure?) return Err(failure);
      final c = crypto;
      final s = store;
      if (c is! Ok<CryptoService> || s is! Ok<AttachmentStore>) {
        return Err(
          c is Err<CryptoService>
              ? c.failure
              : (s as Err<AttachmentStore>).failure,
        );
      }
      final plan = await _plan(session, options, c.value);

      var skippedAttachments = plan.skippedAttachments;
      final attachmentRows = <AttachmentsCompanion>[];
      final total = plan.attachments.length;
      if (total > 0) zip = await ZipEntryReader.open(session.zip.path);
      for (final (i, a) in plan.attachments.indexed) {
        onProgress?.call(i, total);
        final id = a['id'] as String;
        final bytes = await zip!.read('files/$id');
        final processed = bytes == null
            ? null
            : await processor.describe(bytes);
        if (bytes == null || processed is! Ok<ProcessedAttachment>) {
          skippedAttachments++;
          continue;
        }
        final put = await s.value.put(id, bytes, processed.value.thumbnail);
        if (put is Err<StoredFiles>) {
          await s.value.delete(written);
          return Err(put.failure);
        }
        final stored = (put as Ok<StoredFiles>).value;
        written.addAll([stored.blobPath, ?stored.thumbPath]);
        final row = AttachmentRow.fromJson({
          ...a,
          'blobPath': stored.blobPath,
          'thumbPath': stored.thumbPath,
          // The file may be a thumbnail, or an old backup's thumbnail of a
          // PDF: describe what was stored. The hash was checked against
          // these bytes when the backup was opened.
          'sizeBytes': bytes.length,
          'sha256': stored.sha256 ?? session.usableFiles[id],
          'mimeType': processed.value.mimeType,
        });
        attachmentRows.add(row.toCompanion(false));
      }
      onProgress?.call(total, total);

      await db.transaction(() async {
        for (final r in plan.categories) {
          await db.into(db.categories).insert(r);
        }
        for (final r in plan.rooms) {
          await db.into(db.rooms).insert(r);
        }
        for (final r in plan.members) {
          await db.into(db.householdMembers).insert(r);
        }
        for (final r in plan.newItems) {
          await db.into(db.items).insert(r);
        }
        for (final r in plan.replacedItems) {
          await db.into(db.items).insertOnConflictUpdate(r);
        }
        for (final r in plan.repairedItems) {
          await (db.update(
            db.items,
          )..where((t) => t.id.equals(r.id.value))).write(r);
        }
        for (final r in attachmentRows) {
          await db.into(db.attachments).insert(r);
        }
        // A replaced item takes the backup's coverages in place of its own.
        await (db.delete(db.coverages)..where(
              (t) => t.itemId.isIn([
                for (final r in plan.replacedItems) r.id.value,
              ]),
            ))
            .go();
        for (final r in plan.coverages) {
          await db.into(db.coverages).insert(r);
        }
        for (final r in plan.serviceEvents) {
          await db.into(db.serviceEvents).insert(r);
        }
        for (final r in plan.reminders) {
          await db.into(db.reminders).insert(r);
        }
        for (final r in plan.settings) {
          await db.into(db.settings).insert(r);
        }
        await db.reindexSearchKeys();
        await db.refreshCoverageEnd();
        await (db.delete(
          db.settings,
        )..where((t) => t.key.equals(keyResetNoticeKey))).go();
      });
      written.clear();

      try {
        await reminders.syncAll();
      } on Object {
        // The data is in; reminders catch up the next time the app syncs.
      }
      return Ok(
        RestoreSummary(
          added: plan.newItems.length,
          replaced: plan.replacedItems.length,
          skipped: plan.skippedItems,
          skippedAttachments: skippedAttachments,
          repaired: plan.repaired,
          damaged: session.preview.damaged,
        ),
      );
    } on Object catch (e) {
      await storeValue?.delete(written);
      return Err(
        e is FormatException ||
                e is TypeError ||
                (e is SqliteException && e.resultCode == _sqliteConstraint)
            ? const ValidationFailure('corrupted', [RestoreError.corrupted])
            : UnknownFailure(e.toString()),
      );
    } finally {
      await zip?.close();
      await session.dispose();
    }
  }

  Future<_Plan> _plan(
    RestoreSession session,
    RestoreOptions options,
    CryptoService crypto,
  ) async {
    final t = session.tables;
    final localItems = {
      for (final r in await db.select(db.items).get()) r.id: r,
    };
    final localCategories = {
      for (final r in await db.select(db.categories).get())
        r.id: r.name?.toLowerCase(),
    };
    final localRooms = {
      for (final r in await db.select(db.rooms).get())
        r.id: r.name?.toLowerCase(),
    };
    final localAttachments = {
      for (final r in await db.select(db.attachments).get()) r.id,
    };
    final localReminders = {
      for (final r in await db.select(db.reminders).get()) r.id,
    };
    final localSettings = {
      for (final r in await db.select(db.settings).get()) r.key,
    };

    final categoryMap = <String, String>{};
    final categories = <CategoriesCompanion>[];
    final seenCategoryNames = {...localCategories.values.nonNulls};
    for (final j in t['categories'] ?? const <Map<String, dynamic>>[]) {
      final row = CategoryRow.fromJson({'rev': 0, ...j});
      if (localCategories.containsKey(row.id)) continue;
      final name = row.name?.toLowerCase();
      if (name != null && seenCategoryNames.contains(name)) {
        final same = localCategories.entries.where((e) => e.value == name);
        if (same.isNotEmpty) categoryMap[row.id] = same.first.key;
        continue;
      }
      if (name != null) seenCategoryNames.add(name);
      localCategories[row.id] = name;
      categories.add(row.toCompanion(false));
    }

    final roomMap = <String, String>{};
    final rooms = <RoomsCompanion>[];
    final seenRoomNames = {...localRooms.values.nonNulls};
    for (final j in t['rooms'] ?? const <Map<String, dynamic>>[]) {
      final row = RoomRow.fromJson({'rev': 0, ...j});
      if (localRooms.containsKey(row.id)) continue;
      final name = row.name?.toLowerCase();
      if (name != null && seenRoomNames.contains(name)) {
        final same = localRooms.entries.where((e) => e.value == name);
        if (same.isNotEmpty) roomMap[row.id] = same.first.key;
        continue;
      }
      if (name != null) seenRoomNames.add(name);
      localRooms[row.id] = name;
      rooms.add(row.toCompanion(false));
    }

    final localMembers = {
      for (final r in await db.select(db.householdMembers).get())
        r.id: r.name.toLowerCase(),
    };
    final memberMap = <String, String>{};
    final members = <HouseholdMembersCompanion>[];
    for (final j in t['household_members'] ?? const <Map<String, dynamic>>[]) {
      final row = MemberRow.fromJson({'rev': 0, ...j});
      if (localMembers.containsKey(row.id)) continue;
      final name = row.name.toLowerCase();
      final same = localMembers.entries.where((e) => e.value == name);
      if (same.isNotEmpty) {
        memberMap[row.id] = same.first.key;
        continue;
      }
      localMembers[row.id] = name;
      members.add(row.toCompanion(false));
    }

    final newItems = <ItemsCompanion>[];
    final replacedItems = <ItemsCompanion>[];
    final repairedItems = <ItemsCompanion>[];
    final repairable = <String>{};
    var skippedItems = 0;
    final itemIds = {...localItems.keys};
    final keyResetAt = int.tryParse(
      await SettingsStore(db).read(keyResetAtKey) ?? '',
    );
    for (final j in t['items'] ?? const <Map<String, dynamic>>[]) {
      final id = j['id'] as String;
      final local = localItems[id];
      final replace =
          local != null &&
          options.replaceIfNewer &&
          local.deletedAt == null &&
          (j['updatedAt'] as int) > local.updatedAt;
      if (local != null && !replace) {
        // Emptied by a key reset and not edited since: the backup's values
        // fill the fields back. Once filled, later restores leave them alone.
        final lostInReset =
            keyResetAt != null &&
            local.deletedAt == null &&
            local.updatedAt <= keyResetAt &&
            local.serialEnc == null &&
            local.invoiceNoEnc == null &&
            local.notesEnc == null;
        if (!lostInReset) {
          skippedItems++;
          continue;
        }
        repairable.add(id);
        final enc = await _encrypted(crypto, id, j);
        if ((enc.serialEnc.value ??
                enc.invoiceNoEnc.value ??
                enc.notesEnc.value) !=
            null) {
          repairedItems.add(enc.copyWith(id: Value(id)));
        }
        continue;
      }
      final category = categoryMap[j['categoryId']] ?? j['categoryId'];
      final room = roomMap[j['roomId']] ?? j['roomId'];
      // A backup made before members existed says nothing about them, so it
      // must not clear the one picked on this phone.
      final member = t.containsKey('household_members')
          ? memberMap[j['responsibleMemberId']] ?? j['responsibleMemberId']
          : local?.responsibleMemberId;
      final row = ItemRow.fromJson({
        ...j,
        'categoryId': localCategories.containsKey(category) ? category : null,
        'roomId': localRooms.containsKey(room) ? room : null,
        'responsibleMemberId': localMembers.containsKey(member) ? member : null,
        if (replace) 'rev': local.rev + 1,
      });
      final enc = await _encrypted(crypto, id, j);
      final companion = row
          .toCompanion(false)
          .copyWith(
            serialEnc: enc.serialEnc,
            serialHash: enc.serialHash,
            invoiceNoEnc: enc.invoiceNoEnc,
            notesEnc: enc.notesEnc,
          );
      (replace ? replacedItems : newItems).add(companion);
      itemIds.add(id);
    }

    // Events merge by id, like files. An item keeps one open claim: an open
    // one from the backup is left out when the item already has one.
    final localEvents = await db.select(db.serviceEvents).get();
    final eventIds = {for (final r in localEvents) r.id};
    final openClaimItems = {
      for (final r in localEvents)
        if (r.deletedAt == null && _isOpenClaim(r.type, r.status)) r.itemId,
    };
    final serviceEvents = <ServiceEventsCompanion>[];
    for (final j in t['service_events'] ?? const <Map<String, dynamic>>[]) {
      final id = j['id'] as String;
      if (eventIds.contains(id) || !itemIds.contains(j['itemId'])) continue;
      final row = ServiceEventRow.fromJson(j);
      if (_isOpenClaim(row.type, row.status) &&
          !openClaimItems.add(row.itemId)) {
        continue;
      }
      eventIds.add(id);
      final description = _text(j['description']);
      final reference = _text(j['reference']);
      final provider = _text(j['provider']);
      serviceEvents.add(
        row
            .toCompanion(false)
            .copyWith(
              descriptionEnc: Value(
                description == null
                    ? null
                    : await crypto.encryptField(
                        description,
                        DriftClaimRepository.table,
                        DriftClaimRepository.descriptionColumn,
                        id,
                      ),
              ),
              referenceEnc: Value(
                reference == null
                    ? null
                    : await crypto.encryptField(
                        reference,
                        DriftClaimRepository.table,
                        DriftClaimRepository.referenceColumn,
                        id,
                      ),
              ),
              providerEnc: Value(
                provider == null
                    ? null
                    : await crypto.encryptField(
                        provider,
                        DriftClaimRepository.table,
                        DriftRepairRepository.providerColumn,
                        id,
                      ),
              ),
            ),
      );
    }

    final attachments = <Map<String, dynamic>>[];
    var skippedAttachments = 0;
    for (final a in t['attachments'] ?? const <Map<String, dynamic>>[]) {
      if (localAttachments.contains(a['id']) ||
          !itemIds.contains(a['itemId']) ||
          // The file of an event that was left out would never show.
          (a['serviceEventId'] != null &&
              !eventIds.contains(a['serviceEventId']))) {
        continue;
      }
      if (session.usableFiles.containsKey(a['id'])) {
        attachments.add(a);
      } else {
        skippedAttachments++;
      }
    }
    final repaired = {
      for (final r in repairedItems) r.id.value,
      for (final a in attachments)
        if (repairable.contains(a['itemId'])) a['itemId'] as String,
    };
    skippedItems += repairable.length - repaired.length;

    // Coverages follow their item: an item kept as it is here keeps its own.
    final replacedIds = {for (final r in replacedItems) r.id.value};
    final coverageItems = {
      for (final r in newItems) r.id.value,
      ...replacedIds,
    };
    final localCoverages = {
      for (final r in await db.select(db.coverages).get())
        if (!replacedIds.contains(r.itemId)) r.id,
    };
    final coverages = <CoveragesCompanion>[
      for (final j in t['coverages'] ?? const <Map<String, dynamic>>[])
        if (!localCoverages.contains(j['id']) &&
            coverageItems.contains(j['itemId']))
          CoverageRow.fromJson(j).toCompanion(false),
    ];

    final reminders = <RemindersCompanion>[
      for (final j in t['reminders'] ?? const <Map<String, dynamic>>[])
        if (!localReminders.contains(j['id']) &&
            (j['itemId'] == null || itemIds.contains(j['itemId'])))
          ReminderRow.fromJson(j).toCompanion(false),
    ];
    final settings = <SettingsCompanion>[
      for (final j in t['settings'] ?? const <Map<String, dynamic>>[])
        if (backupSettingKeys.contains(j['key']) &&
            !localSettings.contains(j['key']))
          SettingRow.fromJson(j).toCompanion(false),
    ];

    return _Plan(
      categories: categories,
      rooms: rooms,
      members: members,
      newItems: newItems,
      replacedItems: replacedItems,
      repairedItems: repairedItems,
      repaired: repaired.length,
      skippedItems: skippedItems,
      attachments: attachments,
      skippedAttachments: skippedAttachments,
      coverages: coverages,
      serviceEvents: serviceEvents,
      reminders: reminders,
      settings: settings,
    );
  }

  static bool _isOpenClaim(String type, String? status) =>
      type == claimEventType && (ClaimStatus.fromCode(status)?.isOpen ?? false);

  /// The backup's plain serial, invoice number and notes, encrypted with
  /// this phone's key.
  static Future<ItemsCompanion> _encrypted(
    CryptoService crypto,
    String id,
    Map<String, dynamic> j,
  ) async {
    final serial = _text(j['serial']);
    final invoiceNo = _text(j['invoiceNo']);
    final notes = _text(j['notes']);
    return ItemsCompanion(
      serialEnc: Value(
        serial == null
            ? null
            : await crypto.encryptField(serial, 'items', 'serial_enc', id),
      ),
      serialHash: Value(
        serial == null ? null : await crypto.serialHash(serial),
      ),
      invoiceNoEnc: Value(
        invoiceNo == null
            ? null
            : await crypto.encryptField(
                invoiceNo,
                'items',
                'invoice_no_enc',
                id,
              ),
      ),
      notesEnc: Value(
        notes == null
            ? null
            : await crypto.encryptField(notes, 'items', 'notes_enc', id),
      ),
    );
  }

  static String? _text(Object? v) => v is String && v.isNotEmpty ? v : null;
}

class _Plan {
  const _Plan({
    required this.categories,
    required this.rooms,
    required this.members,
    required this.newItems,
    required this.replacedItems,
    required this.repairedItems,
    required this.repaired,
    required this.skippedItems,
    required this.attachments,
    required this.skippedAttachments,
    required this.coverages,
    required this.serviceEvents,
    required this.reminders,
    required this.settings,
  });

  final List<CategoriesCompanion> categories;
  final List<RoomsCompanion> rooms;
  final List<HouseholdMembersCompanion> members;
  final List<ItemsCompanion> newItems;
  final List<ItemsCompanion> replacedItems;
  final List<ItemsCompanion> repairedItems;

  /// Items that got encrypted fields or files back after a key reset.
  final int repaired;
  final int skippedItems;
  final List<Map<String, dynamic>> attachments;
  final int skippedAttachments;
  final List<CoveragesCompanion> coverages;
  final List<ServiceEventsCompanion> serviceEvents;
  final List<RemindersCompanion> reminders;
  final List<SettingsCompanion> settings;
}
