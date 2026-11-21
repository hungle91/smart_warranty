# Android APK Feature Analysis

Ngày phân tích: 2026-11-20. Công cụ: REA `rea-agents@6.8.0` (CLI, provider JADX headless 0.7.1, Java 21.0.13) + `jadx-core` cùng JAR để decompile hàng loạt. Chỉ phân tích tĩnh, không chạy APK.

Báo cáo chi tiết từng app: `analysis/apps/app_0X/REPORT.md`; dữ liệu có cấu trúc: `analysis/apps/app_0X/findings.json`; inventory: `analysis/INVENTORY.md`; tiến độ: `analysis/progress.md`.

Quy ước độ tin cậy: **VERIFIED** (code/luồng rõ), **PARTIALLY VERIFIED** (bằng chứng một phần), **INFERRED** (suy từ tên/chuỗi/dependency), **UNKNOWN**.

---

## 1. Executive Summary

- Tổng số ứng dụng: **3**. Đã phân tích: **3** (app_02 ở mức một phần do Hermes bytecode).
- Cả 3 đều là app **quản lý đồ vật + bảo hành, local-first, không account**, dùng PairIP license check và R8 obfuscation.
- Nhóm tính năng nổi bật: lưu hóa đơn/ảnh, tính hạn bảo hành, nhắc trước hạn, export/backup, OCR/barcode.
- Phát hiện đáng chú ý:
  1. **KeepSure (app_01)** là app có chiều sâu kỹ thuật nhất. Serial được mã hóa bằng Android Keystore AES-256-GCM. Tài liệu cũng được mã hóa. Backup `.keepbackup` dùng PBKDF2-SHA256 210000 vòng và AES-GCM theo frame. App có OCR hóa đơn Anh–Hindi, lịch sử sửa chữa, lịch bảo dưỡng, và tra hotline chính hãng bằng HTML scraping có ràng buộc an toàn. App nhắm thị trường Ấn Độ.
  2. **My Warranty (app_02)** là app duy nhất **kiếm tiền**: freemium cứng với 1 item miễn phí, RevenueCat subscription. Tính năng nổi bật là **báo cáo PDF cho bảo hiểm**, App Lock sinh trắc học và barcode lookup. App viết bằng React Native/Expo.
  3. **Inventar & Garantie (app_03)** tối giản và privacy tuyệt đối: không có quyền `INTERNET`, chụp ảnh không cần quyền `CAMERA`. App có CSV export/import chống trùng bằng UUID và feedback qua email có cấu trúc.
- Môi trường: REA MCP lỗi `runtime_missing` vì `JAVA_HOME` trong registration trỏ tới JDK đã gỡ. Phân tích dùng REA CLI cùng phiên bản thay thế (chi tiết ở `analysis/INVENTORY.md`).

## 2. Application Inventory

| ID | App | Package | Version (code) | Min/Target | Framework | Class | Split | Monetization | Network |
|---|---|---|---|---|---|---|---|---|---|
| app_01 | KeepSure | `com.arapplications.keepsure` | 1.2.0 (14) | 29/36 | Kotlin + Compose | 7538 | 32 (1 ABI, 7 density, 24 language) | Không | Firebase Analytics/Crashlytics + tra hotline HTTPS |
| app_02 | My Warranty | `com.householdapps.homeinventory` | 1.0.1 (10) | 24/36 | React Native + Expo 57 (Hermes v98) | 12385 | 2 (ABI, xxhdpi) | Freemium + RevenueCat | RevenueCat, FCM SDK |
| app_03 | Inventar & Garantie | `de.jenssdroid.inventar` | 0.3.5 (13) | 24/36 | Kotlin + Compose | 2971 | 2 (ABI, en) | Không | Không có quyền INTERNET |

## 3. Detailed Application Analysis

### 3.1. app_01 – KeepSure

