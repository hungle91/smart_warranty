## Categories & Rooms
Files: `lib/features/taxonomy/presentation/classifier_management_page.dart`, `classifier_dialogs.dart`, `classifier_display.dart`. Route `/settings/categories-rooms` (trong shell, `lib/app/router.dart:118`).

### Current UX Assessment
AppBar + `TabBar` 2 tab (Danh mục / Phòng, `classifier_management_page.dart:24-31`). Mỗi tab là một `ListTile` list: icon, tên, subtitle "Hidden" khi bị ẩn; các thao tác nằm trong menu ⋮ (Rename / Hide-Unhide / Delete; mục mặc định của hệ thống không có Delete, `:60-85`). FAB mở dialog tạo mới (`:93-97`). Flow đơn giản, phù hợp một màn quản trị ít dùng. Chưa có vấn đề lớn.

### What Works Well
- Xoá có dialog nêu số món bị ảnh hưởng ("N items will move to Uncategorized", `classifier_management_page.dart:150-156`, `classifier_dialogs.dart:20-37`). Nút xoá dùng màu `error`.
- Dialog tên giữ dialog mở và hiện lỗi validate (trùng, rỗng, quá dài) qua `errorText`, chặn submit kép bằng `_busy` (`classifier_dialogs.dart:69-87,100-110`).
- Tooltip menu theo tên mục (`menuActionsFor`, `:66`). List có `fabClearance` để FAB không che dòng cuối (`:58`).
- Loading/error dùng `ErrorState` có Retry (`:88-91`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Interaction | `ListTile` không có `onTap` (`classifier_management_page.dart:61-85`). Muốn đổi tên (thao tác thường nhất) phải mở ⋮ rồi chọn Rename, tức 2 tap trên target 48dp ở mép phải. | Tap vào tên không có phản hồi gì, lệch kỳ vọng của list quản trị. Thao tác chậm hơn mức cần. |
| P3 | Visual | Mục bị ẩn chỉ khác ở dòng subtitle "Hidden" (`:63-64`). Icon và tên vẫn đậm như mục đang dùng. | Quét list khó phân biệt mục đang dùng với mục bị ẩn. |
| P3 | Accessibility | Tooltip FAB là `createNew` = "+ Create new" (`:94`, `app_en.arb:12`), giống nhau cho cả hai tab. TalkBack đọc cả ký tự "+". | Không nói rõ đang tạo danh mục hay phòng. |
| P3 | Purpose/UX | Mục hệ thống không có Delete nhưng không có gợi ý vì sao (`:78-82`). | Người dùng tìm Delete mà không thấy. Hide là lối thay thế nhưng không được nói ra. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Gán `onTap` của dòng = mở `ClassifierNameDialog` (rename). Giữ menu ⋮ cho Hide/Delete. | Thao tác chính chỉ còn 1 tap, cả dòng thành target. | `classifier_management_page.dart:61`: `onTap: () => _onAction(context, ref, c, _Action.rename)`. |
| P3 | Mục ẩn: icon + tên màu `onSurfaceVariant`, có thể thêm `AppIcons.eyeSlash` (đã có, `phosphor_icons.dart:445`) cạnh subtitle. | Trạng thái đọc được bằng icon + chữ + độ đậm. | `:62-64`, `ListTile(iconColor:, textColor:)`. |
| P3 | Tooltip FAB theo tab: `newCategoryTitle` / `newRoomTitle` (các key đã có, `:107-109`). | Nhãn rõ cho TalkBack, không thêm chuỗi mới. | `:94`. |
| P3 | Với mục hệ thống, menu có thể thêm một dòng disabled/ghi chú "Built-in, can be hidden". Đây là tuỳ chọn và cần chuỗi mới. | Giải thích vì sao không có Delete. | `:78-82`. |

### Proposed Visual Direction
Layout · Colors · Typography · Components · Spacing · Icons · Motion: KEEP. Interaction: tap dòng = rename. Mục ẩn hiển thị muted.

### Before → After
**Current** → Tap tên không làm gì; đổi tên = ⋮ → Rename; mục ẩn chỉ khác ở chữ "Hidden".
**Recommended** → Tap dòng mở dialog đổi tên; mục ẩn mờ hơn và có icon mắt gạch.

### Implementation Scope
Small — `classifier_management_page.dart`.
