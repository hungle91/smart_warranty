## Report export (Insurance PDF report)
Files: `lib/features/reports/presentation/report_export_page.dart`. Liên quan: `lib/features/reports/application/report_export_controller.dart` (state: `previewLoading`, `previewFailed`, `progress`, `fontProgress`), `lib/core/widgets/form_widgets.dart` (`LabeledField`, `boxDecoration`), `pro_badge.dart`, `paywall_card.dart` (`openPaywall`). Route `/reports/export` (ngoài shell), mở từ CTA ở Reports (`reports_page.dart:591`). Không có mockup riêng; so với `docs/UI_UX_DESIGN.md` §7 (Loading/Lỗi/Premium gate), §8.10 (màn tùy chọn), §13.3.

### Current UX Assessment
Một trang cuộn có `AppBar` "Insurance PDF report". Nội dung: nhãn "What to include", chip phạm vi All / Room / Category / Status kèm dropdown con khi cần, ba `SwitchListTile` (ảnh đồ, hoá đơn ở phụ lục, che serial kèm hint), ô "Owner name (optional)", nhãn "Preview of page 1" và ảnh preview tỉ lệ A4 (`report_export_page.dart:185-245`). CTA "Export & share" 56dp nằm trong `bottomNavigationBar`, có PRO khi Free (`report_export_page.dart:246-257`).

Luồng xuất bám sát spec §8.10 và §13.3:
1. Gate Premium chỉ chặn ở bước xuất. Free vẫn xem được preview; mua xong thì xuất tiếp (`report_export_page.dart:83-85`).
2. Nếu thiếu font CJK: dialog hỏi tải, nêu tên font và dung lượng (`report_export_page.dart:118-141`). Tiếp theo là dialog tiến trình % có Hủy (`report_export_page.dart:142-147,439-484`). Tải lỗi thì có dialog "Export anyway" (`report_export_page.dart:155-172`).
3. Dialog tạo PDF "Creating PDF… 12/24 items" có Hủy, chặn back (`report_export_page.dart:87-94,486-519`).
4. Share sheet hệ thống. SnackBar báo ảnh bị bỏ qua hoặc lỗi (`report_export_page.dart:95-109`).

Logic và feedback đầy đủ, nhiều trường hợp biên đã có test (`test/features/reports/report_export_page_test.dart:255-492`). Vấn đề còn lại chủ yếu là phần nhìn và semantics: nhãn section không phải heading, dropdown không có tên accessible, dialog tiến trình không có tiêu đề, SnackBar lỗi không có hành động, và CTA không dùng component chung.

