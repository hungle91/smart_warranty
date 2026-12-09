## CSV Export
Files: `lib/features/csv/presentation/csv_export_page.dart`. Route `/settings/csv-export` (`lib/app/router.dart:130`). Vào từ Settings → Data → Export CSV. Free bị chuyển qua paywall trước (`openCsvExport`, `csv_export_page.dart:16-23`).

### Current UX Assessment
Một lựa chọn duy nhất (dấu phân cách `,` / `;` bằng `SegmentedButton`, mặc định theo locale, `:36-41,75-82`), một câu gợi ý, và nút chính 56dp có trạng thái đang chạy (`:86-96`). Thành công thì mở share sheet hệ thống, lỗi thì hiện SnackBar (`:50-61`). Đúng spec §8.12 ("chọn dấu phân cách → chia sẻ"). Màn gọn và đủ.

### What Works Well
- Mặc định dấu phân cách theo locale. Gợi ý giải thích khi nào chọn `;` (`app_en.arb:1475`).
- Nút có spinner 20dp + nhãn "Exporting…" và bị khoá khi bận (`:88-95`).
- Gate kiểm lại ngay trước khi xuất (`:45-48`), nên vẫn an toàn nếu entitlement đổi trong lúc mở trang.

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P3 | Visual | Nhãn "Separator" dùng `titleSmall` (`:73`). `typography.dart` không định nghĩa role này, nên nó rơi về M3 default 14/500. Các màn khác dùng `labelLarge` hoặc `titleMedium` cho tiêu đề phụ. | Chỉ là không nhất quán typography. |

### Recommended Improvements
KEEP — No meaningful change recommended.

Tuỳ chọn (P3): đổi `titleSmall` thành `labelLarge` (`csv_export_page.dart:73`). Nên làm cùng các chỗ dùng `titleSmall` khác trong consistency pass.

### Proposed Visual Direction
KEEP.

### Before → After
**Current** → Separator [, | ;] · gợi ý · [Export].
**Recommended** → Giữ nguyên.

### Implementation Scope
Small — `csv_export_page.dart:73` (tuỳ chọn).
