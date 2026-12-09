## Household (Thành viên gia đình)
Files: `lib/features/household/presentation/household_page.dart`, `member_dialog.dart`, `member_error_text.dart`. Route `/settings/household` (`lib/app/router.dart:122`).

### Current UX Assessment
AppBar, ghi chú "Stored only on this phone, not synced." (`household_page.dart:29-32`, đúng spec §8.17), rồi list thành viên (tên + vai trò) với menu ⋮ (Edit/Delete, `:61-79`) và FAB thêm (`:53-57`). Dialog thêm/sửa có 2 trường, lỗi validate hiện trong dialog với `liveRegion` (`member_dialog.dart:88-97`). Xoá có xác nhận kèm số món bị ảnh hưởng (`household_page.dart:116-138`). Flow gọn. Empty state thiếu giải thích tính năng.

### What Works Well
- Ghi chú local-only luôn hiện, đúng tinh thần privacy-first.
- `MemberDialog`: `scrollable: true` an toàn khi bàn phím mở, `textInputAction.next`, submit từ trường cuối, `_busy` chặn submit kép (`member_dialog.dart:64,74,85,106`).
- Dialog xoá nêu hậu quả ("N items will no longer have a responsible person", `app_en.arb:1673`).
- Loading/error/empty đều có (`household_page.dart:35-49`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Purpose/UX | Empty state chỉ có title "No members yet", không mô tả, không action (`household_page.dart:36-39`). Thành viên dùng để làm gì (gán "Người phụ trách" cho món đồ) không được nói ở đâu trên màn. | Người lần đầu vào không biết thêm thành viên có lợi gì. Hành động duy nhất là FAB ở góc. |
| P3 | Interaction | Dòng không có `onTap`; sửa phải đi ⋮ → Edit (`:63-78`). Giống Categories & Rooms. | Thêm 1 tap. Tap tên không có phản hồi. |
| P3 | Accessibility | Tooltip FAB chung "+ Create new" (`:54`, `app_en.arb:12`), trong khi dialog đã có tiêu đề riêng `newMemberTitle` (`:92`). | Nhãn TalkBack mơ hồ. |
| P3 | Visual | Ghi chú dùng style mặc định của `Text` (không đặt role/màu, `:31`), nặng ngang tên thành viên. Dòng thành viên không có `leading`, khác Categories (có icon). | Thứ bậc thông tin phẳng. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Empty state: thêm `description` một câu giải thích công dụng (ví dụ "Add the people in your home, then choose who looks after each item.") và `action` FilledButton "Add member" gọi `_edit(context, ref, null)`. | Progressive disclosure ở đúng lúc. Có CTA trong vùng mắt nhìn. | `EmptyState(description:, action:)` đã hỗ trợ. Cần 1–2 key ARB mới. |
| P3 | `onTap` dòng = `_edit(context, ref, m)`. | Nhất quán với đề xuất cho Categories & Rooms. | `household_page.dart:63`. |
| P3 | Tooltip FAB = `l.newMemberTitle`. | Nhãn rõ, không thêm chuỗi. | `:54`. |
| P3 | Ghi chú: `bodyMedium` + `onSurfaceVariant`, có thể kèm icon `AppIcons.lock`/`info` 16dp. Dòng thành viên: `leading` icon người (proposed) cho nhịp giống Categories. | Hint lùi về sau, list có thứ bậc. | `:29-32,63`. |

### Proposed Visual Direction
Layout/Components/Spacing/Motion: KEEP. Typography: ghi chú dùng `bodyMedium` muted. Interaction: tap dòng để sửa. Empty state có mô tả + CTA.

### Before → After
**Current** → Empty: vòng icon + "No members yet", không gì thêm; FAB "+ Create new".
**Recommended** → Empty: icon + "No members yet" + một câu công dụng + nút "Add member"; FAB đọc "New member".

### Implementation Scope
Small — `household_page.dart`, ARB (1–2 key).
