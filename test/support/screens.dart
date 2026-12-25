import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/entitlements/entitlement_cache_store.dart';
import 'package:smart_warranty/core/entitlements/entitlement_service.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';
import 'package:smart_warranty/features/backup/presentation/auto_backup_page.dart';
import 'package:smart_warranty/features/backup/providers.dart';
import 'package:smart_warranty/features/entitlements/providers.dart';
import 'package:smart_warranty/features/csv/domain/csv_file_picker.dart';
import 'package:smart_warranty/features/csv/presentation/csv_import_page.dart';
import 'package:smart_warranty/features/csv/providers.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/presentation/room_sweep_page.dart';
import 'package:smart_warranty/features/items/presentation/same_receipt_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/lock/presentation/lock_screen.dart';
import 'package:smart_warranty/features/lock/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/paywall/presentation/paywall_page.dart';
import 'package:smart_warranty/features/reminders/presentation/reminder_form_page.dart';
import 'package:smart_warranty/features/scan/domain/parsed_receipt.dart';
import 'package:smart_warranty/features/scan/presentation/read_sheet.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import 'attachment_fakes.dart';
import 'entitlement_fakes.dart';
import 'fakes.dart';
import 'golden.dart';
import 'lock_fakes.dart';
import 'reminder_fakes.dart';

/// The new-item form with fakes, shared by the golden and accessibility tests.
Widget itemFormScreen({
  Brightness brightness = Brightness.light,
  DateTime? now,
}) => ProviderScope(
  overrides: [
    ...FakeAttachmentBackend().overrides,
    itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
    draftStoreProvider.overrideWithValue(FakeDraftStore()),
    classifierRepositoryProvider.overrideWith(
      (ref, kind) => FakeClassifierRepo(),
    ),
    initialSettingsProvider.overrideWithValue(const {}),
    deviceLocaleProvider.overrideWithValue('vi_VN'),
    if (now != null) clockProvider.overrideWithValue(() => now),
  ],
  child: goldenApp(brightness: brightness, home: const ItemFormPage()),
);

class _CsvPicker implements CsvFilePicker {
  const _CsvPicker();

  @override
  Future<Result<CsvPicked?>> pick() async => Ok(
    CsvPicked(
      'do-gia-dung.csv',
      Uint8List.fromList(
        utf8.encode(
          'Tên,Ngày mua,Giá,Thời hạn BH,Ghi chú khác\n'
          'Tivi Samsung 55,12/11/2025,14990000,24,Mua trả góp\n'
          'Tủ lạnh LG,03/02/2025,abc,12,\n',
        ),
      ),
    ),
  );
}

/// CSV import before a file is picked; tap "Chọn tệp" to reach the matcher.
Widget csvImportScreen({
  Brightness brightness = Brightness.light,
  DateTime? now,
}) => ProviderScope(
  overrides: [
    csvFilePickerProvider.overrideWithValue(const _CsvPicker()),
    itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
    initialSettingsProvider.overrideWithValue(const {}),
    deviceLocaleProvider.overrideWithValue('vi_VN'),
    if (now != null) clockProvider.overrideWithValue(() => now),
  ],
  child: goldenApp(brightness: brightness, home: const CsvImportPage()),
);

/// The paywall with three offers. Call inside a test: it registers the teardown.
Widget paywallScreen({Brightness brightness = Brightness.light}) {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final service = EntitlementService(
    gateway: FakeGateway()
      ..packages = const [
        PremiumPackage(
          plan: PremiumPlan.yearly,
          priceText: '299.000 ₫',
          priceAmount: 299000,
          hasTrial: true,
          trialDays: 7,
        ),
        PremiumPackage(
          plan: PremiumPlan.monthly,
          priceText: '39.000 ₫',
          priceAmount: 39000,
          hasTrial: false,
        ),
        PremiumPackage(
          plan: PremiumPlan.lifetime,
          priceText: '699.000 ₫',
          priceAmount: 699000,
          hasTrial: false,
        ),
      ],
    cache: EntitlementCacheStore(db, DateTime.now),
    clock: DateTime.now,
    apiKey: 'key',
  );
  addTearDown(service.dispose);
  return ProviderScope(
    overrides: [entitlementServiceProvider.overrideWithValue(service)],
    child: goldenApp(
      brightness: brightness,
      home: const PaywallPage(reason: BlockReason.ocrLimit),
    ),
  );
}

