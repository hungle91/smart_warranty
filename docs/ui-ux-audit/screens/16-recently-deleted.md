## Recently Deleted
Files: `lib/features/items/presentation/recently_deleted_page.dart`. Route `/settings/recently-deleted` (`lib/app/router.dart:138`).

### Current UX Assessment
List các món đã xoá mềm. Đầu list có câu "kept for 30 days" (`recently_deleted_page.dart:69-75`). Mỗi dòng gồm tên, "brand · room" và "Deleted {date} · N days left" (`:84-91`), kèm nút "Restore". Restore bắn SnackBar xác nhận (`:23-36`). Empty state dùng lại câu 30 ngày làm mô tả (`:62-66`). Màn đúng mục đích, rõ ràng, không có hành động phá huỷ.

### What Works Well
- Số ngày còn lại luôn hiện. Dòng đã quá hạn bị lọc ngay cả khi stream chưa cập nhật (`:76-80`).
- Nút Restore có nhãn semantics theo tên món (`restoreItemSemantics`, `:123-129`). Khi text scale ≥1.3, nút chuyển xuống dưới nội dung (`:119,133-139`).
- SnackBar `clearSnackBars()` trước khi hiện, nên restore liên tiếp không xếp hàng (`:27-28`).
- Đủ loading / error (Retry) / empty (`:55-66`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P3 | Interaction | SnackBar sau khi restore chỉ có chữ, không có action "View" (`:29-34`). Dòng biến mất khỏi list. | Muốn kiểm tra món vừa khôi phục phải quay về Home và tìm. Ảnh hưởng nhỏ. |

### Recommended Improvements
KEEP — No meaningful change recommended.

Tuỳ chọn (P3): thêm `SnackBarAction` "View" mở `/item/<id>` khi restore thành công (`recently_deleted_page.dart:29-34`), dùng key ARB hành động "View" nếu đã có.

### Proposed Visual Direction
KEEP.

### Before → After
**Current** → Restore → SnackBar "‹name› restored".
**Recommended** → Giữ nguyên. Tuỳ chọn thêm action "View".

### Implementation Scope
Small — `recently_deleted_page.dart` (chỉ khi làm phần tuỳ chọn).
