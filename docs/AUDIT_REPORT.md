# Báo cáo audit bảo mật, hiệu năng và lỗi — Smart Warranty

Ngày audit: 2026-11-26. Nhánh `main`, commit `9f6b59e` cộng các thay đổi chưa commit trong working tree (Home redesign).
Phạm vi: `lib/` (trừ code sinh tự động), `android/`, `pubspec.yaml`, `pubspec.lock`, `env/`. Repo **không có thư mục `ios/`** và không có backend, nên phần iOS/ATS và API server không áp dụng.

Chỉ phân tích, không sửa mã nguồn. Báo cáo lưu trong `docs/` theo quy tắc của `CLAUDE.md`.

---

## Trạng thái xử lý (cập nhật 2026-11-26)

Cả 19 vấn đề đã có issue riêng (#59–#77, issue tổng #58) và đều đã đóng: 18 đã sửa, L2 chấp nhận theo thiết kế (ADR-11) và có thêm kiểm tra lùi đồng hồ. Phần còn lại của báo cáo giữ nguyên như lúc audit; trạng thái từng mục nằm ở cột "Trạng thái" của bảng mục 2.

- **L5** được xác nhận (không chỉ là nghi ngờ) và nâng lên Medium. Bản sửa dùng transaction `BEGIN IMMEDIATE` cho migration, không dùng hướng backoff ở mục 4.
- **M3** chuyển AES-GCM và SHA-256 của tệp sang `Isolate.run`, không dùng `cryptography_flutter` như mục 4 gợi ý.
- **L11:** mật khẩu backup tối thiểu là 8 ký tự (`backupMinPasswordLength`), không phải 12 như bản đầu của báo cáo.
- **I1:** warning analyzer đã hết; các bản patch đã nâng; `osv-scanner` v2.7.1 quét `pubspec.lock` (210 gói) không có lỗ hổng, và CI có workflow `.github/workflows/osv.yml` quét định kỳ.
- Các bản sửa L10, L11 (phần tài liệu), L12 và I1 nằm trên nhánh `claude/mattpocock-skills-grill-74-666fa3`, chưa merge vào `main`.

Còn treo:

- Chưa chạy thử hoặc đo trên máy thật: H1, M1, M2, M3 (chưa profile; thumbnail vẫn giải mã trên main isolate; RAM đỉnh gấp 2 kích thước tệp), M4 (chưa thử backup 1 GB), L1, L5, L9, L11 (thời gian KDF trên máy yếu), L12 (RAM trên máy 2–3 GB). Xem danh sách "Cần kiểm tra khi chạy trên máy thật" ở mục 5.
- M5: zone dự phòng theo offset không có DST; lần mở app sau khi đổi offset sẽ lên lịch lại.
- L8: mỗi lần mở app vẫn lấy write lock cho bước reindex; chưa đo.
- L10: phiên xem trước restore để mở quá 1 giờ có thể mất file ZIP do job dọn hằng ngày.
- I1: workflow OSV và bước `check_manifest` cho các plugin vừa nâng chưa chạy trên GitHub (chỉ chạy khi có PR hoặc vào `main`).

---

## 1. Tóm tắt

| Mức độ | Số lượng |
|---|---|
| Critical | 0 |
| High | 1 |
| Medium | 5 |
| Low | 12 |
| Info | 1 |

Không tìm thấy lỗ hổng Critical. Nền tảng bảo mật tốt: mã hóa theo field và theo file bằng AES-GCM với AAD gắn id, backup `.swbackup` có framing chống cắt/đảo frame, manifest đã khóa backup hệ thống và cleartext, SQL đều dùng tham số. Rủi ro chính nằm ở **luồng phục hồi khi có sự cố** (khóa app, mất DEK, DB mở lỗi) và **công việc nặng chạy trên UI isolate**.

### 5 vấn đề cần xử lý trước

1. **H1** — Bật App Lock rồi gỡ khóa màn hình của máy: app bị khóa vĩnh viễn, màn hình khóa không giải thích gì. Người dùng dễ cài lại app và mất toàn bộ dữ liệu.
2. **M1** — Khi mất DEK, Home gợi ý "Restore", nhưng `RestoreService.apply` luôn thất bại vì `crypto` là `Err`. Người dùng không có đường phục hồi được chỉ dẫn.
3. **M2** — Khi DB mở lỗi (fallback in-memory), restore vẫn báo thành công nhưng ghi vào DB trong RAM. Dữ liệu mất khi khởi động lại.
4. **M5** — `tz.getLocation()` ném lỗi với timezone id không có trong IANA DB thì toàn bộ thông báo nhắc bảo hành ngừng hoạt động.
5. **M3/M4** — SHA-256, AES-GCM (thuần Dart) và đọc ZIP đồng bộ chạy trên UI isolate khi đính kèm, xem file và restore. Có thể giật hoặc treo UI với file 25 MB hay backup lớn.

### Kết quả công cụ

| Lệnh | Kết quả |
|---|---|
| `flutter analyze` | 1 warning: `unused_element` `lastQuery` tại `test/features/items/home_overview_test.dart:94` (file test đang sửa dở, chưa commit). `lib/` sạch. |
| `flutter test` | 1356 test pass, 14 skip (golden chỉ so trên Linux). Có cảnh báo Drift "database opened multiple times" trong log test (chỉ ở test, không ảnh hưởng app). |
| `flutter pub outdated` | Chỉ có bản patch/minor: `flutter_local_notifications` 23.0.3→23.0.4, `flutter_svg` 2.5.0→2.5.1, `sqlite3` 3.9.1→3.9.2, `cupertino_icons` 1→2 (major). Không thấy cảnh báo bảo mật nào cho các bản đang dùng. Chưa đối chiếu với cơ sở dữ liệu CVE (xem mục 5). |

---

## 2. Bảng tổng hợp

| ID | Mức độ | Nhóm | Mô tả ngắn | File:dòng | Độ chắc chắn | Trạng thái |
|---|---|---|---|---|---|---|
| H1 | High | Bug / Bảo mật (khả dụng) | App Lock khóa vĩnh viễn khi máy không còn khóa màn hình | `lib/features/lock/application/lock_controller.dart:60`, `lib/features/lock/data/local_auth_gateway.dart:21` | Đã xác nhận | #59 Đã sửa (`b410e2c`, `ef85bc1`) |
| M1 | Medium | Bug | Gợi ý "Restore" khi mất DEK nhưng restore luôn thất bại | `lib/features/backup/application/restore_service.dart:40`, `lib/features/items/presentation/home_page.dart:115` | Đã xác nhận | #60 Đã sửa (`242fb75`) |
| M2 | Medium | Bug tiềm ẩn (mất dữ liệu) | Restore vào DB in-memory khi DB mở lỗi, báo thành công rồi mất dữ liệu | `lib/bootstrap.dart:66`, `lib/features/backup/application/restore_service.dart:85` | Đã xác nhận (đường code); điều kiện kích hoạt hiếm | #61 Đã sửa (`48bc755`) |
| M3 | Medium | Performance | Hash SHA-256 và AES-GCM thuần Dart trên UI isolate cho file tới 25 MB | `lib/features/attachments/application/attachment_use_cases.dart:64`, `lib/core/files/attachment_store.dart:179` | Đã xác nhận code; mức giật cần profile | #62 Đã sửa (`5a4c4f0`) |
| M4 | Medium | Performance | Restore đọc ZIP đồng bộ, hash, mã hóa toàn bộ file trên UI isolate | `lib/features/backup/application/backup_reader.dart:92`, `lib/features/backup/application/restore_service.dart:49` | Đã xác nhận code; mức treo cần profile | #63 Đã sửa (`b09beca`) |
| M5 | Medium | Bug tiềm ẩn | Timezone id lạ làm hỏng khởi tạo plugin, mất mọi thông báo | `lib/features/reminders/data/local_notification_gateway.dart:37` | Nghi ngờ | #64 Đã sửa (`596fc89`) |
| L1 | Low | Bảo mật | Nội dung có thể lộ trong khoảnh khắc trước khi lớp khóa hiện ra khi resume | `lib/features/lock/application/lock_controller.dart:69` | Nghi ngờ | #65 Đã sửa (`e0900e0`) |
| L2 | Low | Bảo mật | Premium và giới hạn Free chỉ kiểm tra ở client; lùi đồng hồ kéo dài grace khi offline | `lib/core/entitlements/entitlement_service.dart:148` | Đã xác nhận (đúng thiết kế) | #66 Chấp nhận theo thiết kế (ADR-11), thêm kiểm tra lùi đồng hồ (`d7517bc`) |
| L3 | Low | Bug | Một field mã hóa hỏng chặn toàn bộ backup | `lib/features/backup/data/drift_backup_source.dart:69` | Đã xác nhận | #67 Đã sửa (`3026dfd`) |
| L4 | Low | Bug tiềm ẩn (migration) | Migration v<3 gọi query theo schema hiện tại | `lib/core/db/app_database.dart:35` | Đã xác nhận (chưa gây lỗi ở v5) | #68 Đã sửa (`863c04e`) |
| L5 | Low | Bug tiềm ẩn (race) | UI isolate và isolate nền có thể cùng chạy migration sau khi update app | `lib/core/db/open_database.dart:11` | Nghi ngờ | #69 Xác nhận, nâng lên Medium, đã sửa (`f4d3043`) |
| L6 | Low | Bug | Không có handler lỗi toàn cục; một số tác vụ post-frame không bắt lỗi | `lib/bootstrap.dart:181` | Đã xác nhận | #70 Đã sửa (`a4d7a7a`) |
| L7 | Low | Bug tiềm ẩn (race) | Timer draft không bị hủy khi bắt đầu lưu, draft cũ có thể quay lại | `lib/features/items/application/item_form_controller.dart:139` | Nghi ngờ | #71 Đã sửa (`6e1e8c8`) |
| L8 | Low | Performance | `reindexSearchKeys` đọc mọi cột của mọi item mỗi lần mở app, update từng dòng ngoài transaction | `lib/core/db/app_database.dart:57` | Đã xác nhận | #72 Đã sửa (`863c04e`, `8739708`) |
| L9 | Low | Bug tiềm ẩn | Action từ thông báo chạy ở isolate nền, UI đang mở không cập nhật đến khi resume | `lib/bootstrap.dart:136`, `lib/features/reminders/notification_background.dart:31` | Nghi ngờ | #73 Đã sửa (`9ad8bea`, `fdbd069`) |
| L10 | Low | Bảo mật | Bản giải mã (attachment, PDF, ZIP restore) nằm trong cache đến lần mở app sau nếu process bị kill | `lib/core/files/attachment_store.dart:96`, `lib/bootstrap.dart:77` | Đã xác nhận | #74 Đã sửa (`a6c5059`) |
| L11 | Low | Bảo mật | PBKDF2 310 000 vòng, thấp hơn khuyến nghị OWASP hiện tại (600 000) | `lib/core/crypto/backup_cipher.dart:54` | Đã xác nhận | #75 Đã sửa (`bb818ca`, `46e5c42`, `2eaffa7`) |
| L12 | Low | Performance / Bug tiềm ẩn | Giới hạn decode 50 MP cho phép dùng vài trăm MB RAM, có thể OOM trên máy yếu | `lib/core/files/attachment_processor.dart:14` | Nghi ngờ | #76 Đã sửa (`384137c`) |
| I1 | Info | Công cụ | Warning analyzer trong test, dependency có bản patch | `test/features/items/home_overview_test.dart:94` | Đã xác nhận | #77 Đã sửa (`29f391c`) |

---

## 3. Chi tiết

### H1 — App Lock khóa vĩnh viễn khi máy không còn khóa màn hình

- **Mức độ:** High. **Nhóm:** Bug / bảo mật (khả dụng). **Độ chắc chắn:** Đã xác nhận.
- **Vị trí:**

`lib/features/lock/application/lock_controller.dart:60-67`
```dart
Future<bool> unlock(String reason) async {
  if (!state.locked) return true;
  if (!await confirm(reason)) return false;
  state = state.copyWith(locked: false);
  ...
}
```
`lib/features/lock/data/local_auth_gateway.dart:21-30`
```dart
Future<bool> authenticate(String reason) async {
  try {
    return await _auth.authenticate(localizedReason: reason, biometricOnly: false);
  } on Object {
    return false;
  }
}
```
`local_auth_android-2.3.0` (`LocalAuthPlugin.kt:95`): nếu `!isDeviceSupported()` thì trả `NO_CREDENTIALS`, phía Dart ném `LocalAuthException(noCredentialsSet)`. `isDeviceSupported()` = `isDeviceSecure || canAuthenticateWithBiometrics()`.

- **Kịch bản:** Người dùng Premium bật App Lock (lúc này máy có PIN). Sau đó họ vào Cài đặt Android và đổi khóa màn hình thành "Không"/"Vuốt" (Android xóa luôn vân tay). Mở app: `locked = true` (`lock_controller.dart:43`), `LockScreen` gọi `unlock()`, `authenticate` ném lỗi, gateway trả `false`. Nút "Mở khóa" lặp lại đúng như vậy. `LockGate` (`lock_gate.dart:45-46`) chỉ hiện `LockScreen`, không có lối thoát nào, cũng không có thông báo vì sao. `isDeviceSecure()` chỉ được kiểm tra lúc bật khóa (`security_section.dart:85`).
- **Hậu quả:** Người dùng chỉ thoát được nếu tự đoán ra phải đặt lại khóa màn hình. Cách phổ biến hơn là xóa dữ liệu hoặc cài lại app. DEK nằm trong Keystore và backup hệ thống đã tắt, nên làm vậy là mất sạch dữ liệu.
- **Kiểm chứng ngược (Bước 3):** Tìm mọi chỗ gọi `isDeviceSecure` và `unlock`: không có nhánh nào mở khóa hay tắt khóa khi thiết bị không còn bảo mật. Có một đường phục hồi (đặt lại khóa màn hình) nhưng UI không chỉ ra. Giữ mức High.
- **Cách sửa:** Khi xác thực thất bại, kiểm tra thiết bị còn bảo mật không. Nếu không, mở khóa (kẻ đã gỡ khóa máy thì đã kiểm soát máy) và hiện giải thích, hoặc hiện màn hình hướng dẫn kèm nút mở cài đặt bảo mật.

```dart
Future<bool> unlock(String reason) async {
  if (!state.locked) return true;
  if (!await confirm(reason)) {
    if (await ref.read(authGatewayProvider).isDeviceSecure()) return false;
    await disable(); // or keep enabled and show lockNoScreenLock guidance
  }
  state = state.copyWith(locked: false);
  ...
}
```
Nếu không muốn tự tắt khóa, `LockScreen` nên hiện `lockNoScreenLockBody` và nút `openSecuritySettings` khi `isDeviceSecure()` trả false.
- **Cách test:** Unit test `LockController` với `AuthGateway` giả (`authenticate` trả false, `isDeviceSecure` trả false) và kiểm tra trạng thái mở khóa hoặc hướng dẫn. Trên máy thật: bật khóa, gỡ PIN, mở lại app.
- **Công sức:** S.

### M1 — Gợi ý "Restore" khi mất DEK nhưng restore luôn thất bại

- **Mức độ:** Medium. **Nhóm:** Bug. **Độ chắc chắn:** Đã xác nhận.
- **Vị trí:**

`lib/bootstrap.dart:57-64, 213-215`: DB còn mà DEK mất thì `crypto = Err`, DB thật vẫn được mở, `dataUnreadable = true`.

`lib/features/items/presentation/home_page.dart:115-122`
```dart
_ when unreadable => EmptyState(
  ... description: l.unreadableBody, // "Restore from a backup if you have one."
  action: FilledButton(onPressed: () => context.push('/restore'), ...),
```
`lib/features/backup/application/restore_service.dart:40-47`
```dart
if (c is! Ok<CryptoService> || s is! Ok<AttachmentStore>) {
  return Err(c is Err<CryptoService> ? c.failure : ...);
}
```
- **Kịch bản:** Keystore mất khóa (lỗi OEM, nâng cấp `flutter_secure_storage` đổi cách lưu, khôi phục máy). Home hiện "Không đọc được dữ liệu mã hóa, hãy phục hồi từ backup". Người dùng chọn file, nhập đúng mật khẩu, xem preview (bước này không cần DEK), bấm áp dụng thì nhận lỗi chung. `KeyManager.loadOrCreate` chỉ tạo khóa mới khi chưa có DB (`key_manager.dart:21`), nên lần mở sau vẫn y như vậy. Lối thoát duy nhất là "Xóa toàn bộ dữ liệu" ở Danger zone rồi mới restore, nhưng không có chỗ nào hướng dẫn điều này.
- **Cách sửa:** Trong trạng thái mất DEK, cho luồng restore chạy "xóa rồi phục hồi": xác nhận với người dùng, chạy `DataWiper`, khởi động lại app (tạo DEK mới), sau đó mở lại wizard restore với file đã chọn. Cách đơn giản hơn: đổi CTA thành "Xóa và phục hồi" kèm giải thích, dẫn tới danger zone rồi tới `/restore`.
- **Cách test:** Widget test Home với `cryptoServiceProvider = Err(...)`: CTA phải dẫn tới luồng xóa rồi phục hồi. Integration test: xóa `dek_v1` trong secure storage, chạy lại app, phục hồi được.
- **Công sức:** M.

### M2 — Restore vào DB in-memory khi DB mở lỗi

- **Mức độ:** Medium. **Nhóm:** Bug tiềm ẩn, mất dữ liệu. **Độ chắc chắn:** Đã xác nhận đường code; điều kiện kích hoạt hiếm.
- **Vị trí:** `lib/bootstrap.dart:66-75`
```dart
try {
  await seedDefaults(db, DateTime.now);
  settings = await db.readSettings();
} catch (e) {
  dbFailure = UnknownFailure('db open failed: $e');
  ...
  db = AppDatabase(NativeDatabase.memory());
```
`crypto` vẫn `Ok`, nên `RestoreService` (`restore_service.dart:85-108`) ghi các dòng vào DB trong RAM. File đính kèm được ghi ra đĩa thật qua `AttachmentStore.put` (`restore_service.dart:64`).
- **Kịch bản:** Migration lỗi, SQLite báo `SQLITE_BUSY` quá 5 giây vì job nền đang giữ khóa (xem L5), hoặc lỗi I/O tạm thời. Home hiện trạng thái unreadable kèm nút "Restore". Người dùng restore và thấy tóm tắt "đã thêm N món". Lần mở sau app dùng DB thật, các dòng vừa restore biến mất; file đính kèm thành file mồ côi và bị `SweepOrphanAttachments` xóa sau 1 giờ. Ngoài ra thông điệp "dữ liệu có thể đã bị xóa" sai: DB thật vẫn còn nguyên.
- **Cách sửa:** Phân biệt hai trường hợp. Khi `dbFailure != null` (DB không mở được, khóa vẫn còn), Home hiện "Thử lại / khởi động lại app" thay vì "Restore", và `RestoreService.apply` từ chối chạy:

```dart
if (ref.read(dbFailureProvider) != null) {
  return const Err(UnknownFailure('database unavailable'));
}
```
Có thể thêm bước mở lại DB vài lần (backoff) trước khi rơi về in-memory.
- **Cách test:** Unit test `RestoreService` với cờ DB lỗi phải trả `Err`. Widget test Home khi `dbFailureProvider != null`.
- **Công sức:** S.

### M3 — Hash SHA-256 và AES-GCM thuần Dart trên UI isolate

- **Mức độ:** Medium. **Nhóm:** Performance. **Độ chắc chắn:** Đã xác nhận code; mức giật cần profile trên máy thật.
- **Vị trí:** `lib/features/attachments/application/attachment_use_cases.dart:64-77`
```dart
final processed = await processor.process(bytes);   // decode ảnh ở Isolate.run: OK
final stored = await (s as Ok<AttachmentStore>).value.put(id, p.bytes, p.thumbnail, staged: true);
final hash = await Sha256().hash(p.bytes);           // một lần gọi đồng bộ cho tối đa 25 MB
```
`lib/core/files/attachment_store.dart:179-199` (`_write` gọi `cipher.encrypt`), `lib/core/crypto/file_cipher.dart:48`. Gói `cryptography` 2.9.0 không bật `FlutterCryptography`, nên `AesGcm.with256bits()` là `DartAesGcm`, và `encrypt()` gọi `encryptSync` (`cryptography-2.9.0/lib/src/dart/aes_gcm.dart:167-183`). Chiều đọc (`readBytes`/`openRead` cho viewer và thumbnail) cũng giải mã trên UI isolate.
- **Kịch bản:** Đính kèm một PDF 25 MB (PDF không qua isolate, `attachment_processor.dart:37`). AES-GCM chạy từng chunk 64 KB xen giữa các lần ghi I/O (giật nhẹ, nhưng chậm). `Sha256().hash(p.bytes)` thì xử lý 25 MB trong một lần gọi đồng bộ, có thể treo frame hàng trăm ms đến vài giây trên máy tầm thấp. Mở viewer với file lớn cũng giải mã toàn bộ trên UI isolate.
- **Cách sửa:** Đưa cả bước `put` và hash vào `Isolate.run` (truyền `Uint8List` bằng `TransferableTypedData`), hoặc dùng `cryptography_flutter` để AES-GCM chạy native (thêm dependency, cần review quyền theo `docs/ANDROID_PERMISSIONS.md`). Tối thiểu nên chuyển hash vào isolate:

```dart
final hash = await Isolate.run(() async => (await Sha256().hash(bytes)).bytes);
```
- **Cách test:** Profile bằng DevTools (timeline UI thread) khi đính kèm PDF 25 MB trên máy Android tầm thấp. Integration test đo số frame bị rớt.
- **Công sức:** M.

### M4 — Restore chạy ZIP đồng bộ, hash và mã hóa trên UI isolate

- **Mức độ:** Medium. **Nhóm:** Performance. **Độ chắc chắn:** Đã xác nhận code; mức treo cần profile.
- **Vị trí:** `lib/features/backup/application/backup_reader.dart:92-96, 143-159`
```dart
final input = InputFileStream(zip.path);          // archive_io: đọc file đồng bộ
archive = ZipDecoder().decodeStream(input);
...
final bytes = archive.findFile(entry['path'] as String)?.readBytes();
final hash = bytes == null ? null : _hex((await Sha256().hash(bytes)).bytes);
```
`lib/features/backup/application/restore_service.dart:38, 49-83`: mở ZIP lần nữa, `readBytes()` từng file, `processor.process` (có isolate cho ảnh), `store.put` (AES thuần Dart).
- **Kịch bản:** Backup có 300 file đính kèm, tổng 1 GB (giới hạn mềm là 2 GB, `backup.dart:8`). Bước preview đọc và hash mọi file ngay trên UI isolate bằng I/O đồng bộ; bước apply làm lại việc đó và mã hóa thêm. Spinner đứng hình, có thể bị ANR "App không phản hồi" và người dùng kill app giữa chừng. Kill trong lúc apply thì file đã ghi thành mồ côi (được dọn), dữ liệu chưa vào DB (do transaction), nên không hỏng dữ liệu nhưng restore không bao giờ xong.
- **Cách sửa:** Chuyển `_inspect` (giải ZIP, hash) vào cùng `Isolate.run` với bước giải mã, chỉ trả về bảng, map file usable và preview. Cho `apply` đọc, xử lý và mã hóa file trong một worker isolate (giống mẫu `backup_isolate.dart`), main isolate chỉ ghi DB và cập nhật tiến độ.
- **Cách test:** Tạo backup 1 GB trên máy thật, đo thời gian và theo dõi ANR. Test tiến độ trong `restore_wizard_controller`.
- **Công sức:** M.

### M5 — Timezone id lạ làm hỏng toàn bộ thông báo

- **Mức độ:** Medium (nhắc bảo hành là tính năng lõi). **Nhóm:** Bug tiềm ẩn. **Độ chắc chắn:** Nghi ngờ. Cần kiểm tra id mà `flutter_timezone` trả về trên các ROM và khi đặt múi giờ thủ công.
- **Vị trí:** `lib/features/reminders/data/local_notification_gateway.dart:37-41`
```dart
tzdata.initializeTimeZones();
final zone = await FlutterTimezone.getLocalTimezone();
tz.setLocalLocation(tz.getLocation(zone.identifier)); // ném LocationNotFoundException với id không có trong DB
await _plugin.initialize(...);
```
`_ensureReady` (`:32-35`) xóa `_ready` khi lỗi, nên mọi lệnh `schedule`, `pendingIds` và `timeZoneName` đều ném lại lỗi. `NotificationScheduler._run` chỉ ghi `runtimeType` vào settings (`notification_wiring.dart:29-32`) rồi rethrow; caller nuốt lỗi (`bootstrap.dart:146-148`).
- **Kịch bản:** Máy trả id kiểu `GMT+07:00`, hoặc một alias mà gói `timezone` 0.11 không có. Từ đó plugin không bao giờ khởi tạo, không có thông báo nào được lên lịch, kể cả khi bấm thông báo để mở app (`launchedFromNotification` cũng lỗi). Người dùng không thấy cảnh báo nào ngoài trang Diagnostics.
- **Cách sửa:**
```dart
tz.Location location;
try {
  location = tz.getLocation(zone.identifier);
} on Object {
  location = tz.UTC; // or the zone matching DateTime.now().timeZoneOffset
}
tz.setLocalLocation(location);
```
Lưu ý: dùng UTC sẽ lệch giờ bắn thông báo. Nên chọn location có offset hiện tại khớp `DateTime.now().timeZoneOffset`.
- **Cách test:** Unit test tách hàm chọn location với id không hợp lệ. Trên máy thật: tắt múi giờ tự động, chọn múi giờ thủ công, kiểm tra thông báo vẫn được lên lịch.
- **Công sức:** S.

### L1 — Nội dung có thể lộ trước khi lớp khóa hiện ra khi resume

- **Độ chắc chắn:** Nghi ngờ. Cần quan sát trên máy thật.
- **Vị trí:** `lib/features/lock/application/lock_controller.dart:69-81`. App chỉ khóa khi nhận `resumed` và thời gian vắng ≥ timeout. Frame đầu tiên sau resume có thể vẫn là nội dung cũ (surface giữ frame cuối) trước khi rebuild với `LockScreen`. `FLAG_SECURE` (`MainActivity.kt:78-80`) đã che ảnh trong Recents nên mức Low.
- **Cách sửa:** Khi nhận `hidden`/`paused`, phủ ngay một lớp che (privacy cover), đến `resumed` mới quyết định khóa hay bỏ lớp che. Với timeout 0, khóa ngay khi `paused`.
- **Cách test:** Quay màn hình khi chuyển app qua lại với timeout 0. **Công sức:** S.

### L2 — Premium chỉ kiểm tra ở client

- **Độ chắc chắn:** Đã xác nhận (đúng với thiết kế local-first, không có backend).
- **Vị trí:** `lib/core/entitlements/entitlement_service.dart:148-153` (cache trong bảng `entitlement_cache`, grace 3 ngày theo đồng hồ máy), `lib/core/entitlements/feature_gate.dart:108-133` (kiểm tra ở presentation). Máy root sửa được SQLite. Khi offline, lùi đồng hồ máy giữ Premium mãi; khi online, dữ liệu RevenueCat sẽ ghi đè. Gate trả về `Allowed` nếu future lỗi (`item_form_page.dart:113`).
- **Cách sửa:** Chấp nhận rủi ro, hoặc lưu thêm `updatedAt` của lần xác nhận online cuối và giới hạn grace theo đó (chống lùi đồng hồ một phần). **Công sức:** S.

### L3 — Một field mã hóa hỏng chặn toàn bộ backup

- **Độ chắc chắn:** Đã xác nhận.
- **Vị trí:** `lib/features/backup/data/drift_backup_source.dart:69-77`
```dart
final plain = await crypto.value.decryptField(blob, 'items', column, row.id);
if (plain is! Ok<String>) {
  return Err<BackupData>((plain as Err<String>).failure);
}
```
- **Kịch bản:** Một dòng có `notes_enc` hỏng (lỗi ghi, bit rot). Mọi lần backup đều thất bại với lỗi crypto, đúng vào lúc người dùng cần backup nhất. Phần còn lại của app đọc lenient được (`drift_item_repository.dart:504-525`).
- **Cách sửa:** Ghi field đó là `null`, đếm số field bỏ qua và báo trong `BackupReady` (giống `skippedFiles`). **Cách test:** Unit test với blob hỏng. **Công sức:** S.

### L4 — Migration v<3 gọi query theo schema hiện tại

- **Độ chắc chắn:** Đã xác nhận. Hiện chưa gây lỗi vì bảng `items` ở v3 và v5 cùng 26 cột (`drift_schemas/drift_schema_v3.json`, `v5.json`).
- **Vị trí:** `lib/core/db/app_database.dart:35-39` gọi `reindexSearchKeys()`, hàm này chạy `select(items)` với định nghĩa bảng mới nhất (`:57-74`).
- **Kịch bản:** Bản v6 thêm một cột vào `items`. Người dùng nâng cấp thẳng từ v1/v2: bước `from < 3` chạy `SELECT` có cột chưa tồn tại, gặp `no such column`, migration lỗi, app rơi về in-memory (rồi dính M2).
- **Cách sửa:** Bỏ lời gọi trong migration (bootstrap đã reindex sau khi mở DB, `bootstrap.dart:152-158`), hoặc dùng SQL thô chỉ đụng tới cột của v3. `test/core/schema_test.dart` nên có case v1→vN với dữ liệu thật. **Công sức:** S.

### L5 — Hai isolate có thể cùng chạy migration

- **Độ chắc chắn:** Nghi ngờ. Cần kiểm tra Drift có bọc kiểm tra `user_version` và `onUpgrade` trong cùng một transaction ghi hay không.
- **Vị trí:** `lib/core/db/open_database.dart:11-21`. UI isolate, job `workmanager` (`background_task.dart:56`) và handler action thông báo (`notification_background.dart:40`) đều mở cùng file với `busy_timeout = 5000`.
- **Kịch bản:** Ngay sau khi cập nhật app, job nền chạy (WorkManager được kích hoạt lại sau `MY_PACKAGE_REPLACED`) đúng lúc người dùng mở app. Cả hai đọc `user_version` cũ. Một bên migrate xong, bên kia lỗi `table already exists` hoặc `busy`. Nếu bên lỗi là UI thì app chạy in-memory trong phiên đó (M2).
- **Cách sửa:** Thử mở lại có backoff trước khi fallback; hoặc dùng `BEGIN EXCLUSIVE` và đọc lại `user_version` trước khi migrate. **Công sức:** M.

### L6 — Không có handler lỗi toàn cục

- **Độ chắc chắn:** Đã xác nhận.
- **Vị trí:** Không có `FlutterError.onError`, `PlatformDispatcher.instance.onError` hay `runZonedGuarded` trong `lib/`. `lib/bootstrap.dart:181-195`: `cleanupOnStart()` (`root.list(recursive: true)` có thể ném) và `SweepOrphanAttachments` không có try/catch.
- **Hậu quả:** Lỗi async không bị bắt sẽ không làm crash app ở release, nhưng không được ghi lại ở đâu (đã bỏ Firebase), nên khó chẩn đoán lỗi thật ngoài hiện trường.
- **Cách sửa:** Thêm handler ghi lỗi gần nhất vào settings (giống `lastSchedulerErrorKey`) để trang Diagnostics hiển thị; bọc các tác vụ post-frame còn lại trong try/catch. **Công sức:** S.

### L7 — Draft cũ có thể quay lại sau khi lưu

- **Độ chắc chắn:** Nghi ngờ (cửa sổ race hẹp).
- **Vị trí:** `lib/features/items/application/item_form_controller.dart:60-64` (debounce 1 giây), `:82-89` (`_writeDraft` có `await` mã hóa trước khi insert), `:139-153` (`submit` không hủy `_draftTimer` trước khi chờ lưu; chỉ `discardDraft` sau khi lưu xong mới hủy).
- **Kịch bản:** Người dùng gõ xong và bấm Lưu trong vòng 1 giây. Timer bắn trong lúc lưu: `state.saved` vẫn `false`, nên `_writeDraft` bắt đầu mã hóa. Nếu lệnh `clear` của `discardDraft` vào hàng đợi DB trước lệnh insert của draft, draft `draft_item_new` còn lại sau khi lưu. Lần "Thêm món" tiếp theo app hỏi khôi phục draft, người dùng chấp nhận và tạo trùng món.
- **Cách sửa:** Đặt `_draftTimer?.cancel();` ở đầu `submit()`, và trong `_writeDraft` bỏ qua khi `state.saving`. **Cách test:** Unit test với clock và store giả: timer bắn giữa lúc lưu. **Công sức:** S.

### L8 — `reindexSearchKeys` quét toàn bảng mỗi lần mở app

- **Độ chắc chắn:** Đã xác nhận.
- **Vị trí:** `lib/core/db/app_database.dart:57-74` (`select(items).get()` lấy mọi cột, kể cả các blob mã hóa; mỗi dòng lệch được update riêng, ngoài transaction), gọi từ `bootstrap.dart:152-158`.
- **Tác động:** Với vài nghìn món, mỗi lần mở app tốn thêm I/O và RAM. Nếu nhiều dòng lệch (ví dụ đổi thuật toán fold), mỗi update là một lần commit, rất chậm.
- **Cách sửa:** `selectOnly` các cột `id, name, brand, model, retailer, search_key, name_key`; gom update trong `transaction`/`batch`. **Công sức:** S.

### L9 — UI không thấy thay đổi từ action thông báo khi đang mở

- **Độ chắc chắn:** Nghi ngờ. Cần kiểm tra trên máy xem action không mở UI có chạy ở isolate nền ngay cả khi app đang foreground không.
- **Vị trí:** `lib/features/reminders/notification_background.dart:31-62` ghi DB ở isolate khác. Stream Drift của UI chỉ được báo khi resume (`bootstrap.dart:141-144`).
- **Kịch bản:** App đang mở trang Reminders, người dùng kéo thanh thông báo xuống và bấm "Xong". Trang vẫn hiện nhắc nhở cũ; bấm "Xong" lần nữa trong app có thể ghi đè bằng dữ liệu cũ hoặc tạo lần lặp tiếp theo hai lần (`completeReminder` với `newId`).
- **Cách sửa:** Sau khi xử lý action, isolate nền gửi tín hiệu qua `IsolateNameServer` để UI gọi `db.notifyUpdates`; hoặc kiểm tra `rev`/`updatedAt` trước khi lưu trong `ReminderController`. **Công sức:** M.

### L10 — Bản giải mã nằm trong cache

- **Độ chắc chắn:** Đã xác nhận.
- **Vị trí:** `lib/core/files/attachment_store.dart:96-120` (`attachment_cache`, chỉ xóa khi viewer đóng hoặc lần mở app sau, xem `attachment_share_controller.dart:36-41`). PDF báo cáo (chứa serial và số hóa đơn) trong `exports`, ZIP restore đã giải mã trong `restore` (`bootstrap.dart:77-85`, dọn ở `:181-185`).
- **Rủi ro:** Các thư mục này nằm trong vùng riêng của app, nhưng nếu process bị kill, bản rõ tồn tại tới lần mở sau. Máy root hoặc công cụ backup qua ADB trên máy debug có thể đọc.
- **Cách sửa:** Dọn thêm ở `didChangeAppLifecycleState(detached)` và trong job nền hằng ngày; xóa ZIP restore ngay khi apply/dispose (đã có), xóa PDF sau khi share xong. **Công sức:** S.

### L11 — Số vòng PBKDF2

- **Độ chắc chắn:** Đã xác nhận.
- **Vị trí:** `lib/core/crypto/backup_cipher.dart:54` `defaultIterations = 310000`. OWASP (2023) khuyến nghị 600 000 cho PBKDF2-HMAC-SHA256. Mật khẩu tối thiểu 8 ký tự (`backupMinPasswordLength`, `lib/features/backup/backup.dart:7`) bù lại phần nào.
- **Cách sửa:** Tăng `defaultIterations` (header đã lưu số vòng, `maxIterations` = 10 triệu, nên backup cũ vẫn đọc được). Đo thời gian trên máy yếu vì KDF chạy thuần Dart trong isolate. **Công sức:** S.

### L12 — Giới hạn decode ảnh 50 MP

- **Độ chắc chắn:** Nghi ngờ. Cần đo RAM trên máy 2–3 GB.
- **Vị trí:** `lib/core/files/attachment_processor.dart:14` `_maxPixels = 50 * 1000 * 1000`; `:109-113` gồm decode, `bakeOrientation` (tạo bản sao khi EXIF xoay) và `_onWhite` (thêm một bản sao với PNG có alpha).
- **Kịch bản:** Ảnh 50 MP từ camera chế độ độ phân giải cao: khoảng 150–200 MB cho mỗi bản RGB(A), cộng các bản sao, có thể vượt 400 MB trong isolate. Low-memory killer giết app, mất phiên nhập liệu.
- **Cách sửa:** Hạ giới hạn (ví dụ 24 MP), hoặc thu nhỏ bằng codec của nền tảng (`ui.instantiateImageCodec(targetWidth: 1600)`) trước khi xử lý bằng `package:image`; hoặc truyền `maxWidth/maxHeight` cho `image_picker`. **Công sức:** M.

### I1 — Kết quả công cụ

- `test/features/items/home_overview_test.dart:94` có biến `lastQuery` không dùng (CI chạy `dart analyze` nên có thể fail tùy cấu hình fatal-warnings).
- Có thể nâng các bản patch của `flutter_local_notifications`, `flutter_svg`, `sqlite3` khi tiện.

---

## Những điểm đã kiểm tra và không thấy vấn đề

- **Secret:** `env/dev.json` và `env/prod.json` chỉ có khóa SDK công khai (đang trống) và URL công khai. Không thấy API key hay secret hard-code trong Dart, Kotlin, Gradle hay assets. Mật khẩu ký app đọc từ biến môi trường hoặc `key.properties` (đã gitignore).
- **Manifest:** `allowBackup=false`, `dataExtractionRules` loại trừ mọi domain, `usesCleartextTraffic=false` cùng `network_security_config` chặn cleartext. Chỉ activity launcher là exported; receiver của plugin thông báo đều `exported=false`. `FOREGROUND_SERVICE` đã bị gỡ. CI so manifest với `android/permissions.allowlist`.
- **Release:** R8 cùng `shrinkResources`; Gradle chặn build release khi thiếu khóa ký (`build.gradle.kts:96-110`); không có `debuggable`.
- **SQL:** Mọi `customSelect/customUpdate` dùng `Variable`; tên bảng và cột là hằng; mẫu LIKE được escape (`drift_item_repository.dart:264`); `CustomExpression` chỉ ghép số nguyên.
- **Crypto:** AES-256-GCM với nonce ngẫu nhiên, AAD `table:column:rowId` (chống hoán đổi field giữa các dòng); `FileCipher` gắn AAD với id, index và cờ chunk cuối; `BackupCipher` gắn AAD với header, bộ đếm và độ dài, có end frame và kiểm tra dữ liệu thừa phía sau. Draft form được mã hóa (`settings_draft_store.dart`). Serial được tìm qua HMAC chứ không lưu dạng rõ.
- **Deep link / payload:** Không có intent-filter deep link. Payload thông báo được kiểm tra bằng regex UUID (`notification_link.dart:16-37`); link đến khi đang khóa được giữ lại tới lúc mở khóa.
- **Platform channel:** Các method chỉ được gọi từ Dart của chính app; `saveToDocument` có cờ chống gọi chồng.
- **Input file:** CSV giới hạn `csvMaxBytes`, attachment giới hạn 25 MB và kiểm tra magic bytes; CSV export chống formula injection (`guardFormula`); mục `manifest.files` của restore được đối chiếu SHA-256.
- **Log:** Không có listener nào cho `Logger.root`, không có `print`, nên log không đi đâu.
- **Quyền:** Camera có primer, xử lý cả denied và permanentlyDenied, mở cài đặt; quyền thông báo được kiểm tra qua plugin.
- **Dispose:** Các `TextEditingController`, `Timer`, subscription đã kiểm đều được dispose hoặc cancel; trang dùng `mounted` và `ref.mounted` sau `await` (lint `use_build_context_synchronously` sạch).
- **Riêng tư thông báo:** Khi bật App Lock, nội dung thông báo ẩn tên món (`notification_wiring.dart:27`).

---

## 4. Kế hoạch sửa theo giai đoạn

| Giai đoạn | Việc | Phụ thuộc | Nguy cơ regression |
|---|---|---|---|
| 1 (ngay) | H1, M5, L7, I1 | Không | Thấp. H1 đụng `LockController`, cần test lại luồng bật/tắt và khóa khi resume. M5 cần chọn offset đúng, nếu sai thì giờ bắn thông báo lệch. |
| 2 | M2, rồi M1 | M2 trước: tách rõ "DB không mở được" và "mất DEK", M1 dựa trên phân biệt đó. M1 dùng lại `DataWiper` và `restartApp`. | Trung bình. Đụng bootstrap, Home empty state, restore wizard. Cần test widget cho cả 3 trạng thái (bình thường, DB lỗi, mất DEK). |
| 3 | L4, L5, L3, L6, L8 | L5 nên đi cùng M2 (backoff khi mở DB). L4 cần cập nhật `schema_test` v1→v5. | Thấp–trung bình. Migration phải chạy lại toàn bộ test schema. |
| 4 | M3, M4, L12 | M4 dùng lại hạ tầng isolate của backup. M3 có thể cần thêm dependency (`cryptography_flutter`), phải review quyền. | Trung bình. Thay đổi pipeline file; cần test đầy đủ đính kèm, xem, share, backup, restore, sweep orphan. |
| 5 | L1, L9, L10, L11, L2 | L1 đi cùng H1 (cùng `LockController`). | Thấp. L11 làm KDF chậm hơn, cần đo trên máy yếu. |

---

## 5. Phạm vi

### Đã đọc kỹ (toàn bộ file)

`lib/bootstrap.dart`, `lib/main.dart`, `lib/core/env.dart`, `lib/core/crypto/*`, `lib/core/db/app_database.dart`, `open_database.dart`, `db_snapshots.dart`, `lib/core/files/attachment_store.dart`, `attachment_processor.dart`, `device_storage.dart`, `lib/core/settings_store.dart`, `lib/core/utils/isolate_inbox.dart`, `lib/core/entitlements/*` (trừ `purchases_gateway.dart`), `lib/features/lock/**`, `lib/features/backup/application/backup_reader.dart`, `restore_service.dart`, `restore_wizard_controller.dart`, `lib/features/backup/data/backup_isolate.dart`, `drift_backup_source.dart`, `lib/features/backup/domain/backup.dart`, `restore.dart`, `lib/features/items/data/drift_item_repository.dart`, `settings_draft_store.dart`, `lib/features/items/application/item_use_cases.dart`, `item_form_controller.dart`, `lib/features/items/domain/dates.dart`, `lib/features/taxonomy/data/drift_classifier_repository.dart`, `lib/features/attachments/application/attachment_use_cases.dart` (dòng 1–200), `attachment_share_controller.dart`, `lib/features/reminders/background_task.dart`, `notification_background.dart`, `notification_wiring.dart`, `application/notification_action_handler.dart`, `application/notification_scheduler.dart`, `data/local_notification_gateway.dart`, `domain/notification_link.dart`, `lib/app/notification_links.dart`, `lib/features/settings/application/data_wiper.dart`, `lib/core/entitlements/feature_gate.dart`, `android/app/src/main/AndroidManifest.xml`, `MainActivity.kt`, `android/app/build.gradle.kts`, `proguard-rules.pro`, `res/xml/*.xml`, `android/permissions.allowlist`, `pubspec.yaml`, `env/*.json`.

### Đọc một phần hoặc quét bằng grep

`lib/app/router.dart` (redirect), `lib/features/items/presentation/item_form_page.dart` (luồng gate, lưu, draft), `home_page.dart`, `home_query.dart` (timer nửa đêm, provider), `item_form_state.dart` (serialize draft), `csv_import_service.dart` (1–120), `csv_import_controller.dart`, `security_section.dart`, `camera_primer.dart`, `reminders_page.dart`, `recently_deleted_page.dart`, `reminder_board.dart`, `insurance_report_builder.dart`, `backup_writer.dart` (180–240), `backup/providers.dart`. Quét grep toàn `lib/` về: `setState`/`mounted`, controller/timer/listen, `Image.memory`/`cacheWidth`, `ListView`/`shrinkWrap`, raw SQL, log, quyền, `Isolate`.

### Chưa đọc chi tiết (lý do: giới hạn thời gian và context, ưu tiên theo rủi ro)

- Domain OCR và scan: `lib/features/scan/domain/receipt_*.dart`, `form_merger.dart`, `scan_review_controller.dart`, `scan_review_page.dart`, `quick_add_sheet.dart`, `code_scan_page.dart`. Rủi ro chính ở đây là parse văn bản, không phải bảo mật.
- CSV: `csv_row_parser.dart`, `csv_header_map.dart`, `csv_exporter.dart` (mới thấy `guardFormula`).
- Báo cáo PDF: `report_assembler.dart`, `report_isolate.dart`, `attachment_report_assets.dart`, `report_export_controller.dart`, UI báo cáo.
- Backup: `backup_writer.dart` (ngoài đoạn đã đọc), `zip_stream_writer.dart`, `backup_migrator.dart`, `backup_wizard_controller.dart`, các trang wizard.
- Reminders domain: `reminder_planner.dart`, `reminder_actions.dart`, `notification_plan.dart` (mới xem phần id), `drift_reminder_sync.dart`, `reminder_controller.dart`, các trang form.
- Attachments UI: `attachment_viewer_page.dart`, `attachment_pages.dart`, `attachment_strip.dart`, `attachment_strip_controller.dart`.
- Paywall UI, onboarding, settings UI, taxonomy UI, theme, `lib/core/widgets/*`.
- `web/IntroductionPage/` (ngoài phạm vi app), `integration_test/`, `tool/`.
- Không đối chiếu `pubspec.lock` với cơ sở dữ liệu CVE (OSV). Nên chạy `osv-scanner --lockfile=pubspec.lock` hoặc tương đương.

Phiên sau nên tiếp tục theo thứ tự: reminders domain, attachments UI, backup writer/zip, report assembler, OCR/CSV parser, các trang UI còn lại.

### Cần kiểm tra khi chạy trên máy thật

1. **H1:** bật App Lock, gỡ khóa màn hình, mở lại app.
2. **M5:** tắt múi giờ tự động, chọn múi giờ thủ công hoặc offset lạ; kiểm tra thông báo được lên lịch (Diagnostics) và bắn đúng giờ.
3. **M3/M4/L12:** profile UI thread khi đính kèm PDF 25 MB, ảnh 50 MP, restore backup khoảng 1 GB trên máy 2–3 GB RAM; theo dõi ANR và việc bị kill vì thiếu bộ nhớ.
4. **L1:** quay màn hình khi chuyển app qua lại với timeout khóa 0 giây.
5. **L5/M2:** cập nhật app khi job WorkManager đang chạy; mở app ngay sau khi cập nhật.
6. **L9:** bấm action "Xong"/"Hoãn" trên thông báo khi app đang mở ở trang Reminders.
7. WorkManager trên ROM tiết kiệm pin mạnh (Xiaomi, Oppo, Samsung): job hằng ngày có chạy không, thông báo `inexactAllowWhileIdle` lệch bao lâu.
8. Process death khi đang ở picker hệ thống (lưu backup, chọn file) với tùy chọn "Không giữ hoạt động".
9. Thanh toán RevenueCat thật: mua, hủy, pending, restore, hết hạn khi offline.
10. **M1 (#60):** bản debug, xóa `dek_v1` khỏi secure storage (ví dụ `adb shell run-as <package> rm shared_prefs/FlutterSecureStorage.xml`), mở lại app; kiểm tra Home hiện "Mất khóa mã hóa", đặt lại khóa giữ tên và hạn bảo hành, rồi restore một backup cũ để lấy lại serial, ghi chú và file.
11. **M3 (#62):** sau khi chuyển AES và SHA-256 sang worker isolate, mở DevTools (timeline UI thread) trên máy tầm thấp, đính kèm PDF 25 MB và mở viewer một ảnh lớn; đếm frame rớt so với bản trước.
12. **M4 (#63):** trên máy thật, restore một backup khoảng 1 GB (vài trăm file): đo thời gian preview và apply, xem thanh tiến độ chạy đều, không có ANR và UI không đứng; so với bản trước.
13. **M5 (#64):** tắt múi giờ tự động, chọn múi giờ thủ công (kể cả dạng GMT+07:00 và một múi lệch nửa giờ như +05:30), mở app; kiểm tra Diagnostics không có lỗi scheduler và nhắc bảo hành bắn đúng giờ địa phương.
14. **L1 (#65):** bật App Lock với timeout "ngay lập tức", quay màn hình khi chuyển app qua lại và kéo thanh thông báo; khung hình đầu khi quay lại phải là lớp che (icon khiên) hoặc màn hình khóa, không thấy nội dung.
15. **L10 (#74):** chia sẻ một tệp đính kèm hoặc xuất PDF, rồi kill process trước khi quay lại app; chờ job hằng ngày chạy rồi kiểm tra `cache/attachment_cache`, `cache/exports`, `cache/restore` không còn tệp cũ hơn 1 giờ.
16. **L11 (#75):** trên máy tầm thấp, đo thời gian tạo và mở một backup (600 000 vòng PBKDF2 qua KDF native); thử cả trường hợp channel native lỗi (Dart thuần).
17. **L12 (#76):** đính kèm ảnh 48–50 MP (có EXIF xoay và PNG có alpha) trên máy 2–3 GB RAM; theo dõi app có bị kill vì thiếu bộ nhớ không.
