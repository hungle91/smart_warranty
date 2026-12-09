## Quick Add (bottom sheet "Thêm đồ mới")
Files: `lib/features/scan/presentation/quick_add_sheet.dart`, `capture_source.dart`, `camera_primer.dart`; dùng chung `lib/core/widgets/app_sheet.dart`, `lib/core/widgets/pro_badge.dart`. Mở từ FAB Home (`lib/features/items/presentation/home_page.dart:259`) và CTA empty state (`home_empty_state.dart:50`). Mockup: `docs/design/04-quick-add.html`; spec `docs/UI_UX_DESIGN.md` §8.3, §8.4 bước 1.

### Current UX Assessment
Sheet làm tốt việc chính: một lựa chọn được khuyên dùng nổi bật (Quét hoá đơn: nền `primaryContainer`, viền primary 2dp, icon box 48dp nền primary; `quick_add_sheet.dart:199-244`) và hai lựa chọn phụ cân nhau (`quick_add_sheet.dart:157-171`), đúng với wireframe §8.3. Từ 130% chữ, các ô xếp dọc và badge xuống dưới (`quick_add_sheet.dart:157-160, 178-180, 258-268`). Điểm yếu nằm ở **luồng sau khi chạm**: "Chọn ảnh/PDF" mở thêm một sheet chồng lên sheet; quét hoá đơn luôn đi qua một dialog mẹo, kể cả khi đã có quyền camera; khi hết lượt OCR, chọn ảnh có sẵn lặng lẽ bỏ qua OCR; và không có phản hồi "đang xử lý" sau khi chạm.