- **Basic Information:** tên nội bộ "Asset Passport". Application `AssetPassportApplication` (bọc bởi `com.pairip.application.Application`). Main `MainActivity` nhận `ACTION_SEND` cho `image/*` và `application/pdf`. Permissions: INTERNET, POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, FOREGROUND_SERVICE, WAKE_LOCK, …
- **Architecture & Technology:** Compose + ViewModel (`q6.r0`) + Repository (`p6.l0`) + Room `asset-passport.db` (9 bảng) + DataStore + WorkManager. DI thủ công (container `c6.d`). ML Kit (Text Latin/Devanagari, Document Scanner, Code Scanner), Firebase.
- **Feature List:** 33 tính năng (K01–K33). Chi tiết ở `analysis/apps/app_01/REPORT.md`.
- **UI & Screens:** Onboarding, Home/My items, Add/Smart add, Asset detail, Record service, Reminders, Profile & settings. Bottom nav gồm `home`, `add`, `reminders`, `profile`.
- **User Flows:** Scan receipt → OCR → điền form → lưu và mã hóa tài liệu → sinh reminder 30/7/0 → WorkManager 09:00. Refresh helpline → HTTPS GET → parser → lưu.
- **API & Third-party:** 11 trang hỗ trợ brand (Ấn Độ), Firebase, ML Kit, Play Store link.
- **Monetization:** không có ("This release contains no ads").
- **Advanced:** OCR, document scanner, barcode, Keystore, PBKDF2/AES-GCM streaming, WorkManager.
- **Unique:** asset passport (bảo hành + sửa chữa + chứng từ + nhà cung cấp dịch vụ), backup mã hóa chống cắt xén, tra hotline chính hãng có xác minh, Comfort View.
- **Technical Findings:** `allowBackup=false`. `data_extraction_rules` loại trừ mọi domain. Cleartext bị cấm. Analytics có opt-out (`analytics_enabled`). App gửi 23 event analytics tùy chỉnh.
- **Limitations:** `ReminderWorker.c`, một phần `q6.q` và `b7.b.n` chỉ có smali. Cây Compose chưa được trace đầy đủ.

### 3.2. app_02 – My Warranty

- **Basic Information:** `MainApplication` tạo `ReactHost`. Deep link scheme `homeinventorywarranty`. App xin nhiều quyền: CAMERA, USE_BIOMETRIC, BILLING, POST_NOTIFICATIONS, badge.
- **Architecture & Technology:** React Native (Hermes v98, 16064 function) + Expo modules. Dữ liệu lưu bằng `expo-sqlite` (`home-inventory-warranty.db`, 6 bảng). Purchases dùng RevenueCat. Output dùng expo-print, sharing, filesystem.
- **Feature List:** 26 tính năng (M01–M26).
- **UI & Screens:** Inventory list, Item detail, Item form, Scanner, Paywall, Settings, Value/Insurance export, Onboarding (INFERRED từ chuỗi).
- **User Flows:** Export PDF: HTML template → `printToFileAsync` → share. Barcode: scan → `findItemByBarcode` → điền dữ liệu (PARTIALLY).
- **API & Third-party:** RevenueCat API, Google Play Billing, Amazon IAP, Firebase Messaging (SDK), ML Kit.
- **Monetization:** gói free 1 item. Premium mở unlimited items, insurance export, backup, App Lock. Có trial, restore và lifetime (PARTIALLY).
- **Advanced:** OCR hóa đơn (`ExpoTextExtractor`), barcode/QR, biometric.
- **Unique:** PDF bảo hiểm có ảnh, ẩn tên item trong notification khi khóa, restore kiểu merge.
- **Technical Findings:** Expo Updates tắt (`ENABLED=false`). Build release vẫn còn class devlauncher/devmenu.
- **Limitations:** không decompile được Hermes bytecode. Ranh giới chuỗi chỉ gần đúng. JADX OOM, chỉ lưu được 11170/12385 class.

