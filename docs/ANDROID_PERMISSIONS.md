# Quyền Android của bản phát hành

Nguồn: manifest đã merge của `prodRelease`
(`build/app/intermediates/merged_manifests/prodRelease/processProdReleaseManifest/AndroidManifest.xml`),
đối chiếu với `SYSTEM_DESIGN.md` mục "Manifest Android" (phần 8, cập nhật cùng lúc với tài liệu này) và NFR-08; §13 chỉ yêu cầu rà quyền của plugin mới, nên danh sách đầy đủ nằm ở đây.

Danh sách đã duyệt nằm ở `android/permissions.allowlist`. CI chạy
`dart run tool/check_manifest.dart` và thất bại khi manifest merged có quyền mới, mất quyền cũ,
hoặc `allowBackup` khác `"false"`. Khi thêm plugin native, xem quyền nó kéo vào, cân nhắc
`tools:node="remove"` trong `android/app/src/main/AndroidManifest.xml`, rồi cập nhật allowlist và tài liệu này.

## Quyền có trong thiết kế

| Quyền | Nguồn | Lý do |
|---|---|---|
| `INTERNET` | khai báo trong manifest | RevenueCat, kiểm tra hạn dùng thử, Firebase Analytics/Crashlytics khi người dùng bật |
| `ACCESS_NETWORK_STATE` | khai báo trong manifest | RevenueCat và SDK mạng |
| `POST_NOTIFICATIONS` | `flutter_local_notifications` | Nhắc hạn bảo hành (Android 13+, chỉ xin một lần qua màn mồi ngay sau khi lưu đồ đầu tiên có bảo hành) |
| `RECEIVE_BOOT_COMPLETED` | khai báo trong manifest | Lên lịch lại thông báo sau khi khởi động máy |
| `USE_BIOMETRIC` | `local_auth` | Khóa ứng dụng |
| `CAMERA` | khai báo trong manifest | Quét hóa đơn và mã vạch; chỉ xin khi bấm Quét, đi qua `CameraPermissionGate`; kèm `<uses-feature camera required="false">` |
| `com.android.vending.BILLING` | `purchases_flutter` | Mua Premium |

## Quyền do thư viện kéo vào, không có trong danh sách thiết kế

Các quyền này không xin người dùng lúc chạy (quyền "normal", tự cấp khi cài). Đã xem xét và giữ lại
vì gỡ đi làm hỏng chức năng; mục "Manifest Android" của `SYSTEM_DESIGN.md` §8 nhắc tới ba quyền đầu và trỏ về tài liệu này.

| Quyền | Nguồn | Vì sao giữ |
|---|---|---|
| `USE_FINGERPRINT` | `androidx.biometric` (qua `local_auth`) | Khóa bằng vân tay trên Android 8 và 9 (minSdk 26) |
| `VIBRATE` | `flutter_local_notifications` | Thông báo rung theo kênh |
| `WAKE_LOCK` | `androidx.work` (qua `workmanager`) | Job nền hằng ngày làm mới nhắc hạn |
| `<app id>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX | Quyền riêng của app, không cấp cho app khác |

## Đã gỡ khỏi manifest

`FOREGROUND_SERVICE` và `FOREGROUND_SERVICE_SHORT_SERVICE` (do `workmanager` thêm cho foreground worker;
job hằng ngày không phải foreground worker) bằng `tools:node="remove"`.

Firebase Analytics/Crashlytics (opt-in) kéo thêm `com.google.android.gms.permission.AD_ID`,
`ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_AD_ID` và `com.google.android.finsky.permission.BIND_GET_INSTALL_REFERRER_SERVICE`.
App không có quảng cáo nên cả bốn bị gỡ bằng `tools:node="remove"`.

## Analytics và Data safety

- Mặc định tắt: manifest đặt `firebase_analytics_collection_enabled`, `firebase_crashlytics_collection_enabled` và
  `google_analytics_adid_collection_enabled` là `false`. Firebase chỉ khởi tạo sau khi người dùng bật
  "Chia sẻ thống kê ẩn danh" (Cài đặt → Quyền riêng tư).
- Gửi khi bật: tên sự kiện cố định (`SYSTEM_DESIGN.md` §9) với tham số enum/số, báo cáo crash kèm stack trace,
  custom key `schemaVersion` và `isPremium`. Firebase tự gắn mã cài đặt ẩn danh (app instance ID), không có ad ID.
- Không bao giờ gửi: tên Đồ, serial, giá, ghi chú, ảnh, nội dung tệp. Tham số analytics không nhận chuỗi tự do.
- Khai báo Play Console (Data safety): *App activity → App interactions*, *App info and performance → Crash logs, Diagnostics*,
  *Device or other IDs → Device or other IDs* (app instance ID). Mục đích: Analytics. Thu thập tùy chọn (người dùng bật),
  không chia sẻ với bên thứ ba ngoài Google Firebase, mã hóa khi truyền.
- `android/app/google-services.json` không được commit. Thiếu file thì Gradle không áp plugin Firebase,
  `Firebase.initializeApp()` lỗi, app giữ `NoopAnalytics`.

## Không có

Không có quyền storage, location, `SYSTEM_ALERT_WINDOW` hay `SCHEDULE_EXACT_ALARM` (nhắc hạn dùng lịch inexact).

## Thuộc tính ứng dụng

`allowBackup="false"`, `fullBackupContent="false"`, `dataExtractionRules` loại trừ mọi domain,
`usesCleartextTraffic="false"`, `networkSecurityConfig` cấm cleartext.
