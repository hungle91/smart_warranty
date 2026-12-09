## Code scan (Quét mã vạch/QR, route `/item/scan-code`)
Files: `lib/features/scan/presentation/code_scan_page.dart`, `code_flow.dart`; theo import: `lib/features/scan/data/mobile_camera_view.dart` (preview + nút đèn), `lib/features/scan/providers.dart:93-99`. Mở từ form item (`lib/features/items/presentation/item_form_page.dart:266`). Không có mockup riêng; spec `docs/UI_UX_DESIGN.md` §8.5.

### Current UX Assessment
Màn tối giản, đúng spec: camera full màn, khung ngắm bo góc, gợi ý "Hướng camera vào mã vạch hoặc QR", nút "Nhập mã thủ công" luôn có sẵn ở đáy kể cả khi chưa có quyền camera (`code_scan_page.dart:130-161`). Có đủ trạng thái chưa cấp / từ chối / bị chặn (`code_scan_page.dart:122-129, 184-188`). Mã trùng với đồ khác mở sheet có hai hành động rõ thứ bậc (`code_flow.dart:38-55, 79-87`). Vấn đề đáng kể nhất: **nút đèn flash nằm dưới AppBar trong suốt**, gần như chắc chắn bị AppBar che và nuốt chạm. Ngoài ra khung ngắm màu primary teal khó thấy trên nền camera ở theme sáng.