### 3.3. app_03 – Inventar & Garantie

- **Basic Information:** `InventarApp` tạo Room `inventar.db`. Chỉ có 1 Activity. Không có quyền INTERNET/CAMERA/Storage.
- **Architecture & Technology:** Compose + `AndroidViewModel` (`F1.C0060l`) + repository `B.E` + Room (1 bảng `items`) + SharedPreferences `einstellungen`.
- **Feature List:** 24 tính năng (F01–F24).
- **UI & Screens:** List + summary card, add/edit form, photo menu, delete dialog, feedback, Legal (3 tab).
- **User Flows:** Export CSV (`F1.C0059k.m` → `E1.a.a` → FileProvider → `ACTION_SEND`). Import CSV (`E1.d.a`, khử trùng). Chụp ảnh → `p056u.e.f` resize 1280 px.
- **API & Third-party:** không có.
- **Monetization:** không có.
- **Advanced:** xử lý ảnh (EXIF rotate, downscale).
- **Unique:** privacy tuyệt đối, round-trip CSV song ngữ DE/EN, feedback mailto có thông tin kỹ thuật.
- **Limitations:** `E1.d.a` chỉ có smali.

## 4. Cross-Application Feature Comparison

Ký hiệu: ✅ VERIFIED · ◐ PARTIALLY VERIFIED · ○ INFERRED · — không có/không thấy bằng chứng.

| Tính năng | app_01 KeepSure | app_02 My Warranty | app_03 Inventar |
|---|---|---|---|
| CRUD đồ vật/tài sản | ✅ | ✅ (SQL) | ✅ |
| Serial number | ✅ (mã hóa) | ✅ | ✅ |
| Model number / brand | ✅ | ✅ (model) | — |
| Category mặc định | ✅ (10, theo thiết bị) | ◐ | ✅ (7, enum) |
| Category tùy chỉnh | ✅ | ○ | — |
| Room / vị trí | ✅ (location text) | ✅ (bảng room) | ✅ (text + gợi ý) |
| Giá mua | ✅ (REAL) | ✅ (REAL) | ✅ (cents) |
| Ngày hết bảo hành | ✅ (nhập ngày) | ✅ (tháng hoặc ngày) | ✅ (tính từ tháng) |
| Trạng thái bảo hành / sắp hết | ✅ | ◐ (ngưỡng tùy chỉnh) | ✅ (90 ngày cố định) |
| Ảnh đồ vật | ◐ (qua documents) | ✅ (nhiều ảnh) | ✅ (1 ảnh) |
| Ảnh/PDF hóa đơn | ✅ (PDF + ảnh, mã hóa) | ✅ (ảnh) | ✅ (1 ảnh) |
| Thumbnail / resize ảnh | — | ✅ | ✅ |
| OCR hóa đơn | ✅ | ◐ | — |
| Document scanner | ✅ | — | — |
| Barcode/QR | ◐ (serial label) | ✅ (lookup item) | — |
| Nhận file Share từ app khác | ✅ | — | — |
| Reminder bảo hành tự động | ✅ (30/7/0) | ◐ (lead days, override theo item) | — |
| Lịch bảo dưỡng định kỳ | ✅ | — | — |
| Reminder tùy chỉnh / snooze | ◐ | — | — |
| Lịch sử sửa chữa + chi phí | ✅ | — | — |
| Nhà cung cấp dịch vụ / hotline | ✅ | — | — |
| Thành viên gia đình | ✅ (local) | — | — |
| Tìm kiếm | ◐ | ◐ | — |
| Lọc category | ◐ | ◐ | ◐ |
| Sắp xếp | — (không xác minh) | ○ | ✅ (4 kiểu, lưu) |
| Tổng giá trị tài sản | ○ | ○ | ◐ |
| Export CSV | — | — | ✅ |
| Import CSV | — | — | ✅ |
| Export PDF (bảo hiểm) | — | ✅ | — |
| Export text/ZIP | ✅ (text) | ◐ (ZIP) | — |
| Backup/Restore riêng | ✅ (mã hóa mật khẩu) | ◐ (Premium) | — (dùng Android Auto Backup) |
| Mã hóa dữ liệu at-rest | ✅ | — | — |
| App Lock sinh trắc học | — | ◐ (Premium) | — |
| Theme dark/light | ✅ | — (`userInterfaceStyle: light`) | UNKNOWN |
| Accessibility mode | ✅ (Comfort View) | — | — |
| Đa ngôn ngữ | ✅ (24 split) | ✅ (5) | ◐ (base + en) |
| Đổi tiền tệ | — (₹ cố định) | ◐ | ✅ (locale) |
| Onboarding | ◐ | ◐ | — |
| Analytics / Crash | ✅ (Firebase, opt-out) | — | — |
| Ads | — | — | — |
| IAP / Subscription | — | ◐ (RevenueCat) | — |
| Account / Cloud sync | — | — | — |
| Feedback / Rate / Share app | ✅ | — | ✅ (feedback) |

