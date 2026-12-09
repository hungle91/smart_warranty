## Item Form (Thêm đồ / Sửa đồ)
Files: `lib/features/items/presentation/item_form_page.dart`, `item_error_text.dart`, `item_saved.dart`, `lib/core/widgets/form_widgets.dart` (`LabeledField`, `FormCard`, `MoneyField`, `DateField`, `PrimaryBar`, `CollapsibleSection`), `lib/core/widgets/step_progress.dart`, `lib/core/widgets/discard_dialog.dart`, `lib/features/taxonomy/presentation/classifier_picker.dart`, `classifier_display.dart`, `lib/features/household/presentation/member_picker.dart`, `lib/features/reminders/presentation/offsets_sheet.dart`, `lib/features/attachments/presentation/attachment_strip.dart`, `lib/features/settings/presentation/currency_picker.dart` (để so sánh). Route `/item/new` (`lib/app/router.dart:182`), `/item/:id/edit` (`:210`). Mockup `docs/design/06-item-form.html`, `06b-item-form-open.html`; spec `docs/UI_UX_DESIGN.md` §8.6.

### Current UX Assessment
**Thêm** là wizard 3 bước, **Sửa** là một trang cuộn (`item_form_page.dart:194-195, 920-941`), đúng spec §8.6:

| Bước | Nội dung (code) |
| --- | --- |
| 1 · Cơ bản | `AttachmentStrip` → FormCard "Sản phẩm" (Tên * 56dp, Danh mục + Phòng cạnh nhau, Người phụ trách) → FormCard "Mua hàng" (Giá + tiền tệ, Nơi mua, Số hoá đơn) (`:602-679`) |
| 2 · Bảo hành | FormCard "Bảo hành" (Ngày mua, SegmentedButton Số tháng/Ngày hết hạn, chip 6/12/24/36, ô số tháng, dòng xem trước "Hết hạn: …") → FormCard "Nhắc hạn" (Switch + dòng mốc nhắc mở sheet) (`:680-829`) |
| 3 · Chi tiết sản phẩm | Nút "Quét mã" → Hãng, Model, Serial, Mã vạch, Ghi chú (`:830-873`) |

Ở chế độ Sửa, nhóm 3 nằm trong `CollapsibleSection`, tự mở khi đã có dữ liệu (`:347-350, 925-930`). `StepProgress` có 3 đoạn chạm được, target 48dp (56 Comfort) (`step_progress.dart:53-59`). `PrimaryBar` docked: bước 1–2 là "Lưu" outlined (1/3) + "Tiếp" filled (2/3); bước 3 và chế độ Sửa chỉ có "Lưu" (`item_form_page.dart:945-953`, `form_widgets.dart:422-446`). Back ở bước 2–3 lùi bước; ở bước 1 có thay đổi thì hỏi "Bỏ thay đổi?" (`item_form_page.dart:879-893`). Lưu không hợp lệ: nhảy tới bước/section của field lỗi đầu, cuộn, focus, đọc lỗi cho TalkBack (`:461-470, 487-493`, `form_widgets.dart:24-38`). Đồ mới chưa có bảo hành: hỏi một lần (`item_form_page.dart:403-430`). Lưu xong: thay form bằng trang chi tiết, snackbar tổng hợp "Đã lưu … · Nhắc lần tới …" (`item_saved.dart:46-71`).

Màn này đã được làm rất kỹ: validate/reveal, draft, gate Free, Comfort và text scale đều có xử lý. Phần còn lại chủ yếu là ô Giá ở text scale lớn, bộ chọn tiền tệ, vài tín hiệu trạng thái và tinh chỉnh bàn phím.

