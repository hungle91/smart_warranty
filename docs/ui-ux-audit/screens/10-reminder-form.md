## Reminder form (tạo / sửa nhắc tuỳ chỉnh) + Offsets sheet
Files: `lib/features/reminders/presentation/reminder_form_page.dart`, `lib/features/reminders/presentation/offsets_sheet.dart`. Widget dùng chung: `lib/core/widgets/form_widgets.dart` (`LabeledField`, `DateField`, `boxDecoration`, `revealField`, `PrimaryBar`), `discard_dialog.dart`, `saved_snack_bar.dart`, `app_sheet.dart`. Route: `/reminder/new[?item=]`, mở từ nút + của tab Reminders (`reminders_page.dart:241-245`) và chi tiết đồ (`item_detail_page.dart:334`); `/reminder/:id/edit` mở từ menu ⋮ trên card (`reminders_page.dart:114-118`). Offsets sheet mở từ form đồ (`item_form_page.dart:815`) và Settings (`settings_page.dart:126`). Không có mockup riêng; so với `docs/UI_UX_DESIGN.md` §6 (TextField, DateField, PrimaryBar), §7 (Rời form), §11 (Form).

### Current UX Assessment
Form ngắn, một cột: Item (`DropdownMenu`), Title (80 ký tự), Date, Time, Repeat (segmented "Does not repeat / Every few days" và ô số ngày hiện khi chọn lặp), nút Save 56dp cuối list (`reminder_form_page.dart:269-378`). Hành vi form đã tốt. Lỗi chỉ hiện sau lần Save đầu (`reminder_form_page.dart:239`). Field lỗi đầu tiên được cuộn tới, focus và announce (`reminder_form_page.dart:202-215`). Back khi có thay đổi sẽ hỏi bỏ thay đổi, so sánh với giá trị gốc chứ không dựa vào "đã chạm" (`reminder_form_page.dart:82-83,258-262`). Lưu xong, SnackBar báo "Saved {title}" kèm "Next reminder: …" nếu thông báo được phép (`reminder_form_page.dart:193-198`, `next_reminder_text.dart:13-42`).

Điểm yếu nằm ở phần nhìn: field Time là `ListTile` nên trông khác hẳn các field còn lại, nhãn Repeat dùng một role chữ khác, và segmented Repeat không có phương án cho chữ lớn như ở tab Reminders. Có thêm một khoảng trống UX: form mở được khi chưa có đồ nào.

Offsets sheet đi qua `showAppSheet` (handle, tiêu đề, nút đóng). Nội dung gồm hint, switch "Use default", các `FilterChip` mốc ngày và Save (`offsets_sheet.dart:66-139`). Gọn và đúng mẫu. Vấn đề duy nhất là chip bị disable khi bật "Use default".

