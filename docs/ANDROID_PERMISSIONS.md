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
| `INTERNET` | khai báo trong manifest | RevenueCat, kiểm tra hạn dùng thử; tải danh bạ Hỗ trợ hãng (`/support/v1/<COUNTRY>.json`) chỉ khi người dùng mở màn đó |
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
| `WAKE_LOCK` | `androidx.work` (qua `workmanager`) | Job nền hằng ngày làm mới nhắc hạn, và job sao lưu tự động (#283) |
| `<app id>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX | Quyền riêng của app, không cấp cho app khác |

## Đã gỡ khỏi manifest

`FOREGROUND_SERVICE` và `FOREGROUND_SERVICE_SHORT_SERVICE` (do `workmanager` thêm cho foreground worker;
job hằng ngày và job sao lưu tự động đều không phải foreground worker) bằng `tools:node="remove"`.

## Không có

Không có quyền storage, location, `SYSTEM_ALERT_WINDOW` hay `SCHEDULE_EXACT_ALARM` (nhắc hạn dùng lịch inexact).

## Thuộc tính ứng dụng

`allowBackup="false"`, `fullBackupContent="false"`, `dataExtractionRules` loại trừ mọi domain,
`usesCleartextTraffic="false"`, `networkSecurityConfig` cấm cleartext.

## Activity mở cho app khác

`ShareActivity` có `exported="true"` để nhận ảnh và PDF từ bảng chia sẻ (#273). Nó không cần quyền nào: quyền đọc từng URI do app gửi cấp và chỉ có hiệu lực khi activity còn chạy. Activity chỉ nhận `content://`, từ chối `file://`, tối đa 10 file mỗi lượt. File được chép vào `cache/shared_in` và chờ người dùng quyết định trong app, sau App Lock.

## Plugin không thêm quyền

`device_info_plus` (đọc model và phiên bản Android cho email phản hồi) không thêm quyền vào manifest merged; `android/permissions.allowlist` giữ nguyên.

`quick_actions` (lối tắt ở icon app, #282) không thêm quyền, activity hay receiver vào manifest merged (kiểm bằng `tool/check_manifest.dart` trên bản `prodRelease`). "Thêm vào lịch" mở app lịch bằng `Intent.ACTION_INSERT`: người dùng tự lưu sự kiện ở đó nên app không xin `READ_CALENDAR` / `WRITE_CALENDAR`, và không cần mục `<queries>` vì app chỉ gọi `startActivity` rồi bắt `ActivityNotFoundException`.

`packages/backup_folder` (plugin cục bộ của sao lưu tự động, #283) không khai quyền, activity hay receiver nào (kiểm bằng `tool/check_manifest.dart` trên bản `prodRelease`). Quyền đọc và ghi do người dùng cấp cho đúng một thư mục trong trình chọn của hệ thống (`ACTION_OPEN_DOCUMENT_TREE`), được giữ bằng `takePersistableUriPermission` và trả lại khi đổi thư mục, tắt tính năng hoặc xóa toàn bộ dữ liệu. App không thấy phần còn lại của bộ nhớ.