### What Works Well
- Hierarchy hành động rõ: 1 tile khuyên dùng + 2 tile phụ, viền `outline` cho tile phụ (`quick_add_sheet.dart:294-297`), tile phụ minHeight 96 (`quick_add_sheet.dart:304-305`) và `IntrinsicHeight` cân chiều cao (`quick_add_sheet.dart:162-171`).
- Lượt OCR miễn phí hiển thị như mockup (badge "Còn N lượt", màu `secondary` là điểm nhấn cam duy nhất của sheet), semantics đọc câu đầy đủ (`quick_add_sheet.dart:204-225`). Khi hết lượt thì hiện `ProBadge` + dòng giải thích, không dùng ổ khoá (`quick_add_sheet.dart:206, 257`; `pro_badge.dart:6-7`).
- Guard `_busy` chặn chạm đôi, tránh mở hai camera hoặc chồng dialog (`quick_add_sheet.dart:42-51`). Huỷ picker giữ sheet mở (`quick_add_sheet.dart:98-119`).
- Flow quyền camera đầy đủ, mỗi bước đều có lối thoát "Chọn ảnh" (`capture_source.dart:13-80`, `camera_primer.dart:17-38`). Bị chặn vĩnh viễn thì dẫn sang Cài đặt hệ thống.
- Gate OCR fail-open: lỗi bộ đếm không chặn việc quét (`quick_add_sheet.dart:53-61`).
- Khung sheet dùng chung `showAppSheet` (drag handle, title header, nút đóng, SafeArea, keyboard inset; `app_sheet.dart:14-77`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Interaction | "Chọn ảnh/PDF có sẵn" mở **sheet thứ hai chồng lên** Quick Add, chỉ có 2 dòng "Ảnh" / "PDF" (`quick_add_sheet.dart:72-96`). | Thêm một lớp modal và một bước chạm cho lựa chọn nhị phân. Hai scrim chồng nhau làm mất ngữ cảnh. |
| P2 | Purpose/UX | Khi hết lượt OCR (`_scanGate()` không phải `Allowed`), "Chọn ảnh/PDF" đưa file thẳng vào form (`/item/new?source=scan`) mà **không báo** là sẽ không tự đọc (`quick_add_sheet.dart:74, 95, 117`). Form chỉ gắn ảnh và khôi phục values, không thông báo gì (`lib/features/items/presentation/item_form_page.dart:222-232`). Tile cũng không gợi ý điều này (`quick_add_sheet.dart:134-138`). | Người dùng chờ app tự điền nhưng nhận một form trống, dễ nghĩ OCR bị lỗi. |
| P2 | Interaction | Đã có quyền camera mà mỗi lần quét vẫn hiện `AlertDialog` mẹo "Đặt hoá đơn trên nền tối" kèm 2 nút Đóng / Mở camera (`capture_source.dart:14-17`, `camera_primer.dart:18-22`), chồng lên sheet. | Thêm 1 chạm và 1 lớp modal cho luồng J1 (mục tiêu < 30 s, §8.4). Vì người dùng mở app thưa nên mẹo có ích, cái cần bàn là tần suất. (Đề xuất cho user quyết.) |
| P2 | Interaction | Không có phản hồi đang xử lý: sau khi chạm, `_once` chỉ đặt cờ `_busy` (`quick_add_sheet.dart:40-51`), tile không đổi trạng thái trong lúc chờ gate (`:63-66`) hay chờ `pickReceiptProvider` xử lý file sau khi picker đóng (`:106`). Chạm thêm bị bỏ qua mà không có tín hiệu. | Với file PDF hoặc ảnh lớn (assumption: bước xử lý mất thời gian thấy được), người dùng thấy sheet đứng yên và chạm lại vô ích. |
| P3 | Visual | Tile "Chọn ảnh/PDF" không có subtitle, tile "Nhập tay" có (`quick_add_sheet.dart:134-144`). Với `IntrinsicHeight`, tile trái có khoảng trống phía dưới. | Hai ô lệch thị giác (mockup có subtitle cho cả hai). |
| P3 | Accessibility | Dialog camera không có `title`, chỉ có `content` (`camera_primer.dart:41-51`). Các dialog khác trong phạm vi đều có title (`code_scan_page.dart:239`, `home_page.dart:352`). | TalkBack không có tiêu đề để định hướng khi dialog mở. Thiếu nhất quán. |
| P3 | Visual | Badge "Còn N lượt" có radius `Radii.sm` (`quick_add_sheet.dart:217`), trong khi `ProBadge` ở cùng vị trí dùng `Radii.full` (`pro_badge.dart:27`). | Hai trạng thái của cùng một badge đổi hình dạng. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Bỏ sheet thứ hai, cho user chọn: (a) `MenuAnchor` neo vào tile, hiện 2 mục Ảnh / PDF; hoặc (b) tách thành 2 tile nhỏ "Ảnh" và "PDF" trong hàng phụ (3 tile, xếp dọc từ 130%). | Bớt một lớp modal; lựa chọn hiện ngay tại chỗ chạm. | `quick_add_sheet.dart:72-96, 134-138`. Với (a), dùng `MenuAnchor` + `MenuItemButton` (M3, có sẵn trong Flutter); giữ `_once` và `ocr` như hiện tại. |
| P2 | Khi `left == 0`, tile "Chọn ảnh/PDF" thêm subtitle "Ảnh sẽ được đính kèm, không tự đọc" (chuỗi mới) và khi vào form thì hiện SnackBar 1 lần. | Đặt kỳ vọng đúng trước khi chọn file. | `quick_add_sheet.dart:134-138` (subtitle dựa trên `left`); chuỗi mới trong `lib/app/l10n/app_en.arb` / `app_vi.arb`. |
| P2 | (User quyết) Chỉ hiện dialog mẹo khi quyền đã cấp trong N lần quét đầu (ví dụ cho đến lần quét thành công đầu tiên), hoặc đưa mẹo vào subtitle của tile quét. | Bớt 1 chạm cho người đã quen, mẹo vẫn còn cho người mới. | `capture_source.dart:14-17`. Cần một cờ setting (persisted). Nếu không muốn thêm state thì phương án subtitle chỉ đụng `quick_add_sheet.dart:256`. |
| P2 | Khi `_busy`, hiện `CircularProgressIndicator` 24dp thay icon của tile đang chạy và tắt `onTap` của các tile khác. | Có phản hồi, người dùng không chạm lặp. | `quick_add_sheet.dart`: đổi `_busy` thành state có `setState`, truyền `busy` vào `_ScanReceiptTile`/`_Tile` (thay `Icon` ở `:243`, `:311`). |
| P3 | Thêm subtitle cho tile Chọn ảnh/PDF, ví dụ "Ảnh chụp sẵn hoặc hoá đơn điện tử" (chuỗi mới). | Cân 2 tile, khớp mockup. | `quick_add_sheet.dart:134-138`. |
| P3 | Thêm `title` cho dialog camera (ví dụ "Chụp hoá đơn" / "Quyền camera"). | Định hướng TalkBack; nhất quán dialog. | `camera_primer.dart:41`; thêm 1 trường title vào record `switch` ở `:17-38`. |
| P3 | Badge lượt OCR dùng `Radii.full` như `ProBadge`. | Một hình dạng cho một vị trí. | `quick_add_sheet.dart:217`. |

### Proposed Visual Direction
- **Layout**: giữ 1 tile khuyên dùng full-width + hàng tile phụ, xếp dọc từ 130%. Không chồng sheet.
- **Colors**: giữ `primaryContainer` + viền primary 2dp cho tile khuyên dùng; cam `secondary` chỉ ở badge lượt OCR/PRO.
- **Typography**: tiêu đề tile `titleMedium`, mô tả `bodyMedium` (giữ). Badge `labelMedium` chấp nhận được vì là nhãn ngắn và semantics đã đọc câu đầy đủ.
- **Components**: `showAppSheet` (giữ); `MenuAnchor` cho chọn nguồn; `AlertDialog` có title.
- **Spacing**: `Space.lg` padding tile, `Space.md` giữa tile (giữ).
- **Icons**: `AppIcons.scan`, `image`, `filePdf`, `pencilSimple` (giữ).
- **Interaction**: có trạng thái busy trên tile; báo trước khi OCR không chạy.
- **Motion**: không thêm animation; progress indicator mặc định.

### Before → After
**Current** → Chạm "Chọn ảnh/PDF" thì mở sheet thứ hai (Ảnh / PDF), rồi picker. Hết lượt thì vào form trống mà không giải thích. Chạm "Quét hoá đơn" thì gặp dialog mẹo (kể cả đã có quyền), rồi mới tới camera. Trong lúc xử lý sheet đứng yên.
**Recommended** → Chạm "Chọn ảnh/PDF" thì menu Ảnh / PDF hiện ngay tại tile. Khi hết lượt, tile ghi "đính kèm, không tự đọc". Mẹo chụp chỉ hiện cho người mới (hoặc nằm trong subtitle). Tile đang chạy hiện vòng xoay, các tile khác tạm tắt.

### Implementation Scope
Small–Medium — `lib/features/scan/presentation/quick_add_sheet.dart` (menu chọn nguồn, busy state, subtitle), `camera_primer.dart` (title), `capture_source.dart` (tần suất mẹo, nếu user chọn), `lib/app/l10n/app_*.arb` (2–3 chuỗi mới, 20 ngôn ngữ). Nếu chọn "mẹo N lần đầu" thì cần thêm một setting, ngoài phạm vi UI thuần.
