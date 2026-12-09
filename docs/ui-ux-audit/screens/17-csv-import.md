## CSV Import
Files: `lib/features/csv/presentation/csv_import_page.dart`, `csv_labels.dart`. Route `/settings/csv-import` (trong shell, `lib/app/router.dart:126`). Mockup: `docs/design/16-csv-import.html`. Spec: `docs/UI_UX_DESIGN.md` §8.12.

### Current UX Assessment
Một trang, 3 stage trong cùng một `ListView` (`csv_import_page.dart:61-68`):
1. **Pick**: đoạn hướng dẫn + nút chọn tệp (`:88-116`).
2. **Map**: thẻ tóm tắt tệp `primaryContainer`, danh sách "cột trong tệp → trường" bằng dropdown, có giá trị mẫu và cờ "không nhận dạng", preview dòng đầu, rồi `PrimaryBar` docked "Import N rows" (`:69-83,118-184`).
3. **Result**: Sẽ thêm / Trùng / Lỗi, thẻ Premium khi vượt giới hạn, xem dòng lỗi trong sheet, rồi Save và Done (`:186-256`).

Stage Map bám sát mockup và spec. Thoát khi còn dữ liệu chưa lưu thì hỏi lại (`:54-58,42-47`). Hai điểm yếu: stage Pick quá trơ (chỉ là chữ), và nút hành động đổi vị trí giữa các stage.

### What Works Well
- Stage Map: tóm tắt có tên tệp, số dòng, số cột, "detected automatically" (`:125-166`). Mỗi cột có mẫu dữ liệu. Cột không nhận dạng hiện icon + chữ lỗi (`_errorLine` → `fieldError`, `:23-26,290`). Preview hiển thị giá trị đã parse như khi lưu (`:356-450`).
- Từ text scale >1.3, hàng cột và hàng preview tự xếp dọc (`:28-30,328-350,425-443`).
- Nút Import bị khoá cho đến khi có cột Name, kèm lý do ngay trên nút (`:74-79`). Spec yêu cầu đúng như vậy.
- Không mất dữ liệu: `PopScope` + `confirmDiscard`. Done dùng `Navigator.maybePop` để đi qua `PopScope` (`:249-253`).
- Kết quả: icon + nhãn + số `titleLarge`, `MergeSemantics` từng dòng (`:190-209`). Sheet lỗi có nút chia sẻ (`:491-521`).
- Vượt giới hạn free: dùng `PaywallCard` sẵn có ngay tại bước xem trước (`:210-217`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Visual | Stage Pick chỉ có 2 đoạn `Text` cùng style mặc định (`:91-93`) và một nút. Không có icon, không có thứ bậc giữa câu chính ("Choose a CSV file…") và gợi ý ("The name column is required…"). Lỗi tệp là `Text` đỏ không icon (`:94-101`), khác `_errorLine` có icon dùng ở stage Map. | Màn đầu tiên của một tác vụ hiếm dùng trông như placeholder. Lỗi tệp chỉ nổi bằng màu. |
| P2 | Layout | Nút hành động đổi chỗ giữa các stage. Map dùng `PrimaryBar` docked ở đáy (`:69-83`). Pick và Result đặt nút trong `ListView` (`:103-109,239-254`). Ở Result, Save/Done nằm sau 3 dòng số, `PaywallCard` và link lỗi, nên có thể rơi xuống dưới mép màn khi text scale lớn. | Ở bước quyết định (Save), CTA chính không ở vị trí cố định như bước trước. Người dùng phải cuộn tìm. |
| P3 | Layout | Ở Result, chữ lỗi `csvImportFailed` dính sát nút Save, không có khoảng cách (`:234-240`), và cũng không có icon. | Lỗi khó tách khỏi nút. |
| P3 | Visual | Sheet "dòng lỗi" là chuỗi `Text` liền nhau, không có khoảng cách giữa các dòng (`:506-511`). | Nhiều dòng lỗi dính thành một khối khó đọc. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Stage Pick: thêm icon `AppIcons.fileCsv` (đã có) 48dp trong vòng `primaryContainer` (cùng mẫu `EmptyState`). Câu chính dùng `titleMedium`, gợi ý dùng `bodyMedium` + `onSurfaceVariant`. Lỗi tệp đổi sang `_errorLine(context, …)`. | Có thứ bậc và điểm neo thị giác. Lỗi có icon + chữ, nhất quán với stage Map. | `csv_import_page.dart:88-116`. Có thể dùng thẳng `EmptyState(icon:, title:, description:, action:)` nếu bố cục giữa màn hợp lý. Assumption: cần thử với text scale 200%. |
| P2 | Stage Result: chuyển Save/Done vào `PrimaryBar(docked: true, label: actionSave, secondaryLabel: csvDone, onSecondary: …)`. Khi đã lưu: chỉ còn Done. `csvImportFailed` đưa vào `above:`. | Một vị trí CTA cố định suốt flow, giống stage Map và form item (Design 06). `PrimaryBar` đã hỗ trợ nút outlined phụ và `above`. | `:69-83` (mở rộng điều kiện `bottomNavigationBar`), bỏ `:233-254`. Giữ `Navigator.maybePop` cho Done. |
| P3 | Sheet lỗi: mỗi dòng `Padding(vertical: Space.xs)` hoặc `ListTile(dense)` có icon `warningCircle`. | Dễ đọc theo từng dòng. | `:506-511`. |

### Proposed Visual Direction
- Layout: CTA luôn ở `PrimaryBar` docked ở Map và Result. Pick có khối hướng dẫn kiểu empty state.
- Colors: KEEP (`primaryContainer` cho tóm tắt, `error` cho lỗi có icon).
- Typography: Pick dùng `titleMedium` + `bodyMedium` muted.
- Components: `EmptyState`/`PrimaryBar`/`fieldError` sẵn có.
- Spacing: `Space.md` giữa lỗi và nút.
- Icons: `fileCsv`, `warningCircle`.
- Interaction/Motion: KEEP.

### Before → After
**Current** → Pick: 2 đoạn chữ + nút. Result: 3 dòng số rồi nút Save/Done cuối list.
**Recommended** → Pick: icon CSV + tiêu đề + gợi ý muted + nút. Result: số liệu cuộn được, thanh đáy cố định [Done] [Save].

### Implementation Scope
Small–Medium — `csv_import_page.dart`. Golden `csv_import_map_*` không đổi (stage Map giữ nguyên). Widget test CSV import có thể cần sửa finder nút Save/Done.
