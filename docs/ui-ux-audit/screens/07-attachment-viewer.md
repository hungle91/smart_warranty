## Attachment Viewer (Trình xem ảnh/hoá đơn)
Files: `lib/features/attachments/presentation/attachment_viewer_page.dart`, `attachment_pages.dart`, `attachment_labels.dart`, `lib/app/theme/viewer_colors.dart`, `lib/core/widgets/undo_delete.dart`. Route `/attachment/:id` (`lib/app/router.dart:215`). Vào từ hero / lưới tệp / "Mở hoá đơn" ở Item Detail (`item_detail_widgets.dart:120`, `:317`, `item_detail_page.dart:263-264`). Mockup `docs/design/08-invoice-viewer.html`; spec `docs/UI_UX_DESIGN.md` §8.8.

### Current UX Assessment
Toàn màn nền tối cố định (`ViewerColors.background` #0B0F14) cả khi app đang theme sáng (`viewer_colors.dart:3-11`). AppBar 2 dòng: loại tệp + "1/3 · tên tệp", chiều cao tăng theo text scale tới 1.34× (`attachment_viewer_page.dart:164-191`). Thân là `PageView` vuốt ngang giữa các tệp của đồ. Ảnh dùng `InteractiveViewer` 1–5× (`attachment_pages.dart:118-131`). PDF render từng trang, cuộn dọc, pinch 1–3× tự viết bằng `Listener`, badge "Trang x/y" nổi ở trên, giới hạn 100 trang (`attachment_pages.dart:144-445`). Khi đang zoom, PageView khoá vuốt (`attachment_viewer_page.dart:198-200`). Thanh dưới `ViewerColors.bar` có Chia sẻ · Đổi loại · Xoá (đỏ nhạt) + ghi chú mã hoá (`:220-244, 253-293`). Xoá ngay, có Undo (`:342-351`). Danh sách đổi thì giữ đúng tệp hoặc nhảy sang tệp kế bên, hết tệp thì đóng (`:112-140`).

Màn đúng spec §8.8 và mockup 08, xử lý cạnh kỹ (đồng bộ danh sách, PDF lớn, file hỏng). Chỉ còn vài tiện ích thao tác và chi tiết hiển thị.

### What Works Well
- Nền tối cố định + `SystemUiOverlayStyle.light` giúp đọc hoá đơn trên giấy trắng (`ViewerColors.paper`) tương phản tốt.
- Khoá vuốt khi zoom (`attachment_viewer_page.dart:198-200, 212-216`) tránh xung đột pan/vuốt trang.
- PDF: tải lười, giữ tối đa vài trang đã decode, tạm dừng rasterize khi đủ trang phía trước (`attachment_pages.dart:221-235`). Có trạng thái đang mở / bị cắt 100 trang / lỗi ở cuối (`:418-444`).
- Semantics: mỗi ảnh có nhãn "loại, tên, trang x/y" (`attachment_pages.dart:44-52`). Mỗi trang PDF có nhãn riêng (`:400-404`).
- "Chia sẻ" tắt cho tới khi đọc được nội dung (`attachment_viewer_page.dart:261-262, 275`). Màu disabled 38% theo M3 (`:265`).
- Xoá có Undo + announcement (`undo_delete.dart:27-48`). Xoá tệp cuối thì tự đóng viewer (`attachment_viewer_page.dart:115-117`).
- Ghi chú mã hoá luôn hiện, đúng spec và hướng privacy-first.
- Loading / error (retry) / not found / file hỏng đều có (`attachment_viewer_page.dart:39-50`, `attachment_pages.dart:36-40, 59-84`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Interaction | Không có double-tap để zoom. Ảnh chỉ có pinch trong `InteractiveViewer` (`attachment_pages.dart:118-131`). PDF chỉ có pinch qua `Listener` (`:332-336, 268-289`). | Người lớn tuổi hoặc dùng một tay khó pinch để đọc số trên hoá đơn. Đây là việc chính của màn này. Double-tap là quy ước Android phổ biến trong trình xem ảnh. |
| P3 | Visual | Scaffold chính của `_Viewer` không bọc `Theme(buildTheme(Brightness.dark))`, còn `_Frame` thì có (`attachment_viewer_page.dart:68-69` so với `:162-247`). Spinner trong trang (`attachment_pages.dart:37, 325, 442`) vì vậy lấy `primary` sáng #0F766E trên #0B0F14, tương phản ~3.5:1 (tính từ `color_schemes.dart:7`, `viewer_colors.dart:5`). Spinner ở `_Frame` thì dùng primary dark #5EEAD4. | Spinner tối hơn và khác màu giữa lúc mở viewer và lúc tải từng tệp. Vẫn đạt 3:1 cho đồ hoạ nên chỉ là cosmetic/nhất quán. |
| P3 | Visual | Ghi chú mã hoá chỉ có chữ `bodySmall` (`attachment_viewer_page.dart:225-241`). Mockup 08 có icon khoá. | Mất tín hiệu nhìn nhanh "an toàn". |
| P3 | Layout | Ba hành động là `TextButton.icon` nằm ngang trong `Wrap` (`attachment_viewer_page.dart:267-292`). Ở 200%/Comfort chúng xuống 2 hàng, thanh dưới cao thêm. Mockup 08 dùng nút icon trên, nhãn dưới, tối thiểu 88×56. | Mất chiều cao hiển thị hoá đơn ở text scale lớn. Bố cục hành động không ổn định giữa các cỡ chữ. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Double-tap: ảnh chuyển 1× ↔ 2.5× (proposed, nằm giữa min 1 và max 5) quanh điểm chạm. PDF chuyển 1× ↔ 2× (max 3). Animation dùng `motionDuration(context, Motion.base)` (reduce motion ≤100ms). | Đọc chi tiết hoá đơn bằng một tay. Theo quy ước nền tảng. | `ZoomableImage`: `GestureDetector(onDoubleTapDown: lưu vị trí, onDoubleTap: animate TransformationController)`, gọi `_check()` sau khi đổi. `PdfPages`: `onDoubleTap` gọi `_setZoom(_zoom > 1.01 ? 1 : 2)`. Cần thử trên máy thật để chắc không làm chậm single-tap (hiện không có single-tap handler nên không xung đột). |
| P3 | Bọc `body` của Scaffold trong `_Viewer` bằng cùng `Theme(data: buildTheme(Brightness.dark, comfort: …))` như `_Frame`. Có thể tách thành helper chung trong file. | Một theme tối duy nhất cho mọi thứ trong viewer (spinner, widget sau này). | `attachment_viewer_page.dart:193`. Không ảnh hưởng `_Actions` vì style đã đặt tay. |
| P3 | Thêm `Icon(AppIcons.lock, size: 16, color: ViewerColors.mutedText)` trước ghi chú, đặt trong `Row` + `Flexible`. | Khớp mockup, tín hiệu tin cậy. | `attachment_viewer_page.dart:225-241`. |
| P3 | Thanh hành động: `Row` 3 nút `Expanded`, mỗi nút là cột icon 24 + nhãn `labelMedium`, `minHeight` 56 (proposed, theo mockup 08 và target Comfort). | Thanh không xuống hàng, chiều cao ổn định. Ở 200% nhãn tự xuống dòng trong cột riêng. | `attachment_viewer_page.dart:267-292`. Giữ `style` màu hiện có. |

### Proposed Visual Direction
- **Layout**: KEEP (AppBar 2 dòng, PageView, thanh dưới). Thanh hành động 3 cột đều.
- **Colors**: KEEP `ViewerColors`. Cả màn dùng theme dark.
- **Typography**: KEEP.
- **Components**: nút hành động dạng icon-trên-nhãn.
- **Spacing**: KEEP.
- **Icons**: thêm khoá cho ghi chú mã hoá.
- **Interaction**: thêm double-tap zoom. KEEP khoá vuốt khi zoom, Undo khi xoá.
- **Motion**: zoom double-tap có animation theo `motionDuration`.

### Before → After
**Current** → Muốn đọc số tiền nhỏ trên hoá đơn phải pinch hai ngón. Ở cỡ chữ lớn, 3 nút hành động xuống 2 hàng.
**Recommended** → Double-tap vào số tiền để phóng 2.5×, double-tap lần nữa để về 1×. Thanh dưới luôn là 3 cột icon + nhãn. Ghi chú mã hoá có icon khoá.

### Implementation Scope
Small — `lib/features/attachments/presentation/attachment_pages.dart` (double-tap), `attachment_viewer_page.dart` (theme, thanh hành động, icon).
