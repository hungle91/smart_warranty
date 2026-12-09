## Lock screen (App Lock) + privacy cover
Files: `lib/features/lock/presentation/lock_screen.dart`, `lib/features/lock/presentation/lock_gate.dart`, `lib/features/lock/presentation/lock_badge.dart`, `lib/features/lock/presentation/screen_lock_dialog.dart` (hộp thoại liên quan). Logic tham chiếu: `lib/features/lock/application/lock_controller.dart`, `lib/features/lock/data/local_auth_gateway.dart`. Mockup: `docs/design/17-app-lock.html`. Spec: `docs/UI_UX_DESIGN.md` §8.14.

Cách vào: không có route. `LockGate` bọc mọi route (`lib/app/app.dart`) và vẽ `LockScreen` chồng lên app khi `locked` (`lock_gate.dart:65-75`); `_PrivacyCover` khi app rời màn hình (`lock_gate.dart:73`, `:93-104`).

### Current UX Assessment
Màn khoá tối giản, đúng một việc: badge khiên + khoá 104dp, title `headlineSmall`, mô tả `bodyLarge` `onSurfaceVariant`, một nút “Mở khóa” 56dp có icon vân tay ở đáy (`lock_screen.dart:81-126`). Tự gọi prompt hệ thống khi app thật sự ở foreground (`lock_screen.dart:27`, `:38-51`). Back khi đang khoá thoát app thay vì lộ navigator phía sau (`lock_gate.dart:41-45`). App phía sau `Offstage` (không vẽ, không hit-test, không vào semantics) và che bằng `ExcludeSemantics` khi `covered` (`lock_gate.dart:68-71`). Việc bỏ link “Dùng mã PIN” của mockup có lý do được ghi trong spec §8.14 (`biometricOnly: false` ở `local_auth_gateway.dart:22-25` đã gồm mã máy).

Đây là một trong những màn chỉn chu nhất trong phạm vi: text scale lớn thì cuộn (`lock_screen.dart:71-75`), body giữ độ dài dòng khoảng 280dp mà không làm vỡ intrinsic height (`:63-65`, `:99-104`), bề rộng giới hạn `ReadingWidth.maxWidth` (`:69-70`).

### What Works Well
- 1 CTA duy nhất, full-width, `primaryActionStyle` (`lock_screen.dart:117-125`), khớp mockup 17 và spec.
- Badge là decorative và bị loại khỏi semantics; title có `header` + `namesRoute` (`lock_badge.dart:11`, `lock_screen.dart:89-97`).
- Privacy cover dùng cùng badge, nên chuyển cover → màn khoá không nháy hình khác (`lock_gate.dart:96-103`).
- Bàn phím được đóng khi khoá (`lock_gate.dart:55-57`), nên không còn IME nổi trên màn khoá.
- Chống double prompt: `confirm` trả `failed` nếu đang xác thực (`lock_controller.dart:70`), nên bấm “Mở khóa” liên tục không mở nhiều prompt.
- Mất khoá màn hình: tự tắt App Lock rồi giải thích bằng `showScreenLockDialog` có nút mở cài đặt bảo mật (`lock_gate.dart:58-64`, `:78-89`, `screen_lock_dialog.dart:16-33`), không nhốt chủ máy ngoài app.

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P3 | Interaction | Kết quả `unlock` bị bỏ qua (`lock_screen.dart:53-57`); mọi exception của `local_auth` ngoài `noCredentialsSet` thành `failed` im lặng (`local_auth_gateway.dart:27-33`). Nếu prompt không hiện được (ví dụ hệ thống huỷ ngay), bấm “Mở khóa” trông như không có tác dụng. (Assumption: tần suất phụ thuộc thiết bị; prompt hệ thống tự báo lỗi sinh trắc học trong đa số trường hợp.) | Hiếm gặp; người dùng có thể nghĩ app treo. |

### Recommended Improvements
KEEP — No meaningful change recommended.

Tuỳ chọn (P3, chỉ khi có báo cáo thực tế): sau khi `unlock` trả `false`, hiện một dòng `bodyMedium` `onSurfaceVariant` dưới nút (ví dụ “Chưa mở khóa. Bấm để thử lại.”) bọc `Semantics(liveRegion: true)`; xoá dòng này khi bấm lại. Hướng triển khai: biến `_lastFailed` trong `_LockScreenState` (`lock_screen.dart:21-57`), cần 1 chuỗi l10n mới.

### Proposed Visual Direction
- Layout: KEEP (khối giữa căn giữa dọc, CTA dính đáy, padding `Space.xl`/`Space.xxl`).
- Colors: KEEP (`primaryContainer` vòng tròn, khiên `primary`, khoá `onPrimary`; nền `surface`).
- Typography: KEEP (`headlineSmall`, `bodyLarge` muted).
- Components: KEEP.
- Spacing: KEEP (`Space.lg` giữa badge/title/body, `Space.xl` trên CTA).
- Icons: KEEP (`AppIcons.fingerprint` 20dp theo spec, dù prompt có thể là khuôn mặt/PIN).
- Interaction: KEEP; tuỳ chọn dòng phản hồi khi thất bại.
- Motion: KEEP (không animation; cover hiện tức thì là đúng cho mục tiêu che nội dung).

### Before → After
**Current** → Màn khoá một nút, tự gọi prompt, che hoàn toàn app, Back thoát app.
**Recommended** → Giữ nguyên. Chỉ thêm (tuỳ chọn) một dòng phản hồi live region khi lần mở khoá không thành công.

### Implementation Scope
Small (chỉ nếu làm phần tuỳ chọn) — `lib/features/lock/presentation/lock_screen.dart`, `lib/app/l10n/app_*.arb`.