/// Automatic backups turned on, into a folder on the phone itself, which is
/// the state with the most on the page.
Widget autoBackupScreen({Brightness brightness = Brightness.light}) {
  final now = DateTime(2026, 6, 15, 9);
  final settings = FakeSettingsStore()
    ..written.addAll(
      const AutoBackupConfig(
        enabled: true,
        folder: BackupFolderInfo(
          token: 'folder',
          name: 'SmartWarranty',
          place: BackupPlace.device,
        ),
        installTag: 'k3x9',
      ).toMap(),
    )
    ..written.addAll(
      const AutoBackupState()
          .succeeded(
            at: now.subtract(const Duration(days: 2)),
            digest: 'digest',
            bytes: 5 * 1024 * 1024,
            versions: 3,
          )
          .toMap(),
    );
  return ProviderScope(
    overrides: [
      settingsStoreProvider.overrideWithValue(settings),
      clockProvider.overrideWithValue(() => now),
      featureGateProvider.overrideWithValue(
        (feature, {itemId}) async => const Allowed(),
      ),
      autoBackupEstimateProvider.overrideWith(
        (ref, thumbnailsOnly) async => (thumbnailsOnly ? 2 : 12) * 1024 * 1024,
      ),
    ],
    child: goldenApp(brightness: brightness, home: const AutoBackupPage()),
  );
}

/// A new custom reminder for one item; tap "Lưu" to show the errors.
Widget reminderFormScreen({
  Brightness brightness = Brightness.light,
  required DateTime now,
}) => ProviderScope(
  overrides: [
    ...reminderOverrides(FakeReminderStore()),
    itemRepositoryProvider.overrideWithValue(
      FakeItemRepo(
        items: [Item(id: 'i1', name: 'Máy giặt LG')],
      ),
    ),
    initialSettingsProvider.overrideWithValue(const {}),
    clockProvider.overrideWithValue(() => now),
  ],
  child: goldenApp(
    brightness: brightness,
    home: const ReminderFormPage(itemId: 'i1'),
  ),
);

/// The lock screen after the user dismissed the system prompt.
Widget lockScreen({Brightness brightness = Brightness.light}) => ProviderScope(
  overrides: [
    initialSettingsProvider.overrideWithValue(const {
      'app_lock_enabled': 'true',
    }),
    settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
    authGatewayProvider.overrideWithValue(FakeAuthGateway()..result = false),
    secureWindowProvider.overrideWithValue(FakeSecureWindow()),
  ],
  child: goldenApp(brightness: brightness, home: const LockScreen()),
);

/// Room Sweep on its first step; pick "Phòng khách" to reach the item step.
Widget roomSweepScreen({
  Brightness brightness = Brightness.light,
  required DateTime now,
}) => ProviderScope(
  overrides: [
    ...FakeAttachmentBackend().overrides,
    itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
    classifierRepositoryProvider.overrideWith(
      (ref, kind) => FakeClassifierRepo(systemClassifiers(kind)),
    ),
    initialSettingsProvider.overrideWithValue(const {}),
    clockProvider.overrideWithValue(() => now),
  ],
  child: goldenApp(brightness: brightness, home: const RoomSweepPage()),
);

/// The other items of a receipt, with a name typed in by the test.
Widget sameReceiptScreen({
  Brightness brightness = Brightness.light,
  required DateTime now,
}) => ProviderScope(
  overrides: [
    ...FakeAttachmentBackend().overrides,
    itemRepositoryProvider.overrideWithValue(
      FakeItemRepo(
        items: [
          Item(
            id: 'tv',
            name: 'Tivi Samsung 55',
            purchaseDate: DateTime.utc(2026, 6, 1),
            price: const Money(30000000, 'VND'),
            retailer: 'Điện Máy Xanh',
            invoiceNo: 'HD-20260601',
          ),
        ],
      ),
    ),
    initialSettingsProvider.overrideWithValue(const {}),
    clockProvider.overrideWithValue(() => now),
  ],
  child: goldenApp(
    brightness: brightness,
    home: const SameReceiptPage(itemId: 'tv'),
  ),
);

/// Tap "open" for the sheet that confirms what was read from a receipt.
Widget readSheetScreen({
  Brightness brightness = Brightness.light,
  required DateTime now,
}) => ProviderScope(
  overrides: [clockProvider.overrideWithValue(() => now)],
  child: goldenApp(
    brightness: brightness,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showReadSheet(
            context,
            item: const Item(id: 'tv', name: 'Tivi Samsung', serial: '0AB128'),
            reading: Future.value(
              ParsedReceipt(
                model: const ParsedField('UA55AU7700K', 0.9),
                serial: const ParsedField('0AB123', 0.9),
                date: ParsedField(DateTime.utc(2026, 6), 0.9),
                total: const ParsedField(14990000, 0.9),
                currency: const ParsedField('VND', 0.9),
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  ),
);
