# Smart Warranty – System Design

Phiên bản tài liệu: 1.2 (2026-12-23, cập nhật trạng thái phát hành; đối chiếu với code lần cuối sau S6.8)
Trạng thái: đã phát hành công khai trên [Google Play](https://play.google.com/store/apps/details?id=com.xocami.smart_warranty)
Nền tảng: Flutter (hiện chỉ có Android; iOS sẽ sớm triển khai, xem §3.5)
Nguồn yêu cầu: phân tích KeepSure, My Warranty, Inventar & Garantie (`APK_FEATURE_ANALYSIS.md`, đã xóa, xem git history)

Tài liệu mô tả kiến trúc, dữ liệu, luồng xử lý và quyết định kỹ thuật cho Smart Warranty. Phần nào là **đề xuất thiết kế** thì ghi rõ; phần nào lấy cảm hứng từ app đã phân tích thì có tham chiếu `[app_0X/Kxx|Mxx|Fxx]`.

---

## 1. Mục tiêu và phạm vi

### 1.1. Định vị sản phẩm

Smart Warranty là **"hộ chiếu tài sản gia đình" local-first**:

- Lưu đồ vật, hóa đơn, bảo hành, lịch sử sửa chữa và lịch bảo dưỡng.
- Nhắc trước khi bảo hành hết hạn.
- Xuất báo cáo cho bảo hiểm.
- Mặc định không cần account; dữ liệu nằm trên thiết bị và được mã hóa.

### 1.2. Mục tiêu

| # | Mục tiêu | Đo bằng |
|---|---|---|
| G1 | Thêm một item trong < 30 giây nhờ OCR và scan | Thời gian từ màn Add tới Save |
| G2 | Không bỏ lỡ hạn bảo hành | Tỉ lệ item có reminder hợp lệ |
| G3 | Dữ liệu an toàn khi mất máy hoặc đổi máy | Backup mã hóa; restore thành công |
| G4 | Riêng tư mặc định | Không gửi dữ liệu item ra ngoài; không có analytics hay crash reporting |
| G5 | Kiếm tiền bền vững | Tỉ lệ chuyển đổi Premium |

### 1.3. Phạm vi theo phiên bản

| Phiên bản | Tính năng |
|---|---|
| **MVP (v1.0)** | CRUD item; category/room; ảnh và hóa đơn; trạng thái bảo hành; search/filter/sort; reminder 30/7/0 + override theo item; OCR hóa đơn; barcode; PDF bảo hiểm; backup/restore mã hóa; CSV import/export; App Lock; Premium (RevenueCat); đa ngôn ngữ; dark mode; Comfort View |
| **v1.1** | Lịch sử sửa chữa; lịch bảo dưỡng theo chu kỳ; nhà cung cấp dịch vụ; document scanner; nhận file Share; tổng giá trị (value breakdown) |
| **v1.2** | Danh bạ hỗ trợ chính hãng (JSON từ CDN); thành viên gia đình (local) |
| **v2.0** | Cloud sync mã hóa end-to-end, chia sẻ gia đình (subscription) |

### 1.4. Ngoài phạm vi (MVP)

- Account và đăng nhập.
- Backend riêng.
- Quảng cáo.
- Web app.
- Tra cứu UPC qua API bên ngoài.
- Scraping website hãng; app_01 làm việc này, Smart Warranty thay bằng JSON quản lý tập trung.

---

## 2. Yêu cầu

### 2.1. Functional requirements

| ID | Yêu cầu | Nguồn tham chiếu | Gói |
|---|---|---|---|
| FR-01 | Tạo/sửa/xóa item với: name, category, room, brand, model, serial, purchase date, price, currency, retailer, invoice number, warranty (tháng hoặc ngày hết), notes, barcode | app_01/K01, app_02/M01, app_03/F01 | Free |
| FR-02 | Category và room mặc định, cùng category/room tùy chỉnh | app_01/K03, app_02/M02 | Free |
| FR-03 | Nhiều ảnh item, nhiều hóa đơn (ảnh/PDF) cho mỗi item; nén ≤ 1600 px; xoay theo EXIF; sinh thumbnail | app_02/M03, app_03/F13 | Free |
| FR-04 | Trạng thái bảo hành `ACTIVE` / `EXPIRING_SOON` / `EXPIRED` / `NONE`, ngưỡng "sắp hết" cấu hình được (mặc định 30 ngày) | app_02/M07, app_03/F04 | Free |
| FR-05 | Search (name, brand, model, serial, retailer), filter (category, room, responsible person, status), sort (name, purchase date, price, warranty end); lưu lựa chọn sort | app_01/K30, app_03/F08 | Free |
| FR-06 | Reminder bảo hành tự động ở các mốc 30/7/0 ngày (cấu hình global) và override theo item; giờ nhắc mặc định 09:00 | app_01/K09, app_02/M08 | Free |
| FR-07 | OCR hóa đơn: trích brand, model, serial, invoice, ngày, giá; chỉ điền trường trống; người dùng xác nhận | app_01/K07, app_02/M06 | Free (giới hạn lượt) / Premium |
| FR-08 | Quét barcode/QR: tìm item có cùng code, hoặc điền serial/name | app_02/M05, app_01/K08 | Free |
| FR-09 | Báo cáo PDF bảo hiểm: bảng item, thumbnail, giá, trạng thái, tổng giá trị | app_02/M11 | Premium |
| FR-10 | Backup mã hóa bằng mật khẩu (`.swbackup`) và restore kiểu merge | app_01/K20–K21, app_02/M13 | Free (không kèm tệp đính kèm) / Premium (đầy đủ) |
| FR-11 | CSV export/import, khử trùng bằng UUID hoặc khóa tổ hợp | app_03/F15–F17 | Premium (export), Free (import) |
| FR-12 | App Lock (biometric/passcode); ẩn tên item trong notification khi khóa | app_02/M09–M10 | Premium |
| FR-13 | Lịch sử sửa chữa: ngày, việc đã làm, nơi sửa, chi phí, bảo hành sửa chữa, hóa đơn sửa (#280; chẩn đoán, phụ tùng và kỹ thuật viên gộp vào một ô mô tả) | app_01/K15 | Free ghi, Premium nhắc bảo hành sửa |
| FR-14 | Lịch bảo dưỡng theo chu kỳ (1–365 ngày), tính lần kế tiếp từ ngày bấm Xong, gợi ý theo category | app_01/K10 | Free 3 đồ, Premium không giới hạn (v1.1) |
| FR-15 | Reminder tùy chỉnh: lặp lại, snooze 7 ngày, mark complete | app_01/K11 | Free |
| FR-16 | Nhà cung cấp dịch vụ theo item; gọi/email nhanh | app_01/K16 | Free (v1.1) |
| FR-17 | Document scanner cho hóa đơn | app_01/K07 | Free (v1.1) |
| FR-18 | Nhận ảnh/PDF qua Share intent | app_01/K06 | Free |
| FR-19 | Value breakdown theo room/category | app_02/M14 | Premium (v1.1) |
| FR-20 | Danh bạ hỗ trợ chính hãng theo quốc gia | app_01/K17 | Free (v1.2) |
| FR-21 | Thành viên gia đình và người phụ trách item | app_01/K18 | Free (v1.2) |
| FR-22 | Onboarding, empty state, mẹo "chụp hóa đơn" | app_01/K28, app_03/F21 | Free |
| FR-23 | Cài đặt: ngôn ngữ, tiền tệ, theme (System/Light/Dark), Comfort View, reminder | app_01/K24–K26, app_02/M17–M18 | Free |
| FR-24 | Feedback qua email có thông tin thiết bị; rate app; share app | app_03/F19, app_01/K32 | Free |
| FR-25 | Xóa toàn bộ dữ liệu cục bộ | app_01/K23 | Free |

### 2.2. Non-functional requirements

| ID | Yêu cầu |
|---|---|
| NFR-01 | **Offline 100%** cho mọi tính năng lõi. Mạng chỉ dùng cho Premium (RevenueCat), và danh bạ hỗ trợ. |
| NFR-02 | **Bảo mật at-rest:** serial, invoice number, notes và file đính kèm được mã hóa AES-256-GCM; key nằm trong Android Keystore / iOS Keychain. |
| NFR-03 | **Không mất dữ liệu:** ghi DB trong transaction; file ghi vào tạm rồi rename; migration có test; backup kiểm tra toàn vẹn trước khi restore. |
| NFR-04 | **Hiệu năng:** danh sách 5.000 item cuộn 60 fps; mở app < 1,5 s (cold start, máy tầm trung); OCR < 3 s/ảnh. |
| NFR-05 | **Dung lượng:** ảnh nén (JPEG/WebP, ≤ 1600 px, quality 85); thumbnail 256 px. |
| NFR-06 | **Accessibility:** hỗ trợ text scale tới 200%, TalkBack, contrast AA, Comfort View. |
| NFR-07 | **i18n:** hỗ trợ 20 ngôn ngữ: `vi`, `en` (mặc định), `zh` (简体中文), `zh_TW` (繁體中文), `ja`, `ko`, `es`, `fr`, `de`, `pt`, `ru`, `ar` (RTL), `hi`, `id`, `th`, `ms`, `it`, `tr`, `pl`, `nl`; định dạng ngày/tiền theo locale. Mỗi ngôn ngữ được hỗ trợ phải có `assets/ocr/rules_<locale>.json` và fixture OCR trong `test/fixtures/ocr/<locale>/` (§6.4); test cấu trúc fail nếu thiếu. Tiền tệ hỗ trợ: toàn bộ ISO 4217. |
| NFR-08 | **Quyền tối thiểu:** không xin `READ/WRITE_EXTERNAL_STORAGE`; dùng Photo Picker/SAF; `CAMERA` chỉ xin khi người dùng bấm Quét hóa đơn, qua màn mồi có lối "Chọn ảnh" (từ chối hoặc bị chặn vẫn chọn được ảnh có sẵn). |
| NFR-09 | **Android backup:** tắt Auto Backup (`allowBackup=false`) vì key Keystore không di chuyển được; dùng `.swbackup`. |
| NFR-10 | **Min SDK** 26 (Android 8), target SDK mới nhất. |

---

## 3. Kiến trúc tổng thể

### 3.1. Sơ đồ hệ thống

```mermaid
flowchart TB
  subgraph Device["Thiết bị người dùng"]
    UI["Presentation<br/>Flutter widgets + Riverpod"]
    APP["Application<br/>use cases / services"]
    DOM["Domain<br/>entities, rules"]
    DATA["Data<br/>repositories"]
    DB[("SQLite (Drift)")]
    FS[("App files<br/>attachments/*.enc")]
    KS[("Keystore / Keychain<br/>DEK wrapping")]
    PLUG["Platform plugins<br/>ML Kit, notifications,<br/>local_auth, share intent"]
  end
  RC["RevenueCat"]
  CDN["CDN JSON<br/>support directory"]

  UI --> APP --> DOM
  APP --> DATA
  DATA --> DB
  DATA --> FS
  DATA --> KS
  APP --> PLUG
  APP -. Premium .-> RC
  APP -. v1.2 .-> CDN
```

### 3.2. Layer

Kiến trúc theo **feature-first + layered** (Presentation → Application → Domain ← Data).

| Layer | Trách nhiệm | Quy tắc |
|---|---|---|
| Presentation | Widget, routing, state UI (`Notifier`/`AsyncNotifier`) | Không gọi DB hay plugin trực tiếp |
| Application | Use case / service: `SaveItem`, `OcrService`, `BackupWriter`, `NotificationScheduler`… | Điều phối repository + service; không có widget |
| Domain | Entity bất biến (`freezed`), value object (`Money`, `WarrantyPeriod`), rule thuần (`warrantyInfoOf`, `planWarrantyReminders`) | Dart thuần, không có import Flutter; CI chặn khi line coverage của các file `domain/` < 90% (`tool/check_domain_coverage.dart`) |
| Data | Repository impl, Drift DAO, `AttachmentStore`, `CryptoService`, adapter plugin | Chuyển đổi DTO ↔ entity |

### 3.3. Công nghệ

| Mảng | Lựa chọn | Lý do |
|---|---|---|
| State / DI | `flutter_riverpod` (provider viết tay; `riverpod_generator` có trong `dev_dependencies` nhưng chưa dùng) | DI và state một chỗ, dễ test; tránh service locator thủ công như app_01 |
| Routing | `go_router` | Deep link nội bộ từ notification (`/item/:id`, `/reminders`) |
| DB | `drift` + `sqlite3` | Type-safe, migration có test, stream query cho UI reactive |
| Model | `freezed` (`json_serializable` có trong `dev_dependencies` nhưng chưa dùng; backup/CSV tự ánh xạ JSON) | Entity bất biến, copyWith |
| Mã hóa | `cryptography` (AES-GCM, PBKDF2) + `flutter_secure_storage`; PBKDF2 của backup chạy native trên Android (channel `com.xocami.smart_warranty/crypto`) | Key được Keystore/Keychain bảo vệ |
| Ảnh | `image_picker` (Photo Picker), `image` (EXIF, resize, JPEG) | Không cần quyền storage |
| OCR | `google_mlkit_text_recognition`: recognizer theo script của locale app (Latin mặc định; Chinese cho zh/zh_TW, Japanese ja, Korean ko, Devanagari hi). ru/ar/th cần kiểm chứng ML Kit có hỗ trợ không | On-device |
| Barcode | `mobile_scanner` | CameraX + ML Kit, iOS hỗ trợ |
| Document scan | `google_mlkit_document_scanner` (Android) / VisionKit qua plugin (iOS) | v1.1 |
| Notification | `flutter_local_notifications` + `timezone` + `flutter_timezone` | Lên lịch chính xác; tự reschedule sau boot |
| Background | `workmanager` | Job hằng ngày: làm mới reminder, dọn file tạm |
| PDF | `pdf` + `printing` | Tạo PDF bằng Dart thuần |
| CSV | `csv` | |
| Zip | `archive` | Gói backup |
| Share/File | `share_plus`, `file_picker` (SAF); nhận chia sẻ bằng `ShareActivity.kt`, không dùng plugin (§6.11) | |
| Biometric | `local_auth` | |
| Quyền | `permission_handler` | Quyền camera (`CameraPermissionGate`) |
| Mở link | `url_launcher` | Terms/Privacy ở paywall, quản lý gói trong Settings |
| Màu động | `dynamic_color` | Material You (Android 12+), mặc định tắt |
| IAP | `purchases_flutter` (RevenueCat) | Paywall, trial, restore; app_02 cũng dùng RevenueCat |
| i18n | `flutter_localizations`, `intl`, ARB | |
| Phiên bản app | `package_info_plus` | Dòng Phiên bản trong Settings |
| Logging | `logging` (ring buffer cục bộ chưa làm) | Đính kèm vào feedback khi người dùng đồng ý |

### 3.4. Cấu trúc thư mục

```text
lib/
├── main.dart
├── bootstrap.dart                 # init DB, crypto, notifications, purchases
├── app/
│   ├── router.dart                # go_router
│   ├── notification_links.dart    # mở link từ notification
│   ├── shell/                     # AppShell (NavigationBar 4 tab)
│   ├── theme/                     # light/dark/comfort
│   └── l10n/                      # ARB
├── core/
│   ├── crypto/                    # CryptoService, KeyManager, FileCipher, BackupCipher
│   ├── db/                        # Drift database, tables, migrations, DbSnapshots
│   ├── files/                     # AttachmentStore, AttachmentProcessor, PdfRasterizer, DeviceStorage
│   ├── notifications/             # (trống; NotificationGateway nằm ở features/reminders/data)
│   ├── entitlements/              # EntitlementService, FeatureGate, OcrQuotaCounter, RevenueCat gateway
│   ├── utils/                     # Clock, Result, currencies, money format, text fold
│   ├── widgets/                   # EmptyState, PaywallCard, ProBadge, undo xóa…
│   ├── env.dart, providers.dart, settings_store.dart, default_currency.dart
└── features/
    ├── items/                     # list, detail, form; Money, WarrantyPeriod
    ├── attachments/
    ├── share_in/                  # nhận ảnh/PDF từ app khác
    ├── shortcuts/                 # lối tắt ở icon app (#282)
    ├── calendar/                  # "Thêm vào lịch": intent tạo sự kiện, file .ics (#282)
    ├── taxonomy/                  # category/room: seed, quản lý, picker
    ├── warranty/                  # status calculator
    ├── reminders/                 # planner, scheduler, screens
    ├── scan/                      # OCR, barcode, document scan
    ├── service_history/           # v1.1
    ├── maintenance/               # kế hoạch bảo dưỡng: gợi ý, trang của item (#281)
    ├── providers/                 # service providers (v1.1)
    ├── support_directory/         # v1.2
    ├── household/                 # v1.2
    ├── reports/                   # PDF, value breakdown
    ├── backup/                    # .swbackup export/restore, sao lưu tự động (#283)
    ├── csv/                       # import/export
    ├── checkup/                   # kiểm tra trước khi hết bảo hành (#278)
    ├── lock/                      # App Lock
    ├── paywall/
    ├── onboarding/
    ├── entitlements/              # provider nối entitlement vào UI
    ├── gallery/                   # Design gallery (chỉ flavor dev, dùng cho golden)
    └── settings/                  # gồm Diagnostics
       (mỗi feature: domain/ application/ data/ presentation/ khi cần, cộng providers.dart)
packages/
└── backup_folder/                 # plugin cục bộ, chỉ có mã native: thư mục sao lưu (§6.6)
```

### 3.5. Chừa chỗ cho iOS

Máy build iOS (Mac mini) đã có nên bản iOS sẽ sớm được triển khai (issue #297). Repo chưa có thư mục `ios/`, và mỗi thay đổi từ nay không được làm việc đó khó hơn:

1. **Nêu rõ iOS trong thiết kế.** Issue, plan và mô tả PR của một tính năng ghi iOS sẽ làm thế nào: dùng chung, cần mã native riêng, hay không có tương đương.
2. **Mã nền tảng nằm sau một interface.** Domain, Application và Presentation không gọi `MethodChannel`, không kiểm tra `Platform.isAndroid`. Tầng Data giữ phần đó, để iOS chỉ cần thêm một cài đặt.
3. **Hợp đồng native được ghi lại.** Tên channel, tham số và định dạng file mà Kotlin và Dart trao đổi phải có mô tả ở phía Dart, đủ để viết bản Swift mà không cần đọc Kotlin.
4. **Plugin mới phải hỗ trợ iOS**, hoặc có phương án thay thế ghi trong PR.
5. **Giới hạn của nền tảng là tham số, không phải giả định.** Ví dụ thời gian giữ file, số thông báo đang chờ, tần suất tác vụ nền.
6. **Không đưa khái niệm chỉ có ở Android vào dữ liệu lưu hoặc `.swbackup`** (URI `content://`, đường dẫn tuyệt đối, resource id): bản sao lưu phải khôi phục được giữa hai nền tảng.

Phần Android đang cần bản iOS tương đương:

| Phần | Android | Ghi chú cho iOS |
|---|---|---|
| Channel `…/storage` (`freeBytes`, `syncDirectory`, `saveToDocument`) | `MainActivity.kt` | Viết lại bằng Swift |
| Channel `…/window` (`setSecure`, `copySensitive`, `openSecuritySettings`, `restartApp`) | `MainActivity.kt` | iOS không có `FLAG_SECURE` và không cho app tự khởi động lại; cần thiết kế khác |
| Channel `…/crypto` (`pbkdf2Sha256`) | `MainActivity.kt` | Đã có bản Dart thuần làm dự phòng |
| Channel `…/pdf` (`pageCount`) | `MainActivity.kt` | Không bắt buộc: thiếu channel thì `PrintingPdfRasterizer` đọc đến khi hết trang. Bản Swift: `CGPDFDocument.numberOfPages` |
| Channel `…/calendar` (`insertAllDayEvent`) | `MainActivity.kt` | `EKEventEditViewController`, hoặc bỏ qua để chia sẻ file `.ics` (§6.19) |
| Channel `…/backup_folder` (`pick`, `describe`, `copyIn`, `list`, `delete`, `release`) | Plugin cục bộ `packages/backup_folder` | Thêm bản Swift vào cùng plugin: `UIDocumentPickerViewController` chọn thư mục, security-scoped bookmark làm thẻ thư mục, ghi qua `NSFileCoordinator`. Hợp đồng nằm ở `lib/features/backup/domain/backup_folder.dart` (§6.6) |
| Lối tắt ở icon app | `quick_actions` + `res/drawable/ic_shortcut_*.xml` | Plugin dùng chung; thêm ba image set cùng tên (§6.19) |
| Nhận file chia sẻ | `ShareActivity.kt` | Share Extension + App Group, cùng định dạng thư mục (§6.11) |
| Job hằng ngày | `workmanager` | iOS không bảo đảm giờ chạy |
| Job sao lưu tự động | `workmanager`, tác vụ một lần sau `AutoBackupTrigger` | `BGProcessingTask` chỉ là cố gắng thêm; đường chính là lần chạy trong app lúc mở (§6.6) |

---

## 4. Mô hình dữ liệu

### 4.1. Nguyên tắc

- **Primary key là UUID v4 (TEXT)** cho mọi bảng nghiệp vụ. Lý do: CSV/backup merge không đụng ID, và sẵn sàng cho sync v2.0 (bài học từ app_03/F18 và app_01).
- **Ngày lưu dạng `epochDay` (INTEGER)**, timestamp lưu dạng `epochMillis` UTC. Tránh lệch múi giờ khi tính hạn.
- **Tiền lưu ở minor unit (INTEGER) + `currency` ISO 4217**, không dùng REAL (app_01/app_02 dùng REAL, app_03 dùng cents).
- **Field nhạy cảm lưu ciphertext** (`*_enc`, BLOB): serial, invoice number, notes.
- **Soft delete** (`deleted_at`) cho item và attachment. Lý do: cho phép undo, và chuẩn bị cho sync. Job dọn dẹp xóa vĩnh viễn sau 30 ngày.
- Bảng nghiệp vụ có `created_at`; `items`, `reminders`, `entitlement_cache` có thêm `updated_at` (`categories`, `rooms`, `attachments` chưa có). `items` và `attachments` có thêm `rev` (INTEGER, tăng mỗi lần sửa) để chuẩn bị sync.

### 4.2. ERD

```mermaid
erDiagram
  CATEGORY ||--o{ ITEM : has
  ROOM ||--o{ ITEM : located
  HOUSEHOLD_MEMBER ||--o{ ITEM : responsible
  ITEM ||--o{ ATTACHMENT : has
  ITEM ||--o{ COVERAGE : has
  ITEM ||--o{ REMINDER : has
  ITEM ||--o{ SERVICE_EVENT : has
  ITEM ||--o{ SERVICE_PROVIDER : has
  SERVICE_EVENT ||--o{ ATTACHMENT : evidence
  SUPPORT_CONTACT }o--o{ ITEM : "match by brand"
```

### 4.3. Bảng

**`items`**

| Cột | Kiểu | Ghi chú |
|---|---|---|
| `id` | TEXT PK | UUID |
| `name` | TEXT NOT NULL | ≤ 160 ký tự |
| `category_id` | TEXT FK → categories, `ON DELETE SET NULL` | |
| `room_id` | TEXT FK → rooms, `ON DELETE SET NULL` | |
| `brand` | TEXT | dùng để khớp support directory |
| `model` | TEXT | |
| `serial_enc` | BLOB | AES-GCM |
| `serial_hash` | TEXT | HMAC-SHA256(serial) – để dedupe/search exact mà không giải mã |
| `barcode` | TEXT | index |
| `purchase_date` | INTEGER (epochDay) | |
| `price_minor` | INTEGER | |
| `currency` | TEXT | ISO 4217 |
| `retailer` | TEXT | |
| `invoice_no_enc` | BLOB | |
| `warranty_months` | INTEGER | null nếu dùng ngày cụ thể |
| `warranty_end` | INTEGER (epochDay) | tính sẵn = purchase + months, hoặc nhập trực tiếp |
| `notes_enc` | BLOB | |
| `responsible_member_id` | TEXT FK | v1.2 |
| `reminders_enabled` | INTEGER (bool) | mặc định 1 |
| `reminder_offsets_override` | TEXT (JSON `[30,7,0]`) | null = dùng global |
| `created_at`, `updated_at`, `deleted_at`, `rev` | INTEGER | |
| `search_key` | TEXT, mặc định `''` | name + brand + model + retailer đã chuẩn hóa (chữ thường, bỏ dấu; `buildSearchKey`), dùng cho `LIKE` |
| `name_key` | TEXT, mặc định `''` | name đã chuẩn hóa, dùng để sort theo tên |

Index: `name` (cột `COLLATE NOCASE`), `warranty_end`, `category_id`, `room_id`, `barcode`, `serial_hash`, `deleted_at`. `search_key`/`name_key` được tính lại khi lưu và sau frame đầu (`reindexSearchKeys`).

**`categories`** / **`rooms`**: `id`, `name`, `icon_key`, `is_system`, `is_hidden`, `sort_order`, `maintenance_default_days` (chỉ categories, cho gợi ý bảo dưỡng), `created_at`. `name` nullable: mục hệ thống có id cố định (`sys_cat_*`, `sys_room_*`) và `name` NULL nghĩa là dùng tên mặc định theo ngôn ngữ từ ARB; đổi tên thì lưu `name`.

- Mục mặc định (`is_system = 1`) được đổi tên và ẩn (`is_hidden`), không xóa cứng.
- Mục tùy chỉnh xóa được. Đồ bên trong chuyển về "Chưa phân loại" (`ON DELETE SET NULL`). UI hỏi lại trước khi xóa: "3 đồ sẽ chuyển về Chưa phân loại".

**`attachments`**

| Cột | Kiểu | Ghi chú |
|---|---|---|
| `id` | TEXT PK | |
| `item_id` | TEXT FK CASCADE | |
| `service_event_id` | TEXT FK nullable | file thuộc về một Sự kiện dịch vụ: ảnh lỗi của một Yêu cầu bảo hành, hóa đơn của một Lần sửa |
| `kind` | TEXT | `PHOTO`, `RECEIPT`, `WARRANTY_CARD`, `MANUAL`, `SERVICE_BILL` (hóa đơn của một Lần sửa, luôn có `service_event_id`, #280), `FAULT_PHOTO` (v9, ảnh lỗi của một Yêu cầu bảo hành, luôn có `service_event_id`), `OTHER` |
| `mime_type` | TEXT | `image/jpeg` (ảnh JPEG/PNG/WebP đầu vào đều được mã lại thành JPEG), `application/pdf` |
| `file_name` | TEXT | tên hiển thị |
| `blob_path` | TEXT UNIQUE | đường dẫn tương đối `attachments/<id>.enc` (khi đang ở form chưa lưu: `staging/<id>.enc`) |
| `thumb_path` | TEXT | `thumbs/<id>.enc` |
| `size_bytes` | INTEGER | giới hạn 25 MB/file |
| `sha256` | TEXT | của plaintext; kiểm tra toàn vẹn khi restore |
| `source` | TEXT | `CAMERA`, `GALLERY`, `DOC_SCAN`, `SHARE_INTENT`, `FILE` |
| `created_at`, `deleted_at`, `rev` | INTEGER | |

**`reminders`**

| Cột | Kiểu | Ghi chú |
|---|---|---|
| `id` | TEXT PK | Reminder tự sinh có ID xác định: `warranty:<itemId>:<offset>`, `return:<coverageId>:<offset>`, `repair:<repairId>:<offset>`; reminder tùy chỉnh: `custom:<uuid>`; kế hoạch bảo dưỡng: `maintenance:<uuid>` |
| `item_id` | TEXT FK CASCADE nullable | |
| `type` | TEXT | `WARRANTY_AUTO`, `RETURN_AUTO` (v8), `REPAIR_WARRANTY`, `MAINTENANCE`, `CUSTOM` |
| `title` | TEXT | |
| `due_date` | INTEGER (epochDay) | |
| `time_of_day` | INTEGER (phút) | mặc định 540 = 09:00 |
| `repeat_days` | INTEGER | 0 = không lặp; `MAINTENANCE` luôn 1–365 |
| `status` | TEXT | `OPEN`, `DONE`, `DISMISSED` |
| `snoozed_until` | INTEGER nullable | |
| `last_notified_on` | INTEGER nullable | chống thông báo trùng |
| `notification_id` | INTEGER | int32 ổn định cho plugin |
| `created_at`, `updated_at` | INTEGER | |

**`coverages`** (schema v8, #272): Lớp bảo vệ ngoài bảo hành chính của một item.

| Cột | Kiểu | Ghi chú |
|---|---|---|
| `id` | TEXT PK | UUID |
| `item_id` | TEXT FK → items, `ON DELETE CASCADE` | index |
| `kind` | TEXT | `EXTENDED_WARRANTY`, `RETURN_WINDOW`; chuỗi mở, loại app chưa biết được giữ nguyên và không hiển thị |
| `label` | TEXT nullable | ≤ 80 ký tự |
| `start_date`, `end_date` | INTEGER (epochDay) | `CHECK(end_date >= start_date)`, tính cả hai ngày |
| `provider` | TEXT nullable | ≤ 80 ký tự |
| `cost_minor`, `currency` | INTEGER, TEXT nullable | |
| `created_at`, `updated_at` | INTEGER | |
| `rev`, `deleted_at` | INTEGER | bỏ một lớp là xóa mềm; không có màn khôi phục |

- Không mã hóa field nào. Tối đa 10 lớp mỗi item, tối đa một `RETURN_WINDOW`.
- Xóa mềm hay khôi phục item không đụng tới `coverages`; xóa hẳn item thì cascade.
- `items.coverage_end` (v8, có index) là cột suy ra: ngày xa nhất giữa `warranty_end` và `end_date` của các `EXTENDED_WARRANTY` còn sống. `AppDatabase.refreshCoverageEnd` tính lại sau mỗi lần ghi item/coverage và sau restore. `RETURN_WINDOW` không tính.
- `.swbackup` có thêm `data/coverages.jsonl` (chỉ lớp còn sống của item còn sống). Bản sao lưu cũ không có file này vẫn restore được.

**`service_events`** (schema v9, #279; cột của Lần sửa từ v10, #280): một việc xảy ra với Đồ sau khi mua. Ghi Yêu cầu bảo hành, Lần sửa và Lần bảo dưỡng (#281, dùng lại các cột có sẵn, không đổi schema).

| Cột | Kiểu | Ghi chú |
|---|---|---|
| `id` | TEXT PK | UUID. Với `MAINTENANCE`: đúng UUID của reminder `maintenance:<uuid>` đã đóng |
| `item_id` | TEXT FK CASCADE | |
| `type` | TEXT | `CLAIM`, `REPAIR` (v10), `MAINTENANCE`. Loại mới chỉ thêm, không đổi tên |
| `event_date` | INTEGER | epoch day. Với `CLAIM`: ngày tạo khi còn nháp, ngày gửi khi đã gửi. Với `REPAIR`: ngày sửa. Với `MAINTENANCE`: ngày làm |
| `status` | TEXT nullable | của `CLAIM`: `DRAFT`, `SUBMITTED`, `RESOLVED`, `REJECTED`. `REPAIR` và `MAINTENANCE` không có trạng thái (NULL) |
| `description_enc` | BLOB nullable | mô tả lỗi của `CLAIM`, việc đã làm của `REPAIR`, ghi chú của `MAINTENANCE`; mã hóa như `notes_enc` (AAD `service_events:description_enc:<id>`) |
| `reference_enc` | BLOB nullable | mã phiếu của hãng, mã hóa cùng cách |
| `follow_up_reminder_id` | TEXT nullable | id Nhắc hạn tự tạo dùng để theo dõi; không FK |
| `provider_enc` | BLOB nullable | v10, của `REPAIR` và `MAINTENANCE`: nơi sửa, nơi làm; mã hóa cùng cách (AAD `service_events:provider_enc:<id>`) |
| `cost_minor` | INTEGER nullable | v10, của `REPAIR` và `MAINTENANCE`: chi phí theo đơn vị nhỏ nhất, 0..`maxPriceMinor`. Không mã hóa, như `items.price_minor`, để cộng được |
| `currency` | TEXT nullable | v10: mã tiền tệ của `cost_minor`, lưu theo từng sự kiện |
| `repair_warranty_end` | INTEGER nullable | v10, của `REPAIR`: epoch day cuối cùng lần sửa còn được bảo hành. Không tính vào `items.coverage_end` |
| `created_at`, `updated_at`, `deleted_at`, `rev` | | `rev` + `deleted_at` để sẵn cho sync |

- Mỗi Đồ có nhiều Yêu cầu bảo hành nhưng chỉ một cái đang mở (`DRAFT` hoặc `SUBMITTED`); `DriftClaimRepository.save` từ chối cái thứ hai trong cùng transaction.
- Ảnh lỗi là `attachments` loại `FAULT_PHOTO` có `service_event_id`. `watchByItem` và ảnh đại diện bỏ qua mọi file có `service_event_id`, nên chúng không lẫn vào file của Đồ và không tính vào giới hạn Free 3 file. Tối đa 5 ảnh mỗi yêu cầu (`maxFaultPhotos`).
- Lần sửa (`Repair`, `RepairRepository`): một Đồ có bao nhiêu cũng được. `DriftRepairRepository` chỉ đọc và ghi dòng `REPAIR`: nó từ chối lưu đè hay xóa một dòng loại khác. Mô tả bắt buộc, tối đa 2000 ký tự; nơi sửa tối đa 120; ngày sửa không ở tương lai và không bị ràng buộc với ngày mua; `repair_warranty_end` không trước ngày sửa (`validateRepair`).
- Lần bảo dưỡng (`MaintenanceRecord`, `MaintenanceRepository`): dòng chỉ được tạo khi bấm Xong (`ReminderStore.complete`), kho này chỉ đọc, sửa và xóa mềm dòng `MAINTENANCE`. Tên việc không nằm trong dòng mà đọc từ `reminders.title` của kế hoạch đã đóng; không còn reminder đó thì giao diện hiện "Bảo dưỡng". Ghi chú tối đa 2000 ký tự, nơi làm 120, ngày không ở tương lai (`validateMaintenanceRecord`).
- Hóa đơn sửa là `attachments` loại `SERVICE_BILL` có `service_event_id`, nên cũng nằm ngoài file của Đồ và ngoài giới hạn Free 3 file. Giới hạn đếm theo từng Lần sửa: Free 1, Premium 5 (`repairBillLimit`); `attachmentLimitCheckProvider` bỏ qua loại này và `RepairController.addBill` tự đếm.
- Xóa mềm hay khôi phục item không đụng tới `service_events`; xóa hẳn item thì cascade (file của ảnh lỗi và hóa đơn sửa được dọn cùng các file khác của item).
- `.swbackup` có thêm `data/service_events.jsonl`: chỉ sự kiện còn sống của item còn sống, mô tả, mã phiếu và nơi sửa (`provider`) ở dạng đã giải mã. Dòng thiếu các khóa của v10 (bản sao lưu từ schema v9) đọc thành NULL. Bản app ở schema v9 không đọc được bản sao lưu v10: `BackupReader` từ chối `schemaVersion` lớn hơn của mình. Bản sao lưu cũ không có file này vẫn restore được. Khi restore, sự kiện gộp theo id như file đính kèm; một Yêu cầu đang mở trong bản sao lưu bị bỏ qua (cùng ảnh lỗi của nó) nếu Đồ đó đã có một cái đang mở.
- `KeyReset` xóa trắng `description_enc`, `reference_enc` và `provider_enc`, giữ dòng (ngày, trạng thái, chi phí, hạn bảo hành sửa).

Không có bảng `maintenance_plans`: một Kế hoạch bảo dưỡng là một dòng `reminders` loại `MAINTENANCE` đang `OPEN` (§5.3). `categories.maintenance_default_days` không được dùng.

**`service_providers`** (v1.1): `id`, `item_id`, `name`, `phone`, `email`, `website`, `address`, `notes`.

**Support directory cache** (v1.2): không phải bảng DB. File trong app support dir `support/<COUNTRY>.json` + `.json.sig` + `.meta` (`etag`, `fetched_at`), kiểm chữ ký lại mỗi lần đọc; không vào `.swbackup`/CSV (§6.10).

**`household_members`** (v1.2): `id`, `name` (1–40 ký tự, unique `NOCASE`), `role` (chữ tự do, không bắt buộc, tối đa 40), `created_at`. `items.responsible_member_id` tham chiếu bảng này, `ON DELETE SET NULL`.

`categories`, `rooms`, `household_members` có thêm `rev` + `deleted_at` từ v8 (#292, chuẩn bị cho sync); code chưa đọc hai cột này.

**`settings`** (key–value): `locale`, `currency`, `theme_mode`, `comfort_mode`, `dynamic_color`, `expiring_soon_days` (30), `reminder_offsets` (`[30,7,0]`), `reminder_time` (540), `reminders_enabled`, `app_lock_enabled`, `lock_timeout_sec` (60), `sort_mode`, `onboarding_done`, `ocr_free_uses`, `ocr_free_month` (tháng của bộ đếm), `defaults_seeded` (đã seed danh mục/phòng mặc định), `last_backup_at`, `backup_banner_dismissed_at`, `report_owner_name`, `notif_primer_done`, `notif_scheduled` (sổ các notification đã lên lịch), `pending_capture` (form nào đang chờ kết quả camera, để gắn ảnh nếu app bị kill giữa chừng), `draft_item_<id|new>` (bản nháp form), `last_scheduler_error` và `last_app_error` (cho màn Diagnostics), `key_reset_at` (thời điểm đặt lại khóa sau khi mất DEK), `key_reset_notice` (Home còn gợi ý restore sau khi đặt lại khóa), nhóm `auto_backup_*` (cấu hình và trạng thái của sao lưu tự động, §6.6), `ownership_lifetime_years` (tuổi thọ người dùng đặt theo danh mục, JSON, §6.20).
- Hiện code chỉ đọc `locale` (ngôn ngữ notification ở isolate nền), chưa có chỗ ghi.
- Backup chỉ mang theo `expiring_soon_days`, `sort_mode`, `reminder_offsets`, `reminder_time`, `reminders_enabled`, `report_owner_name`, `ownership_lifetime_years` (`backupSettingKeys`). Nhóm `auto_backup_*` thuộc về từng máy nên không vào `.swbackup`: khôi phục sang máy mới thì phải bật lại sao lưu tự động.

**`entitlement_cache`** (singleton, `id` luôn = 1): `is_premium`, `product_id`, `expires_at`, `will_renew`, `updated_at`, `request_date` (giờ server của CustomerInfo mới nhất đã thấy, chỉ tăng; v7). Cách làm theo app_02/M21: app đọc được trạng thái Premium khi offline.

### 4.4. Migration

- Dùng `drift` schema versioning và `drift_dev schema dump`. Mỗi version có test `SchemaVerifier`.
- Hiện tại: schema v10 (`AppDatabase.latestSchemaVersion`). v1 `categories`, `rooms`, `items`, `settings`; v2 thêm `attachments`; v3 thêm `items.search_key`, `items.name_key`; v4 thêm `reminders`; v5 thêm `entitlement_cache`; v6 thêm `household_members` và dựng lại `items` từ SQL đang lưu để gắn FK cho `responsible_member_id` (tắt `foreign_keys` trong lúc migrate); v7 thêm `entitlement_cache.request_date`; v8 thêm `coverages`, `items.coverage_end` (khởi tạo bằng `warranty_end`) và `rev` + `deleted_at` cho `categories`, `rooms`, `household_members`. v9 thêm `service_events`. v10 thêm `provider_enc`, `cost_minor`, `currency`, `repair_warranty_end` vào `service_events` (DB mở từ dưới v9 tạo bảng đã có sẵn bốn cột này). Dump nằm ở `drift_schemas/drift_schema_v<N>.json`, helper sinh ra ở `test/generated_migrations/`, test ở `test/core/schema_test.dart`. Mỗi lần mở DB bật `PRAGMA foreign_keys = ON` và cài busy handler `installBusyWait` (`lib/core/db/busy_wait.dart`): chờ lock tối đa 5 s theo đồng hồ thật. Không dùng `PRAGMA busy_timeout`: handler mặc định của SQLite cộng các lần ngủ mà không đo, trên Linux chỉ chờ ~1/90 thời gian đặt (#81).
- UI isolate và isolate nền có thể cùng mở DB sau khi cập nhật app. Vì vậy các bước migration chạy trong một transaction `BEGIN IMMEDIATE` (chờ lock tối đa 30 s), đọc lại `user_version` bên trong transaction; isolate đến sau thấy version đã mới thì bỏ qua. Lỗi giữa chừng thì rollback. Bước migration chỉ đọc các cột có từ version của nó (`selectOnly`), không dùng query theo schema hiện tại.
- Không bao giờ drop cột có dữ liệu trong migration tự động. Muốn bỏ cột: tạo bảng mới → copy dữ liệu → rename.
- Chụp DB trước migration: lưu bản sao `db.sqlite.pre-v<N>` (đã mã hóa field sẵn). Bản sao bị xóa sau khi app khởi động thành công 3 lần.
- Khi mở DB lỗi, bootstrap phân loại lỗi (`classifyOpenError`, `lib/core/db/db_open_problem.dart`) thành `DbOpenFailure`:
  - **transient**: `SQLITE_BUSY` 5, `LOCKED` 6, `IOERR` 10, `FULL` 13, `CANTOPEN` 14, hoặc lỗi không rõ. Home đề xuất khởi động lại.
  - **corrupt**: `CORRUPT` 11, `NOTADB` 26.
  - **migration**: file vẫn có `user_version` < latest (migration đã rollback). Home báo dữ liệu vẫn an toàn và chờ bản sửa. Không đề xuất khôi phục, vì snapshot giống hệt file hiện tại.
- Khôi phục snapshot (chỉ áp dụng cho lỗi corrupt, khi còn snapshot chưa thử): Home đề xuất bản `pre-v<N>` có N lớn nhất, kèm xác nhận rằng dữ liệu thêm sau ngày chụp sẽ mất. Đồng ý thì ghi marker `db.sqlite.restore` và khởi động lại. Bootstrap hoán đổi file trước khi mở DB. Marker chỉ dùng một lần. Snapshot được đánh dấu `.tried`. File cũ (và `-journal` nếu có) được giữ lại thành `db.sqlite.failed-<ms>`, rồi bị xóa như snapshot sau 3 lần khởi động thành công. Attachment thêm sau ngày chụp sẽ thành mồ côi và bị sweep xóa sau khi `failed-<ms>` bị xóa.
  - Marker chỉ bị xóa sau khi đã copy xong snapshot sang `db.sqlite.restoring`. Nhờ vậy, từ lúc yêu cầu đến lúc hoán đổi xong, trên đĩa luôn còn marker hoặc `.restoring`. Trong khoảng đó, isolate nền (job hằng ngày, action thông báo) mở DB qua `openDatabaseInBackground` và bỏ qua lượt chạy.
  - Nếu crash giữa hai lần đổi tên, lần khởi động sau sẽ thấy `.restoring` mà không có `db.sqlite`, và hoàn tất việc hoán đổi.
  - Ngày chụp là `mtime` của snapshot, được đặt bằng thời điểm chụp ngay sau khi copy.
- Khôi phục từ bản sao lưu (lỗi corrupt, có hay không có snapshot, #82): Home có nút "Khôi phục từ bản sao lưu". Nút này là nút chính khi không còn snapshot chưa thử, nếu còn thì là nút phụ. Hộp thoại xác nhận nói rõ:
  - Dữ liệu hỏng được cất riêng, không bị xóa.
  - App bắt đầu với dữ liệu trống.
  - Chỉ lấy lại được những gì có trong bản sao lưu.
  - Cần có tệp `.swbackup` và mật khẩu của nó.
  - Ngôn ngữ, giao diện, khóa ứng dụng phải đặt lại.

  Đồng ý thì ghi marker `db.sqlite.restore` với nội dung `fresh` và khởi động lại. Bootstrap đổi tên `db.sqlite` (và `-journal`) thành `failed-<ms>` mà không copy gì vào chỗ đó, rồi mở một DB trống. DEK giữ nguyên. Bootstrap ghi `onboarding_done` vào DB trống và mở `/restore` một lần sau frame đầu. Wizard gộp bản sao lưu vào DB trống, mã hóa lại field và attachment bằng DEK hiện tại. Những setting không có trong bản sao lưu (`backupSettingKeys`) trở về mặc định. Nếu đổi tên lỗi, file được trả về chỗ cũ. Không có `.tried`, nên lần mở sau người dùng thử lại được.
- Sweep attachment mồ côi không chạy khi DB đang là bản in-memory thay thế, vì bản này không trỏ tới file nào. Sweep cũng không chạy khi còn `db.sqlite.failed-*`, vì file đó có thể còn trỏ tới các attachment trên đĩa.

---

## 5. Business rules (Domain)

### 5.1. Warranty

```dart
// lib/features/warranty/domain/warranty_status.dart
WarrantyInfo warrantyInfoOf(
  DateTime? warrantyEnd,
  DateTime today, {
  int expiringSoonDays = defaultExpiringSoonDays, // 30
}) {
  if (warrantyEnd == null) {
    return const WarrantyInfo(status: WarrantyStatus.none);
  }
  final daysLeft = toEpochDay(warrantyEnd) - toEpochDay(today);
  final status = daysLeft < 0
      ? WarrantyStatus.expired
      : daysLeft <= expiringSoonDays
      ? WarrantyStatus.expiringSoon
      : WarrantyStatus.active;
  return WarrantyInfo(status: status, end: warrantyEnd, daysLeft: daysLeft);
}
```

`warrantyEnd` lấy từ getter `Item.warrantyEnd` (`lib/features/items/domain/item.dart`): `WarrantyMonths` thì bằng `plusMonths(purchaseDate, months)` (null nếu thiếu ngày mua), `WarrantyUntil` thì là ngày nhập trực tiếp.

- `plusMonths` cắt ngày về cuối tháng nếu cần (31/01 + 1 tháng = 28 hoặc 29/02).
- **Hạn bảo hành tính cả ngày cuối:** ngày `end` vẫn còn bảo hành (trạng thái `EXPIRING_SOON`). Từ `end + 1` mới là `EXPIRED`.
- **Mỗi Đồ có tối đa một Hạn bảo hành** (bảo hành chính, `warranty_end`). Bảo hành mua thêm là một Lớp bảo vệ `EXTENDED_WARRANTY` trong `coverages`, không sửa `warranty_end`. Bảo hành sửa chữa là khái niệm riêng, gắn với một Lần sửa (`service_events.repair_warranty_end`, #280): nó không sửa `warranty_end`, không tính vào Hạn bảo vệ và không đổi trạng thái, bộ lọc hay thứ tự của Đồ, vì thường chỉ che phần đã sửa.
- **Hạn bảo vệ** (`Item.coverageEnd`, cột `items.coverage_end`) là ngày xa nhất giữa Hạn bảo hành và các Bảo hành mở rộng. Trạng thái, lọc, sắp xếp, nhắc hạn, trần snooze, PDF và cột `status` của CSV tính theo Hạn bảo vệ. CSV vẫn xuất `warranty_end` là bảo hành chính và không xuất/nhập Lớp bảo vệ.
- Lớp bảo vệ (#272): `end ≥ start`; cho phép chồng nhau và cách quãng; Bảo hành mở rộng không cần bảo hành chính; Hạn đổi trả (`RETURN_WINDOW`) không cần ngày mua và không tính vào Hạn bảo vệ. Tối đa 10 lớp, tối đa một Hạn đổi trả, nhãn và nơi bán ≤ 80 ký tự.
- Validation:
  - Name là bắt buộc.
  - Chế độ "Số tháng" (`warranty_months` có giá trị) bắt buộc có `purchase_date`. Chế độ "Ngày hết hạn" không cần ngày mua.
  - Ngày mua không được ở tương lai.
  - `warranty_end` phải ≥ `purchase_date`.
  - Price ≥ 0 và ≤ 10^12 đơn vị nhỏ nhất (`maxPriceMinor`, tránh tràn `SUM`); currency là mã 3 chữ in hoa.
  - `warranty_months` nằm trong khoảng 0..600.
  - Name ≤ 160 ký tự; retailer ≤ 120; brand, model ≤ 80; serial, barcode, invoice number ≤ 64; notes ≤ 2000 (`itemTextLimits`, `lib/features/items/domain/item_validation.dart`).

### 5.2. Reminder planner

`ReminderPlanner` là hàm thuần `planWarrantyReminders` (`lib/features/reminders/domain/reminder_planner.dart`). Đầu vào: item và settings. Đầu ra: danh sách reminder mong muốn.

1. Lấy offsets: `item.reminderOffsetsOverride ?? settings.reminderOffsets` (mặc định `[30, 7, 0]`).
2. Với mỗi offset, nếu `warrantyEnd - offset ≥ today`, sinh reminder `WARRANTY_AUTO` với ID `warranty:<itemId>:<offset>`.
3. Thêm `REPAIR_WARRANTY` từ `service_events.repair_warranty_end` (mục 10). `MAINTENANCE` do người dùng tạo (§5.3), planner không sinh ra.
4. `ReminderSync` so sánh tập mong muốn với DB. Reminder mới thì insert. Reminder có due/title đổi thì update. Reminder tự sinh không còn hợp lệ thì xóa. `CUSTOM` và `MAINTENANCE` không bao giờ bị planner đụng tới.
5. Khi `due_date` của một `WARRANTY_AUTO` thay đổi (người dùng sửa Hạn bảo hành), đặt lại `status = OPEN` và xóa `snoozed_until`. Hạn mới thì nhắc lại từ đầu.
6. **Mỗi Đồ có tối đa một `WARRANTY_AUTO` đang mở.** Khi mốc sau đến hạn, mốc trước đang `OPEN` chuyển sang `DISMISSED` (tự đóng). Qua Hạn bảo hành (`today > warrantyEnd`), mốc cuối cũng tự đóng. Tự đóng không tính là `DONE`.
7. `DONE` chỉ đóng đúng reminder đó; các mốc sau vẫn nhắc. Muốn tắt hẳn thì dùng `reminders_enabled = 0` trên item.
8. Snooze không bao giờ vượt Hạn bảo vệ: `snoozed_until = min(from + 7, coverageEnd)`, với `from = max(today, snoozed_until ?? due_date)`: reminder chưa đến hạn được hoãn tính từ ngày nó sẽ bắn, không bao giờ bị kéo sớm hơn. Mốc 0 ngày, và reminder đã hoãn tới đúng Hạn bảo hành, không có snooze.
9. `planReturnReminders` sinh `RETURN_AUTO` cho Hạn đổi trả của item với mốc cố định 3, 1, 0 ngày, ID `return:<coverageId>:<offset>`, theo cùng công tắc nhắc của item và của app. Bỏ Hạn đổi trả hoặc xóa item thì các reminder này bị xóa. Không snooze; thông báo đứng riêng (không gộp nhóm theo ngày), chỉ có View và Done. Bảo hành mở rộng không có reminder riêng: `planWarrantyReminders` nhận Hạn bảo vệ, ID `warranty:<itemId>:<offset>` giữ nguyên.
10. `planRepairReminders` (#280) sinh `REPAIR_WARRANTY` cho mỗi Lần sửa còn sống có `repair_warranty_end`, với mốc cố định 7 và 0 ngày (`repairReminderOffsets`), ID `repair:<repairId>:<offset>`. Không dùng offsets của item: bảo hành sửa thường 1–3 tháng, mốc 30 ngày sẽ bắn gần như ngay sau khi sửa. Mỗi Lần sửa có bộ mốc và quy tắc "một mốc đang mở" của riêng nó. Theo cùng công tắc nhắc của item và của app. **Chỉ Premium có các reminder này:** cổng nằm ở đầu vào của planner (`enabled`), nên hạ cấp thì lần sync sau xóa chúng, lên Premium thì sinh lại. `DriftReminderSync` hỏi `isPremium` được truyền vào (bootstrap đưa `EntitlementService.current` và sync lại mỗi khi entitlement đổi); ở nơi không có `EntitlementService` (job hằng ngày, hành động trên Thông báo) nó đọc `entitlement_cache` qua `entitlementOfCache`. Xóa Lần sửa, bỏ hạn bảo hành sửa hoặc xóa item thì các reminder này bị xóa. Không snooze; thông báo đứng riêng, kênh `warranty`, chỉ có View và Done; trên trang Nhắc hạn mỗi Lần sửa là một thẻ, đếm tới ngày hết bảo hành sửa (`repairWarrantyEndOf`).

Khi item được lưu, xóa, khôi phục, khi một Lần sửa được lưu hoặc xóa, khi settings hoặc entitlement đổi, app chạy `ReminderSync` cho các item bị ảnh hưởng, sau đó chạy `NotificationScheduler` (§6.3).

### 5.3. Bảo dưỡng (#281)

- Một Kế hoạch bảo dưỡng là một reminder `MAINTENANCE` đang `OPEN` với `repeat_days` 1–365. Một Đồ có bao nhiêu kế hoạch cũng được, mỗi việc một kế hoạch.
- Bấm Xong (trong app hoặc trên Thông báo) làm ba việc trong một transaction (`ReminderStore.complete`): đóng reminder; ghi một `service_events` loại `MAINTENANCE` ngày hôm nay với id là UUID của reminder đó; tạo reminder kế tiếp hạn `hôm nay + repeat_days`. Tính từ hôm nay, không từ hạn cũ: làm trễ thì lần sau lùi theo.
- Dòng sự kiện không có chữ nào cần mã hóa, vì hành động trên Thông báo chạy ở isolate nền không có DEK. Tên việc đọc từ reminder đã đóng.
- Hoàn tác (`ReminderStore.reopen`) mở lại reminder cũ, xóa reminder kế tiếp và sự kiện.
- Xóa kế hoạch chỉ xóa reminder đang mở; các Lần bảo dưỡng giữ nguyên. Sửa ngày của một Lần bảo dưỡng không dời hạn kế tiếp.
- Công tắc nhắc của item và của app không ảnh hưởng tới kế hoạch, giống `CUSTOM`. Đổi danh mục không đổi kế hoạch; nhân bản item không chép kế hoạch.
- Gợi ý theo danh mục là hằng số Dart (`maintenanceTasksOf`), tên việc trong ARB. Ngày: máy lạnh 90/180, máy lọc nước 180/180, máy giặt 30/90, tủ lạnh 90/180, xe 30/180, laptop 180. Kế hoạch chỉ được tạo khi người dùng chạm "Thêm".

### 5.4. Free vs Premium

| Tính năng | Free | Premium |
|---|---|---|
| Số item | **25** (đề xuất thiết kế; app_02 cho 1 item – quá chặt). Item đã soft delete không tính | Không giới hạn |
| Ảnh / hóa đơn mỗi item | 3 (hóa đơn đầu tiên của mỗi item không tính) | Không giới hạn |
| OCR hóa đơn | 10 lượt/tháng lịch (giờ địa phương, đặt lại ngày 1). Chỉ trừ lượt khi điền được ≥ 1 trường | Không giới hạn |
| Reminder bảo hành | ✅ | ✅ |
| PDF bảo hiểm, value breakdown | — | ✅ |
| Backup mã hóa | ✅ không kèm tệp đính kèm | ✅ đầy đủ |
| Sao lưu tự động (#283) | — | ✅ |
| Chi phí sở hữu và gợi ý sửa hay thay (#284) | — | ✅ |
| CSV export | — | ✅ |
| CSV import | ✅ (để chuyển từ app khác sang) | ✅ |
| App Lock | — | ✅ |
| Lịch sử dịch vụ: ghi Lần sửa (#280) | ✅ không giới hạn, 1 hóa đơn sửa mỗi lần | ✅ 5 hóa đơn sửa mỗi lần |
| Nhắc bảo hành sửa chữa (#280) | — (vẫn nhập và thấy hạn) | ✅ |
| Kế hoạch bảo dưỡng (#281) | 3 item còn sống có kế hoạch đang mở; item đã có kế hoạch thì thêm việc không giới hạn | ✅ không giới hạn |
| Lịch sử và chi phí bảo dưỡng (#281) | ✅ | ✅ |

`FeatureGate.check(Feature f, FeatureGateContext c)` trả về `Allowed | Blocked(reason)`. Nếu `Blocked`, presentation mở paywall với `reason` (`items_limit`, `attachments_limit`, `ocr_limit`, `backup_full`, `pdf_report`, `csv_export`, `app_lock`, `value_breakdown`, `maintenance_limit`, `auto_backup`, `ownership_insights`), theo cách `paywallReason_*` của app_02.

Quy tắc khi vượt giới hạn (hạ cấp, khôi phục backup, Hoàn tác xóa): **chỉ chặn hành động mới, không khóa dữ liệu đã có.**
- Không xóa dữ liệu, không khóa item nào. Chỉ chặn thêm item mới khi số item ≥ 25.
- Tệp đính kèm đã có được giữ nguyên; chỉ chặn thêm tệp mới.
- Kế hoạch bảo dưỡng đã có vẫn nhắc, vẫn Xong, sửa và lặp tiếp; chỉ chặn kế hoạch cho item chưa có kế hoạch nào.
- Khôi phục `.swbackup` luôn khôi phục đủ, kể cả khi vượt 25 item. CSV import vẫn giới hạn 25 (§6.7).
- App Lock đang bật vẫn tiếp tục hoạt động. Người dùng tự tắt được, nhưng bật lại cần Premium.
- Backup đầy đủ (kèm tệp) vẫn dùng được trong 30 ngày sau khi hết Premium (grace period).
- Sao lưu tự động đang bật chạy tiếp trong cùng 30 ngày đó rồi tạm dừng. Thư mục, khóa và các bản đã ghi được giữ; mua lại thì chạy tiếp.

---

## 6. Thiết kế thành phần chính

### 6.1. Crypto & Key management

```mermaid
flowchart LR
  KS["Android Keystore / iOS Keychain"] -->|wrap/unwrap| DEK["DEK 256-bit<br/>(random, 1 lần)"]
  DEK --> F["Field encryption<br/>AES-256-GCM"]
  DEK --> B["Attachment encryption<br/>AES-256-GCM streaming"]
  DEK --> H["HMAC key (HKDF)<br/>serial_hash"]
```

- **DEK (Data Encryption Key):** 32 byte ngẫu nhiên, tạo khi cài lần đầu. Lưu trong `flutter_secure_storage`; trên Android nó được bọc bởi key Keystore (`encryptedSharedPreferences` / AES Keystore).
- **Định dạng field:** `0x01 | nonce(12) | ciphertext | tag(16)`. AAD = `table:column:rowId` để chặn hoán đổi ciphertext giữa các row.
- **File đính kèm:** chunk 64 KiB, mỗi chunk AES-GCM với nonce ngẫu nhiên 12 byte ghi ngay trước ciphertext (`nonce(12) || ciphertext || tag(16)`). Header `SWAT | version | chunkSize u32`. Khóa là subkey HKDF dẫn xuất từ DEK (`info = smart_warranty:file`), tách miền với mã hóa field. AAD = `attachmentId || chunkIndex || isLast`. Chống cắt xén và hoán vị chunk (học theo frame design của app_01/K20).
- **Preview:** luôn giải mã thẳng vào bộ nhớ (`OpenAttachment` → `AttachmentStore.readBytes`, chạy trong isolate), không tạo bản rõ trên đĩa. Chỉ chia sẻ (`AttachmentShareController`) mới giải mã vào `cache/attachment_cache/` và xóa khi rời màn hình xem. Bản sao còn sót (process bị kill) được dọn khi app khởi động và trong job `workmanager` hằng ngày (xem "Thư mục tạm" bên dưới).
- **Mất DEK** (DB còn nhưng khóa trong Keystore mất): chỉ các field mã hóa (serial, số hóa đơn, ghi chú), tệp đính kèm và bản nháp không đọc được nữa. Home hiện "Mất khóa mã hóa" kèm nút "Đặt lại khóa": `KeyReset` (`lib/features/settings/application/key_reset.dart`) bỏ những gì khóa cũ đã mã hóa, giữ phần dữ liệu thường, rồi lưu khóa mới (làm lại được nếu bị cắt ngang). Sau đó Home gợi ý restore từ backup để điền lại phần đã mất. Đây là trade-off có chủ ý, giống app_01.
- Mã hóa/giải mã và SHA-256 của tệp đính kèm chạy trong `Isolate.run` (`AttachmentStore`); field ngắn vẫn mã hóa trên main isolate.
- **Thư mục tạm:** `TempDirs` (`lib/core/files/temp_dirs.dart`) gom các thư mục có thể chứa bản rõ: `attachment_cache`, `exports` (PDF, CSV), `backups`, `auto_backup` (đã mã hóa; lúc khởi động chỉ dọn mục cũ hơn 1 giờ, vì job nền có thể đang ghi), `restore`, `ocr` (ảnh đưa vào ML Kit), `shared_in` (file nhận từ app khác, §6.11), `share_plus` và `file_picker` (bản sao do plugin tạo). App khởi động thì xóa sạch, trừ lượt chia sẻ người dùng chưa quyết định và chưa quá 1 giờ (§6.11); job `workmanager` hằng ngày chỉ xóa mục cũ hơn 1 giờ (`staleTempAge`), vì mục mới hơn có thể đang được app hoặc app nhận share đọc. `image_picker` ghi thẳng vào gốc cache (`<uuid>….jpg`, `<uuid>/<tên>`), nên cả hai lúc dọn đều xóa mục ở gốc có tên bắt đầu bằng UUID và cũ hơn 1 giờ; lúc khởi động cũng giữ ngưỡng này để `retrieveLostData` còn lấy được ảnh vừa chụp. Picker xóa bản sao của plugin ngay sau khi đọc (`deletePickedCopy`, chỉ xóa đường dẫn nằm trong cache); bản `.swbackup` đã chọn được giữ đến khi rời wizard khôi phục. Không dọn ở `paused`/`detached`: share sheet làm app vào `paused`, và Android hầu như không gọi `detached` khi kill process.

Tùy chọn cân nhắc: dùng SQLCipher để mã hóa toàn bộ DB. **Quyết định MVP:** mã hóa theo field + file. Lý do: giữ được search nhanh trên name/brand và không phụ thuộc native SQLCipher. Đánh giá lại ở v2.0.

### 6.2. Attachment pipeline

```mermaid
sequenceDiagram
  participant U as User
  participant UI as AttachmentPicker
  participant P as AttachmentProcessor (isolate)
  participant S as AttachmentStore
  participant DB as Drift
  U->>UI: Camera / Gallery / File / Share
  UI->>P: bytes + mime
  P->>P: resize ≤1600px, rồi xoay theo EXIF, xóa EXIF, phủ nền trắng nếu có alpha, JPEG q85, thumbnail 256px JPEG q80
  P-->>UI: processed + thumb
  UI->>S: put(attachmentId, bytes)
  S->>S: encrypt → write attachments/<id>.enc.tmp → fsync → rename
  S->>DB: INSERT attachments (sha256, size, paths) in transaction
  DB-->>UI: Stream update
```

- PDF giữ nguyên, không nén. Thumbnail của PDF lấy từ trang 1 (`printing.raster`).
- Tệp thêm trong form item chưa lưu được ghi vào `staging/` (`StageAttachment`), chỉ chuyển sang `attachments/`, `thumbs/` khi lưu item (`CommitStagedAttachment`); bỏ form thì xóa (`DiscardStaged`).
- Khi kiểm tra hạn mức Free (3 file/item), check trước khi xử lý ảnh.
- Kiểm tra dung lượng trống trước khi ghi; báo lỗi thân thiện khi thiếu (app_02 có thông báo tương tự).
- Job dọn dẹp xóa file mồ côi: file có trên đĩa nhưng không có row trong DB, hoặc row có `deleted_at` > 30 ngày.

### 6.3. Notification scheduler

Ràng buộc nền tảng:
- Android giới hạn khoảng 500 alarm mỗi app.
- iOS giới hạn 64 notification đang chờ.
- Exact alarm cần quyền `SCHEDULE_EXACT_ALARM`. Smart Warranty dùng **inexact** (`AndroidScheduleMode.inexactAllowWhileIdle`) là đủ vì reminder chỉ cần đúng ngày.

Thiết kế **rolling window**:

1. Lấy các reminder `OPEN`, chưa snooze qua thời điểm hiện tại, sắp xếp theo `due`. Lấy **N = 50** cái gần nhất (`notificationWindow`; iOS 50, chừa chỗ cho thông báo khác). Reminder cùng ngày với cái thứ 50 cũng được lấy nốt, nên tập có thể hơn 50.
2. Hủy notification đã lên lịch không còn nằm trong tập; lên lịch phần còn thiếu (`zonedSchedule` lúc `due_date + time_of_day` theo giờ địa phương). Notification đã tới giờ (đã hiện, hoặc alarm inexact đang bị Doze hoãn) **không** bị hủy chỉ vì giờ đã qua: nó ở lại khay tới khi reminder hết `OPEN` (đã xong, bỏ qua, đồ bị xóa, tắt nhắc) hoặc nội dung đổi (bật App Lock, đổi tên, đổi ngôn ngữ, nhóm trong ngày mất một đồ). Ledger (`notif_scheduled`) giữ cả các id này để lần chạy sau còn hủy được (`firedNotifications`). Reminder hoãn trong app thì gỡ bản cũ trên khay rồi lên lịch lại.
   **Bắn bù trong ngày:** reminder `OPEN` của hôm nay mà giờ hẹn đã qua nhưng chưa từng báo (tạo lúc 15:00 cho 09:00 hôm nay, thêm đồ còn đúng N ngày sau giờ nhắc, đổi giờ nhắc về sớm hơn hiện tại) vẫn được lên lịch, gateway dời alarm về `now + 1 phút`. "Đã báo" = id của nó (hoặc id nhóm trong ngày, nếu reminder tạo trước giờ đó) có trong ledger mà không còn pending. Id đã báo hôm nay ở lại ledger (giá trị rỗng) tới hết ngày dù đã bị gỡ khỏi khay, để không báo lại. Không bắn bù cho ngày trước; form vẫn cho chọn giờ đã qua của hôm nay. Cột `last_notified_on` không dùng.
3. Chạy lại khi:
   - app foreground;
   - dữ liệu reminder thay đổi;
   - job `workmanager` chạy hằng ngày;
   - sau boot (plugin tự khôi phục alarm đã lên lịch; job hằng ngày bù phần còn lại).
4. Nội dung notification:
   - App Lock tắt: `"<Item name>: bảo hành hết hạn sau 7 ngày"`.
   - App Lock bật: `"Một bảo hành sắp hết hạn"` – không lộ tên (app_02/M09).
5. Payload: `sw://item/<id>?r=<reminderId>`, `sw://reminders`, `sw://backup` hoặc `sw://backup/auto` (§6.6). `parseNotificationPayload` kiểm tra ID item theo regex `^[0-9a-f-]{36}$` và ID reminder theo `warranty:<uuid>:<n>` / `custom:<uuid>` / `maintenance:<uuid>` trước khi điều hướng (app_01/K14).
6. Action trên notification: **Snooze 7 ngày** (giới hạn bởi Hạn bảo hành, §5.2; mốc 0 ngày không có), **Đã xong**. Xử lý trong background isolate: đọc lại reminder trong DB trước khi ghi (không dùng dữ liệu cũ trong payload), cập nhật DB, chạy lại scheduler, rồi báo cho UI isolate qua `notifyDbChanged` (`lib/core/db/db_change_signal.dart`) để màn đang mở cập nhật ngay.
7. Android 13+: xin `POST_NOTIFICATIONS` ngay sau khi người dùng lưu đồ đầu tiên có bảo hành (`maybeShowNotificationPrimer`), hoặc thêm nhắc tự tạo hay kế hoạch bảo dưỡng đầu tiên (`maybeShowReminderPrimer`), tùy cái nào đến trước, qua một màn mồi (chỉ một lần cho cả app, cờ `notif_primer_done`); không xin ngay khi mở app. Khi bị chặn, banner trong màn Reminders hướng dẫn vào Settings.

Notification channels: `warranty` (importance default), `maintenance`, `custom`, `backup` (§6.6), `digest` (§6.14).

Timezone: lịch nhắc dùng timezone của máy. Nếu id không có trong IANA DB đi kèm (ví dụ máy đặt tay `GMT+07:00`), `resolveLocalLocation` (`lib/features/reminders/data/local_location.dart`) dùng một zone cố định theo offset hiện tại. Zone này không có DST; khi offset đổi, lần chạy scheduler sau lên lịch lại toàn bộ. Gateway đọc lại timezone, nhãn action và tên channel ở đầu mỗi lần chạy (`NotificationGateway.prepare`), nên đổi múi giờ hay đổi ngôn ngữ khi process còn sống cũng được lên lịch lại theo giá trị mới; đổi ngôn ngữ trong app chạy scheduler ngay.

### 6.4. Scan: OCR, barcode, document

```mermaid
flowchart LR
  A["Ảnh hóa đơn / doc scan"] --> B["ML Kit TextRecognizer"]
  B --> C["ReceiptParser (Dart thuần)"]
  C --> D["ParsedReceipt {brand?, model?, serial?, invoiceNo?, date?, total?, currency?, retailer?}<br/>+ confidence mỗi field"]
  D --> E["FormMerger: chỉ điền field trống"]
  E --> F["UI review: highlight field được điền, user xác nhận"]
```

**`ReceiptParser`** dựa trên luật, cấu hình được theo locale (file `assets/ocr/rules_<locale>.json`):

- Phạm vi locale: đủ 20 ngôn ngữ của NFR-07, mỗi ngôn ngữ một file luật. Tìm luật theo thứ tự mã đầy đủ (`zh_TW`) → mã ngôn ngữ (`zh`) → `en`; không bao giờ ném lỗi. Hằng `receiptLocales` liệt kê 20 mã. Test cấu trúc yêu cầu mỗi mã có file luật và fixture (≥ 5 cho `en`, `vi`; ≥ 2 cho các locale còn lại) và `AppLocalizations.supportedLocales` ⊆ `receiptLocales`, nên thêm ngôn ngữ mới thì phải thêm luật và fixture.
- Đầu vào: `List<String>` đã theo thứ tự đọc, locale, ngày hôm nay, `fallbackCurrency` (tiền tệ đang chọn trong form). Đầu ra: `ParsedField<T>{value, confidence 0..1}` cho mỗi trường, cộng `suggestedName` (loại + hãng, ví dụ "Tivi Samsung"; bảng từ khóa loại nằm trong rules). Parser thuần Dart, nhận rules và brands đã nạp sẵn; không import Flutter.
- Chuẩn hóa: chữ số Ả Rập-Ấn, Devanagari, fullwidth về ASCII trước khi khớp.
- Ngày: nhiều pattern (`dd/MM/yyyy`, `dd.MM.yyyy`, `yyyy-MM-dd`, `d MMM yyyy`, `yyyy年M月d日`; năm Phật lịch `th` trừ 543). Thứ tự chính theo `dateOrder` của rules; thử thứ tự còn lại khi thứ tự chính không hợp lệ. Chọn ngày hợp lệ ≤ hôm nay; ưu tiên dòng có nhãn ("Date", "Ngày", "Datum"). Dòng ngày in, hết hạn, bảo hành (`ignoreDateLabels` trong rules) không được coi là ngày mua. Ngoài phạm vi: năm hiệu Nhật, lịch Hijri.
- Tổng tiền: chỉ xét số trên dòng (hoặc dòng kế) có nhãn tổng ("Total", "Tổng cộng", "Gesamt"); bỏ nhãn con (subtotal, thuế, chiết khấu) và nhãn tiền khách đưa/tiền thừa; trên mỗi dòng nhãn lấy số đầu tiên sau nhãn (bỏ số kèm `%`, nên tiền khách đưa ghi cùng dòng không bị lấy), giữa các dòng nhãn chọn số lớn nhất. Dòng nhãn đứng riêng thì lấy dòng kế, trừ khi dòng kế mở đầu bằng nhãn bị bỏ. Không có nhãn tổng thì `total` null. Tiền tệ: mã ISO hoặc ký hiệu không mơ hồ (`₫`, `€`, `₹`, …); ký hiệu mơ hồ (`$`, `¥`, `kr`, …) tra `symbolCurrency` của rules; không có thì dùng `fallbackCurrency` và hạ confidence. Dấu thập phân suy ra từ số chữ số sau dấu phân cách cuối và số mũ ISO 4217; hỗ trợ dấu phân cách nghìn là `.`, `,`, khoảng trắng, `'` và nhóm kiểu Ấn Độ. Kết quả là minor unit + mã ISO 4217. Bảng tiền tệ (mã, số mũ, ký hiệu) là một nguồn duy nhất, gồm toàn bộ ISO 4217.
- Model/serial/invoice: nhãn đa ngôn ngữ (`model no`, `S/N`, `serial`, `số máy`, `invoice no`, `số hóa đơn`, …) theo cách app_01/K07. Lấy token sau nhãn trên cùng dòng; chỉ khi không có token hợp lệ mới xét dòng kế tiếp. Token ≥ 3 ký tự gồm chữ, số, `-/._`; serial và số hóa đơn phải có ít nhất một chữ số; token là một nhãn khác thì bỏ. Nhiều ứng viên lấy cái đầu và hạ confidence. Bố cục hai cột bị ML Kit tách khối chưa xử lý.
- Brand: so khớp với `assets/brands.json` (tên + alias), không phân biệt hoa thường.
- Retailer: so khớp danh sách nơi bán trong rules; không khớp thì null.

**`FormMerger`**: `merge(Item current, ParsedReceipt parsed)` trả về `{Item merged, List<ReceiptField> filled, List<FieldProposal> proposals}`. Chỉ điền trường trống (null hoặc chỉ có khoảng trắng). Trường đã có giá trị khác sinh `FieldProposal{field, current, fromReceipt}`; trùng giá trị (sau trim, không phân biệt hoa thường, cùng ngày, cùng `Money`) không sinh đề xuất. Không có ngưỡng confidence; UI dùng confidence để highlight. Khi giá trống, điền cả giá và tiền tệ từ hóa đơn. `filled` dùng cho "Đã tìm thấy n thông tin" và để trừ Lượt quét hóa đơn.
- Ảnh gốc luôn được lưu thành attachment `RECEIPT`.

**Barcode** (`mobile_scanner`):
1. Tìm item có `barcode = code` (bỏ item đã xóa). Nếu có, đề nghị mở item đó hoặc copy thông tin từ nó (app_02/M05).
2. Nếu chưa có: đặt code vào `barcode`. Nếu code là QR có dạng `S/N:` hoặc giống serial, đề nghị điền serial.
3. Không gọi API UPC ở MVP. Có thể thêm provider sau qua interface `ProductLookup`.

**`OcrService`** (S4.3): `ocrScriptFor(locale)` chọn recognizer; `ru`, `ar`, `th` dùng Latin vì `google_mlkit_text_recognition` 1.0.3 chỉ có Latin, Chinese, Japanese, Korean, Devanagari. Model các script phi-Latin gắn sẵn trong app qua `implementation` trong `android/app/build.gradle.kts`, không tải lúc chạy, và plugin không thêm quyền manifest nào. Kết quả rỗng thì thử lại một lần với Latin + rules `en`; lỗi hoặc quá 10 giây coi như không đọc được. PDF dựng trang 1 ở 200 dpi.

**Quét nhãn máy và Đọc lại cho món đã có** (#276):

- `ReceiptParser.parseLabel` (`receipt_label.dart`) chỉ trả về hãng, model và serial. Ngày trên nhãn là ngày sản xuất nên không bao giờ thành ngày mua. Hàm dùng lại `modelLabels`/`serialLabels` của rules, cộng `E-Nr.` và `Service Tag`; các từ này không nằm trong rules nên kết quả đọc hóa đơn không đổi.
- Serial in thành nhóm (`45612 00789`) được giữ đủ nhóm; thông số điện, khối lượng và năm đứng sau mã bị bỏ. Hàng nhãn nhiều cột ghép với hàng giá trị theo vị trí, chỉ khi số giá trị bằng số nhãn. Mã không có nhãn thì không đoán. IMEI chỉ dùng khi không có serial.
- `suggestionsFor` (`read_suggestions.dart`) đổi kết quả `FormMerger` thành đề xuất. Ô trống được chọn sẵn. Ô đã có giá trị khác, thời hạn bảo hành và giá thì không: tổng hóa đơn có thể gồm nhiều món (§6.13). Tên và danh mục không được đề xuất.
- `showReadSheet` cho chọn và sửa từng giá trị. Từ trang chi tiết và trình xem, `ApplyReadValues` đọc lại món rồi lưu. Từ form, giá trị chỉ được điền vào form.
- Lượt quét hóa đơn chỉ bị trừ khi áp dụng ít nhất một trường (với món đã lưu: sau khi lưu xong). Hết lượt thì mở paywall `ocr_limit` trước khi chụp hoặc đọc.
- Ảnh nhãn chỉ để đọc, không lưu thành tệp đính kèm. Nếu Android đóng app khi đang chụp thì người dùng chụp lại.
- Giới hạn: "Đọc lại" chỉ đọc trang đầu của PDF, và ảnh đã lưu có cạnh dài tối đa 1600 px nên có thể đọc kém hơn lần quét đầu (4000 px).
- iOS: dùng chung toàn bộ mã Dart. Phần nền tảng vẫn chỉ là `OcrGateway`, `AttachmentPicker` và `CameraPermissionGateway`; không có channel mới.

**Document scanner** (v1.1): `google_mlkit_document_scanner` trên Android. Trên iOS dùng `VNDocumentCameraViewController` qua plugin hoặc Platform Channel. Output là PDF hoặc JPEG, đưa vào attachment pipeline.

### 6.5. Báo cáo PDF bảo hiểm

- Input: danh sách item theo filter hiện tại (mặc định tất cả), có tùy chọn kèm ảnh.
- Layout:
  - Header: tên báo cáo, ngày tạo, tên chủ sở hữu (nhập tùy chọn).
  - Summary: số item, tổng giá trị theo currency, số item còn bảo hành.
  - Bảng: thumbnail, name, brand/model, serial (tùy chọn che `••••1234`), ngày mua, giá, trạng thái bảo hành có màu.
  - Phụ lục: ảnh hóa đơn mỗi item (tùy chọn).
- Footer: "Prices as recorded by the owner" (app_02/M11). Không hứa hẹn giá trị pháp lý.
- Tạo PDF trong isolate bằng package `pdf`. Ảnh được giải mã, resize còn 512 px rồi mới nhúng. Lưu tạm vào `cache/exports/`, chia sẻ bằng `share_plus`, xóa sau khi chia sẻ xong; bản còn sót được dọn khi app khởi động và trong job hằng ngày (`TempDirs`, §6.1).
- Lỗi thiếu dung lượng hoặc ảnh hỏng: bỏ ảnh lỗi, ghi chú trong PDF, báo số ảnh bị bỏ.

### 6.6. Backup & Restore (`.swbackup`)

**Nội dung (plaintext trước khi mã hóa)** – file ZIP:

```text
manifest.json      { format: "smart-warranty-backup", formatVersion: 1, schemaVersion: N,
                     appVersion, createdAt, counts: {items, attachments, ...},
                     files: [{ id, path, sha256, size }] }
data/items.jsonl   (mỗi dòng 1 entity, field đã GIẢI MÃ)
data/categories.jsonl ... data/reminders.jsonl ...
files/<attachmentId>   (bytes plaintext)
```

**Mã hóa file** (thiết kế học từ app_01/K20):

```text
magic  "SWBK" 0x01          (5 B)
kdf    0x01 = PBKDF2-HMAC-SHA256
iter   u32 (mặc định 600000; bản cũ 310000 vẫn đọc được)
salt   16 B
nonceP 8 B
frames: [len u32][ciphertext len + tag 16]   len ≤ 1 MiB
        nonce = nonceP || counter(u32)
        AAD   = header || counter || len
end frame: len = 0 (ciphertext rỗng + tag) → phát hiện cắt xén
```

- **Dẫn xuất khóa:** trên Android, worker isolate gọi channel `com.xocami.smart_warranty/crypto` (method `pbkdf2Sha256`, `SecretKeyFactory("PBKDF2WithHmacSHA256")` chạy trên executor nền của `MainActivity`) qua `BackgroundIsolateBinaryMessenger` (`lib/core/crypto/native_kdf.dart`). Không có channel hoặc channel lỗi thì dùng PBKDF2 Dart (`cryptography`). Khi giải mã, nếu khóa native không mở được frame đầu thì thử lại một lần bằng khóa Dart, để bản sao lưu cũ (khóa Dart) vẫn mở được dù nền tảng mã hóa mật khẩu không phải ASCII khác Dart.
- Mật khẩu ≥ 8 ký tự, có thanh đo độ mạnh. **Không có cách khôi phục** nếu quên mật khẩu; UI phải nói rõ điều này.
- **Không dùng DEK cục bộ** cho backup. Backup chỉ phụ thuộc mật khẩu, nên restore được trên máy mới.
- Ghi theo stream (ZIP → cipher → file tạm `cache/backups/<…>.swbackup`), không giữ toàn bộ trong RAM. Chạy trong isolate. Sau đó người dùng chọn nơi lưu: `MainActivity` mở `ACTION_CREATE_DOCUMENT` và chép file tạm sang (channel `com.xocami.smart_warranty/storage`, method `saveToDocument`). File tạm được giữ đến khi rời wizard (để nút Chia sẻ dùng), và bị dọn khi app khởi động hoặc trong job hằng ngày nếu cũ hơn 1 giờ (`TempDirs`, §6.1).
- Gặp field mã hóa không đọc được thì ghi field đó là rỗng và báo số field bị bỏ, không chặn cả bản backup.
- Giới hạn mềm 2 GB. Nếu lớn hơn, cảnh báo và cho chọn bỏ ảnh gốc, chỉ giữ thumbnail. Cảnh báo dựa trên ước lượng của lựa chọn đang chọn, nên vẫn có thể hiện khi đã chọn thumbnail.
- "Chỉ giữ ảnh thu nhỏ" chỉ áp dụng cho ảnh thường: tệp phải có `kind = PHOTO`, `mime_type` là `image/*` và có thumbnail. Hóa đơn, giấy tờ, PDF và tệp không có thumbnail luôn giữ bản gốc, vì đó là bằng chứng khi đi bảo hành.
  - Mỗi entry trong `manifest.files` có cờ `thumbnail`.
  - Cờ toàn cục `thumbnailsOnly` nghĩa là "có ít nhất một thumbnail", để bản app cũ vẫn đọc được. Bản sao lưu cũ chỉ có cờ toàn cục, khi đó cờ áp cho mọi tệp.
  - Khi restore, `size_bytes`, `sha256` và `mime_type` lấy từ bytes được khôi phục.

**Restore (merge):**

1. Đọc header; sai magic hoặc version → báo "không phải backup Smart Warranty" hoặc "tạo bởi phiên bản mới hơn" (app_02/M13).
2. Giải mã stream vào `cache/restore/<uuid>.zip`. Tag sai ở bất kỳ frame nào → dừng, xóa file tạm, báo backup hỏng.
3. Kiểm tra `manifest.files[].sha256`. Liệt kê file thiếu hoặc hỏng.
   Sau bước migrate, `dropDamagedRows` (`lib/features/backup/application/backup_row_validator.dart`) bỏ những row mà nếu ghi vào DB sẽ làm hỏng app, và đếm số row bị bỏ (`damaged`). Lỗi nằm trong một row chỉ làm mất row đó; lỗi cấu trúc (jsonl không đọc được) vẫn từ chối cả backup.
   - Item: `id` là UUID; tên dài 1..160 ký tự, đo cả khoảng trắng và không chứa ký tự NUL (`length()` của SQLite dừng ở NUL), để khớp `CHECK` của bảng; `reminder_offsets_override` là danh sách số nguyên; qua `validateItem`, trừ luật "ngày mua sau hôm nay" vì đồng hồ và múi giờ của hai máy khác nhau.
   - Reminder: `type` và `status` đã biết; `time_of_day` 0..1439; `repeat_days` 0..36500; `notification_id` vừa int32.
   - Attachment: đúng kiểu dữ liệu. `kind`/`source` lạ vẫn nhận (đọc ra là `OTHER`/`FILE`).
   - Member: tên dài 1..40 ký tự, không chứa NUL.
   - Mọi cột ngày (epoch day) và thời điểm (ms) nằm trong 0000-01-01..9999-12-31, tức mọi ngày CSV import nhận được (năm 4 chữ số). Restore không bỏ những gì chính app đã lưu, kể cả hạn bảo hành "trọn đời" 9999-12-31.
   Attachment và reminder của item bị bỏ sẽ bị bỏ theo ở bước import, không tính vào `damaged`.
4. Màn xem trước: "X item mới, Y item đã có (bỏ qua), Z ảnh thiếu", và số row hỏng nếu có. Màn kết quả cũng nhắc lại số này.
5. Import trong **một transaction**. Gặp ID đã tồn tại: mặc định bỏ qua; tùy chọn "Thay bằng bản trong backup nếu mới hơn" (so `updated_at`). Không bao giờ xóa dữ liệu hiện có.
6. Mã hóa lại field và file bằng DEK cục bộ, rồi chạy `ReminderSync` + scheduler.
7. Xóa file tạm trong `finally`. Đọc ZIP, kiểm tra hash và mã hóa lại tệp chạy trong worker isolate, có thanh tiến trình. Phiên xem trước để mở quá 1 giờ có thể mất file ZIP do job dọn hằng ngày; khi đó restore báo lỗi và người dùng mở lại file backup.
8. Khi DB mở lỗi (đang chạy DB in-memory), restore bị chặn (§11).

**Gói Free:** backup chỉ gồm `manifest.json` và `data/*.jsonl`, không có `files/`. `manifest` ghi `attachmentsIncluded: false`. Restore bản này thì attachment có row nhưng thiếu file được bỏ qua và liệt kê ở màn xem trước.

Nhắc backup: banner khi chưa backup quá 30 ngày và có ≥ 5 item. Banner dẫn tới wizard backup cho cả Free và Premium; không chặn xem dữ liệu.

Cùng ngưỡng đó, app gửi notification nhắc backup (kênh `backup`, payload `sw://backup`): ngày thứ 31 kể từ lần backup cuối (hoặc từ item cũ nhất nếu chưa backup), sau đó lặp mỗi 30 ngày, theo giờ nhắc trong settings. Tắt nhắc hạn thì không gửi. Bước đầu của wizard backup khuyên lưu tệp ngoài điện thoại (Google Drive, máy tính).

#### Sao lưu tự động (#283)

Premium. Người dùng đặt mật khẩu và chọn một thư mục một lần; từ đó app tự ghi `.swbackup` đầy đủ vào thư mục khi dữ liệu có thay đổi. Định dạng file, `manifest.json` và schema không đổi: bản tự động mở bằng mật khẩu ở wizard khôi phục, trên máy khác và trên các bản app đã phát hành.

**Khi nào chạy.** `AutoBackupRunner` (`application/auto_backup_runner.dart`) là một hàm chạy chung cho app và job nền, nối ở `auto_backup_wiring.dart`. Có ba điểm kích:

1. Rời app: xếp tác vụ WorkManager một lần `smart_warranty.auto_backup`, trễ 10 phút (`autoBackupDelay`), ràng buộc pin không yếu, chính sách `keep` (thay thế sẽ hủy một bản đang ghi).
2. Job hằng ngày chỉ xếp cùng tác vụ đó, không tự sao lưu.
3. Mở app (5 giây sau khi khởi động, và mỗi lần quay lại): chạy ngay trong app nếu đã đến hạn, tối đa một lần mỗi giờ.

Hệ thống có thể dời job rất lâu và dừng nó sau 10 phút, nên điểm 3 là đường bảo đảm: bản quá lớn không kịp chạy nền sẽ xong ở lần mở app kế tiếp. Không dùng foreground service.

**Một lần chạy.** Kiểm tra theo thứ tự: đã bật, không tạm dừng, có thư mục, đến hạn (tối đa một bản mỗi ngày hoặc mỗi tuần, tính theo ngày lịch), còn quyền (đọc từ `entitlement_cache`), không có backup, restore hay lần chạy khác đang diễn ra. Sau đó:

1. Đọc dữ liệu và băm SHA-256 (`backupDigest`) cùng tùy chọn và dấu của khóa. Trùng bản gần nhất thì không ghi gì.
2. Ghi file mã hóa vào `cache/auto_backup`, chép vào thư mục dưới tên `.part` rồi đổi tên. Nơi không cho đổi tên thì ghi thẳng và xóa nếu lỗi.
3. So kích thước file trong thư mục với file nguồn. Không khớp, hoặc thư mục không cho biết kích thước, thì tính là lỗi. Không đọc lại để giải mã thử.
4. Khớp rồi mới xóa bản cũ, giữ N bản gần nhất (2 / 3 / 5 / 10, mặc định 3).

Tên file: `SmartWarranty-auto-<mã bản cài 4 ký tự>-<yyyyMMdd-HHmmss>.swbackup`. App chỉ đếm và xóa file mang mã của chính bản cài, nên hai máy dùng chung một thư mục không xóa bản của nhau, và bản sao lưu thủ công không bao giờ bị đụng tới. Khóa một-lần-chạy là file `cache/auto_backup.lock` có nhịp 30 giây; quá 2 phút không có nhịp thì coi như lần chạy đó đã bị dừng.

**Khóa.** App không lưu mật khẩu. Lúc bật, app dẫn xuất khóa một lần (PBKDF2, 600.000 vòng) và cất khóa, salt, số vòng (`BackupKey`) trong `flutter_secure_storage`, cùng kho không tự xóa khi lỗi như DEK. Mỗi file lặp lại salt và số vòng trong header với một tiền tố nonce ngẫu nhiên mới. Mật khẩu có ký tự ngoài ASCII luôn dẫn xuất bằng Dart, để khóa mở được trên mọi nền tảng. Đổi mật khẩu tạo khóa và salt mới; bản cũ vẫn mở bằng mật khẩu cũ.

**Thư mục.** `BackupFolder` (domain) che phần nền tảng. Android dùng `ACTION_OPEN_DOCUMENT_TREE` với quyền URI lâu dài; từ Android 11 hệ thống không cho chọn gốc bộ nhớ và `Download`. Mã native nằm trong plugin cục bộ `packages/backup_folder`, vì engine nền của `workmanager` chỉ có plugin, không gọi được channel của `MainActivity`. Android có thể đóng băng tiến trình phục vụ thư mục khi job nền gọi tới, nên plugin gọi lại đến khi nó trả lời.

Thư mục thuộc một trong ba loại: bộ nhớ của máy, thẻ nhớ hoặc USB, thư mục của app khác. Bản nằm trên chính máy không ghi `last_backup_at`, nên banner và notification nhắc backup vẫn chạy, với câu chữ riêng. Ghi được vào thư mục của một app đám mây không có nghĩa là file đã được tải lên: app không biết và không khẳng định điều đó.

**Lỗi.** `folderLost` (mất quyền hoặc mất thư mục) và `keyLost` cần người dùng xử lý nên báo ngay. Lỗi khác (`temporary`) có thể tự hết: thử lại im lặng, chỉ báo khi kéo dài 3 ngày (`autoBackupAlertAfter`). Báo ở thẻ trên Home, dòng ở Settings, một notification mỗi đợt lỗi (kênh `backup`, payload `sw://backup/auto`, không theo công tắc nhắc hạn) và một dòng ở Diagnostics chỉ có loại lỗi và thời điểm.

**Bảo vệ các bản còn tốt.**
- Sau "Đặt lại khóa", tệp đính kèm đã mất khỏi app: sao lưu tự động tạm dừng đến khi người dùng cho tiếp tục, để bản mới không đẩy các bản còn ảnh ra khỏi thư mục.
- "Xóa toàn bộ dữ liệu" hủy job, trả quyền thư mục và xóa khóa. Tắt sao lưu tự động cũng vậy. File đã ghi luôn ở lại.
- DB mở lỗi thì không sao lưu (§11).

**iOS.** Domain, Application và Presentation dùng chung. Cần bản Swift của `packages/backup_folder` và một cài đặt `AutoBackupTrigger` (§3.5). Khóa cất trong Keychain qua cùng `flutter_secure_storage`. Đường chạy chính là lúc mở app; việc ghi vào thư mục đã chọn từ `BGProcessingTask` chưa được kiểm chứng.

### 6.7. CSV import/export

- **Export** (Premium): UTF-8 có BOM, phân cách `,` (có tùy chọn `;` cho locale châu Âu). Cột cố định:
  `id, name, category, room, responsible, brand, model, serial, barcode, purchase_date (ISO), price, currency, retailer, invoice_no, warranty_months, warranty_end (ISO), status, notes`.
  Escape theo RFC 4180. Thêm biện pháp chống **CSV injection**: giá trị bắt đầu bằng `= + - @` thì thêm tiền tố `'`.
- **Import** (Free):
  1. Tự nhận dạng delimiter và BOM.
  2. Ánh xạ header bằng từ điển đa ngôn ngữ, gồm header của app_03 (`Name/Kategorie/Kaufdatum/Preis EUR/Seriennummer…`) để chuyển dữ liệu từ app khác.
  3. Màn mapping thủ công khi không nhận ra cột.
  4. Xem trước (dry run, không ghi gì); chỉ ghi khi người dùng bấm "Lưu", và khử trùng lại tại lúc ghi.
- **Dedupe:** trùng `id` → bỏ qua. Nếu không có `id`, dùng khóa tổ hợp `lower(name) | serial_hash | purchase_date | price_minor` (app_03/F17).
- Kết quả: `imported / duplicates / invalid rows`. Có thể tải báo cáo các dòng lỗi.
- Giới hạn Free vẫn áp dụng: import vượt 25 item thì chỉ import 25 và đề nghị Premium.

### 6.8. App Lock

- `local_auth` với `biometricOnly: false` để cho phép passcode thiết bị. Nếu thiết bị không có khóa màn hình thì không cho bật. Nếu khóa màn hình bị gỡ sau khi đã bật, lần mở khóa kế tiếp tự tắt App Lock và báo "Đã tắt khóa ứng dụng" (người gỡ khóa màn hình phải biết PIN, nên là chủ máy; giữ khóa chỉ nhốt chủ máy ở ngoài).
- Khóa khi cold start và khi resume sau `lock_timeout_sec` (mặc định 60 s).
- Khi khóa: overlay che toàn bộ UI (`LockGate` trong `MaterialApp.builder`). Khi App Lock bật, `FLAG_SECURE` được bật qua Platform Channel `com.xocami.smart_warranty/window` (method `setSecure`, xử lý trong `MainActivity`) để chặn screenshot và ẩn nội dung trong recent apps. Thời gian tự khóa chọn được: 0, 60, 300 giây.
- Khi app vào `inactive` (mở recent apps, kéo thanh thông báo) và App Lock bật, một lớp che phủ ngay để nội dung không lộ trong lúc chờ khóa; quay lại `resumed` mà chưa tới hạn khóa thì bỏ lớp che.
- Notification ẩn tên item (§6.3).
- App Lock chỉ chặn mở UI, không thêm lớp mã hóa riêng (DEK đã được Keystore bảo vệ). Tài liệu UI phải mô tả đúng như vậy.

### 6.9. Entitlements (RevenueCat)

```mermaid
sequenceDiagram
  participant App
  participant ES as EntitlementService
  participant RC as RevenueCat SDK
  participant DB as entitlement_cache
  App->>ES: init()
  ES->>DB: read cache → emit state ngay (offline OK)
  ES->>RC: configure(apiKey, appUserId = anonymous)
  RC-->>ES: CustomerInfo listener
  ES->>DB: upsert cache
  ES-->>App: Stream<Entitlement>
```

- Một entitlement: `premium`. Gói: monthly, yearly (có trial 7 ngày), lifetime. Offering cấu hình trên dashboard RevenueCat.
- `appUserId` ẩn danh, không gắn email.
- Paywall tự xây bằng Flutter (đồng bộ design system). Có nút **Restore purchases** và link Terms/Privacy.
- Offline: tin `entitlement_cache` tới `expires_at` + 3 ngày grace, trừ khi đồng hồ máy sớm hơn `updated_at` (lần ghi cache cuối) thì coi là Free tới khi online (ADR-11).
- Chỉ CustomerInfo có `requestDate` mới hơn `request_date` đã lưu mới là dữ liệu live: set trạng thái ngay (kể cả hạ Free khi refund/huỷ) và ghi cache. Offline, SDK phát lại CustomerInfo trong cache của nó và tự tính `active` với grace tính từ `requestDate` chứ không từ hạn, nên có thể báo hết hạn sớm hơn grace của app. Bản phát lại đó xếp ngang cache app: không ghi đè, chỉ kéo dài hạn của cache đang Premium (không lật cache đã nói Free), trạng thái vẫn tính từ cache. Các CustomerInfo được xử lý lần lượt. Khi app trở lại foreground, trạng thái luôn tính lại từ cache, vì SDK không báo khi entitlement hết hạn trong lúc app chạy (#186).
- Server-side receipt validation do RevenueCat đảm nhiệm. App không có backend.

### 6.10. Support directory (v1.2)

- Nguồn: file JSON tĩnh trên CDN (`/support/v1/<country>.json`), được ký **Ed25519**. App kiểm tra chữ ký bằng public key nhúng sẵn trước khi dùng.
- Nội dung mỗi entry: `brand_key`, `aliases[]`, `support_url` (bắt buộc `https`), `phone[]`, `email`, `verified_on`, và từ #279 thêm `warranty_check_url` (tùy chọn, `https`): trang của hãng cho tra cứu bảo hành theo serial. Giá trị sai chỉ làm mất liên kết đó, entry vẫn dùng được. Bản app phát hành trước #279 chỉ đọc các khóa nó biết nên bỏ qua trường này.
- Tải khi người dùng mở màn Support (không tải ngầm); cache 30 ngày; có ETag. Payload `{"format":1,"country","version","entries"}`: từ chối file sai chữ ký, lệch `country`, hoặc `version` nhỏ hơn bản cache (chống rollback). Tải lỗi thì giữ bản cũ.
- Quốc gia: region của locale thiết bị, đổi được trong màn Support (setting `support_country`). Picker liệt kê mọi nước ISO (tên tiếng Anh + tên bản địa, `countries.dart`); nước chưa có file thì server trả 404. Thêm nước chỉ cần thêm file, không cần bản app mới. Thị trường chính: US, châu Âu.
- Khớp `items.brand` với `brand_key`/`aliases` sau `foldForSearch`, bằng tuyệt đối.
- Ký và xoay khóa: `docs/SUPPORT_DIRECTORY.md`.
- Thay thế cách scrape HTML của app_01/K17. Lý do: dữ liệu ổn định, kiểm duyệt được, không phụ thuộc cấu trúc website hãng.
- Các action `tel:`, `mailto:`, mở website (`url_launcher`) phải kiểm tra định dạng trước (regex trong `lib/features/support_directory/domain/support_directory.dart`; app_01/K16 không có regex dùng được).

### 6.11. Nhận file chia sẻ (`features/share_in`, #273)

**Nhận file (Android).** `ShareActivity` có intent-filter `ACTION_SEND` / `ACTION_SEND_MULTIPLE` với `image/*` và `application/pdf`, không thêm quyền nào. Filter không đặt trên `MainActivity`, vì bảng chia sẻ luôn mở đích trong một task mới: app sẽ có hai Flutter engine và hai kết nối DB. `ShareActivity` chép file vào cache trong lúc quyền đọc URI còn hiệu lực, rồi mở `MainActivity` bằng intent của launcher; camera hoặc bộ chọn ảnh đang mở phía trên vẫn giữ nguyên.

- Chỉ nhận URI `content://`, tối đa 10 file mỗi lượt.
- Ảnh được chuyển sang JPEG, cạnh dài tối đa 4000 px (nhờ vậy nhận được HEIC). Android 8 giữ nguyên ảnh gốc, nên không nhận HEIC.
- File khác được chép tối đa 25 MB + 1 byte, để Dart nhận ra file quá lớn.

**Định dạng thư mục (hợp đồng giữa native và Dart).** `cache/shared_in/<millis>_<số file bị bỏ>_<uuid>/<thứ tự>_<tên hiển thị>`. Tên bắt đầu bằng dấu chấm nghĩa là chưa chép xong, hoặc đã được nhận xử lý (`.claimed_`). File rỗng nghĩa là không đọc được. `FolderSharedDrop` đọc thư mục này.

**Hỏi người dùng.** `SharedFilesListener` kiểm tra thư mục khi app mở, khi quay lại, khi mở khóa, khi xong onboarding và khi đổi màn.

- Bảng chọn chỉ hiện ở 4 tab chính và trang chi tiết đồ, khi không có sheet hay hộp thoại nào mở. Ở màn khác, app báo file đang chờ.
- App đang khóa, chưa xong onboarding hoặc không mở được DB: file nằm yên, không hiện gì.
- Nhiều lượt được hỏi lần lượt, cũ trước. Người dùng đóng bảng chọn thì file bị xóa ngay.
- File chưa xử lý được giữ tối đa 1 giờ (`sharedFilesMaxAge`), rồi được dọn khi mở app hoặc bởi job hằng ngày.

**Tạo đồ mới.** File đầu tiên đi qua OCR như Quick Add; các file còn lại vào cùng form, loại Hóa đơn. Hết lượt quét thì mở thẳng form. "Chụp lại" chỉ thay hóa đơn đã quét.

**Đính vào đồ có sẵn.** Chọn đồ (có tìm kiếm), chọn loại tệp chung cho cả lượt, rồi lưu từng file. Chạm giới hạn Free thì dừng, báo số file đã lưu và mở lối tới Premium.

**iOS (chưa làm).** Share Extension ghi cùng định dạng thư mục vào App Group. Extension không có cách chính thức để tự mở app, nên người dùng có thể mở app muộn hơn nhiều: hằng `sharedFilesMaxAge` phải dài hơn 1 giờ, và nên có hộp chờ trên Trang chủ.

### 6.12. Thêm nhanh theo phòng (`features/items`, #274)

`RoomSweepController` giữ món đang nhập và danh sách id đã thêm trong lượt này; `/item/sweep` có ba trạng thái: chọn phòng, nhập món, tổng kết. Không đổi schema.

- **Lưu.** Mỗi món đi qua `SaveItem`, rồi ảnh được gắn bằng `attachmentStripProvider('sweep')`. Ảnh lỗi không làm mất món.
- **Ảnh.** Dùng dải ảnh tạm của form thay vì `ItemAttachmentAdder`, vì ảnh có trước món. Khóa `sweep` tách ảnh này khỏi ảnh của form thêm mới.
- **App bị tắt khi camera đang mở.** `pending_capture` ghi khóa `sweep`; ảnh được lấy lại khi người dùng mở lại trang. Phòng, tên và danh mục của món đó không được giữ.
- **Giới hạn Free.** Kiểm tra `AddItem` khi mở trang, sau mỗi lần lưu và khi quyền Premium đổi.

**iOS.** Dùng chung toàn bộ phần Dart. Bản iOS cần `NSCameraUsageDescription`. `image_picker` trên iOS không có `getLostData`, nên `retrieveLost()` trả về rỗng.

### 6.13. Món cùng hóa đơn (`features/items`, #275)

Trang chi tiết của món có Hóa đơn mở `/item/:id/same-receipt`. `SameReceiptController` giữ món đang nhập và giá của món gốc. Không đổi schema.

- **Dữ liệu mang sang.** `itemOnSameReceipt` chỉ lấy ngày mua, nơi mua và số hóa đơn. Loại tiền theo giá món gốc. Món gốc thiếu ngày mua thì trang hỏi thêm ngày mua cho các món mới, không ghi ngược về món gốc.
- **Giá món gốc.** OCR điền tổng hóa đơn vào giá món đầu, nên trang cho sửa giá đó để tổng giá trị không bị tính hai lần. Giá được ghi trước món mới, trên bản vừa đọc lại; ghi lỗi thì dừng.
- **Tệp.** `CopyReceipts` cho mỗi món một bản sao riêng của mọi Hóa đơn, giữ nguyên byte (`AttachmentProcessor.describe`) để ảnh không bị nén lại. Tệp lỗi không làm mất món. Bản sao lưu lớn thêm theo số món.
- **Giới hạn Free.** Kiểm tra `AddItem` khi mở trang, sau mỗi lần lưu và khi quyền Premium đổi. Không dùng Lượt quét hóa đơn. Hóa đơn đầu tiên của mỗi món không tính vào giới hạn tệp.
- **Ngoài phạm vi.** Các món không liên kết với nhau: sửa ngày mua ở một món không đổi món khác. Không tự tách dòng hàng, không đối chiếu tổng giá.

**iOS.** Dùng chung toàn bộ phần Dart, không có mã native, plugin hay quyền mới.

### 6.14. Hồ sơ đầy đủ và Bản tin tháng (`features/items`, `features/reminders`, #277)

Không đổi schema, không cần giải mã, Free.

**Điểm hồ sơ** (`ItemHealth`, `ItemRepository.watchHealth`):

- Ba tiêu chí bằng nhau: bảo hành (`coverage_end` có giá trị), hóa đơn (đính kèm `RECEIPT`; Phiếu bảo hành không tính), ảnh (đính kèm `PHOTO` không phải PDF). Điểm tính trên mọi Đồ chưa xóa, kể cả Đồ đã hết bảo hành, và làm tròn xuống để 100% nghĩa là không thiếu gì.
- Serial (`serial_hash`) có bộ lọc nhưng không trừ điểm: nhiều Đồ không có serial và không có chỗ lưu điều đó.
- Bộ lọc `ItemQuery.missing` dùng chung điều kiện SQL (`_missingClause`) với các con số, nên danh sách luôn khớp số đếm. Nó đọc bảng `attachments`, nên thêm tệp là danh sách cập nhật.

**Bản tin tháng** (`monthly_digest.dart`, `plannedDigest`):

- Được `NotificationScheduler` lên lịch trước cho ngày 1 theo giờ nhắc trong settings, giống nhắc backup, và tính lại ở mỗi lần scheduler chạy. Job hằng ngày chỉ là một trong các lần đó. Nếu app và job đều không chạy trong thời gian dài thì con số có thể cũ.
- Nội dung chỉ có số, không có tên Đồ, nên App Lock không cần bản riêng: số bảo hành hết hạn trong 60 ngày (`digestExpiringDays`) kể từ ngày 1, số Đồ thiếu ít nhất một trong ba tiêu chí, và một dòng khi backup đã quá 30 ngày (cùng quy tắc với banner). Hai số đầu đều bằng 0 thì bỏ qua tháng đó; backup cũ không đủ để gửi vì đã có thông báo riêng.
- Mỗi tháng một id (`digestIdOf`). Alarm inexact có thể tới trễ: bản tin tháng này còn pending thì giữ nguyên, không dời sang tháng sau. Đã hiện rồi thì ledger giữ id tới hết tháng, nên đổi giờ nhắc trong ngày 1 không gửi lần hai.
- Kênh `digest`, payload `sw://home`. Công tắc `monthly_digest` bật mặc định và phụ thuộc công tắc nhắc hạn chung.

**iOS.** Dùng chung toàn bộ phần Dart, không có mã native, plugin hay quyền mới. Vì được lên lịch trước, bản tin không cần job nền chạy đúng ngày. Nó chiếm một chỗ trong 64 thông báo đang chờ. Nội dung nhiều dòng nằm sẵn trong `body` vì iOS không có `InboxStyle`; iOS cũng không có kênh, nên chỉ tắt riêng được bằng công tắc trong app.

### 6.15. Kiểm tra trước khi hết bảo hành (`features/checkup`, #278)

- Danh sách nằm ở `checkup/domain/checkup.dart`: 6 danh mục hệ thống (TV, điện thoại, laptop, điều hòa, máy giặt, tủ lạnh) có 5 mục riêng, còn lại (danh mục khác, tự tạo, chưa chọn) dùng danh sách chung. Câu chữ nằm trong ARB (`check*`), nên test khóa ARB bắt được bản dịch thiếu. Mỗi câu mô tả trạng thái tốt.
- Câu trả lời chỉ sống cùng trang: không đổi schema, không vào `.swbackup`. Ghi thành sự kiện loại "kiểm tra" trong `service_events` chưa làm (#280 chỉ thêm Lần sửa); `type` là TEXT nên không cần migration.
- "Ổn cả" đóng Nhắc hạn bảo hành đang mở đã đến ngày của Đồ đó (`dueWarrantyReminder`) như "Đã xong", có Hoàn tác. Không dùng id trong payload, vì mốc của Thông báo cũ có thể đã bị mốc sau thay. Chưa mốc nào đến thì không đóng gì.
- "Có vấn đề" không đóng Nhắc hạn. Nó mở trang "Đồ hỏng?" (§6.16) với mô tả điền sẵn: mỗi mục bị đánh dấu có vấn đề thành một dòng `claimCheckFailed`. Chuỗi đi qua `extra` của route, không lưu ở đâu.
- Payload không đổi. `notificationRoutes` mở thêm `/item/:id/checkup` trên trang chi tiết khi `r` là `warranty:…` và Đồ còn trong Hạn bảo vệ (`itemIsCovered`), nên Thông báo do bản cũ lên lịch vẫn mở đúng. Nhắc hạn đổi trả, nhắc tự tạo và Thông báo gộp giữ nguyên.
- Hành động `check` thay `view` ở mọi mốc bảo hành; `NotificationAction.opensApp` cho biết hành động nào mở app.

**iOS.** Dùng chung toàn bộ phần Dart, không có mã native, plugin hay quyền mới. Khi làm các nút Thông báo trên iOS (#297), `check` cần tùy chọn foreground giống `view`, theo `opensApp`.

### 6.16. Yêu cầu bảo hành: trang "Đồ hỏng?" (`features/claim`, `features/service_history`, #279)

- Chia việc: `service_history` giữ thực thể `Claim`, quy tắc thuần (`describeClaim`, `submitClaim`, `closeClaim`, `openClaimOf`) và `ClaimRepository`, để #280 dùng tiếp cùng bảng. `claim` giữ `ClaimController`, quy tắc lớp đang che (`claim_cover.dart`) và trang `/item/:id/claim` (`?c=<id>` mở một yêu cầu cụ thể, thường là cái đã đóng).
- Trang là một danh sách cuộn, không phải wizard: (1) còn bảo hành không, theo lớp nào, còn đổi trả không; (2) giấy tờ: Hóa đơn, Phiếu bảo hành, Serial, mỗi dòng có hay thiếu; (3) liên hệ; (4) mô tả lỗi và ảnh lỗi; (5) ghi lại yêu cầu. Ba mục đầu chỉ đọc.
- Liên hệ chỉ đọc cache danh bạ (`cachedSupportContactProvider`), như nút "Gọi" ở trang chi tiết: trang không tự gọi mạng. Dòng "Hỗ trợ hãng" mở trang hỗ trợ sẵn có. Không có hotline và email thì hiện nơi mua và lời khuyên liên hệ nơi mua.
- Dòng `service_events` được tạo khi bấm Lưu ở mục mô tả, hoặc khi thêm ảnh lỗi đầu tiên, ở trạng thái `DRAFT`. Chữ đã gõ còn được lưu khi rời trang và trước khi mở cuộc gọi hay email, vì app có thể bị đóng trong lúc gọi. Mở trang rồi gọi mà chưa gõ gì thì không tạo yêu cầu. Mô tả điền sẵn từ check-up chỉ được lưu khi người dùng sửa, bấm Lưu, thêm ảnh hoặc liên hệ.
- Trạng thái: `DRAFT` → `SUBMITTED` → `RESOLVED` hoặc `REJECTED`. "Đánh dấu đã gửi" ghi ngày gửi, mã phiếu và tạo nhắc theo dõi; yêu cầu đã gửi vẫn sửa được ngày và mã phiếu. Chỉ yêu cầu đã gửi mới đóng được. Đóng là chốt (có Hoàn tác trên snackbar, so `updated_at` như `ReminderUndo`). Đóng là "Đã xong" thì app hỏi "Ghi lại lần sửa?" và, nếu đồng ý, mở form Lần sửa thay cho trang này; hai dòng không có liên kết dữ liệu; yêu cầu đã đóng chỉ xem và xóa được, không mở lại.
- Nhắc theo dõi là một Nhắc hạn tự tạo bình thường (`ReminderController.saveCustom`, mặc định sau `claimFollowUpDays` = 7 ngày, không lặp), nên bảng `reminders`, payload và trang Nhắc hạn không đổi. Yêu cầu giữ id của nó: đóng yêu cầu thì `markDone`, xóa yêu cầu thì xóa nhắc. Tạo nhắc lỗi không làm hỏng việc ghi yêu cầu.
- Xóa: hỏi lại một lần, rồi xóa mềm dòng và các ảnh lỗi. Không có thùng rác riêng.
- Trang chi tiết: dòng "Đồ hỏng?" đứng đầu nhóm điều hướng và luôn hiện, kể cả khi hết Hạn bảo vệ. Có yêu cầu đang mở thì dòng đổi thành "Yêu cầu bảo hành: <trạng thái>"; các yêu cầu đã đóng nằm ở Lịch sử dịch vụ (§6.17), không còn liệt kê ở đây.
- Hãng có `warranty_check_url` trong danh bạ đã tải thì mục liên hệ có thêm dòng "Tra cứu bảo hành trên web hãng": app chép serial bằng `copySensitive` (Android ẩn bản xem trước và tự xóa sau một phút) rồi mở trang đó ở trình duyệt. Đồ chưa có serial thì chỉ mở trang. Dòng này chỉ có ở trang "Đồ hỏng?".
- Free và Pro như nhau ở mọi phần trên. Riêng Hồ sơ yêu cầu bảo hành (Claim Pack) là của Pro, xem dưới.

**Hồ sơ yêu cầu bảo hành (Claim Pack).** Một file PDF cho một yêu cầu, để gửi hãng hoặc đưa trung tâm bảo hành.

- Nút "Xuất hồ sơ" ở cuối trang "Đồ hỏng?" hiện với mọi người khi yêu cầu đã được lưu, kể cả nháp và yêu cầu đã đóng. Cổng là `PdfReport` với lý do `pdf_report`, như PDF bảo hiểm: Free thấy paywall. Trang `/item/:id/claim-pack/:claimId` tự kiểm tra cổng lần nữa, nên mở bằng đường dẫn cũng không qua được.
- Nội dung (`claimPackContentOf`): tên Đồ, hãng, model, serial đầy đủ (không che: trung tâm bảo hành cần đúng số), ngày mua, nơi mua, số hóa đơn, tên chủ nếu đã đặt ở trang xuất PDF bảo hiểm (`report_owner_name`); Hạn bảo hành chính và mọi Lớp bảo vệ; ngày gửi và mã phiếu (yêu cầu nháp thì bỏ ngày); mô tả lỗi; ảnh lỗi, hai ảnh một hàng; rồi Hóa đơn và Phiếu bảo hành, mỗi trang một ảnh. Không có dòng giá, không kèm sách hướng dẫn, ảnh sản phẩm hay file loại khác.
- Ảnh: ảnh lỗi thu về cạnh dài 800 px, giấy tờ 1600 px (PDF bảo hiểm dùng 512 px, không đủ để đọc hóa đơn). File PDF gốc lấy tối đa 5 trang đầu (`claimPackPagesPerFile`). Ảnh không đọc được thì bỏ, đếm và ghi một dòng trong file.
- `ClaimPackAssets` đọc file trên isolate chính (cần DEK); `assembleClaimPack` giải mã, thu nhỏ ảnh và dựng PDF trong `Isolate.run`. File nằm trong bộ nhớ (`ClaimPack`) cho tới khi người dùng chọn Chia sẻ hoặc Lưu vào máy; lúc đó mới ghi ra `cache/exports/`, đưa cho share sheet hoặc hộp "lưu thành" của hệ thống, rồi xóa. Không có bản nào nằm lại trên đĩa.
- Trang xem trước là bước xác nhận trước khi chia sẻ: ảnh trang 1, danh sách những gì có trong file (serial, hóa đơn, phiếu bảo hành, ảnh lỗi: có hay thiếu) và lời nhắc chỉ gửi cho hãng hoặc nơi bán. Không có công tắc bật tắt từng phần.
- Dùng lại của PDF bảo hiểm (§6.5): font và cách đặt chữ Ả Rập (`ReportType`), `shrinkImage`, bộ nạp font (`reportFontLoaderProvider`) và luồng hỏi rồi tải font CJK (`fontDownloadProvider`, `ensureReportFonts`). Font CJK được chọn từ mọi chữ người dùng gõ, kể cả mô tả lỗi và mã phiếu. Nhãn theo `pdfLocale`: hi và ar dùng nhãn tiếng Anh; ja, zh, zh_TW, ko dùng nhãn của mình khi font đã có trên máy.
- Giới hạn đã biết: ảnh chụp bằng camera cho yêu cầu không được khôi phục nếu Android đóng app khi camera đang mở (file của Đồ thì có, qua `PendingCaptureStore`). Trình xem file vẫn cho xóa ảnh lỗi của một yêu cầu đã đóng.

**iOS.** Dùng chung toàn bộ phần Dart, không có mã native, plugin hay quyền mới. `tel:` và `mailto:` đi qua `url_launcher` đang dùng; khi có `ios/` cần khai `LSApplicationQueriesSchemes` cho `tel` và `mailto`. Dữ liệu lưu và `.swbackup` không chứa khái niệm riêng của Android. `copySensitive` trên iOS rơi về chép thường (`Clipboard.setData`); muốn có hạn tự xóa thì dùng `UIPasteboard` với `expirationDate` sau interface sẵn có. Claim Pack: dựng PDF và share sheet (`share_plus`) chạy được trên iOS như PDF bảo hiểm. "Lưu vào máy" đi qua interface `BackupSaver`; bản Android dùng kênh `saveToDocument`, bản iOS cần một cài đặt của interface đó (`UIDocumentPickerViewController` ở chế độ export), cùng việc với sao lưu.

### 6.17. Lịch sử dịch vụ và Lần sửa (`features/service_history`, #280)

- Chia việc: `domain` có `Repair`, `validateRepair`, `repairBillLimit`, `RepairRepository` và `serviceTimeline` (gộp Lần sửa với Yêu cầu đã đóng thành `ServiceEntry`, mới nhất trước; cùng ngày thì cái ghi sau đứng trước). `application/RepairController` lưu, xóa và thêm hóa đơn. `presentation` có hai trang. Thực thể `Claim` vẫn ở đây, trang của nó ở `features/claim` (§6.16).
- `/item/:id/service` (`ServiceHistoryPage`): một danh sách chỉ đọc. Lần sửa hiện việc đã làm, ngày, nơi sửa, chi phí và "Bảo hành sửa đến <ngày>"; Yêu cầu đã đóng hiện trạng thái và ngày, chạm vào mở `/item/:id/claim?c=<id>`. Yêu cầu đang mở không nằm ở đây. Nút "Thêm lần sửa" ở thanh dưới.
- `/item/:id/service/repair` (`RepairFormPage`, `?r=<id>` để sửa một Lần sửa): bắt buộc ngày (mặc định hôm nay) và một dòng mô tả. "Thêm chi tiết" mở nơi sửa, chi phí, hạn bảo hành sửa và hóa đơn; form của một Lần sửa đã có chi tiết thì mở sẵn. Hạn bảo hành sửa nhập bằng ngày hoặc bằng chip 1, 3, 6, 12 tháng tính từ ngày sửa (`plusMonths`); chỉ ngày được lưu. Tiền tệ điền sẵn theo giá của Đồ, không có thì theo tiền tệ mặc định, và đổi được.
- Sửa được mọi trường bất cứ lúc nào. Rời form khi còn thay đổi chưa lưu thì hỏi lại (`confirmDiscard`). Xóa: hỏi lại một lần, rồi xóa mềm dòng cùng hóa đơn và Nhắc hạn của nó. Không có thùng rác riêng.
- Hóa đơn cần một Lần sửa để gắn vào, nên thêm hóa đơn vào form mới sẽ lưu Lần sửa trước (và báo lỗi nếu chưa có mô tả). Nguồn: chụp ảnh, chọn ảnh, chọn PDF. Free đã có một hóa đơn thì chạm "Thêm hóa đơn" mở paywall với lý do `attachments_limit`. Trình xem file không cho đổi loại của file có `service_event_id`.
- Trang chi tiết có một dòng "Lịch sử dịch vụ (n)" trong nhóm điều hướng, n là số Lần sửa cộng số Yêu cầu đã đóng; không có gì thì dòng không kèm số.
- Free có Lần sửa còn trong hạn bảo hành sửa thấy một dòng "Bật nhắc với Premium" ngay dưới Lần sửa đó, mở `/paywall`. Không có banner hay hộp thoại nào khác.
- Thông báo của Nhắc bảo hành sửa (§5.2 mục 10) giữ payload `sw://item/<id>?r=repair:<repairId>:<offset>`; `notificationRoutes` mở `/item/:id/service` trên trang chi tiết. Tiêu đề chỉ có hai dạng, "sắp hết" và "hết hôm nay", vì chỉ có hai mốc và không hoãn.
- Chưa làm trong #280: Lần sửa trong PDF bảo hiểm, Claim Pack và CSV; tổng chi phí (P14); sự kiện "kiểm tra". Lần bảo dưỡng (#281) nằm chung danh sách, xem §6.18.
- Giới hạn đã biết: như ảnh lỗi, ảnh hóa đơn chụp bằng camera không được khôi phục nếu Android đóng app khi camera đang mở. Sau `KeyReset` một Lần sửa còn ngày và chi phí nhưng mất mô tả, nên hiện với dòng tiêu đề trống cho tới khi được sửa lại.

**iOS.** Dùng chung toàn bộ phần Dart, không có mã native, plugin hay quyền mới. Bộ chọn ảnh, camera và PDF đi qua `AttachmentPicker` sẵn có ở tầng Data. Dữ liệu lưu và `.swbackup` không chứa khái niệm riêng của Android. Nhắc bảo hành sửa dùng chung planner và payload; trên iOS chúng tính vào 64 thông báo đang chờ như mọi Nhắc hạn khác.

### 6.18. Bảo dưỡng (`features/maintenance`, #281)

- Chia việc: `maintenance` giữ gợi ý (`MaintenanceTask`, `maintenanceTasksOf`) và trang của item. Kế hoạch là reminder nên lưu, Xong, Hoãn, Xóa, Hoàn tác đi qua `ReminderController`; phần nút bấm và snack bar dùng chung với tab Nhắc hạn qua mixin `ReminderActions`. Lần bảo dưỡng ở `service_history`. Quy tắc ở §5.3.
- Lối vào duy nhất là dòng "Bảo dưỡng (n)" ở trang chi tiết. Chưa có kế hoạch mà danh mục có gợi ý thì dòng có thêm một câu gợi mở. Không hỏi gì sau khi lưu item.
- `/item/:id/maintenance` (`MaintenancePage`): thẻ của từng kế hoạch, rồi các gợi ý chưa dùng kèm "Gợi ý – bạn có thể đổi". "Thêm" tạo kế hoạch ngay (hạn đầu = hôm nay + chu kỳ), có Hoàn tác. Gợi ý bị ẩn khi có kế hoạch đang mở cùng tên; đổi tên kế hoạch hoặc đổi ngôn ngữ thì gợi ý hiện lại.
- Việc tự đặt và sửa kế hoạch dùng form Nhắc hạn (`/reminder/new?type=maintenance&item=`, `/reminder/:id/edit`): luôn lặp, không đổi được item.
- Cổng `AddMaintenance` chỉ hỏi khi thêm; hết lượt Free thì mở paywall với `maintenance_limit`.
- Mỗi kế hoạch một Thông báo riêng, kênh `maintenance`, nút Xem, Xong, Hoãn 7 ngày; bật App Lock thì ẩn tên việc và tên item. `notificationRoutes` mở `/item/:id/maintenance` trên trang chi tiết. Kế hoạch cũng nằm ở tab Nhắc hạn và tính vào số trên tab, không vào Bản tin tháng.
- `/item/:id/service/maintenance/:recordId` (`MaintenanceRecordPage`): sửa ngày làm, chi phí, nơi làm, ghi chú, hoặc xóa. Tên việc chỉ đọc. Không có hóa đơn hay bảo hành riêng.
- `.swbackup` không đổi định dạng: kế hoạch nằm trong `reminders`, Lần bảo dưỡng trong `service_events`.
- Chưa làm: vật tư tiêu hao, Lần bảo dưỡng trong PDF và CSV (#307).

**iOS.** Dùng chung toàn bộ phần Dart, không có mã native, plugin hay quyền mới. Thông báo đi qua gateway sẵn có. iOS không có kênh thông báo, nên muốn ngừng một việc thì xóa kế hoạch; kế hoạch tính vào 64 thông báo đang chờ.

### 6.19. Lối tắt ở icon app và "Thêm vào lịch" (`features/shortcuts`, `features/calendar`, #282)

Phần widget màn hình chính của #282 tách sang #309.

**Lối tắt.** Nhấn giữ icon app hiện ba lối tắt, theo thứ tự của `AppShortcut`: Quét hóa đơn (`sw://scan`), Thêm đồ (`sw://add`), Tìm (`sw://search`).

- Lối tắt là động, đăng ký qua plugin `quick_actions` sau `ShortcutGateway` (`QuickActionsGateway`). `ShortcutLabels` (trong `MaterialApp.builder`) đăng ký lại mỗi khi ngôn ngữ hiển thị đổi, nên nhãn theo ngôn ngữ của app, không theo ngôn ngữ máy. Nhãn dùng lại chuỗi sẵn có (`quickAddScanReceipt`, `fabAddItem`, `searchHint`). Hệ quả: máy chưa mở app lần nào thì chưa có lối tắt.
- Một lối tắt mở như một link thông báo: `bootstrap` đưa `AppShortcut.link` vào `openLink`, nên App Lock giữ link tới khi mở khóa.
- `sw://add` mở `/item/new` trên Home. `sw://scan` và `sw://search` về Home rồi gửi một `HomeRequest` qua `homeRequestProvider`; Home lấy yêu cầu đúng một lần (`take`), kể cả khi nó được dựng sau lúc yêu cầu tới (app khởi động từ lối tắt). `quickAdd` mở sheet Thêm nhanh, nên hạn mức OCR, paywall và quyền camera đi đúng luồng cũ. `search` xóa bộ lọc Home rồi đưa con trỏ vào ô tìm; Home chưa có đồ nào thì không làm gì.
- Khi onboarding chưa xong, hoặc dữ liệu không đọc hoặc không ghi được (`dataUnreadableProvider`, `openFailureProvider`), lối tắt chỉ mở Home và không để lại yêu cầu nào (`shortcutOrHome`, gọi trong `openLink`).
- Hợp đồng native: `AppShortcut.name` là mã loại của lối tắt, `AppShortcut.icon` là tên ảnh do nền tảng giữ. Android: `res/drawable/ic_shortcut_scan|add|search.xml`, được giữ lại trong `res/raw/keep.xml` vì plugin tìm theo tên lúc chạy và bản release có `shrinkResources`.

**Thêm vào lịch.** Trang chi tiết có dòng "Thêm vào lịch" khi đồ còn trong hạn (`daysLeft >= 0`). Ngày được thêm là `Item.coverageEnd`, sự kiện cả ngày, tiêu đề `calendarEventTitle` ("<tên đồ>: hết bảo hành"). Không có serial, giá hay ghi chú.

- `AddToCalendar` gọi `CalendarGateway.insertAllDayEvent`; Android mở màn tạo sự kiện của app lịch bằng `Intent.ACTION_INSERT` trên `CalendarContract.Events` (channel `com.xocami.smart_warranty/calendar`). Người dùng tự bấm lưu trong app lịch, nên app không cần quyền lịch và không biết sự kiện có được lưu hay không.
- Máy không có app nào nhận intent đó thì `AddToCalendar` ghi `exports/calendar-event.ics` (`allDayEventIcs`, RFC 5545) và mở bảng chia sẻ. File có `UID` cố định theo đồ (`<itemId>@smart-warranty`), `SEQUENCE` tăng theo phút xuất, và một `VALARM` trước hạn số ngày lớn nhất trong các mốc nhắc của đồ (không có thì của cài đặt chung); mốc 0 thì báo 09:00 đúng ngày.
- Vì sao không dùng `.ics` làm đường chính: đo trên Xiaomi (HyperOS) và emulator Pixel, không app lịch nào nhận `ACTION_SEND` hay `ACTION_VIEW` với `text/calendar`, còn `ACTION_INSERT` thì Google Calendar, Xiaomi Calendar và Outlook đều nhận. Đổi lại, sự kiện tạo qua intent không mang `UID` và nhắc trước: thêm lần hai sẽ có hai sự kiện, và lời nhắc theo mặc định của app lịch.
- Kế hoạch bảo dưỡng (§6.18): menu của mỗi kế hoạch ở `/item/:id/maintenance` có "Thêm vào lịch" (`ReminderCard.onAddToCalendar`, `AddToCalendar.event`). Sự kiện là một ngày, đúng ngày đến hạn hiện tại, tiêu đề `calendarTaskTitle` ("<tên đồ>: <việc>"), `UID` là id của Nhắc hạn. Không lặp lại: lần kế tiếp tính từ ngày bấm Xong, nên một sự kiện lặp trong lịch sẽ lệch. Tab Nhắc hạn chưa có mục này.
- Chưa làm: hạn đổi trả.

**iOS.** `quick_actions` hỗ trợ iOS: chỉ cần ba image set cùng tên trong asset catalog. Phần Dart của lịch dùng chung; cần một bản Swift của channel `…/calendar` bằng `EKEventEditViewController` (từ iOS 17 không cần quyền), hoặc bỏ channel để dùng đường `.ics`, vốn mở được bằng Lịch của iOS. Không có gì của hai phần này nằm trong dữ liệu lưu hay `.swbackup`.

### 6.20. Chi phí sở hữu (`features/reports`, #284)

Premium, cùng ranh giới với phân bổ giá trị (`OwnershipInsights`, lý do paywall `ownership_insights`). Không đổi schema.

- **Dữ liệu:** `ReportSnapshot.owned` là mọi đồ còn sống có giá mua hoặc có chi phí dịch vụ (Lần sửa và lần bảo dưỡng còn sống, có `cost_minor` và `currency`). Yêu cầu bảo hành không có chi phí.
- **Tính** (`domain/ownership.dart`, hàm thuần): mỗi lần chỉ một tiền tệ, không quy đổi (tiền tệ chính đứng đầu, có chip chọn tiền tệ khi nhiều hơn một).
  - Tổng = mua + sửa + bảo dưỡng.
  - Chi phí mỗi năm = tổng / số năm từ ngày mua; dưới một năm tính là một năm. Không có ngày mua thì không có số này.
  - Chi tiêu theo năm: giá mua vào năm mua, chi phí dịch vụ vào năm làm; giá không có ngày mua nằm ở "Không có ngày".
  - Theo danh mục: dùng lại `valueBreakdown`.
  - Tỷ lệ giá trị còn bảo hành = giá mua của đồ có `coverageEnd >= hôm nay` / tổng giá mua.
  - Giá trị ước tính: khấu hao đường thẳng về 0 theo tuổi thọ danh mục, chỉ cho đồ có ngày mua; màn hình ghi rõ "ước tính" và đếm số đồ bị bỏ ra.
- **Tuổi thọ:** hằng số theo danh mục mặc định (danh mục tự tạo và không danh mục: 5 năm); người dùng chỉnh 1–30 năm, lưu ở `settings` (`ownership_lifetime_years`) và đi kèm `.swbackup`. Giá trị lạ bị bỏ qua khi đọc.
- **UI:** thẻ "Chi phí sở hữu" ở tab Báo cáo (chỉ hiện khi có đồ có cả giá lẫn ngày mua, hoặc có chi phí dịch vụ; Free thấy thẻ khóa) mở `/reports/ownership`. Danh sách đồ xếp theo chi phí mỗi năm; chạm một đồ mở bottom sheet dòng tiền.
- **Sửa hay thay:** khi tiền sửa (cùng tiền tệ với giá mua) đạt 50% giá mua, sheet của đồ, form Lần sửa (tính cả số đang gõ) và trang Lịch sử dịch vụ hiện "Đã chi x% giá mua cho sửa chữa" (chỉ Premium).
- **iOS:** toàn bộ là Dart, không có mã nền tảng.

---

## 7. Presentation

### 7.1. Điều hướng

```mermaid
flowchart TB
  Splash --> Lock{App Lock?}
  Lock -->|ok| Onboarding{Lần đầu?}
  Onboarding -->|có| OB[Onboarding 3 bước] --> Home
  Onboarding -->|không| Home
  subgraph Shell["Bottom navigation (4 tab) + FAB"]
    Home["Home<br/>dashboard + danh sách"]
    Rem["Reminders"]
    Report["Reports"]
    Set["Settings"]
  end
  FAB(("FAB Thêm đồ")) --> Form["Item form"]
  Home --> Detail["Item detail"]
  Form --> Scan["Scan: receipt / barcode / doc"]
  Detail --> Form
  Detail --> Att["Attachment viewer"]
  Detail --> Svc["Service history (v1.1)"]
  Detail --> Maint["Maintenance plans"]
  Detail --> Sup["Brand support (v1.2)"]
  Set --> Backup["Backup & Restore"]
  Set --> CSV["Import/Export CSV"]
  Report --> PDF["PDF / Value breakdown"]
  Set --> Paywall
  Set --> Cats["Categories & Rooms"]
  Set --> Legal["Privacy / Licenses"]
```

Route `go_router` (`lib/app/router.dart`):
- Trong shell 4 tab: `/`, `/reminders?item=`, `/reports`, `/settings` với `/settings/categories-rooms`, `/settings/household`, `/settings/csv-export`, `/settings/auto-backup`, `/settings/recently-deleted`, `/settings/diagnostics` (mở bằng 7 lần chạm dòng Phiên bản trong 3 giây).
- Ngoài shell (che bottom bar): `/onboarding`, `/backup`, `/restore`, `/settings/csv-import`, `/settings/auto-backup-setup` (`?password=1` chỉ đổi mật khẩu), `/reports/export`, `/reports/ownership`, `/paywall?reason=`, `/reminder/new?item=`, `/reminder/:id/edit`, `/item/new?source=scan`, `/item/scan-code`, `/item/scan-review`, `/item/sweep`, `/item/:id`, `/item/:id/same-receipt`, `/item/:id/checkup`, `/item/:id/maintenance`, `/item/:id/service/maintenance/:recordId`, `/item/:id/edit`, `/attachment/:id`, `/design-gallery` và `/backup-folder-lab` (chỉ flavor `dev`, `Env.isDevFlavor`).
- Chưa có onboarding thì mọi route chuyển về `/onboarding`. Không có route `/lock`: màn khóa là overlay `LockGate`.

### 7.2. Màn hình chính

| Màn hình | Thành phần |
|---|---|
| Home | Thẻ tổng quan (số item, tổng giá trị, "Cần chú ý": sắp hết/đã hết), search bar, chip filter, danh sách (thumbnail, name, badge trạng thái, ngày hết), empty state + mẹo |
| Item form | Section: Cơ bản (name, category, room), Sản phẩm (brand, model, serial, barcode), Mua hàng (date, price, retailer, invoice), Bảo hành (tháng hoặc ngày; reminder override), Ảnh & hóa đơn, Notes. Nút "Scan hóa đơn" ở đầu. Guard "Discard changes?" |
| Item detail | Header ảnh, trạng thái, countdown ngày còn lại, các section ở trên, timeline sửa chữa/bảo dưỡng, nhà cung cấp |
| Reminders | Tab: Sắp tới / Quá hạn / Đã xong; action Snooze/Done; banner khi notification bị chặn |
| Reports | MVP: tổng giá trị, số đồ, số đồ còn bảo hành, timeline hết hạn 12 tháng, CTA xuất PDF (Premium). v1.1: phân bổ theo phòng/danh mục (FR-19). Chi phí sở hữu (Premium, §6.20) |
| Settings | Premium, Reminder (offsets, giờ, ngưỡng sắp hết), App Lock, Giao diện (theme, Comfort View, ngôn ngữ, tiền tệ), Dữ liệu (backup, sao lưu tự động, restore, CSV, xóa toàn bộ), Feedback / Rate / Share, Pháp lý |

### 7.3. Design system

- Material 3, seed color + dynamic color (Android 12+) có thể tắt.
- Comfort View: `textScaler × 1.3`, chiều cao touch target tối thiểu 56 dp, icon kèm label, tăng tương phản.
- Màu trạng thái giống nhau trong app và PDF: Active = xanh lá, Expiring = cam, Expired = đỏ, None = xám. Luôn kèm text/icon, không chỉ dựa vào màu.

---

## 8. Bảo mật & quyền riêng tư

| Mối đe dọa | Biện pháp |
|---|---|
| Đọc DB/file khi máy bị root hoặc bị trích xuất | Field + file mã hóa AES-GCM; DEK bọc Keystore |
| Người khác cầm máy đang mở khóa | App Lock + `FLAG_SECURE` + ẩn tên trong notification |
| Backup bị đánh cắp | PBKDF2 600k + AES-GCM; mật khẩu ≥ 8 ký tự |
| Khóa của sao lưu tự động bị lấy từ máy | Chỉ cất khóa dẫn xuất, không cất mật khẩu, trong cùng kho Keystore với DEK; đổi mật khẩu hoặc tắt thì khóa cũ bị thay hoặc xóa |
| Bản sao lưu tự động nằm ở nơi người khác đọc được | File luôn mã hóa như `.swbackup` thủ công; app chỉ có quyền trên thư mục người dùng chọn, trả lại quyền khi tắt hoặc đổi thư mục |
| Backup bị sửa hoặc cắt | AEAD theo frame + end frame + sha256 từng file |
| CSV injection khi mở bằng Excel | Tiền tố `'` cho giá trị nguy hiểm |
| Deep link độc hại | Chỉ scheme nội bộ; validate ID; không thực thi action ghi từ link |
| Share intent độc hại (file lớn, MIME giả, `file://` trỏ vào dữ liệu riêng của app) | Chỉ nhận `content://`; tối đa 10 file; ảnh được giải mã và thu nhỏ khi nhận, file khác bị cắt ở 25 MB; Dart kiểm tra lại loại file theo nội dung; decode trong isolate có try/catch |
| Dữ liệu support directory giả mạo | Chữ ký Ed25519 + chỉ chấp nhận `https` |
| Log lộ dữ liệu | Logger tự che serial/invoice/notes; ring buffer chỉ nằm cục bộ |

Manifest Android:
- `allowBackup="false"`; `dataExtractionRules` loại trừ mọi domain (học từ app_01).
- `usesCleartextTraffic="false"`; `networkSecurityConfig` cấm cleartext.
- Quyền:
  - `INTERNET`, `ACCESS_NETWORK_STATE`
  - `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`
  - `USE_BIOMETRIC`
  - `CAMERA` – khai báo trong manifest cùng `<uses-feature camera required=false>`. Khi đã khai báo, cả intent camera hệ thống cũng đòi quyền, nên `CameraPermissionGate` (màn mồi → hộp thoại hệ thống → hướng dẫn mở cài đặt khi bị chặn vĩnh viễn) chạy trước mọi lần mở camera; chụp ảnh thường vẫn đi qua intent camera hệ thống như app_03
  - `com.android.vending.BILLING`
  - Do thư viện kéo vào, không xin lúc chạy: `USE_FINGERPRINT` (`androidx.biometric`, vân tay Android 8–9), `VIBRATE` (`flutter_local_notifications`), `WAKE_LOCK` (`androidx.work`). Sao lưu tự động không thêm quyền nào: quyền ghi do người dùng cấp cho một thư mục trong trình chọn của hệ thống. Danh sách đã duyệt và lý do: `docs/ANDROID_PERMISSIONS.md`; CI so manifest merged với `android/permissions.allowlist`.
- **Không** xin storage, location hay `SYSTEM_ALERT_WINDOW`.

---

## 9. Observability

- App không có analytics hay crash reporting; không gửi telemetry nào ra ngoài. Crash và ANR xem qua Android vitals của Play Console.
- Health check cục bộ: màn "Diagnostics" (ẩn, `/settings/diagnostics`, mở bằng 7 lần chạm dòng Phiên bản trong 3 giây) hiển thị số reminder đã lên lịch, lỗi scheduler gần nhất (`last_scheduler_error`), lỗi ứng dụng gần nhất (`last_app_error`, ghi bởi `FlutterError.onError` và `PlatformDispatcher.onError`), kích thước dữ liệu.

---

## 10. Hiệu năng & tài nguyên

- Danh sách dùng `ListView.builder` + `SliverList`. Query Drift có phân trang/stream theo filter. Thumbnail giải mã vào `ImageCache` giới hạn 50 MB, có LRU riêng cho bytes đã giải mã.
- Stream danh sách (`watchAll`, `watchList`, `watchDeleted`) không giải mã field nhạy cảm (serial, số hóa đơn, ghi chú); chỉ đọc từng Đồ (`get`, `watchOne`, `findByBarcode`) và `loadFull` (CSV, PDF) mới giải mã.
- Search: `LIKE` theo từng từ trên `search_key` (name/brand/model/retailer đã chuẩn hóa chữ thường, bỏ dấu, nên "tu lanh" tìm được "Tủ Lạnh"). Serial tìm exact qua `serial_hash`. Khi > 10.000 item thì cân nhắc FTS5.
- Việc nặng (resize ảnh, OCR post-processing, PDF, backup, CSV lớn) chạy trong `Isolate.run`, có progress và cho hủy.
- Startup:
  - Mở DB và đọc settings + entitlement cache đồng bộ.
  - Khởi tạo RevenueCat, scheduler sau frame đầu tiên.

---

## 11. Xử lý lỗi

- Repository trả về `Result<T>` (`Ok<T>` | `Err<T>` mang `AppFailure`, `lib/core/utils/result.dart`). `AppFailure` gồm: `ValidationFailure`, `StorageFullFailure`, `NotFoundFailure`, `CryptoFailure`, `PermissionDeniedFailure`, `CancelledFailure`, `BlockedFailure` (mang `BlockReason` của FeatureGate), `UnknownFailure`.
- UI ánh xạ mỗi failure sang thông báo đã bản địa hóa và hành động gợi ý (thử lại, mở Settings, giải phóng dung lượng).
- Ghi thất bại giữa chừng: transaction rollback, file `.tmp` bị xóa. Không bao giờ để row DB trỏ tới file chưa ghi xong.
- Mất DEK khi DB còn (`dataUnreadableProvider`): Home hiện "Mất khóa mã hóa" kèm nút "Đặt lại khóa" (§6.1). Không crash.
- DB mở lỗi hoặc Keystore không trả lời (`openFailureProvider`, app chạy DB in-memory): Home hiện "Không mở được dữ liệu" kèm nút "Khởi động lại ứng dụng"; ghi dữ liệu, backup, restore và nhập CSV bị chặn để không ghi vào DB trong RAM rồi mất khi khởi động lại.
- Lỗi không bắt được: `FlutterError.onError` và `PlatformDispatcher.onError` ghi `last_app_error` (xem ở Diagnostics). Các tác vụ sau frame đầu tiên chạy riêng từng việc, một việc lỗi không bỏ qua việc khác.

---

## 12. Kiểm thử

| Loại | Phạm vi | Công cụ |
|---|---|---|
| Unit | Domain: warranty calculator (edge cases cuối tháng, năm nhuận), reminder planner, receipt parser (bộ ảnh mẫu → text fixture), CSV mapper/dedupe, money formatting | `flutter_test` (matcher `expect`) |
| Crypto | Round-trip field/file/backup; sửa 1 byte → phải fail; cắt mất frame cuối → phải fail; hoán vị frame → phải fail | `flutter_test` |
| DB | Migration từng version (`SchemaVerifier`), DAO query, constraint | `drift_dev` |
| Widget | Form validation, list filter, paywall gate, lock overlay | `flutter_test` |
| Integration | Thêm item bằng OCR mock → reminder được lên lịch; backup → xóa dữ liệu → restore → so sánh | `integration_test` |
| Golden | PDF report (raster trang 1, `integration_test/insurance_report_golden_test.dart`, chạy trên máy/desktop vì `printing` raster native); UI light/dark/comfort: ItemCard, StatusBadge, WarrantyRing, form có lỗi, paywall, Sao lưu tự động (`test/goldens/ui_goldens_test.dart`, tag `golden`) | `flutter_test` `matchesGoldenFile`, `image` (so PNG của PDF) |
| Manual | Notification trên Android 8/13/14, Doze, reboot; Photo Picker; share intent từ Gmail/Files; sao lưu tự động (thư mục trên máy, thẻ nhớ, app đám mây; job nền khi app đã đóng) bằng trang `/backup-folder-lab` của flavor `dev` | Device lab |

Fixture OCR: thư mục `test/fixtures/ocr/<locale>/*.txt` (kèm `*.expected.json`) chứa output thô của ML Kit, dùng để test parser không cần thiết bị.

Golden UI chỉ so trên Linux (CI); ở nơi khác hoặc khi `test/goldens/` chưa có PNG thì test bị skip. Ảnh chuẩn được sinh bằng workflow thủ công "Update goldens" (`.github/workflows/update-goldens.yml`: `flutter test --tags golden --update-goldens` với `GOLDEN_FORCE=1`, tải PNG lên làm artifact để commit).

---

## 13. Build, release & cấu hình

- Flavors: `dev` (RevenueCat sandbox; `applicationIdSuffix .dev`, tên "Smart Warranty Dev"), `prod`. Mọi lệnh chạy/build Android cần `--flavor`.
- Cấu hình bằng `--dart-define-from-file=env/<flavor>.json`: `REVENUECAT_API_KEY`, `SUPPORT_CDN_BASE`, `SUPPORT_PUBKEY` (đọc qua `lib/core/env.dart`; hiện để trống). Đây là public key/SDK key, không phải secret server. Flavor đọc qua `appFlavor` (`Env.isDevFlavor`).
- R8/obfuscation: `--obfuscate --split-debug-info=build/symbols`. CI lưu `build/symbols` thành artifact `debug-symbols`. Native `.so` (libflutter, libdartjni...) được strip trong `.aab`; `android/app/build.gradle.kts` đặt `ndk { debugSymbolLevel = "FULL" }` cho release để AGP sinh `native-debug-symbols.zip`, CI lưu thành artifact `native-debug-symbols`. Khi phát hành `.aab` lên Play Console, tải kèm `native-debug-symbols.zip` (và `build/symbols` cho Dart) để xử lý cảnh báo về debug symbols.
- CI (`.github/workflows/ci.yml`, Flutter 3.50.1, JDK 21):
  1. `dart format --set-exit-if-changed`
  2. `dart analyze`
  3. `flutter test --coverage`
  4. Cổng coverage domain (`tool/check_domain_coverage.dart coverage/lcov.info 90`)
  5. Build appbundle `prod` (`--obfuscate --split-debug-info`): ký bằng upload key từ secret `ANDROID_KEYSTORE_BASE64` (+ mật khẩu) khi không phải PR; PR luôn build không ký (`ALLOW_UNSIGNED_RELEASE=true`); push lên `main` thiếu secret thì build không ký kèm cảnh báo; tag `v*` thiếu secret thì CI thất bại. Build release cục bộ không có cấu hình ký thì Gradle báo lỗi (không ký bằng debug key)
  6. Kiểm quyền manifest merged (`tool/check_manifest.dart`)
  7. Play App Signing ký lại khi phát hành
- Workflow thủ công "Update goldens" sinh lại ảnh golden UI (§12).
- Workflow `.github/workflows/osv.yml` quét `pubspec.lock` bằng OSV-Scanner khi có PR, push `main` và hằng tuần (thứ Hai 03:00 UTC). Có lỗ hổng thì job fail; lỗ hổng chấp nhận được ghi vào `IgnoredVulns` trong `osv-scanner.toml` kèm lý do.
- Kiểm soát dependency: pin version, `dart pub outdated` hằng tháng; plugin native mới phải review quyền nó thêm vào manifest.

---

## 14. Lộ trình phát triển

MVP (S1–S7) đã phát hành công khai trên Google Play. Nhãn `v1.1`, `v1.2`, `v2.0` dưới đây là mốc tính năng, không phải `version` trong `pubspec.yaml`.

| Sprint (2 tuần) | Nội dung | Phụ thuộc |
|---|---|---|
| S1 | Bootstrap, Drift schema v1, crypto (DEK, field), CRUD item, category/room seed, list + form | — |
| S2 | Attachment pipeline + mã hóa file, item detail, warranty status, search/filter/sort | S1 |
| S3 | Reminder planner + scheduler + notification actions, settings reminder | S1 |
| S4 | OCR receipt parser (rules theo locale, fallback en) + barcode, form merger | S2 |
| S5 | RevenueCat + FeatureGate + paywall, App Lock | S1 |
| S6 | PDF report, backup/restore `.swbackup`, CSV import/export | S2, S5 |
| S7 | i18n đủ 20 ngôn ngữ (NFR-07), Comfort View, onboarding, QA, release MVP | Tất cả |
| v1.1 | Service history, maintenance, providers, doc scanner, share intent (đã có trên Android, #273), value breakdown | MVP |
| v1.2 | Support directory CDN, household members | v1.1 |
| v2.0 | E2E sync: thiết kế riêng (bên dưới) | v1.2 |

Hướng v2.0 (chưa chốt):
- Mỗi row đã có UUID + `rev` + `deleted_at`.
- Sync theo log thay đổi; payload mã hóa bằng key gia đình (X25519 key exchange giữa thiết bị).
- Server chỉ lưu blob mã hóa (Supabase Storage hoặc Firebase).
- Conflict giải quyết bằng last-writer-wins theo field.
- Cần ADR riêng.

---

## 15. Quyết định thiết kế (ADR tóm tắt)

| # | Quyết định | Phương án bị loại | Lý do |
|---|---|---|---|
| ADR-01 | Flutter + Riverpod + Drift | React Native (app_02), Kotlin native (app_01/03) | Một codebase cho Android/iOS; Drift cho migration an toàn |
| ADR-02 | UUID TEXT làm PK | INTEGER autoincrement (app_02/app_03) | Merge backup/CSV và sync không xung đột |
| ADR-03 | Tiền ở minor unit INTEGER | REAL (app_01/app_02) | Không sai số làm tròn |
| ADR-04 | Mã hóa theo field + file, DEK bọc Keystore | SQLCipher; không mã hóa (app_02/app_03) | Search vẫn nhanh; ít phụ thuộc native; bảo vệ phần nhạy cảm |
| ADR-05 | Backup mật khẩu PBKDF2 + AES-GCM theo frame | Android Auto Backup (app_03); ZIP không mã hóa | Khôi phục trên máy mới, an toàn, phát hiện cắt xén |
| ADR-06 | Notification rolling window 50 | Lên lịch toàn bộ | Giới hạn 500 (Android) / 64 (iOS) |
| ADR-07 | Support directory JSON ký số | Scrape HTML (app_01) | Ổn định, kiểm duyệt được, an toàn hơn |
| ADR-08 | Free 25 item | 1 item (app_02) | Cho người dùng trải nghiệm đủ giá trị trước paywall (đề xuất, cần A/B test) |
| ADR-09 | Không analytics, không crash reporting (đã gỡ Firebase) | Firebase Analytics/Crashlytics opt-in (app_01) | Opt-in cho ít dữ liệu và lệch; nhất quán privacy-first, bớt quyền và khai báo Data safety; crash xem qua Play vitals |
| ADR-10 | Camera hệ thống cho ảnh thường; xin `CAMERA` chỉ khi bấm Quét, qua `CameraPermissionGate` | Camera tự quản lý toàn bộ | Ít quyền, đơn giản (app_03) |
| ADR-12 | Bảo hành chính ở lại `items`; lớp thêm (bảo hành mở rộng, hạn đổi trả) ở bảng `coverages`, kèm cột suy ra `items.coverage_end` (#272) | Chuyển cả bảo hành chính vào `coverages`; tính Hạn bảo vệ bằng subquery mỗi lần đọc | Không phải migrate dữ liệu người dùng đang có, `.swbackup`/CSV cũ giữ nguyên nghĩa; lọc và sắp xếp vẫn dùng một cột có index |
| ADR-13 | Nhận file chia sẻ bằng `ShareActivity` riêng, giao file qua một thư mục trong cache (#273) | Filter trên `MainActivity` với `singleTask`; plugin nhận chia sẻ | Không có engine thứ hai, không đóng camera hay paywall đang mở; định dạng thư mục dùng lại được cho Share Extension của iOS |
| ADR-14 | Sao lưu tự động ghi vào một thư mục chọn qua trình chọn của hệ thống, bằng plugin cục bộ, với khóa dẫn xuất cất trên máy (#283) | Google Drive API; Android Auto Backup; cất mật khẩu; foreground service; `saf_util` + `saf_stream` | Không cần tài khoản, server hay quyền mới. Mật khẩu không nằm trên máy. Khai báo foreground service `dataSync` của Play không nhận việc sao lưu chạy hoàn toàn tự động. Mã quyết định an toàn dữ liệu do repo tự giữ, và hai gói kia chỉ có Android |
| ADR-11 | Premium và giới hạn Free chỉ kiểm tra ở client: cache `entitlement_cache` có hiệu lực tới `expiresAt` + 3 ngày theo đồng hồ máy, trừ khi đồng hồ sớm hơn lần ghi cache cuối (`updatedAt`, giờ máy); "live" chỉ là CustomerInfo có `requestDate` (giờ server) mới hơn bản đã lưu, CustomerInfo SDK phát lại từ cache của nó không hạ được cache; không giới hạn thời gian offline; form thêm item cho qua khi gate lỗi (fail open) | Server xác thực / nguồn giờ tin cậy; giới hạn số ngày offline; fail closed | Local-first, không có server. Chấp nhận: máy root sửa SQLite, lùi đồng hồ vào khoảng giữa `updatedAt` và `expiresAt` (hoặc kéo dài grace 30 ngày của full backup) khi offline; RevenueCat ghi đè khi online. Ngược lại, nếu đồng hồ chạy nhanh lúc ghi cache rồi được chỉnh lại, người đã trả tiền thành Free khi offline tới lần online kế tiếp. Giới hạn offline sẽ hạ người mua gói năm xuống Free oan; fail closed khóa người dùng khi lỗi DB, trong khi tệ nhất chỉ là thêm item thứ 26 (audit #66) |

---

## 16. Truy vết yêu cầu → thành phần

| FR | Module chính | Mục |
|---|---|---|
| FR-01, 02, 05 | `features/items`, `features/taxonomy`, `core/db` | §4, §7 |
| FR-03 | `features/attachments`, `core/files`, `core/crypto` | §6.2, §6.1 |
| FR-04 | `features/warranty` | §5.1 |
| FR-06, 15 | `features/reminders` | §5.2, §6.3 |
| FR-07, 08, 17 | `features/scan` | §6.4 |
| FR-09, 19 | `features/reports` | §6.5 |
| Chi phí sở hữu (#284) | `features/reports` | §6.20 |
| FR-10 | `features/backup` | §6.6 |
| FR-10 (sao lưu tự động, #283) | `features/backup` (`AutoBackupRunner`, `AutoBackupController`), `packages/backup_folder` | §6.6 |
| FR-11 | `features/csv` | §6.7 |
| FR-12 | `features/lock` | §6.8 |
| FR-13, 14, 16 | `features/service_history` (FR-13: §4.3, §5.2 mục 10, §6.17), `maintenance` (FR-14: §5.3, §6.18), `providers` | §4.3 |
| FR-18 | `features/share_in`, `ShareActivity.kt` | §6.11 |
| Lối tắt và "Thêm vào lịch" (#282) | `features/shortcuts`, `features/calendar`, `notification_link.dart` | §6.19 |
| FR-20 | `features/support_directory` | §6.10 |
| FR-21 | `features/household` | §4.3 |
| FR-01 (nhập nhanh, #274) | `features/items` (`RoomSweepController`) | §6.12 |
| FR-01 (món cùng hóa đơn, #275) | `features/items` (`SameReceiptController`), `features/attachments` (`CopyReceipts`) | §6.13 |
| FR-04, FR-06 (hồ sơ đầy đủ, bản tin tháng, #277) | `features/items` (`ItemHealth`), `features/reminders` (`monthly_digest.dart`) | §6.14 |
| FR-22–25 | `features/onboarding`, `settings` | §7.2 |
| Premium | `core/entitlements`, `features/paywall` | §5.4, §6.9 |