## 5. Common Features

Có trong cả 3 app: CRUD đồ vật kèm serial, giá và ngày mua. Cả 3 tính hạn và trạng thái bảo hành, lưu hóa đơn dạng ảnh và có category. Tất cả lưu dữ liệu local, không có account, dùng PairIP license check và không có quảng cáo.

Có trong 2 app:
- Reminder bảo hành: app_01, app_02.
- OCR hóa đơn: app_01 (VERIFIED), app_02 (PARTIALLY).
- Barcode: app_01, app_02.
- Backup/restore riêng: app_01, app_02.
- Search: app_01, app_02.
- Resize ảnh: app_02, app_03.
- Room/vị trí có cấu trúc: app_02, app_03.

## 6. Unique Features

| App | Tính năng chỉ có ở app này |
|---|---|
| app_01 | Mã hóa Keystore cho serial và tài liệu. Backup mã hóa mật khẩu theo frame AES-GCM. Lịch sử sửa chữa có chi phí và mức xác minh. Lịch bảo dưỡng theo chu kỳ. Danh bạ hỗ trợ chính hãng và tra hotline tự động. Document scanner. Nhận file chia sẻ. Thành viên gia đình. Comfort View. Text export che serial. Audit log (INFERRED). |
| app_02 | Báo cáo PDF bảo hiểm. App Lock biometric. Ẩn tên item trong notification. Barcode lookup item đã lưu. Lead time reminder theo từng item. Freemium với RevenueCat. Entitlement cache offline. |
| app_03 | CSV export/import song ngữ, khử trùng UUID/khóa tổ hợp. Hoạt động hoàn toàn không cần quyền INTERNET/CAMERA. Feedback mailto có template và thông tin thiết bị. Sort được lưu lại. Màn hình pháp lý tích hợp. |

## 7. Flutter Development Opportunities

