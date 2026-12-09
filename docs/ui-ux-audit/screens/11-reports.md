## Reports (tab Báo cáo)
Files: `lib/features/reports/presentation/reports_page.dart`. Widget dùng chung: `lib/core/widgets/empty_state.dart`, `error_state.dart`, `pro_badge.dart`, `paywall_card.dart` (`openPaywall`). Mockup: `docs/design/10-reports.html`. Spec: `docs/UI_UX_DESIGN.md` §8.10, §11 (chart có nhãn giá trị), `docs/design/design-tokens.md` §2 (tabular figures, 12sp chỉ cho nhãn trục).

### Current UX Assessment
Màn gồm tiêu đề `headlineSmall` cố định (`reports_page.dart:42-57`) và một `ListView` bốn khối (`reports_page.dart:90-101`):
1. Thẻ hero Tổng giá trị, nền `primaryContainer`, radius `Radii.xl` 24 (`reports_page.dart:117-154`). Số lớn `displaySmall` với tabular figures, mỗi tiền tệ một dòng; dòng thứ hai trở đi dùng `headlineSmall`.
2. Card Phân bổ theo Phòng | Danh mục, dạng horizontal bar. Free thấy bản mẫu làm mờ + PRO + "See Premium" (`reports_page.dart:182-258`, `336-388`).
3. Card "Warranties ending in the next 12 months": column chart 12 tháng, dòng "Peak", và bảng thay thế trong `ExpansionTile` (`reports_page.dart:442-513`).
4. CTA cam "Export insurance PDF report" + PRO (`reports_page.dart:583-612`).

Màn bám mockup và spec gần như tuyệt đối. Data viz được làm cẩn thận: một series một màu nên không cần legend, có nhãn giá trị trên mọi bar, có text alternative ở cả mức chart (`reportsChartSemantics`) lẫn mức từng bar (`reportsBreakdownRow`), có bảng dữ liệu, và dùng tabular figures. Còn lại vài lỗ hổng semantics heading, một rủi ro với `DataTable` ở chữ lớn, và một câu hỏi thứ bậc cho người dùng Free.

