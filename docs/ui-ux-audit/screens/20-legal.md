## Legal (Privacy policy / Terms)
Files: `lib/features/legal/presentation/legal_page.dart`, `markdown_view.dart`. Route `/legal/:doc` (ngoài shell, `lib/app/router.dart:157`). Vào từ Settings → Legal (`legal_section.dart:20-29`).

### Current UX Assessment
AppBar với tên tài liệu, nội dung Markdown subset render native trong `SingleChildScrollView` padding `Space.lg` (`legal_page.dart:41-47`). Heading 1–3 map sang `headlineSmall`/`titleLarge`/`titleMedium` có `Semantics(header: true)` (`markdown_view.dart:112-133`). Thân bài `bodyLarge`, bullet và danh sách số có marker thẳng cột (`markdown_view.dart:85-106,134-139`). Link `https` mở Custom Tab, `mailto` mở ngoài (`legal_page.dart:17-26`). Bản cache hoặc bản đóng gói hiện ngay, nên gần như không thấy loading (`skipLoadingOnReload`, `legal_page.dart:40`). Màn đọc tốt. Độ rộng dòng đã được giới hạn toàn cục bởi `ReadingWidth` ở router (`lib/app/router.dart:57`).

### What Works Well
- Thân bài 16sp (`bodyLarge`), heading có semantics, nên điều hướng theo heading bằng TalkBack được.
- Link có màu `primary` + gạch chân, không chỉ dựa vào màu (`markdown_view.dart:66-70`).
- Dọn `TapGestureRecognizer` mỗi lần build và khi dispose (`markdown_view.dart:30-47,83`).
- Error có Retry (`legal_page.dart:49-50`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P3 | Layout | Đoạn văn và mục danh sách cùng khoảng cách dưới `Space.sm` 8 (`markdown_view.dart:89`). Không có gì tách đoạn văn với đoạn văn rõ hơn giữa các bullet. | Văn bản pháp lý dài trông hơi đặc. Ảnh hưởng nhỏ. |
| P3 | Accessibility | Link inline là `TextSpan` với recognizer (`markdown_view.dart:63-73`). Vùng chạm chỉ bằng chiều cao dòng chữ (~24dp với `bodyLarge`, assumption). Link có được TalkBack đọc thành node "link" riêng hay không thì chưa kiểm được từ code. | Link khó chạm hơn mức 48dp khuyến nghị. Đây là trade-off bình thường của link trong đoạn văn. |

### Recommended Improvements
KEEP — No meaningful change recommended.

Tuỳ chọn (P3): đoạn văn thường dùng khoảng cách dưới `Space.md` 12, bullet giữ `Space.sm` 8 (`markdown_view.dart:88-90,139`). Kiểm thủ công TalkBack trên link (`docs/QA_TALKBACK.md`).

### Proposed Visual Direction
KEEP.

### Before → After
**Current** → Heading / đoạn / bullet đều cách 8dp.
**Recommended** → Giữ nguyên. Tuỳ chọn đoạn văn cách 12dp.

### Implementation Scope
Small — `markdown_view.dart` (tuỳ chọn).