| Feature | Source App | Description | Complexity | Flutter Feasibility | Backend Required | Third-party API | Monetization | Priority |
|---|---|---|---|---|---|---|---|---|
| CRUD tài sản + bảo hành + trạng thái | Cả 3 | Model item, tính ngày hết hạn, badge trạng thái | LOW | Flutter thuần (`drift`/`sqflite`) | Không | Không | Nền tảng | P0 |
| Ảnh đồ vật + hóa đơn, resize/thumbnail | app_02, app_03 | Camera/gallery, nén ≤1280 px, xoay EXIF | LOW | `image_picker`, `image`/`flutter_image_compress` | Không | Không | Trung bình | P0 |
| Reminder bảo hành 30/7/0 + lead time theo item | app_01, app_02 | Local notification lên lịch theo ngày | MEDIUM | `flutter_local_notifications` + `timezone`; reschedule sau boot do plugin xử lý; giới hạn số alarm cần quản lý | Không | Không | Cao (giữ chân user) | P0 |
| OCR hóa đơn tự điền | app_01, app_02 | Nhận diện text, regex ngày/giá/model/serial/invoice | MEDIUM | `google_mlkit_text_recognition` (plugin native, có sẵn); regex phải theo từng thị trường | Không | ML Kit on-device | Cao (Premium) | P0 |
| Báo cáo PDF bảo hiểm có ảnh | app_02 | Bảng item, thumbnail, tổng giá trị, trạng thái | MEDIUM | `pdf` + `printing`/`share_plus` – Flutter thuần | Không | Không | Rất cao (paywall) | P0 |
| Backup mã hóa bằng mật khẩu | app_01 | ZIP + PBKDF2 + AES-GCM theo frame | HIGH | `archive` + `cryptography`/`pointycastle`; PBKDF2 210k vòng nên chạy trong `Isolate`; chọn nơi lưu bằng `file_picker` (SAF) | Không | Không | Cao (Premium) | P1 |
| Freemium + subscription | app_02 | Free 1 item (nên nới), Premium unlock | MEDIUM | `purchases_flutter` (RevenueCat) hoặc `in_app_purchase` | RevenueCat (SaaS) | RevenueCat | Rất cao | P0 |
| App Lock biometric + ẩn tên trong notification | app_02 | Khóa app khi mở/resume | LOW | `local_auth` (plugin native) | Không | Không | Cao (Premium) | P1 |
| Barcode/QR scan | app_01, app_02 | Quét serial/label, tìm item trùng code | LOW | `mobile_scanner` hoặc `google_mlkit_barcode_scanning` | Không (lookup local) | Tùy chọn API UPC | Trung bình | P1 |
| Document scanner | app_01 | Crop/perspective tài liệu | MEDIUM | `google_mlkit_document_scanner` (chỉ Android, Play services) hoặc `cunning_document_scanner` | Không | Play services | Trung bình | P2 |
| Mã hóa serial/tài liệu at-rest | app_01 | Keystore AES-GCM | MEDIUM | `flutter_secure_storage` giữ key + `cryptography`; Keystore trực tiếp cần **Platform Channel** nếu muốn key không xuất được | Không | Không | Trung bình (điểm bán privacy) | P2 |
| Lịch sử sửa chữa + chi phí | app_01 | Service events, phụ tùng, kỹ thuật viên, bảo hành sửa chữa | MEDIUM | Flutter thuần | Không | Không | Trung bình | P1 |
| Lịch bảo dưỡng theo category | app_01 | Chu kỳ 1/3/6/12 tháng, tự tính lần sau | LOW | Flutter thuần + notification | Không | Không | Trung bình | P1 |
| Nhà cung cấp dịch vụ + gọi/email | app_01 | Contact theo item, `tel:`/`mailto:` | LOW | `url_launcher` | Không | Không | Thấp | P2 |
| Danh bạ hỗ trợ chính hãng + refresh hotline | app_01 | Seed URL theo brand, scrape có kiểm soát | HIGH | `http` + parser HTML; rủi ro: website đổi cấu trúc, cần cập nhật dữ liệu theo vùng | Nên có backend/CDN JSON thay vì scrape | Website brand | Trung bình | P2 |
| CSV export/import khử trùng | app_03 | `;`, escape, header đa ngôn ngữ, UUID | LOW | `csv` + `share_plus` + `file_picker` | Không | Không | Trung bình (Premium) | P1 |
| Nhận file chia sẻ (Share → app) | app_01 | Nhận PDF/ảnh hóa đơn | MEDIUM | `receive_sharing_intent` (plugin native, cấu hình intent-filter Android) | Không | Không | Trung bình | P2 |
| Thành viên gia đình (local) | app_01 | Gán người phụ trách | LOW | Flutter thuần | Không (local); có nếu muốn sync | Không | Thấp → cao nếu thêm sync | P3 |
| Comfort View / dark mode | app_01 | Chữ lớn, vùng chạm lớn, theme | LOW | `ThemeData`, `MediaQuery.textScaler` | Không | Không | Thấp | P2 |
| Đa ngôn ngữ + tiền tệ theo locale | app_02, app_03 | 5 ngôn ngữ, chọn currency | LOW | `flutter_localizations`, `intl` | Không | Không | Thấp | P1 |
| Feedback mailto có thông tin thiết bị | app_03 | Template báo lỗi/đề xuất | LOW | `url_launcher` + `device_info_plus` + `package_info_plus` | Không | Không | Thấp | P3 |
| Analytics có opt-out | app_01 | Firebase + toggle | LOW | `firebase_analytics`, `firebase_crashlytics` | Firebase | Firebase | Gián tiếp | P2 |
| Cloud sync / chia sẻ gia đình (chưa app nào có) | — | Đồng bộ đa thiết bị | VERY HIGH | Flutter + Firebase/Supabase; cần mã hóa E2E nếu giữ định vị privacy | Có | Có | Rất cao (subscription) | P2 |

