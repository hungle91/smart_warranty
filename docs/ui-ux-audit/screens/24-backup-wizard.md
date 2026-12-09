## Backup wizard (Sao lưu, 3 bước)
Files: `lib/features/backup/presentation/backup_wizard_page.dart`, `lib/features/backup/presentation/backup_widgets.dart` (`WarningCard`, `NoteCard`), `lib/core/widgets/step_progress.dart`, `lib/core/widgets/form_widgets.dart` (`PrimaryBar`, `LabeledField`, `boxDecoration`). Logic tham chiếu: `lib/features/backup/application/backup_wizard_controller.dart`. Mockups: `docs/design/13-backup-step1.html`, `13b-backup-step1-free.html`, `14-backup-step2.html`, `15-backup-step3.html`. Spec: `docs/UI_UX_DESIGN.md` §8.11.

Route: `/backup` (`lib/app/router.dart:79-82`), vào từ Settings (`settings_page.dart:211`) và banner nhắc sao lưu (`backup_reminder_banner.dart:44`).

### Current UX Assessment
Wizard làm tốt phần khó: 3 bước có `StepProgress` (`backup_wizard_page.dart:152-156`), nút điều hướng ở `PrimaryBar` docked đúng spec (“Hủy | Tiếp tục”, “Quay lại | Tiếp tục”, “Chia sẻ | Xong”, `:57-116`), Back hệ thống lùi bước, và khi đang chạy thì hỏi xác nhận dừng (`:128-141`, `:27-48`). Mọi phase của bước 3 đều có màn riêng: đang tạo (progress xác định + đếm), đang chọn nơi lưu, chưa lưu, lỗi (phân biệt đầy bộ nhớ), xong (`:550-597`). Bước mật khẩu đủ yêu cầu spec: hiện/ẩn, đo độ mạnh có chữ, ô xác nhận, checkbox bắt buộc, liệt kê điều còn thiếu khi Continue bị disable (`:390-473`).

Vấn đề còn lại chủ yếu ở mức polish: hoàn tất một tác vụ dài không được announce, password manager chưa được hỗ trợ trọn vẹn, danh sách “còn thiếu” là chữ trần, vài số rời, nút “Thử lại” đặt sai kỳ vọng.