### What Works Well
- **Chart accessible**: bar phân bổ được `ExcludeSemantics`, mỗi hàng là một node `container` đọc "tên: số tiền đầy đủ, N items" (`reports_page.dart:317-332`). Màn hình hiện số rút gọn ("₫22.9M", `NumberFormat.compactSimpleCurrency`, `reports_page.dart:276-279`) nhưng TalkBack đọc số đầy đủ. Đúng §8.10.
- **Timeline**: chart có một label tóm tắt và chỉ đường tới bảng ("The table below lists every month", `app_en.arb:492`, `reports_page.dart:479-484`). Bảng thay thế đủ 12 dòng với cột số `numeric: true` (`reports_page.dart:485-506`). Dòng "Peak: July, 3 items" là takeaway bằng chữ (`reports_page.dart:466-477`).
- **Màu không là tín hiệu duy nhất**: chỉ một màu `primary`. Nhóm "Chưa có phòng" dùng `outline` trung tính và luôn nằm cuối (`reports_page.dart:329,433`). Tháng 0 có bar 4dp ở `primary` 25% kèm số "0" (`reports_page.dart:552-558`), nên không bị đọc thành dữ liệu thiếu.
- **Tabular figures** ở số tổng (`reports_page.dart:144`), số tiền mỗi bar (`reports_page.dart:419-421`) và số đếm trên cột (`reports_page.dart:545-548`), đúng `design-tokens.md` §2.
- **Số không vỡ dòng**: `_OneLine` (`FittedBox.scaleDown`) giữ giá trị trên một dòng (`reports_page.dart:158-170`). Tên và số trong hàng bar dùng `Wrap` `spaceBetween`, nên ở chữ lớn số tự xuống dòng (`reports_page.dart:409-425`). Có test 360dp/200% (`test/features/reports/reports_page_test.dart:296`).
- **Đa tiền tệ trung thực**: không quy đổi, mỗi tiền tệ một dòng tổng. Phân bổ chỉ tính tiền tệ chính và ghi chú số đồ ở tiền tệ khác (`reports_page.dart:288-298`).
- **Premium gate tử tế**: bản mẫu dùng phòng bịa, không bao giờ là dữ liệu thật (`reports_page.dart:174-180`). Mờ `sigma 4` + `ExcludeSemantics`, PRO là chữ không phải ổ khoá (`pro_badge.dart:5-6`), nút tonal (`reports_page.dart:380-383`), nên cam vẫn chỉ có một điểm trên màn.
- Đủ trạng thái: empty state có CTA "Add item" (`reports_page.dart:60-69`), loading (`reports_page.dart:71`), error có Retry (`reports_page.dart:72-73`), "Add a purchase price…" khi chưa có giá (`reports_page.dart:130-137,271-273`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Accessibility | Heading không đồng nhất. Card Phân bổ có `Semantics(header: true)` (`reports_page.dart:210-218`). Tiêu đề Timeline `reportsTimelineTitle` chỉ là `Text` `titleMedium` (`reports_page.dart:464`). Nhãn "Total value of purchased items" của thẻ hero cũng chỉ là `Text` (`reports_page.dart:126-129`). | Người dùng TalkBack nhảy theo heading sẽ bỏ qua card Timeline, mà đây là nội dung trả lời câu hỏi chính của app ("khi nào hết hạn"). |
| P2 | Layout | Bảng thay thế là `DataTable` mặc định (`horizontalMargin` 24, `columnSpacing` 56 của M3) đặt trong card padding 16 và list padding 16 (`reports_page.dart:458-460,489-505`). Tên tháng dài (`DateFormat.yMMMM`, ví dụ vi "tháng 12 năm 2026") và tiêu đề cột "Items expiring" ở 200% có thể vượt bề ngang khoảng 296dp ở màn 360dp. `DataTable` không tự cuộn ngang. (Assumption: chưa render; test hiện chỉ đếm 12 dòng, `reports_page_test.dart:232`.) Ô số `'${m.count}'` không dùng tabular figures (`reports_page.dart:501`). | Rủi ro tràn/cắt chữ đúng ở phương án dành cho người cần đọc thay chart. |
| P2 | Purpose/UX | Với người dùng Free, khối bị khoá (mẫu mờ + chữ + nút, khoảng 200dp) đứng trước card Timeline (`reports_page.dart:93-97`), mà Timeline là dữ liệu thật và miễn phí. Thứ tự này khớp mockup và §8.10 nhưng đẩy giá trị miễn phí xuống dưới một upsell. | Màn đầu tiên của tab cho người Free phần lớn là thứ họ không xem được. Đây là quyết định sản phẩm, để user chốt. |
| P3 | Visual | Bar phân bổ là `LinearProgressIndicator` (`reports_page.dart:428-436`). Đây là widget progress chứ không phải data bar. Tuỳ cờ `year2023` của bản Flutter đang dùng, kiểu M3 2024 có thể vẽ gap và stop indicator ở cuối track (assumption: chưa kiểm phiên bản/cờ). | Bar dữ liệu có thể đổi hình khi nâng Flutter. Semantics progress đã bị chặn nên không hại a11y. |
| P3 | Visual | Khi không có bảo hành nào hết trong 12 tháng, card vẫn vẽ 12 cột phẳng 4dp, 12 số "0" và bảng 12 dòng 0 (`reports_page.dart:466-507`), dù dòng phụ đã nói "No warranties end in the next 12 months" (`app_en.arb:487`). | Nhiễu thị giác, và dư một expander vô ích cho người dùng TalkBack. |
| P3 | Visual | Export CTA luôn có PRO, kể cả với Premium (`reports_page.dart:607`). Test khẳng định đây là chủ ý (`reports_page_test.dart:258-268`). Trang export thì chỉ hiện PRO khi Free (`report_export_page.dart:252`). | Không nhất quán giữa hai màn của cùng luồng. Với người đã trả tiền, badge PRO thành nhiễu. Cần user xác nhận. |
| P3 | Layout | Số đếm trên cột là `labelSmall` không có `FittedBox` (`reports_page.dart:543-549`), trong khi nhãn tháng bên dưới có (`reports_page.dart:565-573`). Mỗi cột rộng khoảng (296 − 12×6)/12 ≈ 19dp (measured từ padding `horizontal: 3`, `reports_page.dart:539`). Ở 200%, số 2 chữ số (24sp) có thể xuống dòng thành từng chữ số (assumption). | Hiếm (cần ≥10 đồ hết hạn trong một tháng); bảng thay thế vẫn đúng. |
| P3 | Purpose/UX | Thẻ hero khi chưa có giá chỉ có câu "Add a purchase price to see total value" mà không có hành động (`reports_page.dart:130-137`). | Nhỏ: người dùng biết phải làm gì nhưng không biết làm ở đâu (phải vào từng đồ). |
| P3 | Visual | Padding hero `EdgeInsets.all(20)` (`reports_page.dart:118`) và top tiêu đề `20` (`reports_page.dart:45`) không phải token `Space`. Khoảng giữa các card là `Space.lg` 16 (`reports_page.dart:94-98`), trong khi `design-tokens.md` §3.1 ghi "Khoảng giữa section: 24 dp". Cả ba khớp mockup. | Cosmetic. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Bọc tiêu đề Timeline trong `Semantics(header: true)`. Tuỳ chọn: thẻ hero cũng vậy, hoặc gộp cả thẻ thành một node bằng `MergeSemantics` để đọc "Total value…, ₫58,400,000, 24 items · 19 under warranty". | Ba khối nội dung chính đều điều hướng được bằng heading. | `reports_page.dart:464`, `126-129`. |
| P2 | Thay `DataTable` bằng danh sách hàng đơn giản: mỗi tháng là một `Row` (`Expanded(Text(month))` + `Text(count, tabularFigures)`) có `Wrap` fallback ở chữ lớn, hoặc tối thiểu bọc `DataTable` trong `SingleChildScrollView(scrollDirection: Axis.horizontal)` và giảm `horizontalMargin`/`columnSpacing` về `Space.sm`/`Space.lg` (proposed). Thêm tabular figures cho cột số. | Bảng thay thế phải đọc được ở 200%. | `reports_page.dart:489-505`. Thêm test 360dp / 200% mở expander và `takeException() == null`. |
| P2 | Cho user chọn thứ tự cho Free: (a) giữ như spec, (b) với Free đặt Timeline lên trước khối Phân bổ bị khoá. Premium giữ thứ tự hiện tại. | Giá trị miễn phí đứng trước upsell. Upsell vẫn nằm trong màn. | `reports_page.dart:93-97`. Đọc `valueBreakdownAllowedProvider` ở `_Content` để chọn thứ tự. |
| P3 | Vẽ bar phân bổ bằng widget tĩnh: `Container` track `surfaceContainer` cao 10dp, radius `Radii.full`, bên trong là `FractionallySizedBox(widthFactor: fraction, alignment: AlignmentDirectional.centerStart)` màu `primary`/`outline`. | Data bar không phụ thuộc kiểu progress của M3. RTL đúng nhờ `AlignmentDirectional`. | `reports_page.dart:428-436`. Bản mẫu khoá dùng cùng `_BarRow` (`reports_page.dart:362-366`) nên đổi một chỗ. |
| P3 | Khi `top == null`: ẩn chart và expander, chỉ để tiêu đề + câu "No warranties end…". | Bớt nhiễu khi dữ liệu rỗng. | `reports_page.dart:478-507`. |
| P3 | Cho user chốt PRO trên Export CTA với Premium. Nếu bỏ thì dùng `entitlementProvider` như `report_export_page.dart:182,252` và sửa test `reports_page_test.dart:258-268`. Màu cam của CTA có thể giữ vì nó là CTA chính của màn. | Một quy tắc cho PRO: chỉ hiện khi bị khoá, giống card Phân bổ (`reports_page.dart:220`). | `reports_page.dart:583-612` (đổi thành `ConsumerWidget`). |
| P3 | Bọc số đếm trên cột bằng `FittedBox(fit: BoxFit.scaleDown)` như nhãn tháng. | Không xuống dòng giữa chữ số. | `reports_page.dart:543-549`. |
| P3 | Tuỳ chọn: thêm `TextButton` "Add prices" dưới câu "Add a purchase price…" để mở Home đã lọc đồ chưa có giá, nếu Home có bộ lọc đó. Nếu không có thì KEEP. | Có đường đi tới hành động. | `reports_page.dart:130-137`. Phụ thuộc bộ lọc Home: chưa kiểm, không đề xuất thêm bộ lọc mới. |

### Proposed Visual Direction
- **Layout**: KEEP bốn khối. Thứ tự cho Free theo quyết định P2. Khoảng giữa card giữ 16 (mockup) hoặc chuyển 24 theo token §3.1; chọn một và áp chung cho các tab.
- **Colors**: KEEP. Hero `primaryContainer`/`onPrimaryContainer`, bar `primary`, nhóm chưa phân loại `outline`, track `surfaceContainer`, CTA `secondary` (cam, điểm nhấn duy nhất). Không cần palette nhiều màu vì mỗi chart chỉ một series.
- **Typography**: KEEP `displaySmall` (số tổng), `titleMedium` (tiêu đề card), `bodyMedium` (nhãn), `labelLarge` (số tiền), `labelSmall` 12 (nhãn trục, đúng ngoại lệ §2). Bảng: thêm tabular figures. Thay `titleSmall` ở câu khoá (`reports_page.dart:376`, role không định nghĩa) bằng `titleMedium` hoặc `bodyLarge`.
- **Components**: bar tĩnh thay `LinearProgressIndicator`. Bảng hàng đơn giản hoặc `DataTable` cuộn ngang.
- **Spacing**: padding hero `Space.xl - Space.xs` (20) hoặc `Space.xl` 24; cả hai trên lưới 4dp.
- **Icons**: KEEP (`chartBar`/`chartBarFill` cho tab, empty state).
- **Interaction**: KEEP. Chart chỉ để đọc. Không đề xuất tooltip/tap vì đã có nhãn giá trị và bảng.
- **Motion**: KEEP (không có hoạt ảnh chart; hợp tinh thần calm).

### Before → After
**Current** → Ba khối nội dung nhưng chỉ khối Phân bổ là heading. Bảng thay thế là `DataTable` có thể tràn ở 200%. Người dùng Free thấy khối bị khoá trước dữ liệu hết hạn miễn phí. Timeline rỗng vẫn vẽ 12 cột 0.
**Recommended** → Hero, Phân bổ và Timeline đều là heading. Bảng thay thế đọc được ở mọi cỡ chữ. Thứ tự cho Free do user chốt. Timeline rỗng chỉ còn một câu. Bar dữ liệu không phụ thuộc kiểu progress indicator.

### Implementation Scope
Small. File bị ảnh hưởng: `lib/features/reports/presentation/reports_page.dart`. Test: `test/features/reports/reports_page_test.dart` (bảng, badge, thứ tự). Reports không có golden trong `test/goldens/ui_goldens_test.dart`.
