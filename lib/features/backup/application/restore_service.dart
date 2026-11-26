import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/files/attachment_processor.dart';
import '../../../core/files/attachment_store.dart';
import '../../../core/utils/result.dart';
import '../../reminders/domain/reminder_sync.dart';
import '../domain/backup.dart';
import '../domain/restore.dart';

class RestoreService {
  RestoreService({
    required this.db,
    required this.crypto,
    required this.store,
    required this.processor,
    required this.reminders,
    this.dbFailure,
  });

  final AppDatabase db;
  final Result<CryptoService> crypto;
  final Result<AttachmentStore> store;
  final AttachmentProcessor processor;
  final ReminderSync reminders;

  /// Set when the real database failed to open and [db] is a throwaway
  /// in-memory one: a restore into it would vanish on the next launch.
  final AppFailure? dbFailure;

  /// Merges the backup into this phone's data and disposes [session].
  Future<Result<RestoreSummary>> apply(
    RestoreSession session, [
    RestoreOptions options = const RestoreOptions(),
  ]) async {
    final written = <String>[];
    final storeValue = switch (store) {
      Ok(:final value) => value,
      Err() => null,
    };
    final input = InputFileStream(session.zip.path);
    try {
      if (dbFailure case final failure?) return Err(failure);
      final c = crypto;
      final s = store;
      if (c is! Ok<CryptoService> || s is! Ok<AttachmentStore>) {
        return Err(
          c is Err<CryptoService>
              ? c.failure
              : (s as Err<AttachmentStore>).failure,
        );
      }
      final archive = ZipDecoder().decodeStream(input);
      final plan = await _plan(session, options, c.value);

      var skippedAttachments = plan.skippedAttachments;
      final attachmentRows = <AttachmentsCompanion>[];
      for (final a in plan.attachments) {
        final id = a['id'] as String;
        final bytes = archive.findFile('files/$id')?.readBytes();
        final processed = bytes == null
            ? null
            : await processor.process(Uint8List.fromList(bytes));
        if (bytes == null || processed is! Ok<ProcessedAttachment>) {
          skippedAttachments++;
          continue;
        }
        final put = await s.value.put(
          id,
          Uint8List.fromList(bytes),
          processed.value.thumbnail,
        );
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
          if (session.thumbnailsOnly) 'sizeBytes': bytes.length,
          if (session.thumbnailsOnly) 'sha256': session.usableFiles[id],
        });
        attachmentRows.add(row.toCompanion(false));
      }

      await db.transaction(() async {
        for (final r in plan.categories) {
          await db.into(db.categories).insert(r);
        }
        for (final r in plan.rooms) {
          await db.into(db.rooms).insert(r);
        }
        for (final r in plan.newItems) {
          await db.into(db.items).insert(r);
        }
        for (final r in plan.replacedItems) {
          await db.into(db.items).insertOnConflictUpdate(r);
        }
        for (final r in attachmentRows) {
          await db.into(db.attachments).insert(r);
        }
        for (final r in plan.reminders) {
          await db.into(db.reminders).insert(r);
        }
        for (final r in plan.settings) {
          await db.into(db.settings).insert(r);
        }
        await db.reindexSearchKeys();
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
        ),
      );
    } on Object catch (e) {
      await storeValue?.delete(written);
      return Err(
        e is FormatException || e is TypeError
            ? const ValidationFailure('corrupted', [RestoreError.corrupted])
            : UnknownFailure(e.toString()),
      );
    } finally {
      input.closeSync();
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
      final row = CategoryRow.fromJson(j);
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
      final row = RoomRow.fromJson(j);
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

    final newItems = <ItemsCompanion>[];
    final replacedItems = <ItemsCompanion>[];
    var skippedItems = 0;
    final itemIds = {...localItems.keys};
    for (final j in t['items'] ?? const <Map<String, dynamic>>[]) {
      final id = j['id'] as String;
      final local = localItems[id];
      final replace =
          local != null &&
          options.replaceIfNewer &&
          local.deletedAt == null &&
          (j['updatedAt'] as int) > local.updatedAt;
      if (local != null && !replace) {
        skippedItems++;
        continue;
      }
      final serial = _text(j['serial']);
      final invoiceNo = _text(j['invoiceNo']);
      final notes = _text(j['notes']);
      final category = categoryMap[j['categoryId']] ?? j['categoryId'];
      final room = roomMap[j['roomId']] ?? j['roomId'];
      final row = ItemRow.fromJson({
        ...j,
        'categoryId': localCategories.containsKey(category) ? category : null,
        'roomId': localRooms.containsKey(room) ? room : null,
        if (replace) 'rev': local.rev + 1,
      });
      final companion = row
          .copyWith(
            serialEnc: Value(
              serial == null
                  ? null
                  : await crypto.encryptField(
                      serial,
                      'items',
                      'serial_enc',
                      id,
                    ),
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
          )
          .toCompanion(false);
      (replace ? replacedItems : newItems).add(companion);
      itemIds.add(id);
    }

    final attachments = <Map<String, dynamic>>[];
    var skippedAttachments = 0;
    for (final a in t['attachments'] ?? const <Map<String, dynamic>>[]) {
      if (localAttachments.contains(a['id']) ||
          !itemIds.contains(a['itemId'])) {
        continue;
      }
      if (session.usableFiles.containsKey(a['id'])) {
        attachments.add(a);
      } else {
        skippedAttachments++;
      }
    }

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
      newItems: newItems,
      replacedItems: replacedItems,
      skippedItems: skippedItems,
      attachments: attachments,
      skippedAttachments: skippedAttachments,
      reminders: reminders,
      settings: settings,
    );
  }

  static String? _text(Object? v) => v is String && v.isNotEmpty ? v : null;
}

class _Plan {
  const _Plan({
    required this.categories,
    required this.rooms,
    required this.newItems,
    required this.replacedItems,
    required this.skippedItems,
    required this.attachments,
    required this.skippedAttachments,
    required this.reminders,
    required this.settings,
  });

  final List<CategoriesCompanion> categories;
  final List<RoomsCompanion> rooms;
  final List<ItemsCompanion> newItems;
  final List<ItemsCompanion> replacedItems;
  final int skippedItems;
  final List<Map<String, dynamic>> attachments;
  final int skippedAttachments;
  final List<RemindersCompanion> reminders;
  final List<SettingsCompanion> settings;
}