Phần cần Native Plugin hoặc Platform Channel (không phải Flutter thuần):
- ML Kit: text, barcode, document scanner.
- `local_auth`, `receive_sharing_intent`, `flutter_local_notifications` (exact alarm, boot).
- Android Keystore với key không xuất được (Platform Channel nếu `flutter_secure_storage` không đủ).
- Storage Access Framework để lưu backup.
- Billing (RevenueCat/`in_app_purchase`).

## 8. Recommended Features

Đề xuất MVP Flutter "Smart Warranty":

1. **P0 – Lõi:** CRUD item (gồm category, room, brand/model, serial, giá, ngày mua, tháng hoặc ngày hết hạn, retailer, notes) và nhiều ảnh/hóa đơn có nén. Thêm trạng thái bảo hành với ngưỡng "sắp hết" tùy chỉnh, search, filter và sort.
2. **P0 – Giữ chân:** reminder local 30/7/0 ngày (cách của app_01) và cho phép override theo item (cách của app_02).
3. **P0 – Khác biệt:** OCR hóa đơn tự điền. Chỉ điền trường trống và người dùng xác nhận (cả app_01 và app_02 làm vậy). Regex cấu hình được theo locale.
4. **P0 – Kiếm tiền:** báo cáo PDF bảo hiểm (app_02) và tổng giá trị tài sản làm tính năng Premium. Dùng RevenueCat. Giới hạn free nên rộng hơn 1 item (ví dụ 10–20) – đây là đề xuất thiết kế, không phải hành vi quan sát.
5. **P1:** backup mã hóa mật khẩu (theo thiết kế frame của app_01), CSV import/export khử trùng UUID (app_03), App Lock biometric, barcode scan.
6. **P1:** lịch sử sửa chữa và lịch bảo dưỡng (app_01) để mở rộng từ "warranty tracker" thành "home asset passport".
7. **P2:** document scanner, nhận file chia sẻ, danh bạ hỗ trợ brand (nên lấy từ JSON trên backend thay vì scrape), cloud sync gia đình (subscription).

## 9. Technical References

