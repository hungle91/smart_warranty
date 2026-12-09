## Diagnostics (màn ẩn)
Files: `lib/features/settings/presentation/diagnostics_page.dart`. Route `/settings/diagnostics` (`lib/app/router.dart:134`). Vào bằng 7 lần tap trong 3 giây vào dòng Version (`version_tile.dart:10-37`).

### Current UX Assessment
Bốn `ListTile` chỉ đọc: số nhắc đã lên lịch, lỗi scheduler cuối, lỗi app cuối (loại + thời điểm), dung lượng dữ liệu (`diagnostics_page.dart:48-61`). Có loading và `ErrorState` (`:35-38`). Đây là màn hỗ trợ kỹ thuật ẩn, không dành cho người dùng thường. Mức chi tiết hiện tại phù hợp và không lộ dữ liệu cá nhân (chỉ có loại lỗi, không có message).

### What Works Well
- Ngày giờ và dung lượng theo locale (`:18-22,45,58`).
- "None" khi không có lỗi, thay vì để trống (`:43-44`).

### Problems Found
KEEP. Không có vấn đề đáng kể cho một màn ẩn dành cho hỗ trợ.

### Recommended Improvements
KEEP — No meaningful change recommended.

Ghi chú (không phải đề xuất bắt buộc): nếu quy trình hỗ trợ cần người dùng gửi các số này, có thể thêm một nút "Copy" trên AppBar. Điều đó đổi phạm vi tính năng, nên user quyết.

### Proposed Visual Direction
KEEP.

### Before → After
**Current** → 4 dòng title/subtitle.
**Recommended** → Giữ nguyên.

### Implementation Scope
None.