### What Works Well
- Escape route ở mọi phase: Hủy (bước 1), Quay lại (bước 2), Hủy có xác nhận khi đang chạy (`backup_wizard_page.dart:107-113`), “Rời đi” khi chưa lưu (`:92-99`); AppBar back đi qua `PopScope` nên cũng được bảo vệ.
- Hộp thoại dừng nói rõ hậu quả (“Tệp dở dang sẽ bị xoá”, `app_en.arb:1263-1266`).
- Text scale lớn: thẻ thống kê chuyển 1 cột từ 130% (`backup_wizard_page.dart:305-321`); `PrimaryBar` xếp dọc 2 nút (`form_widgets.dart:429-446`).
- Số liệu dùng `FontFeature.tabularFigures()` (`backup_wizard_page.dart:21`, `:338-340`, `:592`).
- Độ mạnh mật khẩu có cả thanh và chữ, thanh bị loại khỏi semantics để không đọc trùng (`backup_wizard_page.dart:507-533`); màu lấy từ `StatusColors` thay vì hex.
- Bản Free: cảnh báo hổ phách + “Xem Premium” cam ngay trong khối, vẫn tiếp tục được (`backup_wizard_page.dart:276-294`), đúng spec §8.11; mua xong thì làm mới wizard (`:290`).
- Success state rõ: vòng 88dp `StatusColors.active` + check, title `headlineSmall` theo số đồ, thẻ tệp (tên + tóm tắt), cảnh báo nếu bỏ qua trường/tệp (`backup_wizard_page.dart:625-711`).
- Mật khẩu: `enableSuggestions: false`, `autocorrect: false`, `autofillHints: newPassword`, paste mặc định vẫn bật (`backup_wizard_page.dart:404-411`, `:435-442`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Accessibility | Từ “đang tạo” sang “xong” không có announcement. `StepProgress` chỉ live khi có `onStep` (`step_progress.dart:82-84`), ở đây không truyền `onStep` (`backup_wizard_page.dart:152-156`); stage vẫn là `save` nên label không đổi. Title xong (`:638-642`) không có `liveRegion`/`header`. Repo đã có tiền lệ `SemanticsService.sendAnnouncement` (`lib/features/items/presentation/item_form_page.dart:465`). | Tác vụ kéo dài vài phút; người dùng TalkBack không biết đã xong hay lỗi nếu không vuốt lại từ đầu. Cũng không có announcement khi chuyển bước 1 → 2 → 3. |
| P2 | Interaction | Hai ô mật khẩu không nằm trong `AutofillGroup` (`backup_wizard_page.dart:401-447`; không có `AutofillGroup` nào trong `lib/`). Spec §8.11 yêu cầu “cho phép password manager”. (Assumption: Android Autofill thường cần nhóm + commit context để đề nghị lưu mật khẩu mới; cần thử trên máy.) | Mật khẩu không khôi phục được (cảnh báo `:395-399`); để password manager lưu là cách giảm rủi ro mất dữ liệu hiệu quả nhất. |
| P2 | Visual | Danh sách điều còn thiếu là chữ trần `bodyMedium` muted, không icon, chỉ hiện mục còn thiếu (`backup_wizard_page.dart:456-471`). | Người dùng không thấy tiến độ (mục đã xong biến mất thay vì được tích); khó quét nhanh lý do nút Continue bị disable. |
| P3 | Interaction | Phase lỗi chỉ có một nút “Thử lại” và nút này gọi `controller.back` (`backup_wizard_page.dart:100-105`), tức quay lại bước mật khẩu (`backup_wizard_controller.dart:181-191`), không chạy lại. Không có nút phụ “Rời đi” như phase chưa lưu (`backup_wizard_page.dart:92-99`). | Nhãn và kết quả lệch nhau; muốn thoát phải dùng Back. |
| P3 | Interaction | Ô mật khẩu đầu không đặt `textInputAction: TextInputAction.next` (`backup_wizard_page.dart:404-411`). | Phím Enter đóng bàn phím thay vì nhảy sang ô xác nhận. |
| P3 | Purpose/UX | `NoteCard(backupDoneTip)` (“giữ tệp ở nơi khác điện thoại”) xuất hiện cả ở bước 1 (`backup_wizard_page.dart:298`) và màn xong (`:709`). Mockup 13 bước 1 chỉ có ghi chú mã hoá. | Lặp; giảm sức nặng của gợi ý ở đúng lúc cần (sau khi có tệp). |
| P3 | Visual | Số rời ngoài token: padding thẻ thống kê `20` (`backup_wizard_page.dart:202`), `vertical: 14` (`:669`, `backup_widgets.dart:101`), radius `3` của thanh độ mạnh (`backup_wizard_page.dart:522`, cũng `step_progress.dart:38`), icon đồng hồ `size: 18` (`backup_wizard_page.dart:223`). | Nhỏ; khó bảo trì. |
| P3 | Visual | Hộp thoại dừng: “Tiếp tục” và “Dừng” đều là `TextButton` (`backup_wizard_page.dart:34-43`), trong khi `confirmDiscard` dùng `FilledButton` cho lựa chọn an toàn (`lib/core/widgets/discard_dialog.dart:15-22`) và `KeyResetDialog` dùng `FilledButton` màu `error` cho lựa chọn phá huỷ (`key_reset_dialog.dart:75-80`). | Ba kiểu hộp thoại xác nhận khác nhau; lựa chọn mặc định không nổi bật. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Announce đổi bước và kết quả cuối. | Tác vụ dài cần feedback không phụ thuộc thị giác. | (a) Cho `StepProgress` thêm tham số `announce` (hoặc bật `liveRegion` cả khi không có `onStep`, `step_progress.dart:84`). (b) Bọc title xong (`backup_wizard_page.dart:638`) và `WarningCard` lỗi (`:565-569`) bằng `Semantics(liveRegion: true, header: true)`, hoặc `SemanticsService.sendAnnouncement` khi `phase` đổi sang `done`/`failed`/`notSaved`. |
| P2 | Bọc 2 ô mật khẩu trong `AutofillGroup`, commit khi rời bước. | Cho password manager đề nghị/lưu mật khẩu mới, đúng spec §8.11. | `AutofillGroup(child: Column(...))` quanh `backup_wizard_page.dart:401-447`; gọi `TextInput.finishAutofillContext()` khi `controller.next` từ bước mật khẩu (hoặc để `onDisposeAction: AutofillContextAction.commit` mặc định khi bước bị gỡ). Thử trên máy có Google Password Manager. |
| P2 | Danh sách yêu cầu dạng checklist có icon. | Thấy tiến độ, quét nhanh. | Thay `:456-471` bằng 3 dòng cố định: `Icon(met ? AppIcons.checkCircle : AppIcons.circle, size: 20, color: met ? status.active.fg : scheme.onSurfaceVariant)` + text `bodyMedium`; `MergeSemantics` mỗi dòng, thêm trạng thái vào label (đạt/chưa đạt). Thêm `AppIcons.circle` nếu chưa có (copy codepoint Phosphor). |
| P3 | Phase lỗi: nhãn khớp hành động + lối thoát phụ. | Kỳ vọng đúng. | `backup_wizard_page.dart:100-105`: thêm `secondaryLabel: l.backupLeave, onSecondary: () => context.pop()`; đổi nhãn thành “Quay lại” (`l.backupBack`) hoặc cho controller chạy lại `_start()` nếu muốn giữ “Thử lại” (quyết định của user). |
| P3 | `textInputAction: TextInputAction.next` cho ô đầu, `done` cho ô xác nhận. | Luồng bàn phím liền mạch. | `backup_wizard_page.dart:404`, `:435`. |
| P3 | Bỏ `NoteCard(backupDoneTip)` ở bước 1. | Gợi ý đúng lúc. | Xoá `backup_wizard_page.dart:297-298`. |
| P3 | Thay số rời bằng token. | Lưới 4dp + `Space`/`Radii`. | `20` thành `Space.lg` hoặc `Space.xl` (`:202`); `14` thành `Space.md` hoặc `Space.lg` (`:669`, `backup_widgets.dart:101`); radius `3` thành `Radii.full` (`:522`, `step_progress.dart:38`); icon `18` thành `20` (`:223`). |
| P3 | Thống nhất hộp thoại xác nhận. | Một pattern cho mọi xác nhận phá huỷ. | `_confirmStop` (`:31-44`): “Tiếp tục” dùng `FilledButton`, “Dừng” giữ `TextButton`, khớp `confirmDiscard`. Ghi vào consistency audit để chốt một pattern chung. |

### Proposed Visual Direction
- Layout: KEEP (AppBar + `StepProgress` + nội dung `ListView` + `PrimaryBar` docked).
- Colors: KEEP (caution hổ phách `StatusColors.expiringSoon`, note `primaryContainer`, success `StatusColors.active`, cam chỉ ở nút Premium bản Free).
- Typography: KEEP (`titleLarge` heading bước, `headlineSmall` số liệu/success, `bodyMedium` muted).
- Components: checklist yêu cầu có icon; `AutofillGroup`; hộp thoại xác nhận theo pattern chung.
- Spacing: token hoá `20`/`14`/`3`/`18`.
- Icons: thêm `circle`/`checkCircle` cho checklist.
- Interaction: announce bước + kết quả; phase lỗi có lối thoát phụ.
- Motion: KEEP (chuyển bước tức thì, progress tuyến tính).

### Before → After
**Current** → Backup chạy xong im lặng với TalkBack; password manager có thể không đề nghị lưu; “còn thiếu” là 3 dòng chữ biến mất dần; lỗi chỉ có “Thử lại” mà thực ra quay lại bước 2.
**Recommended** → Mỗi bước và kết quả được đọc lên; 2 ô mật khẩu trong `AutofillGroup`; checklist có icon tích dần; phase lỗi có “Quay lại” + “Rời đi”.

### Implementation Scope
Small → Medium — `lib/features/backup/presentation/backup_wizard_page.dart`, `lib/features/backup/presentation/backup_widgets.dart` (padding), `lib/core/widgets/step_progress.dart` (live region), `lib/app/theme/phosphor_icons.dart` (nếu thêm icon).