| App | Thành phần | Class / Method / Resource | Evidence |
|---|---|---|---|
| app_01 | Mã hóa serial | `k8.v3.j(String)`, `k8.v3.q()`, alias `asset_passport_local_aes_v1` | JADX source |
| app_01 | Tài liệu mã hóa | `c6.d` (`secure_documents`, `.hap`, `decrypted_previews`) | JADX source |
| app_01 | Backup | `b7.b` (ZIP + `manifest.json`), `r6.b.d` (encrypt), `r6.b.a` (decrypt), `r6.b.f` (cipher frame), `r6.b.h` (PBKDF2) | `ev_e2391d7c…`, `ev_2d146279…`, `ev_43ec8495…` |
| app_01 | Hotline | `o6.a` (URL seed), `p6.l0.m` (fetch), `r6.b.e` (parser) | `ev_3cb66d82…`, `ev_65dc7428…` |
| app_01 | Reminder | `p6.i0` (30/7/0), `p6.f0` (SERVICE_CYCLE), `s6.a.a` (enqueue), `ReminderWorker.c` | `ev_c49a52ed…`, `ev_dba12362…` |
| app_01 | OCR parser | `q6.t5` (regex ngày, `₹/Rs/INR`, nhãn EN/Hindi), `r6.a` (brand list) | JADX source |
| app_01 | Manifest/inventory | — | `ev_fb771e86…`, `ev_e045eaf6…` |
| app_02 | Schema SQLite | 6 bảng, 7 index, 8 `ALTER TABLE` | `analysis/apps/app_02/evidence/hermes_sql_and_ui_strings.txt` |
| app_02 | PDF bảo hiểm | HTML template + `printToFileAsync` | Hermes strings |
| app_02 | Purchases | `com.revenuecat.purchases.react.RNPurchasesModule`, `entitlement_cache` | `ev_2654bedf…` |
| app_02 | Manifest/config | `assets/app.config` (Expo SDK 57, plugins) | `ev_98462722…` |
| app_03 | Room | `D.C0021l` (schema/migration uuid), `D1.f/h/j` (DAO) | JADX source |
| app_03 | Bảo hành | `D1.d.a()` (end date), `D1.p` (status, 90 ngày) | JADX source |
| app_03 | CSV | `E1.a.a` (export), `p066x1.b.a` (escape), `E1.d.a` (import, smali), `E1.c.k` (khóa trùng) | `ev_7adee1c6…`, `ev_70be88ec…`, `ev_018114e7…` |
| app_03 | Ảnh | `F1.i0`, `p056u.e.f(Context, File)` | JADX source |
| app_03 | Feedback | `F1.C0065q` (`ACTION_SENDTO mailto:`, clipboard fallback) | JADX source |
| app_03 | Manifest/inventory | — | `ev_a36e87b9…`, `ev_bd694b14…` |

Evidence ID đầy đủ nằm ở mục "Evidence REA" của từng `REPORT.md` và trong `findings.json` (`rea_evidence`). File JSON gốc của REA ở `analysis/apps/app_0X/evidence/`.

## 10. Analysis Coverage & Limitations

| App | Manifest | Class inventory | Decompile Java | Logic nghiệp vụ | Mức độ bao phủ |
|---|---|---|---|---|---|
| app_01 | Đầy đủ (REA) | 7538/7538 | 7536 file Java (JADX) | Data, crypto, backup, reminder, OCR, network trace sâu; UI Compose suy từ chuỗi | Cao |
| app_02 | Đầy đủ (REA) | 12385/12385 | 11170 (JADX OOM) | JS Hermes **không decompile**; chỉ có SQL + chuỗi | Trung bình – thấp |
| app_03 | Đầy đủ (REA) | 2971/2971 | 3061 file | Gần như toàn bộ nghiệp vụ | Cao |

Giới hạn chung:
- Chỉ phân tích tĩnh, không quan sát runtime. Không xác minh mạng thật hay payload Firebase.
- REA MCP không dùng được trong phiên này. Đã dùng REA CLI 6.8.0 cùng engine.
- R8 obfuscation và class merge của R8 (ví dụ `k8.v3` đa vai trò) khiến tên class/method không mang nghĩa.
- Một số method chỉ có smali: `E1.d.a` (app_03), `ReminderWorker.c` (app_01).
- PairIP chưa được phân tích.
- Split APK chỉ phân loại theo tên và nội dung zip; chưa đọc manifest của từng split.
- Tính nhất quán: số tính năng, trạng thái và evidence ID trong báo cáo này khớp với `REPORT.md` và `findings.json` của từng app (kiểm tra ngày 2026-11-20).