### What Works Well
- Thứ tự field khớp thứ tự lỗi (`_Field`, `reminder_form_page.dart:32-42`). Ngoài focus còn announce câu lỗi (`reminder_form_page.dart:207-211`), đúng §11 "focus vào field lỗi đầu tiên sau khi bấm Lưu".
- Dialog bỏ thay đổi đặt "Keep editing" là nút filled mặc định (`discard_dialog.dart:16-23`), đúng §7.
- Nhắc mới không cho chọn ngày quá khứ (`firstDate`). Nhắc cũ vẫn mở được ở ngày của nó (`reminder_form_page.dart:312-315`).
- `LabeledField` có nhãn luôn hiện (`form_widgets.dart:78-155`). Item dropdown để `mergeSemantics: false` nên nút mở menu là node riêng (`reminder_form_page.dart:272-275`).
- Ô số ngày chỉ nhận số, tối đa 3 chữ số, có lỗi "1 to 365" (`reminder_form_page.dart:357-366`).
- Save bị khoá khi đang lưu, chặn lưu hai lần (`reminder_form_page.dart:158,374`). Lưu lỗi thì mở khoá và báo lỗi (`reminder_form_page.dart:183-188`).
- Offsets sheet hiện lỗi "Choose at least one" ngay tại chỗ và khoá Save (`offsets_sheet.dart:65,103-111,125`). Mốc được sắp giảm dần trước khi trả về (`offsets_sheet.dart:131`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Visual | Field Time là `ListTile(contentPadding: zero, title: "Time", subtitle: time)` (`reminder_form_page.dart:327-332`). Field Date ngay trên là `LabeledField` + ô viền `InputDecorator` có icon lịch (`form_widgets.dart:343-356`). Kết quả: nhãn "Time" là `bodyLarge` 16 `onSurface` (mặc định của ListTile, assumption) còn nhãn "Date" là `labelLarge` 14 `onSurfaceVariant` (`form_widgets.dart:105-107`). Giá trị giờ là `bodyMedium` xám, nhỏ hơn giá trị ngày. Time không có viền, không icon, không chevron. | Thứ bậc nhãn/giá trị bị đảo giữa hai field liền nhau. Time không giống một ô nhập nên khó thấy là sửa được. |
| P2 | Visual | Nhãn "Repeat" là `Text` `titleSmall` (`reminder_form_page.dart:334`). `typography.dart` không định nghĩa `titleSmall`, nên nó rơi về M3 default 14/500 `onSurface`. Mọi nhãn field khác dùng `LabeledField` (`labelLarge` 14/600 `onSurfaceVariant`). Nhãn này cũng không có liên kết semantics với segmented control bên dưới. | Bốn nhãn của form trông theo ba kiểu (LabeledField, ListTile, titleSmall). TalkBack đọc "Does not repeat, selected" mà không có ngữ cảnh "Repeat". |
| P2 | Layout | `SegmentedButton` Repeat không full width và không có nhánh dọc khi chữ lớn (`reminder_form_page.dart:336-348`). Tab Reminders đã xử lý đúng việc này (`reminders_page.dart:305-318`). Nhãn dài theo locale: de "Keine Wiederholung" / "Tagesintervall" (`app_de.arb:378-379`). Ở 200%, chữ có thể bị ngắt giữa từ hoặc segment quá cao (assumption; không có test text scale cho form này trong `test/features/reminders/custom_reminder_ui_test.dart`). | Rủi ro vỡ chữ ở chữ lớn, và lệch với cách cùng component được dùng trong cùng feature. |
| P2 | Purpose/UX | Nút + ở tab Reminders luôn hiện (`reminders_page.dart:294`), kể cả khi chưa có đồ nào. Form khi đó có dropdown Item rỗng (`reminder_form_page.dart:248,281-284`). Người dùng điền hết rồi mới nhận lỗi "Choose an item" (`app_en.arb:919`) mà không có đường tạo đồ. | Dead end: người dùng mới không biết phải tạo đồ trước. |
| P3 | Layout | Nhịp khoảng cách không đều: sau Item `Space.lg` 16, sau Title/Date/Time `Space.md` 12, trước Save `Space.xl` 24 (`reminder_form_page.dart:288,306,326,333,371`). Counter `maxLength` của Title thêm khoảng riêng (`reminder_form_page.dart:295`). | Khoảng cách giữa các field trông ngẫu nhiên. |
| P3 | Interaction | Save là `FilledButton` cuối list (`reminder_form_page.dart:372-376`), khoá khi lưu nhưng không có spinner trong nút. Spec §6 định nghĩa `PrimaryBar` là "spinner trong nút và disable" và component đã có (`form_widgets.dart:360-494`). Form đồ và export PDF dùng thanh đáy (`report_export_page.dart:246-257`). | Không nhất quán vị trí CTA giữa các form. Lần lưu chậm (đọc quyền thông báo, `reminder_form_page.dart:194-196`) không có tín hiệu đang chạy. |
| P3 | Interaction | `DropdownMenu` Item không bật lọc (`enableFilter` mặc định false, `reminder_form_page.dart:275-286`). Nhà có nhiều đồ phải cuộn menu dài. | Chậm khi danh sách dài. |
| P3 | Accessibility | Offsets sheet: khi bật "Use default", chip bị disable (`onSelected: null`) nhưng vẫn được dùng để *hiển thị* các mốc mặc định (`offsets_sheet.dart:89-100`). Chip disabled của M3 vẽ ở độ mờ ~38% (assumption theo M3 default), dưới mức 4.5:1, trong khi đây là thông tin người dùng cần đọc. | Khó đọc các mốc mặc định đang áp dụng, nhất là với người lớn tuổi. |
| P3 | Visual | SnackBar lỗi của form là `SnackBar(content: Text(l.errGeneric))` trơn (`reminder_form_page.dart:186,191`). SnackBar thành công dùng `showSavedSnackBar` (5 s, `clearSnackBars`, `lib/core/widgets/saved_snack_bar.dart:3-17`). | Nhỏ: hai kiểu SnackBar trong một màn. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Làm field Time giống `DateField`: `LabeledField(label: remFieldTime)` + `InkWell` + `InputDecorator(decoration: boxDecoration(context, suffixIcon: Icon(AppIcons.clock)))`, giá trị dùng `tabularFigures`. Tuỳ chọn: ở text scale <1.3, đặt Date và Time cạnh nhau trong một `Row` (2:1). | Một kiểu field cho mọi input. Nhãn và giá trị đúng thứ bậc. Icon cho thấy chạm được. | `reminder_form_page.dart:327-332`. Có thể thêm `TimeField` vào `form_widgets.dart` cạnh `DateField` nếu nơi khác cũng cần (Settings giờ nhắc). Cần kiểm `AppIcons` đã có `clock`: có, được dùng ở `reminder_card.dart:151`. |
| P2 | Bọc segmented Repeat trong `LabeledField(label: remFieldRepeat, mergeSemantics: false)`. Cho nó full width (`SizedBox(width: double.infinity)`) và `direction: textScaleAtLeast(context, 1.3) ? Axis.vertical : Axis.horizontal` như tab Reminders. | Một kiểu nhãn. Có ngữ cảnh cho TalkBack. Không vỡ chữ ở 200%. | `reminder_form_page.dart:334-348`. Tái dùng shape `Radii.lg` khi dọc (`reminders_page.dart:314-318`). Thêm test 200% với `loadAppFonts` + `brokenWords` như `reminders_page_test.dart:343-360`. |
| P2 | Khi chưa có đồ: (a) thay form bằng `EmptyState` "Add an item first" + nút "Add item" (`showQuickAdd`), hoặc (b) ẩn/disable nút + ở tab Reminders khi `itemsProvider` rỗng. Để user chọn. | Bỏ dead end. | (a) `reminder_form_page.dart:267-269`, nhánh `items.isEmpty`; key `emptyHomeAction` đã có (`app_en.arb:129`), câu tiêu đề cần key mới. (b) `reminders_page.dart:232-246`. |
| P3 | Thống nhất khoảng giữa field là `Space.lg` 16 (proposed, theo thang `Space`; khoảng giữa field ở form đồ chưa được đối chiếu), trước CTA giữ `Space.xl` 24. | Nhịp đều. | `reminder_form_page.dart:288,306,326,333,350`. |
| P3 | Dùng `PrimaryBar(docked: true, saving: _saving, …)` làm `bottomNavigationBar`, hoặc tối thiểu thay chữ Save bằng spinner 20dp khi `_saving` như `PrimaryBar` đang làm. | Đúng spec §6, cùng vị trí CTA với các form khác. | `reminder_form_page.dart:371-376`. Với `PrimaryBar` thì bỏ nút khỏi `ListView`. |
| P3 | Bật `enableFilter: true` (và giữ `enableSearch`) cho `DropdownMenu` Item. | Tìm nhanh trong danh sách dài. | `reminder_form_page.dart:275`. |
| P3 | Offsets sheet: khi "Use default" bật, ẩn chip và hiện một dòng `bodyMedium` bằng `offsetsText(l, widget.defaults!)` (đã có, `offsets_sheet.dart:12-14`). Hoặc giữ chip nhưng có thể chọn, và chạm chip thì tự tắt "Use default". | Thông tin không nằm trong control disabled. Không cần chuỗi mới. | `offsets_sheet.dart:84-102`. |
| P3 | Dùng một helper SnackBar cho lỗi (ví dụ `showSavedSnackBar(messenger, [l.errGeneric])`). | Đồng nhất thời lượng/xoá SnackBar cũ. | `reminder_form_page.dart:186,191`. |

### Proposed Visual Direction
- **Layout**: một cột, lề 16dp. Thứ tự Item → Title → Date (+Time cùng hàng khi chữ nhỏ) → Repeat → (số ngày). CTA ở thanh đáy hoặc cuối list theo quyết định chung về form.
- **Colors**: KEEP, toàn bộ từ `inputDecorationTheme` (`app_theme.dart:153-175`).
- **Typography**: mọi nhãn field là `labelLarge` `onSurfaceVariant` qua `LabeledField`. Giá trị là `bodyLarge`. Bỏ `titleSmall`.
- **Components**: `LabeledField` + ô viền cho cả năm input. `SegmentedButton` full width có nhánh dọc. `DropdownMenu` có filter.
- **Spacing**: `Space.lg` giữa field, `Space.xl` trước CTA.
- **Icons**: `calendarBlank` (Date, đã có), `clock` (Time, mới cho field này).
- **Interaction**: KEEP validate-on-submit, focus + announce, confirm discard.
- **Motion**: KEEP (`revealField` dùng `motionDuration`, `form_widgets.dart:31-36`).

### Before → After
**Current** → Date là ô viền có nhãn nhỏ xám; Time ngay dưới là một dòng ListTile chữ to không viền. "Repeat" là nhãn kiểu thứ ba. Segmented Repeat có thể vỡ chữ ở 200%. Chưa có đồ thì vẫn vào form được và bị kẹt ở lỗi "Choose an item".
**Recommended** → Năm field cùng một kiểu `LabeledField` + ô viền, Time có icon đồng hồ. Repeat full width và xếp dọc khi chữ lớn. Chưa có đồ thì form chỉ đường đi tạo đồ.

### Implementation Scope
Small. Các file bị ảnh hưởng: `lib/features/reminders/presentation/reminder_form_page.dart`, `lib/features/reminders/presentation/offsets_sheet.dart`, và tuỳ chọn `lib/core/widgets/form_widgets.dart` (`TimeField`). Nếu chọn (b) cho trường hợp chưa có đồ thì thêm `reminders_page.dart`. Test: `test/features/reminders/custom_reminder_ui_test.dart` (tìm field theo `ListTile`/text có thể phải sửa), golden form có lỗi (`test/goldens/ui_goldens_test.dart:254-273`).