### What Works Well
- Premium gate đúng tinh thần §7: Free cấu hình và xem preview thật, chỉ bị chặn khi bấm xuất. Mua xong quay lại xuất tiếp, không mất lựa chọn (`report_export_page.dart:83-86`; test `report_export_page_test.dart:335,368`).
- Dialog font minh bạch: tên font + dung lượng + "downloaded once and kept on this device" (`app_en.arb:650`). Trước khi bấm xuất, trang đã báo trước bằng một dòng ghi chú (`report_export_page.dart:234-243`). Hợp privacy-first.
- Tiến trình > 2 s có số đếm, % và Hủy như §7 (`report_export_page.dart:470-479,505-514`). Dialog tạo PDF chặn back nhưng biến back thành Hủy (`report_export_page.dart:495-499`). Có chặn bấm Xuất hai lần (`report_export_page.dart:71-79`; test `:492`).
- Preview có đủ ba trạng thái: đang tải (spinner, hoặc ảnh cũ mờ 0.4 kèm spinner khi đổi tuỳ chọn, `gaplessPlayback`), lỗi có Retry, và rỗng "No items in this scope" (`report_export_page.dart:375-412`). Khung giữ tỉ lệ A4 nên layout không nhảy (`report_export_page.dart:418`).
- CTA bị khoá khi phạm vi rỗng hoặc đang xuất (`report_export_page.dart:251`). Lý do hiện ngay trong preview ("No items in this scope").
- Lỗi đầy bộ nhớ có câu riêng (`report_export_page.dart:102-106,150-152`).
- Owner name dùng `LabeledField` + `boxDecoration`, có `maxLength` (`report_export_page.dart:215-223`). "Hide serial numbers" có hint giải thích chỉ còn 4 ký tự cuối (`report_export_page.dart:207-213`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Accessibility | Dropdown con của phạm vi không có tên accessible. Dropdown trạng thái là `DropdownButtonFormField` không `decoration.labelText` và không `LabeledField` (`report_export_page.dart:300-323`). Dropdown phòng/danh mục chỉ có `hint: "Choose…"` (`report_export_page.dart:346-359`). | TalkBack đọc "Choose…, button" hoặc "Plenty of time left, button" mà không biết đang chọn phòng, danh mục hay trạng thái. Ngữ cảnh chỉ suy ra được từ chip đứng trước. |
| P2 | Accessibility | Hai nhãn section "What to include" và "Preview of page 1" là `Text` `titleSmall` không `Semantics(header: true)` (`report_export_page.dart:188-191,225-228`). Ngoài ra `titleSmall` không được định nghĩa trong `typography.dart`, nên rơi về M3 default 14/500. | Không điều hướng được bằng heading. Nhãn section trông gần như nhãn field `labelLarge` 14/600 của Owner (`form_widgets.dart:105-107`), nên thứ bậc section > field không rõ. |
| P2 | Purpose/UX | Xuất lỗi chỉ hiện SnackBar "The PDF could not be created", không có hành động (`report_export_page.dart:101-106`, `_say` ở `:68-69`). §7 yêu cầu lỗi "Luôn có hành động (Thử lại…)". | Người dùng phải tự đoán là bấm lại CTA. SnackBar 4 s mặc định có thể bị lỡ. |
| P3 | Layout | Nhãn "What to include" chỉ đứng trên hàng chip phạm vi. Ba switch nội dung (ảnh, hoá đơn, che serial) và ô Owner nằm liền dưới mà không có nhãn nhóm, chỉ cách `Space.md`/`Space.sm` (`report_export_page.dart:193-224`). | Hai loại lựa chọn ("đồ nào" và "kèm gì") trộn trong một khối. Màn dài, quét chậm. |
| P3 | Visual | CTA dưới là `FilledButton.icon` tự dựng trong `SafeArea` + `Padding(Space.lg)` (`report_export_page.dart:246-257`), không phải `PrimaryBar` (`form_widgets.dart:360-494`). Thanh không có nền `surfaceContainer` + e2 như `PrimaryBar(docked: true)`, nên nội dung cuộn chạy sát dưới nút mà không có ranh giới (assumption: chưa render). | Lệch với thanh CTA của các màn form khác. Thiếu tách lớp khi cuộn. |
| P3 | Visual | Cùng một hành động có hai màu: CTA ở Reports là cam `secondary` + PRO đảo màu (`reports_page.dart:590-608`), CTA ở đây là teal `primary` + PRO cam (`report_export_page.dart:249-254`). Trên nút teal, pill PRO cam nằm sát nền teal (`pro_badge.dart:25-32`). | Hai màu nhấn chồng nhau trên một nút. Màu của bước "xuất" không nhất quán giữa hai màn liên tiếp. |
| P3 | Accessibility | `_FontDownloadDialog` và `_ProgressDialog` là `AlertDialog` không `title` (`report_export_page.dart:465-481,500-516`). Con số %/đếm thay đổi không được announce (không `liveRegion`, không `SemanticsService`). | TalkBack chỉ đọc tên dialog chung chung (assumption: nhãn mặc định của `AlertDialog` trên Android). Người dùng không nghe được tiến độ, chỉ biết khi share sheet mở. |
| P3 | Visual | Khi job chưa biết tổng, `_ProgressDialog` vẫn in "Creating PDF… 0/0 items" kèm thanh indeterminate (`report_export_page.dart:493-507`). | Một khoảnh khắc hiện số vô nghĩa. |
| P3 | Layout | Preview chiếm toàn bộ bề ngang với `AspectRatio(210/297)` (`report_export_page.dart:415-419`). Ở 360dp, khung cao ≈ (360 − 32) × 297/210 ≈ 464dp (measured từ padding `Space.lg`, `report_export_page.dart:186`). Trang này nằm ngoài shell nên không có `ReadingWidth` (`app_shell.dart:25`). Trên tablet/landscape, preview cao hơn màn hình. | Phải cuộn qua một khối rất cao. Trên màn rộng, preview phình quá mức đọc. |
| P3 | Visual | Hai kiểu dropdown cùng tồn tại: trang này dùng `DropdownButtonFormField` (`report_export_page.dart:303,346`), form nhắc dùng `DropdownMenu` (`reminder_form_page.dart:275`). | Hai hành vi menu khác nhau (menu nổi và menu neo) cho cùng loại lựa chọn. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Bọc mỗi dropdown con trong `LabeledField(label: …, mergeSemantics: false)` với nhãn là `l.fieldRoom` / `l.fieldCategory` / `l.reportScopeStatus` (key đã có), và giữ `hint` "Choose…". Dropdown cũng nên dùng `boxDecoration(context)` cho cùng hình ô với Owner. | Mọi control có tên. Không cần chuỗi mới. | `report_export_page.dart:300-323`, `344-360`. |
| P2 | Đổi nhãn section sang `titleMedium` (role đã định nghĩa, 16/600) bọc `Semantics(header: true)`. | Section điều hướng được bằng heading. Thứ bậc section (16/600) > nhãn field (14/600 xám) rõ ràng. | `report_export_page.dart:188-191,225-228`. |
| P2 | SnackBar lỗi xuất thêm `SnackBarAction(label: l.actionRetry, onPressed: _export)` và thời lượng 5 s như các SnackBar có hành động khác (`reminders_page.dart:45-53`). Với lỗi đầy bộ nhớ, giữ nguyên câu và không cần Retry. | Đúng §7: lỗi luôn có hành động. | `report_export_page.dart:68-69,101-106`. `actionRetry` đã có (`app_en.arb:1537`). |
| P3 | Tách thành hai nhóm có nhãn: "Phạm vi" (chip + dropdown) và "Nội dung" (ba switch + Owner). Có thể đặt mỗi nhóm trong `FormCard` như form đồ. | Quét nhanh hơn, đúng progressive disclosure. | `report_export_page.dart:185-224`. Cần 1 key ARB mới cho nhóm "Nội dung" (20 locale), hoặc dùng lại `reportScopeTitle` cho nhóm đầu và thêm một key. |
| P3 | Dùng `PrimaryBar(docked: true, label: l.reportExportAction, saving: s.progress != null, onPressed: …)`. Thêm khả năng hiện PRO vào `PrimaryBar` chỉ khi nhiều màn cần; nếu chỉ màn này cần thì giữ `FilledButton.icon` nhưng bọc bằng cùng nền `surfaceContainer` + e2. | Một kiểu thanh CTA. Có tách lớp khi cuộn. | `report_export_page.dart:246-257`. `PrimaryBar` hiện chưa có slot icon/badge (`form_widgets.dart:360-373`). |
| P3 | Thống nhất màu cho hành động xuất. Đề xuất: khi Free, cả hai CTA cam + PRO đảo màu (`ProBadge(inverted: true)`); khi Premium, cả hai teal và không PRO. Để user chốt (liên quan dòng PRO ở `11-reports.md`). | Cam chỉ xuất hiện khi hành động dẫn tới paywall, đúng design direction. Bớt hai màu nhấn chồng trên một nút. | `report_export_page.dart:249-254` (`style` theo `isFree`, `ProBadge(inverted: true)`), `reports_page.dart:590-608`. |
| P3 | Thêm `title` cho hai dialog tiến trình (ví dụ dùng `reportFontNeededTitle`/`reportExportTitle` sẵn có, hoặc key mới "Downloading font" / "Creating PDF"). Bọc dòng tiến độ trong `Semantics(liveRegion: true)`, hoặc announce ở các mốc 25/50/75%. | Dialog có tên. Người dùng TalkBack nghe tiến độ. | `report_export_page.dart:465-473,500-506`. |
| P3 | Khi `total == 0`, hiện câu không có số (ví dụ dùng `reportExportTitle` hoặc key mới "Preparing…") thay cho "0/0". | Không hiện số vô nghĩa. | `report_export_page.dart:505`. |
| P3 | Giới hạn bề ngang preview, ví dụ `ConstrainedBox(maxWidth: 320)` (proposed: khoảng 2/3 bề ngang điện thoại 480dp, đủ đọc trang 1) đặt trong `Center`. Tuỳ chọn: bọc cả `ListView` trong `ReadingWidth` (max 720) như các tab. | Bớt cuộn trên điện thoại. Không phình trên tablet. | `report_export_page.dart:185-187,413-420`; `lib/core/widgets/reading_width.dart`. |
| P3 | Chọn một kiểu dropdown cho form (đề xuất `DropdownMenu` vì đã có `expandedInsets`/filter, hoặc ngược lại) và ghi vào consistency audit. Không bắt buộc sửa riêng màn này. | Nhất quán hành vi menu. | `report_export_page.dart:303,346`; `reminder_form_page.dart:275`; `form_widgets.dart:249`; `csv_import_page.dart:296`. |

### Proposed Visual Direction
- **Layout**: `AppBar` → nhóm "Phạm vi" → nhóm "Nội dung" → "Preview" (preview giới hạn bề ngang, căn giữa) → thanh CTA dính đáy kiểu `PrimaryBar`.
- **Colors**: preview card `surfaceContainer` (KEEP). CTA teal khi Premium, cam khi Free (theo quyết định của user). Lỗi dùng màu `error` qua theme.
- **Typography**: nhãn section `titleMedium` + header semantics. Nhãn field `labelLarge` `onSurfaceVariant` (LabeledField). Ghi chú font `bodySmall` 14 (đã đúng role, `report_export_page.dart:241`).
- **Components**: `ChoiceChip` (KEEP), dropdown trong `LabeledField` + `boxDecoration`, `SwitchListTile` (KEEP), `PrimaryBar`. Dialog tiến trình có title.
- **Spacing**: `Space.xl` 24 giữa các nhóm, `Space.md` 12 trong nhóm (proposed, theo `design-tokens.md` §3.1 "khoảng giữa section 24").
- **Icons**: không cần thêm.
- **Interaction**: KEEP luồng gate → font → progress → share. SnackBar lỗi có Retry.
- **Motion**: KEEP. Preview dùng crossfade bằng opacity 0.4 khi tải lại, không có hoạt ảnh thừa.

### Before → After
**Current** → Một khối dài, nhãn section mảnh không phải heading. Dropdown con không có tên với TalkBack. Preview A4 cao khoảng 464dp. CTA teal có pill PRO cam, khác màu CTA ở Reports. Xuất lỗi chỉ có SnackBar không hành động. Dialog tiến trình không tiêu đề.
**Recommended** → Hai nhóm "Phạm vi" / "Nội dung" có heading. Dropdown có nhãn. Preview gọn ở giữa. Thanh CTA dính đáy kiểu `PrimaryBar`, màu theo trạng thái Free/Premium. Lỗi có Retry. Dialog có tiêu đề và tiến độ được đọc.

### Implementation Scope
Small–Medium. File bị ảnh hưởng: `lib/features/reports/presentation/report_export_page.dart`; tuỳ chọn `lib/core/widgets/form_widgets.dart` (slot badge cho `PrimaryBar`) và `lib/features/reports/presentation/reports_page.dart` (màu CTA). Có thể cần 1–3 key ARB mới (nhãn nhóm, tiêu đề dialog). Test: `test/features/reports/report_export_page_test.dart` (tìm theo text/type của dropdown và CTA).
