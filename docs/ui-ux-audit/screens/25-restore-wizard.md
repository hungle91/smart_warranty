## Restore wizard (Khôi phục, 4 bước)
Files: `lib/features/backup/presentation/restore_wizard_page.dart`, `lib/features/backup/presentation/backup_widgets.dart` (`WarningCard`), `lib/core/widgets/step_progress.dart`, `lib/core/widgets/form_widgets.dart` (`LabeledField`, `boxDecoration`). Logic tham chiếu: `lib/features/backup/application/restore_wizard_controller.dart`. Luồng phục hồi liên quan (chỉ để hiểu ngữ cảnh): `lib/features/backup/presentation/key_reset_banner.dart`, `lib/features/settings/presentation/key_reset_dialog.dart`. Không có mockup riêng; spec: `docs/UI_UX_DESIGN.md` §8.11 (phần “Khôi phục”).

Route: `/restore` (`lib/app/router.dart:83-86`), được phép trước khi xong onboarding (`router.dart:68-70`). Điểm vào: onboarding (`onboarding_page.dart:130`), Home empty state (`home_empty_state.dart:55`), Settings (`settings_page.dart:218`), banner sau reset khoá (`key_reset_banner.dart:44-47`), tự mở khi khởi động mới sau reset (`lib/bootstrap.dart:262-265`).

### Current UX Assessment
Luồng đúng spec: Chọn tệp → Mật khẩu → Xem trước (đồ mới / đã có / thiếu ảnh, tuỳ chọn cập nhật) → Đang khôi phục → Kết quả. Lỗi được phân loại tốt (không phải tệp backup, phiên bản mới hơn, hỏng, sai mật khẩu, đầy bộ nhớ) và luôn trấn an “dữ liệu chưa bị thay đổi” (`restore_wizard_page.dart:69-75`, `app_en.arb:1072`, `:1378`). Sai mật khẩu hiện dưới ô (`:167-171`), đúng spec. Kết quả lỗi có hành động phục hồi phù hợp (Thử lại / Chọn tệp khác / Đóng, `:333-357`). Back lùi bước khi an toàn (`:25-28`, `:36-45`); khôi phục từ onboarding thì xong về Home (`:22-23`, `:379-380`).

Nhưng về UI, restore kém chỉn chu rõ rệt so với backup wizard cùng feature: nút hành động nằm trong body thay vì `PrimaryBar` docked, không có heading cho từng bước, nhiều `Text` không style, success state khác hẳn backup, nút “Mở” nhỏ hơn chuẩn, và bước đang chạy chặn Back mà không giải thích.

