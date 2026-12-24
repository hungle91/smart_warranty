import 'package:drift/drift.dart';

@DataClassName('CategoryRow')
@TableIndex(name: 'idx_categories_name', columns: {#name}, unique: true)
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable().customConstraint('COLLATE NOCASE')();
  TextColumn get iconKey => text()();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get maintenanceDefaultDays => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RoomRow')
@TableIndex(name: 'idx_rooms_name', columns: {#name}, unique: true)
class Rooms extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable().customConstraint('COLLATE NOCASE')();
  TextColumn get iconKey => text()();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MemberRow')
@TableIndex(name: 'idx_household_members_name', columns: {#name}, unique: true)
class HouseholdMembers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().customConstraint(
    'NOT NULL COLLATE NOCASE CHECK(length(name) BETWEEN 1 AND 40)',
  )();
  TextColumn get role => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ItemRow')
@TableIndex(name: 'idx_items_name', columns: {#name})
@TableIndex(name: 'idx_items_warranty_end', columns: {#warrantyEnd})
@TableIndex(name: 'idx_items_coverage_end', columns: {#coverageEnd})
@TableIndex(name: 'idx_items_category_id', columns: {#categoryId})
@TableIndex(name: 'idx_items_room_id', columns: {#roomId})
@TableIndex(name: 'idx_items_barcode', columns: {#barcode})
@TableIndex(name: 'idx_items_serial_hash', columns: {#serialHash})
@TableIndex(name: 'idx_items_deleted_at', columns: {#deletedAt})
class Items extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()
      .withLength(min: 1, max: 160)
      .customConstraint(
        'NOT NULL COLLATE NOCASE CHECK(length(name) BETWEEN 1 AND 160)',
      )();
  TextColumn get categoryId => text().nullable().customConstraint(
    'REFERENCES categories(id) ON DELETE SET NULL',
  )();
  TextColumn get roomId => text().nullable().customConstraint(
    'REFERENCES rooms(id) ON DELETE SET NULL',
  )();
  TextColumn get brand => text().nullable()();
  TextColumn get model => text().nullable()();
  BlobColumn get serialEnc => blob().nullable()();
  TextColumn get serialHash => text().nullable()();
  TextColumn get barcode => text().nullable()();
  IntColumn get purchaseDate => integer().nullable()();
  IntColumn get priceMinor => integer().nullable()();
  TextColumn get currency => text().nullable()();
  TextColumn get retailer => text().nullable()();
  BlobColumn get invoiceNoEnc => blob().nullable()();
  IntColumn get warrantyMonths => integer().nullable()();
  IntColumn get warrantyEnd => integer().nullable()();
  BlobColumn get notesEnc => blob().nullable()();
  TextColumn get responsibleMemberId => text().nullable().customConstraint(
    'REFERENCES household_members(id) ON DELETE SET NULL',
  )();
  BoolColumn get remindersEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get reminderOffsetsOverride => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();
  TextColumn get searchKey => text().withDefault(const Constant(''))();
  TextColumn get nameKey => text().withDefault(const Constant(''))();

  /// The furthest of [warrantyEnd] and the item's extended warranties, kept
  /// by `AppDatabase.refreshCoverageEnd`. Status, sorting and reminders read
  /// this one.
  IntColumn get coverageEnd => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('AttachmentRow')
@TableIndex(name: 'idx_attachments_item_id', columns: {#itemId})
@TableIndex(name: 'idx_attachments_deleted_at', columns: {#deletedAt})
class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get itemId => text().customConstraint(
    'NOT NULL REFERENCES items(id) ON DELETE CASCADE',
  )();
  TextColumn get serviceEventId => text().nullable()();
  TextColumn get kind => text()();
  TextColumn get mimeType => text()();
  TextColumn get fileName => text()();
  TextColumn get blobPath => text().unique()();
  TextColumn get thumbPath => text().nullable()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();
  TextColumn get source => text()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CoverageRow')
@TableIndex(name: 'idx_coverages_item_id', columns: {#itemId})
class Coverages extends Table {
  TextColumn get id => text()();
  TextColumn get itemId => text().customConstraint(
    'NOT NULL REFERENCES items(id) ON DELETE CASCADE',
  )();
  TextColumn get kind => text()();
  TextColumn get label => text().nullable()();
  IntColumn get startDate => integer()();
  IntColumn get endDate =>
      integer().customConstraint('NOT NULL CHECK(end_date >= start_date)')();
  TextColumn get provider => text().nullable()();
  IntColumn get costMinor => integer().nullable()();
  TextColumn get currency => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One thing that happened to an item after it was bought: a warranty claim
/// (`CLAIM`) or a repair (`REPAIR`, whose columns came with v10). Maintenance
/// adds its own columns when it arrives (design section 4).
@DataClassName('ServiceEventRow')
@TableIndex(name: 'idx_service_events_item_id', columns: {#itemId})
class ServiceEvents extends Table {
  TextColumn get id => text()();
  TextColumn get itemId => text().customConstraint(
    'NOT NULL REFERENCES items(id) ON DELETE CASCADE',
  )();
  TextColumn get type => text()();
  IntColumn get eventDate => integer()();
  TextColumn get status => text().nullable()();
  BlobColumn get descriptionEnc => blob().nullable()();
  BlobColumn get referenceEnc => blob().nullable()();
  TextColumn get followUpReminderId => text().nullable()();
  BlobColumn get providerEnc => blob().nullable()();
  IntColumn get costMinor => integer().nullable()();
  TextColumn get currency => text().nullable()();
  IntColumn get repairWarrantyEnd => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ReminderRow')
@TableIndex(name: 'idx_reminders_item_id', columns: {#itemId})
class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get itemId => text().nullable().customConstraint(
    'REFERENCES items(id) ON DELETE CASCADE',
  )();
  TextColumn get type => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  IntColumn get dueDate => integer()();
  IntColumn get timeOfDay => integer().withDefault(const Constant(540))();
  IntColumn get repeatDays => integer().withDefault(const Constant(0))();
  TextColumn get status => text()();
  IntColumn get snoozedUntil => integer().nullable()();
  IntColumn get lastNotifiedOn => integer().nullable()();
  IntColumn get notificationId => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EntitlementCacheRow')
class EntitlementCache extends Table {
  // The analyzer reads `id` inside check() as recursion; drift documents this form.
  // ignore: recursive_getters
  IntColumn get id => integer().check(id.equals(1))();
  BoolColumn get isPremium => boolean()();
  TextColumn get productId => text().nullable()();
  IntColumn get expiresAt => integer().nullable()();
  BoolColumn get willRenew => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer()();

  /// Server time of the newest CustomerInfo seen, so a copy the SDK replays
  /// from its own cache can be told apart from a fresh answer.
  IntColumn get requestDate => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