### What Works Well
- Lối thoát thủ công luôn hiện, dialog nhập có `autofocus`, giới hạn 64 ký tự, nút "Dùng" tắt khi rỗng (`code_scan_page.dart:151-154, 238-261`).
- Làm sạch mã (bỏ ký tự điều khiển, cắt 64 rune) và chặn pop nhầm khi dialog đang che (`code_scan_page.dart:62-71`).
- Gợi ý và nút đặt trên scrim 55% đen (`_scrim` 0x8C000000, `code_scan_page.dart:14, 132-134`); AppBar có gradient scrim cho chữ trắng (`:95-103`).
- Quyền camera được kiểm tra lại khi app resume (sau khi người dùng vào Cài đặt; `code_scan_page.dart:42-45`).
- Haptic medium chỉ khi tra cứu thành công, không rung khi lỗi (`code_flow.dart:30-31`). Sheet trùng mã: Filled "Mở đồ đã có" + Outlined "Vẫn dùng mã này", full-width (`code_flow.dart:76-88`). Mở đồ đã có thì push để Back quay lại form chưa lưu (`code_flow.dart:50-54`).
- Đèn flash ẩn khi máy không có đèn, `isSelected` phản ánh trạng thái bật (`mobile_camera_view.dart:50-61`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P1 | Interaction | Nút đèn đặt ở `PositionedDirectional(top: Space.lg, end: Space.lg)` trong Stack của preview (`mobile_camera_view.dart:47-49`). Page dùng `extendBodyBehindAppBar: true` (`code_scan_page.dart:90`), nên body bắt đầu từ mép trên màn hình: nút nằm ở y 16–64dp, **trong vùng status bar + AppBar**. `flexibleSpace` của AppBar là `DecoratedBox` có gradient (`code_scan_page.dart:95-103`); `BoxDecoration` hình chữ nhật hit-test true trên toàn bộ diện tích, nên AppBar (vẽ sau body) nhận chạm trước. Suy ra từ code, cần xác minh trên máy thật; test thay camera bằng fake nên không phát hiện được (`providers.dart:95`). | Đèn flash, thứ spec yêu cầu cho môi trường tối, có thể không bật được, và về hình ảnh nó chồng lên icon status bar. |
| P2 | Visual | Viền khung ngắm dùng `scheme.primary` 3dp (`code_scan_page.dart:116`). Ở theme sáng đó là #0F766E (teal đậm, `color_schemes.dart:7`) trên ảnh camera thường tối hoặc lộn xộn; ở theme tối là #5EEAD4 nên dễ thấy. Mọi chữ khác trên màn đã cố định trắng (`code_scan_page.dart:94, 147, 200`). | Khung khó thấy ở theme sáng; cùng một màn camera mà trông khác nhau tuỳ theme. |
| P2 | Accessibility | `MobileScanner` không có `errorBuilder` (`mobile_camera_view.dart:35-46`). Khi camera không khởi động được (đang bị app khác dùng, lỗi phần cứng), widget dùng giao diện lỗi mặc định của package (assumption: không được bản địa hoá, không có hướng dẫn). | Người dùng thấy lỗi kỹ thuật thay vì lời mời "Nhập mã thủ công". |
| P3 | Layout | Khung ngắm cố định 260×260 hình vuông (`code_scan_page.dart:113-114`), trong khi phần lớn mã trên hộp sản phẩm/tem bảo hành là mã vạch 1D nằm ngang. Máy quét toàn khung (không có `scanWindow`), nên khung chỉ mang tính gợi ý. | Gợi ý hình học chưa khớp với loại mã phổ biến; không cản việc quét. |
| P3 | Visual | Trong lúc `_access == null` (đang kiểm tra quyền), màn đen chỉ có AppBar và nút thủ công (`code_scan_page.dart:86-122`). | Thoáng qua; chấp nhận được. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Đưa nút đèn ra khỏi vùng AppBar. Phương án nhỏ nhất: bọc phần nút trong `SafeArea`. Với `extendBodyBehindAppBar`, `Scaffold` đặt `MediaQuery.padding.top` của body bằng chiều cao AppBar, nên `SafeArea` đẩy nút xuống dưới AppBar. Phương án tốt hơn cho công thái học: đặt nút đèn ở thanh đáy, cạnh "Nhập mã thủ công" (vùng ngón cái). Cách này cần đưa `MobileScannerController` lên `CodeScanPage` hoặc truyền callback. | Khôi phục chức năng flash; không chồng status bar. | `mobile_camera_view.dart:47-63`: `PositionedDirectional` → `SafeArea(child: Align(alignment: AlignmentDirectional.topEnd, child: Padding(EdgeInsets.all(Space.lg), …)))`. Nếu chuyển xuống đáy: `code_scan_page.dart:139-155` (thêm `IconButton.filledTonal` 48dp vào `Row` cùng nút thủ công). |
| P2 | Đổi viền khung ngắm sang `Colors.white` 3dp (cùng hệ với chữ trắng đã cố định trên màn này); tuỳ chọn thêm một lớp scrim nhẹ bên ngoài khung. | Dễ thấy trên mọi nền camera và mọi theme. | `code_scan_page.dart:116`. |
| P2 | Thêm `errorBuilder` cho `MobileScanner` hiển thị câu bản địa hoá ("Không mở được camera") trên nền đen. Nút "Nhập mã thủ công" ở đáy vẫn hiện. | Lỗi có hướng xử lý, nhất quán với `_NoCamera`. | `mobile_camera_view.dart:35`: `errorBuilder: (context, error) => Center(child: Text(l.…, style: bodyLarge white))`. Thêm 1 chuỗi l10n. |
| P3 | Khung ngắm chữ nhật ngang, ví dụ 280×180 (proposed, tỉ lệ gần mã EAN-13 có lề), radius `Radii.lg`. Hoặc giữ vuông nếu ưu tiên QR. | Gợi ý đúng hình dạng mã phổ biến. | `code_scan_page.dart:113-114`. |
| P3 | KEEP cho trạng thái kiểm tra quyền. | Chỉ thoáng qua. | — |

### Proposed Visual Direction
- **Layout**: camera full màn; AppBar trong suốt có gradient (giữ); thanh đáy scrim chứa gợi ý + hành động. Đèn flash nằm dưới AppBar hoặc ở thanh đáy.
- **Colors**: màn camera dùng màu cố định không phụ thuộc theme (đen/trắng/scrim), kể cả viền khung ngắm. Không dùng teal trên nền camera.
- **Typography**: gợi ý `bodyLarge` trắng (giữ).
- **Components**: `FilledButton.tonal` cho nhập thủ công, `IconButton.filledTonal` 48dp cho đèn, `AlertDialog` + `LabeledField` (giữ), `showAppSheet` cho trùng mã (giữ).
- **Spacing**: `Space.lg` quanh thanh đáy (giữ).
- **Icons**: `AppIcons.flashlight` (giữ).
- **Interaction**: haptic medium khi thành công (giữ).
- **Motion**: không cần thêm.

### Before → After
**Current** → Nút đèn ở góc trên phải, nằm dưới AppBar trong suốt và đè lên status bar, nhiều khả năng không chạm được. Khung ngắm teal đậm khó thấy ở theme sáng. Lỗi camera hiện UI mặc định của package.
**Recommended** → Nút đèn 48dp ngay dưới AppBar (hoặc ở thanh đáy cạnh "Nhập mã thủ công"). Khung ngắm viền trắng. Lỗi camera hiện câu bản địa hoá, lối thủ công vẫn sẵn.

### Implementation Scope
Small — `lib/features/scan/data/mobile_camera_view.dart` (vị trí nút đèn, `errorBuilder`), `lib/features/scan/presentation/code_scan_page.dart` (màu và kích thước khung ngắm; thanh đáy nếu chuyển đèn xuống), `lib/app/l10n/app_*.arb` (1 chuỗi).