### What Works Well
- Phân loại lỗi tệp và lối ra tương ứng (`restore_wizard_page.dart:69-75`, `:322-357`); spec “không tiết lộ lý do kỹ thuật khác” được tôn trọng.
- Ô mật khẩu: hiện/ẩn có tooltip, `autofillHints: password` (password manager điền được), `onSubmitted` mở luôn, paste mặc định bật (`restore_wizard_page.dart:148-172`).
- Màn xem trước là bước xác nhận thực chất trước khi ghi: đếm rõ, note của dòng “đã có” đổi theo switch (“giữ” / “cập nhật”) nên switch có feedback tức thì (`restore_wizard_page.dart:210-217`, `:235-240`).
- `_CountRow` dùng `MergeSemantics`, đọc “Đồ mới, 18” thành một câu (`restore_wizard_page.dart:266-274`).
- Progress xác định + đếm “x / y” khi biết tổng (`restore_wizard_page.dart:291-302`).
- Sau khôi phục từ onboarding, Back và nút Xong đều về `/` thay vì quay lại onboarding (`restore_wizard_page.dart:37-41`, `:379-380`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P1 | Layout | Mọi CTA của wizard nằm cuối nội dung `ListView` (`restore_wizard_page.dart:98-102`, `:175-185`, `:242-246`, `:334-357`, `:377-382`), trong khi backup wizard và spec §8.11 dùng `PrimaryBar` docked (`backup_wizard_page.dart:57-116`, `:165`). Ở màn xem trước có 3 dòng đếm + 1-3 dòng ghi chú + switch, với text scale 200% nút “Khôi phục” bị đẩy khỏi màn hình đầu. Không có nút Quay lại/Hủy hiển thị nào, chỉ có AppBar back. | Hai wizard cạnh nhau trong cùng feature hành xử khác nhau; CTA chính của tác vụ quan trọng nhất (đổi máy) phải cuộn mới thấy; lối thoát không hiển thị rõ. |
| P2 | Visual | Không có heading cho từng bước: bước chọn tệp mở đầu bằng `Text(l.restoreChoosePrompt)` không style (`restore_wizard_page.dart:96`), bước mật khẩu `Text(l.restorePasswordPrompt(...))` (`:143`), bước xem trước vào thẳng danh sách (`:205`). Backup có heading `titleLarge` cho mỗi bước (`backup_wizard_page.dart:197`, `:393`). | Hierarchy phẳng; người dùng mất định hướng “mình đang làm gì” ngoài dòng nhỏ của `StepProgress`. |
| P2 | Visual | Success state lệch backup: icon `checkCircle` 64dp màu `primary` (`restore_wizard_page.dart:363`), title `titleLarge` (`:365-369`), các dòng chi tiết là `Text` không style, không khoảng cách, không `textAlign` (`:370-375`, nên dòng dài xuống hàng căn trái giữa một cột căn giữa). Backup dùng vòng 88dp `StatusColors.active` + title `headlineSmall` + `WarningCard` cho phần bị bỏ qua (`backup_wizard_page.dart:629-662`). | Kết quả của một tác vụ lớn trông sơ sài; thông tin “bỏ qua / hỏng N” (cần chú ý) lẫn với thông tin trung tính. |
| P2 | Interaction | Bước đang khôi phục: `canPop` false (`restore_wizard_page.dart:37`) nhưng AppBar vẫn hiện nút back (`:47`) và `onPopInvokedWithResult` không làm gì với stage `working` (`:38-44`). Không có dòng nào nói “đừng đóng app”. | Bấm back không có phản hồi, trông như app treo; người dùng có thể vuốt tắt app giữa chừng. |
| P2 | Accessibility | Nút “Mở” khi đang mở tệp chỉ có spinner 20dp không `semanticsLabel` (`restore_wizard_page.dart:179-183`). Paywall đã làm đúng (`paywall_page.dart:461-466`). | TalkBack đọc một nút không tên, bị disable, trong lúc giải mã có thể mất vài giây. |
| P2 | Accessibility | Không có announcement khi khôi phục xong hoặc lỗi: `StepProgress` bị gỡ ở stage `done` (`restore_wizard_page.dart:34`, `:51-54`), title kết quả (`:365-369`) và `WarningCard` lỗi (`:325-331`) không có `liveRegion`. | Giống backup: tác vụ dài kết thúc im lặng với TalkBack. |
| P2 | Visual | Nút “Mở” không dùng `primaryActionStyle` (`restore_wizard_page.dart:175-185`), nên cao 48dp / radius 12 trong khi mọi CTA khác của wizard cao 56dp / radius 16 (`:99`, `:243`, `:335`). | Lệch kích thước giữa các bước của cùng một wizard. |
| P3 | Visual | Ghi chú quan trọng ở màn xem trước là `Text` trần (`restore_wizard_page.dart:223-233`): “N mục hỏng”, “bản sao lưu không gồm ảnh và hóa đơn”, “chỉ có ảnh thu nhỏ”. | Thông tin spec yêu cầu “ghi rõ” (§8.11) có độ nổi thấp. |
| P3 | Visual | Dòng “Ảnh bị thiếu” luôn có icon `warning` trung tính kể cả khi số là 0 (`restore_wizard_page.dart:218-222`), icon không đổi màu khi có thiếu thật. | Gây lo không cần thiết khi 0; không nổi bật khi > 0. |
| P3 | Visual | Ghi chú “Lần khôi phục trước chưa xong, dữ liệu chưa bị thay đổi” dùng tone `error` đỏ (`restore_wizard_page.dart:135-141`). | Thông điệp trấn an mà màu báo động. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Chuyển CTA của restore sang `PrimaryBar` docked như backup. | Nhất quán trong feature; CTA luôn trong tầm ngón cái; lối thoát hiển thị. | Thêm `bottomNavigationBar: _bar(...)` vào `Scaffold` (`restore_wizard_page.dart:46`), theo mẫu `backup_wizard_page.dart:57-116`: pick “Hủy \| Chọn tệp”; password “Quay lại \| Mở” (`saving: state.opening`); preview “Quay lại \| Khôi phục”; working không có bar (hoặc chỉ một dòng ghi chú); done “Xong”; lỗi “Đóng \| Thử lại/Chọn tệp khác”. Xoá các nút inline tương ứng. |
| P2 | Heading `titleLarge` cho mỗi bước, prompt là `bodyMedium` muted bên dưới. | Hierarchy giống backup. | Thêm `Text(..., style: textTheme.titleLarge)` + `SizedBox(height: Space.sm)` trước `:96`, `:143`, `:205`. Cần 2-3 chuỗi l10n mới (hoặc tái dùng `restoreStepFile`/`restoreStepReview` nếu copy phù hợp). |
| P2 | Success/failure state dùng chung khung với backup. | Một ngôn ngữ cho kết quả. | Tách `_Done` hero (vòng 88dp `StatusColors.active.bg` + `AppIcons.check` 44dp + `headlineSmall`, `backup_wizard_page.dart:629-642`) thành widget dùng chung trong `backup_widgets.dart`; restore dùng nó ở `:361-369`. Các dòng skipped/damaged (`:372-375`) gom vào `WarningCard(tone: caution)`; dòng replaced/repaired là `bodyMedium` muted, `textAlign: TextAlign.center`, cách `Space.xs`. |
| P2 | Bước đang chạy: ẩn back, nói rõ không đóng app. | Không có hành động chết; giảm rủi ro người dùng tự ngắt. | `AppBar(automaticallyImplyLeading: state.stage != RestoreStage.working)` (`:47`); thêm `NoteCard(icon: AppIcons.info, text: ...)` dưới progress (`:304`), cần 1 chuỗi l10n. |
| P2 | `semanticsLabel` cho spinner “Mở”. | Nút có tên khi bận. | `CircularProgressIndicator(strokeWidth: 2, semanticsLabel: ...)` ở `:180-183`; nếu chuyển sang `PrimaryBar` thì sửa một chỗ trong `form_widgets.dart:401-406` (spinner của `PrimaryBar` cũng không có label), lợi cho mọi màn dùng `saving`. |
| P2 | Announce kết quả. | Feedback cho tác vụ dài. | `Semantics(liveRegion: true, header: true)` quanh title kết quả (`:365`) và `WarningCard` lỗi (`:325`), hoặc `SemanticsService.sendAnnouncement` khi stage sang `done`. |
| P2 | Nút “Mở” dùng `primaryActionStyle` (nếu chưa làm P1). | 56dp đồng nhất. | `style: primaryActionStyle` ở `:175`. |
| P3 | Ghi chú xem trước dùng `NoteCard`/`WarningCard`. | Nổi bật đúng mức. | `:223-233`: “không gồm ảnh” và “chỉ thu nhỏ” thành `NoteCard(icon: AppIcons.info)`; “N mục hỏng” thành `WarningCard(tone: caution)`. |
| P3 | Dòng “thiếu ảnh”: muted khi 0, màu caution khi > 0. | Màu theo ý nghĩa. | `_CountRow` thêm tham số `tone`; `Icon(color: count > 0 ? status.expiringSoon.fg : scheme.onSurfaceVariant)` ở `:269`. |
| P3 | Ghi chú “lần trước chưa xong” dùng tone caution. | Thông điệp trấn an. | `WarningCard(tone: WarningTone.caution, ...)` ở `:136`, giữ tone `error` cho đầy bộ nhớ. |

### Proposed Visual Direction
- Layout: giống backup: AppBar + `StepProgress` + heading bước + nội dung + `PrimaryBar` docked.
- Colors: success `StatusColors.active`; ghi chú `primaryContainer`; cảnh báo không phá huỷ `StatusColors.expiringSoon`; `errorContainer` chỉ cho lỗi thật.
- Typography: heading bước `titleLarge`; prompt `bodyMedium` `onSurfaceVariant`; số đếm `titleLarge` (giữ, `:272`); title kết quả `headlineSmall`.
- Components: `PrimaryBar`, `NoteCard`/`WarningCard`, hero kết quả dùng chung với backup.
- Spacing: theo backup (`Space.lg` giữa khối, `Space.sm` heading → prompt).
- Icons: KEEP bộ `plus`/`checkCircle`/`warning`; màu theo ý nghĩa.
- Interaction: back ẩn khi đang chạy; announce kết quả; nút có nhãn khi bận.
- Motion: KEEP.

### Before → After
**Current** → Nút nằm cuối nội dung, mỗi bước bắt đầu bằng một câu chữ thường; xong là icon 64dp + vài dòng chữ trần; back khi đang chạy không phản hồi.
**Recommended** → Wizard trông và hành xử như backup: heading mỗi bước, CTA dính đáy kèm Quay lại/Hủy, kết quả dùng hero chung + `WarningCard` cho phần bị bỏ qua, bước đang chạy giải thích và không có nút chết.

### Implementation Scope
Medium — `lib/features/backup/presentation/restore_wizard_page.dart` (bar, heading, kết quả), `lib/features/backup/presentation/backup_widgets.dart` (hero kết quả dùng chung), `lib/features/backup/presentation/backup_wizard_page.dart` (dùng hero chung), `lib/core/widgets/form_widgets.dart` (label spinner `PrimaryBar`), `lib/app/l10n/app_*.arb` (heading, ghi chú “đừng đóng app”).
