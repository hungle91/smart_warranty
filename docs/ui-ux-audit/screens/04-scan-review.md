## Scan review (Kiểm tra thông tin OCR, route `/item/scan-review`)
Files: `lib/features/scan/presentation/scan_review_page.dart`; dùng chung `lib/core/widgets/form_widgets.dart` (`LabeledField`, `DateField`, `MoneyField`, `PrimaryBar`), `lib/core/widgets/discard_dialog.dart`, `lib/features/items/presentation/item_saved.dart`, `lib/features/scan/presentation/capture_source.dart` (chụp lại). Vào từ Quick Add (`quick_add_sheet.dart:117`). Mockup: `docs/design/05-ocr-review.html`; spec `docs/UI_UX_DESIGN.md` §8.4.

### Current UX Assessment
Màn làm đúng các phần khó của OCR review. Lúc đang đọc: ảnh mờ + "Đang đọc hoá đơn…" + skeleton 5 dòng, khớp §8.4 bước 2 (`scan_review_page.dart:573-606, 646-669`). Trường đọc được có nền `primaryContainer` + icon sparkle + chữ "Từ hoá đơn" (icon + text, không chỉ màu; `:504-531`). Trường đã có giá trị thì hiện "Hoá đơn ghi: … [Dùng]" (`:536-544`). Lỗi validate cuộn tới trường và có announcement (`:180-198`). Khi không đọc được gì thì có Chụp lại / Nhập tay (`:292-299`). Thanh đáy docked có Lưu + Thêm chi tiết, xếp dọc từ 130% (`form_widgets.dart:424-447`). Phần cần cải thiện chủ yếu là **nhất quán và phản hồi**: nhãn "Bảo hành" dùng role khác các nhãn trường, chip 12/24/36 thiếu đơn vị trong semantics, không có xem trước ngày hết hạn (form chính có), trường "tìm thấy" thụt lề lệch so với trường thường, và không có announcement khi OCR đọc xong.