### What Works Well
- Progressive disclosure đúng chỗ: chỉ **Tên đồ** bắt buộc. "Lưu" có từ bước 1 nên nhập nhanh được (`item_form_page.dart:951-952`). "Tiếp" không bị lỗi chặn, đúng spec §8.6.
- Nhãn bắt buộc hiện cả `*` đỏ lẫn chữ "(bắt buộc)", TalkBack đọc qua semantics hint (`form_widgets.dart:108-143`).
- Lỗi hiện dưới field, có icon + chữ (`form_widgets.dart:11-20`). Validate khi blur (`item_form_page.dart:528-530`) và khi Lưu. Field lỗi được reveal và `SemanticsService.sendAnnouncement` (`:461-470`). Comment ở `:912-913` giải thích vì sao không dùng ListView lazy (để `revealField` tìm được field).
- Gate Free chặn ngay khi mở form, chưa cho nhập (`item_form_page.dart:88-154`), đúng spec.
- Draft: lưu khi app xuống nền (`:323-326`), hỏi khôi phục, không chồng lên luồng scan (`:352-388`).
- Discard dialog nhấn mạnh lựa chọn an toàn: "Tiếp tục sửa" là FilledButton, "Bỏ" là TextButton (`discard_dialog.dart:15-24`).
- Responsive theo text scale: Danh mục/Phòng xếp dọc từ 130% (`item_form_page.dart:558-572`), hai nút PrimaryBar xếp dọc từ 130% (`form_widgets.dart:429-446`), `_PickerBox` cho tên dài xuống dòng thay vì cắt (`item_form_page.dart:1099-1111`).
- Chip số tháng: visual 40dp, target 48dp (56 Comfort), có `Semantics(selected:)` (`:974-996`).
- Dòng xem trước ngày hết hạn ngay dưới ô số tháng giúp kiểm tra nhanh (`:756-769`), khớp mockup 06.
- Picker Danh mục/Phòng/Người phụ trách là bottom sheet chung (`showAppSheet`) có tìm kiếm và "+ Tạo mới" tại chỗ (`classifier_picker.dart:94-144`, `member_picker.dart:45-63`).
- `textInputAction.next` cho field một dòng, `newline` cho Ghi chú (`item_form_page.dart:538-540`). Giá dùng bàn phím số thập phân, chữ số tabular (`form_widgets.dart:238-244`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P1 | Accessibility | `MoneyField` luôn đặt Giá và tiền tệ trên một hàng. Ô tiền tệ rộng `textScaler.scale(104)` (`form_widgets.dart:267-285`). Ở 200% trên máy 360dp: 360 − 2×16 padding trang (`item_form_page.dart:916`) − 2×16 padding card (`form_widgets.dart:189`) − 12 gap − 208 = **76dp** cho ô Giá (measured, tính từ code), trừ padding 2×12 còn ~52dp cho chữ 32sp. Các cặp khác trong form đều xếp dọc từ 130% (`item_form_page.dart:560`, `form_widgets.dart:430`), riêng MoneyField thì không. | Ở 200% chỉ thấy khoảng 2–3 chữ số giá, không kiểm lại được "14.990.000" vừa nhập. Text scale 200% là nguyên tắc đã chốt. |
| P2 | Interaction | Tiền tệ là `DropdownButtonFormField` với toàn bộ `currencyDigits` (khoảng 160 mã, `lib/core/utils/currencies.dart:22-35, 87-89`), không có tìm kiếm (`form_widgets.dart:249-266`). Cài đặt lại dùng sheet có tìm kiếm cho cùng việc này (`currency_picker.dart:11-78`). | Menu dài phải cuộn để tìm mã ngoài 10 mã ưu tiên. Hai cách chọn tiền tệ khác nhau trong cùng app. |
| P2 | Accessibility | Ô tiền tệ không có nhãn hiện ra: `LabeledField(label: currencyLabel ?? '', hideLabel: true)`, comment ghi "A visible currency label has no l10n key yet" (`form_widgets.dart:277-282`). Mockup 06 có nhãn "Currency". Semantics đọc "Chọn tiền tệ" (`item_form_page.dart:654`), là câu lệnh chứ không phải tên field. | Người nhìn thấy một ô "VND ▾" không tên. Người dùng TalkBack nghe tên field là một mệnh lệnh. |
| P2 | Visual | Dòng xem trước luôn dùng màu `StatusColors.active.fg` + icon `shieldCheck` (`item_form_page.dart:598-600, 756-769`), cả khi ngày tính ra đã qua (ví dụ mua 2019 + 12 tháng). | Tín hiệu "còn bảo hành" (màu + icon) mâu thuẫn với ngày đã hết hạn. Người dùng có thể lưu sai mà không nhận ra. |
| P2 | Interaction | Mọi field text dùng chung `textCapitalization: sentences` và mặc định `autocorrect`/`enableSuggestions` = true (`item_form_page.dart:531-541`), kể cả Serial, Model, Mã vạch, Số hoá đơn (`:671-676, 844-863`). | Bàn phím gợi ý/tự sửa và viết hoa chữ đầu với mã máy như "sn4821…". Dễ nhập sai serial, mà serial là dữ liệu quan trọng khi bảo hành. |
| P2 | Visual | Tile ảnh/tệp 64dp có nút ⋮ `PopupMenuButton` (target 48dp, icon 20) đè góc trên-phải, không có nền/scrim (`attachment_strip.dart:22, 185-199`). Chạm vào thumbnail không làm gì: không xem trước được ảnh vừa thêm (`:146-206`). | Icon tối trên ảnh tối gần như không thấy (assumption, chưa xem render). Cách duy nhất để gỡ tệp là một nút khó thấy. Người dùng không kiểm được mình đã chụp đúng hoá đơn chưa. |
| P2 | Layout | Bước 3 của wizard render field trực tiếp trên nền trang, không có `FormCard` (`item_form_page.dart:830-873, 940`). Bước 1–2 đều nằm trong card trắng có tiêu đề. | Bước cuối trông như một màn khác: mất nhịp card, field nổi trên nền `surface` #F6FAF9. |
| P3 | Accessibility | Chip tháng chỉ có số "6/12/24/36", semantics chỉ là `button + selected` với chữ số (`item_form_page.dart:974-1008`). | TalkBack đọc "12, nút, đã chọn", không có đơn vị. Ngữ cảnh "Số tháng" nằm ở SegmentedButton phía trên. |
| P3 | Visual | Dòng mốc nhắc ghép số thô: "Nhắc trước: 30, 7, 0 ngày" (`item_form_page.dart:803-807`, `app_vi.arb:670`). Sheet lại gọi mốc 0 là "Đúng ngày cuối" (`offsets_sheet.dart:9-10`, `app_vi.arb:665`). | "0 ngày" khó hiểu và khác chữ trong sheet. Mockup cũng viết "0 days", nên đây là vấn đề copy, không phải lệch mockup. |
| P3 | Visual | Dòng "Tạo mới" hiện dấu cộng hai lần: `leading: Icon(AppIcons.plus)` + chữ "+ Tạo mới" (`classifier_picker.dart:138-141`, `member_picker.dart:57-60`, `app_vi.arb:12`). | Lặp thị giác. TalkBack đọc "cộng Tạo mới". |
| P3 | Visual | Số rời thay cho token `Space`: `SizedBox(height: 16)` (`item_form_page.dart:596`), `12` (`:563, 569, 836-864`), `8` (`:723-724`), `6` (`:760`), padding `16` (`:916`), `14` (`:1000`). | Không sai giá trị (đều nằm trên lưới 4dp), nhưng lệch quy ước dùng `Space.*`. |
| P3 | Layout | Ghi chú cố định 3 dòng (`minLines = maxLines = 3`, `item_form_page.dart:536-537, 870`). | Ghi chú dài (gia hạn bảo hành, theo spec §8.6 ghi vào Ghi chú) phải cuộn trong ô nhỏ. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | MoneyField xếp dọc từ 130%: ô Giá full width, ô tiền tệ full width bên dưới, cách `Space.md` (12dp). Dưới 130% giữ hàng ngang 104dp như hiện tại (measured, khớp mockup). | Cùng ngưỡng với `_classifierPair` và `PrimaryBar`. Ở 200% ô Giá được đủ ~296dp (proposed, tính như trên). | `form_widgets.dart:267-285`: `textScaleAtLeast(context, 1.3) ? Column(...) : Row(...)`. Không đổi API. |
| P2 | Đổi ô tiền tệ thành picker box (giống `_PickerBox`) mở sheet tìm kiếm của `showCurrencyPicker`. | Một cách chọn tiền tệ trong toàn app. Có tìm kiếm, 10 mã ưu tiên ở đầu (`currencies.dart:9-20`). | Để giữ chiều phụ thuộc core ← feature: thêm tham số `Future<String?> Function()? onPickCurrency` cho `MoneyField`, `item_form_page.dart` truyền `() => showCurrencyPicker(context, v.currency)`. Hoặc chuyển `currency_picker.dart` vào `lib/core/widgets/`. |
| P2 | Nhãn hiện cho ô tiền tệ: thêm key ARB `fieldCurrency` ("Tiền tệ"/"Currency"), bỏ `hideLabel`. Semantics label = nhãn này. | Khớp mockup 06. Tên field là danh từ, đọc nhất quán với các field khác. | `form_widgets.dart:277-282`. `item_form_page.dart:654`: truyền `l.fieldCurrency`. 20 ARB (máy dịch theo quy trình i18n hiện có). |
| P2 | Dòng xem trước lấy icon và màu theo trạng thái thật: tính `warrantyInfoOf(end, today, expiringSoonDays: …)` rồi dùng `statusPresentation(l, info.status).icon` + tone `StatusColors` tương ứng (đúng cách `WarrantyMeter` làm, `warranty_meter.dart:38-45`). Ngày đã qua thì đổi chữ thành dạng "Đã hết hạn …" (`remainingText`). | Trạng thái luôn có icon + chữ đúng nghĩa. Bắt lỗi nhập ngày ngay khi gõ. | `item_form_page.dart:597-600, 756-769`. Dùng lại `remainingText`/`statusPresentation`, không cần chuỗi mới. |
| P2 | Field mã máy (Serial, Model, Mã vạch, Số hoá đơn): `autocorrect: false`, `enableSuggestions: false`, `textCapitalization: TextCapitalization.characters`. | Không để bàn phím sửa mã. Viết hoa sẵn đúng dạng serial thường gặp. | Thêm 1 tham số `code: true` cho `_textField` (`item_form_page.dart:506-556`), dùng ở `:671, 844, 851, 858`. |
| P2 | Nút ⋮ của tile: thêm nền tròn `scheme.surface.withValues(alpha: 0.85)` ~28dp quanh icon, giữ target 48dp. Chạm thumbnail mở cùng menu đó (hoặc xem trước nếu muốn thêm mục "Xem"). | Nút thấy được trên mọi ảnh. Toàn bộ tile thành vùng chạm rõ ràng. | `attachment_strip.dart:185-199`: bọc `Icon` trong `DecoratedBox(shape: BoxShape.circle)`. Xem trước tệp staged cần route/viewer riêng: **để user quyết** (đổi flow). |
| P2 | Bước 3 của wizard: bọc `details` trong `FormCard(title: l.sectionProduct)`. Bước 2 cũng đang có tiêu đề card trùng nhãn bước, nên làm vậy là nhất quán. Chế độ Sửa giữ `CollapsibleSection` như mockup 06/06b. | Ba bước cùng một ngôn ngữ card. | `item_form_page.dart:940`: `[basic, purchase, [FormCard(title: …, children: details)]][_step]`. Bỏ các `SizedBox(height: 12)` trong `details` khi nằm trong card (FormCard đã chèn 12dp, `form_widgets.dart:194`). |
| P3 | Chip tháng: `Semantics(label: l.unitMonths(n))` (đã có key `unitMonths`, dùng ở `remaining_text.dart:17`); chữ hiển thị giữ số. | TalkBack đọc "12 tháng". | `item_form_page.dart:974-977`. |
| P3 | Dòng mốc nhắc dùng `offsetChipLabel` cho từng mốc rồi nối, ví dụ "Nhắc trước: 30 ngày, 7 ngày, đúng ngày cuối". | Cùng chữ với sheet. | `item_form_page.dart:802-811`. Có thể cần đổi `formRemOffsets` thành `{value}` không kèm "ngày". |
| P3 | Bỏ "+ " khỏi chuỗi `createNew` hoặc bỏ `leading` icon. Khuyên bỏ "+" trong chuỗi vì icon đã có. | Hết lặp dấu cộng. | ARB `createNew` (20 file). Kiểm chỗ khác dùng `createNew` mà không có icon (ví dụ tooltip FAB Household). |
| P3 | Thay số rời bằng `Space.lg`/`Space.md`/`Space.sm`. Riêng `6` (`:760`) và `14` (`:1000`) giữ nếu theo mockup. | Nhất quán token. | `item_form_page.dart` các dòng đã nêu. |
| P3 | Ghi chú: `minLines: 3, maxLines: 8` (proposed). | Thấy được ghi chú dài, vẫn gọn khi trống. | `_textField` nhận thêm `minLines`, hoặc đổi `maxLines` riêng cho Notes. |

### Proposed Visual Direction
- **Layout**: KEEP thứ tự field và cách chia 3 bước (đúng spec §8.6). Ba bước đều dùng FormCard. MoneyField xếp dọc từ 130%.
- **Colors**: KEEP. Dòng xem trước hết hạn lấy tone `StatusColors` theo trạng thái thật, không cố định `active`.
- **Typography**: KEEP (`labelLarge` cho nhãn, `titleMedium` cho tiêu đề card). Nhãn tiền tệ dùng cùng `LabeledField`.
- **Components**: Picker tiền tệ thành picker box + sheet tìm kiếm. Nút ⋮ của tile có nền.
- **Spacing**: dùng token `Space`. Các giá trị hiện tại giữ nguyên số.
- **Icons**: bỏ dấu "+" lặp. Dòng xem trước dùng icon trạng thái từ `statusPresentation`.
- **Interaction**: field mã máy tắt autocorrect/suggestions, viết hoa. Phần còn lại KEEP (reveal + announce, discard, step back).
- **Motion**: KEEP (`revealField` dùng `motionDuration`, `CollapsibleSection` dùng `AnimatedSize` có reduce motion).

### Before → After
**Current** → Ở 200%, hàng Giá chỉ còn ~76dp cạnh ô "VND ▾" 208dp không có nhãn. Đổi tiền tệ phải cuộn dropdown ~160 mục. Nhập 12 tháng cho đồ mua năm 2019 vẫn hiện khiên xanh "Hết hạn: 12/11/2020". Bước 3 là các ô trôi trên nền trang.
**Recommended** → Từ 130%: Giá full width, bên dưới là ô "Tiền tệ" full width. Chạm vào mở sheet tìm kiếm giống Cài đặt. Dòng xem trước đổi sang icon/màu "Hết hạn" kèm "Đã hết hạn 6 năm". Bước 3 nằm trong card "Chi tiết sản phẩm". Serial gõ ra chữ hoa, không bị autocorrect.

### Implementation Scope
Medium — `lib/core/widgets/form_widgets.dart` (`MoneyField`), `lib/features/items/presentation/item_form_page.dart`, `lib/features/attachments/presentation/attachment_strip.dart`, `lib/features/settings/presentation/currency_picker.dart` (tái dùng hoặc chuyển chỗ), ARB (`fieldCurrency`, có thể `createNew`, `formRemOffsets`). Golden `test/goldens/ui_goldens_test.dart` có thể phải regenerate.