### What Works Well
- Trạng thái đọc rõ, skeleton được loại khỏi semantics (`scan_review_page.dart:652`); thanh đáy ẩn khi đang đọc hoặc khi không đọc được gì, nên không thể lưu nửa chừng (`:272-281`).
- Highlight "Từ hoá đơn" tự tắt khi người dùng sửa giá trị (`found` so sánh với giá trị hiện tại, `:324`).
- Mọi lối rời màn đều hỏi trước khi bỏ ảnh đã chụp (`PopScope` + `confirmDiscard`, `:149-158, 242-248`).
- Chạm ảnh mở xem toàn màn có pinch zoom tới 5× (`:610-636`), semantics là nút có nhãn (`:607-609`).
- Lưu có haptic và chuyển trang qua `finishItemSave` (`item_saved.dart:31, 50-57`). Lỗi lưu, lỗi chụp lại và lỗi stage đều báo bằng SnackBar (`:130, 200, 231`).
- Giá được format lại khi rời ô (`:207-217`); chip bảo hành có haptic nhẹ (`:396`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Visual | Nhãn "Bảo hành" dùng `textTheme.titleSmall` (`scan_review_page.dart:385`). Role này không có trong `typography.dart:6-57` nên rơi về M3 default 14/500 `onSurface`. Mọi nhãn trường khác qua `LabeledField` là `labelLarge` 14/600 `onSurfaceVariant` (`form_widgets.dart:105-107`). | Cùng một form có hai kiểu nhãn; "Bảo hành" trông như heading section dù chỉ là một trường. |
| P2 | Accessibility | Chip bảo hành chỉ có chữ "12" / "24" / "36" (`scan_review_page.dart:391-394`); đơn vị "tháng" là một `Text` riêng đứng sau (`:406`). TalkBack đọc "12, đã chọn" mà không có đơn vị. | Người dùng TalkBack không biết 12 là tháng hay năm. |
| P2 | Purpose/UX | Chọn 12/24/36 tháng không hiện ngày hết hạn. Form chính có dòng "Hết hạn: {date}" với icon `shieldCheck` (`lib/features/items/presentation/item_form_page.dart:756-768`), mockup 05 cũng có ("Expires Nov 12, 2028"). | Thiếu xác nhận cho đúng con số người dùng quan tâm nhất. Không nhất quán với form. |
| P2 | Layout | Trường "tìm thấy" được bọc padding `Space.sm` (8dp) trên nền `primaryContainer`; trường không tìm thấy có padding 0 (`scan_review_page.dart:504-510`). Mép trái và phải của các ô nhập vì thế lệch nhau 8dp giữa các dòng. | Cột form răng cưa, khó dò bằng mắt. |
| P2 | Accessibility | Khi OCR đọc xong (chuyển từ `reading` sang có kết quả hoặc `empty`), không có announcement. `ref.listen(scanReviewProvider)` chỉ xử lý lỗi (`scan_review_page.dart:228-235`). | Người dùng TalkBack không biết màn đã sẵn sàng hay đã thất bại. |
| P2 | Purpose/UX | Màn luôn hiện đủ 9 trường, kể cả 5 trường tuỳ chọn trống (brand, model, số HĐ, serial, nơi mua; `scan_review_page.dart:446-479`). | Màn "xem lại nhanh" thành một form dài, đi ngược progressive disclosure, dù đã có "Thêm chi tiết". Spec §8.4 lại vẽ "Số HĐ — (chạm để nhập)", nên đây là đề xuất cho user quyết. |
| P3 | Layout | Ảnh hoá đơn cao cố định 180dp, `BoxFit.cover` (`scan_review_page.dart:567-572, 639`). Hoá đơn dài bị cắt lấy dải giữa; cộng AppBar và padding, trường đầu tiên bắt đầu khoảng 270dp từ đỉnh. Mockup dùng thumbnail 72×96 đặt cạnh dòng "Đã tìm thấy N thông tin". | Tốn chiều dọc mà ảnh vẫn không đọc được nếu không zoom. |
| P3 | Visual | Nút đóng của dialog xem ảnh toàn màn đặt `top: Space.sm` và không có `SafeArea` (`scan_review_page.dart:624-631`). Assumption: Android edge-to-edge (targetSdk 35) làm nút nằm dưới status bar. Cùng chức năng còn có một viewer khác ở `lib/features/attachments/presentation/attachment_pages.dart:118`. | Nút đóng sát hoặc đè status bar; hai cách xem ảnh khác nhau trong app. |
| P3 | Visual | Hint ô trống là "—  (chạm để nhập)" (`app_vi.arb` `scanTapToEnter`, dùng tại `scan_review_page.dart:354`): có gạch ngang, 2 dấu cách và ngoặc, mang kiểu trình bày của wireframe. | Chữ hint rườm; ô đã là TextField nên "chạm để nhập" thừa. |
| P3 | Visual | Trạng thái "không đọc được" chỉ có một đoạn `bodyLarge` và 2 nút (`scan_review_page.dart:292-299`), không có icon. Các empty/error state khác dùng `EmptyState` có icon tròn (`lib/core/widgets/empty_state.dart:26-40`). | Thiếu nhất quán nhẹ. Ảnh hoá đơn phía trên đã cho ngữ cảnh nên ít hại. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Bọc nhóm chip bảo hành trong `LabeledField(label: l.sectionWarranty, mergeSemantics: false, …)` thay cho `Text(… titleSmall)`. | Một kiểu nhãn cho mọi trường (labelLarge 14/600 `onSurfaceVariant`), dùng role đã định nghĩa. | `scan_review_page.dart:385-408`. |
| P2 | Nhãn chip dùng chuỗi có đơn vị `l.unitMonths(n)` ("12 tháng") và bỏ `Text(l.monthsSuffix)`. Nếu chip quá rộng ở 360dp/200% thì `Wrap` tự xuống dòng (đã là `Wrap`). | TalkBack đọc đủ đơn vị; khớp mockup ("12 months"). | `scan_review_page.dart:393, 406`. `unitMonths` đã có (`app_vi.arb:219`, dùng ở `remaining_text.dart:17`). |
| P2 | Dưới chip, hiện dòng xem trước "Hết hạn: {date}" (icon `shieldCheck` 16 + `labelLarge`, màu như form), chỉ khi có ngày mua và số tháng. | Phản hồi tức thì; nhất quán với form chính. | Dùng lại logic `showPreview`/`end`/`expiryColor` của `item_form_page.dart:756-768`, nên tách thành widget dùng chung (ví dụ `WarrantyEndPreview` trong `lib/features/items/presentation/`) rồi gọi ở `scan_review_page.dart:408`. |
| P2 | Giữ padding `Space.sm` cho **mọi** `_FieldRow` (nền trong suốt khi không tìm thấy), hoặc bỏ padding và đánh dấu "tìm thấy" bằng nền + nhãn mà không thụt lề. | Thẳng cột form. | `scan_review_page.dart:509-510`: `padding: const EdgeInsets.all(Space.sm)` cố định. |
| P2 | Khi `phase` rời `reading`, gửi `SemanticsService.sendAnnouncement` với `l.scanFoundCount(n)` hoặc `l.scanNothingRead`. | TalkBack biết kết quả mà không phải dò màn. | Trong `ref.listen(scanReviewProvider(args), …)` sẵn có ở `scan_review_page.dart:228-235`, so `prev?.phase == ScanPhase.reading && next.phase != ScanPhase.reading`. |
| P2 | (User quyết) Chỉ hiện trường tìm thấy + Tên + Bảo hành + Ngày mua + Giá. Gom các trường tuỳ chọn còn trống vào một `CollapsibleSection` "Thông tin khác (N)" (widget đã có, `form_widgets.dart:496`), đóng mặc định. | Rút ngắn màn review, giữ đường nhập nhanh. | `scan_review_page.dart:446-479`. Lưu ý `revealField` cần trường đã build (`:251`): `CollapsibleSection` phải mở khi trường bên trong có lỗi. |
| P3 | Ảnh hoá đơn: thumbnail khoảng 72×96 (proposed, theo mockup 05) đặt cạnh "Đã tìm thấy N thông tin", chạm để zoom như hiện tại. | Đưa trường lên cao khoảng 100dp; ảnh dọc không bị crop vô nghĩa. | `scan_review_page.dart:257-264, 372-375, 637-640` (`Row` + `SizedBox(72, 96)`). |
| P3 | Bọc nút đóng trong `SafeArea`, hoặc dùng lại viewer của `attachment_pages.dart`. | Không đè status bar; một kiểu xem ảnh. | `scan_review_page.dart:615-635`. |
| P3 | Sửa hint thành "Chạm để nhập" (hoặc bỏ hint). | Gọn, đúng mockup. | `lib/app/l10n/app_*.arb` `scanTapToEnter`. |
| P3 | Thêm icon `AppIcons.receipt`/`warningCircle` 24dp trước câu "Không đọc được…", hoặc đặt câu trong `NoteCard`-style banner. | Nhất quán với các state khác. | `scan_review_page.dart:292-299`. |

### Proposed Visual Direction
- **Layout**: thumbnail + tóm tắt "Đã tìm thấy N" ở đầu; cột trường thẳng hàng; trường tuỳ chọn trống được gom lại (nếu user đồng ý); `PrimaryBar` docked (giữ).
- **Colors**: `primaryContainer` cho trường từ hoá đơn (giữ); màu dòng xem trước hết hạn giống form.
- **Typography**: nhãn trường `labelLarge`/`onSurfaceVariant` (kể cả "Bảo hành"); "Từ hoá đơn" `labelLarge` (giữ); "Đã tìm thấy N" `bodyMedium` (có thể lên `titleMedium` nếu đặt cạnh thumbnail như mockup).
- **Components**: `LabeledField`, `ChoiceChip` có đơn vị, `CollapsibleSection`, `PrimaryBar` (đều có sẵn).
- **Spacing**: `Space.md` giữa trường (giữ), `Space.sm` padding đồng nhất cho `_FieldRow`.
- **Icons**: `sparkle` cho "Từ hoá đơn" (giữ), `shieldCheck` cho xem trước hết hạn.
- **Interaction**: announcement khi đọc xong; "Dùng" cho giá trị hoá đơn (giữ).
- **Motion**: giữ blur + spinner lúc đọc; không thêm animation.

### Before → After
**Current** → Ảnh 180dp crop; "Bảo hành" là heading 14/500 khác các nhãn khác; chip "12 · 24 · 36" + chữ "tháng" rời, chọn xong không thấy ngày hết hạn; trường tìm thấy thụt vào 8dp so với trường trống; 9 trường luôn hiện; TalkBack không được báo khi đọc xong.
**Recommended** → Thumbnail cạnh "Đã tìm thấy 4 thông tin"; nhãn "Bảo hành" cùng kiểu các trường; chip "12 tháng · 24 tháng · 36 tháng" kèm "Hết hạn: 12/11/2028"; cột trường thẳng; trường trống tuỳ chọn gom vào "Thông tin khác" (nếu chọn); TalkBack nghe "Đã tìm thấy 4 thông tin".

### Implementation Scope
Small–Medium — `lib/features/scan/presentation/scan_review_page.dart` (nhãn, chip, preview, padding, announcement, thumbnail, SafeArea, collapsible), `lib/features/items/presentation/item_form_page.dart` (tách preview hết hạn thành widget dùng chung), `lib/app/l10n/app_*.arb` (`scanTapToEnter`). Không đổi controller hay logic OCR.
