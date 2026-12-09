## Item Detail (Chi tiết đồ)
Files: `lib/features/items/presentation/item_detail_page.dart`, `item_detail_widgets.dart`, `item_serial_row.dart`, `item_share_text.dart`, `item_delete_flow.dart`, `lib/features/warranty/presentation/warranty_meter.dart`, `status_badge.dart`, `remaining_text.dart`, `lib/features/reminders/presentation/next_reminder_text.dart`, `lib/features/attachments/presentation/attachment_strip.dart` (`showAddAttachmentSheet`, `ExistingAttachmentThumb`), `lib/core/widgets/undo_delete.dart`. Route `/item/:id` (`lib/app/router.dart:195`). Mockup `docs/design/07-item-detail.html`; spec `docs/UI_UX_DESIGN.md` §8.7.

### Current UX Assessment
Thứ tự từ trên xuống (`item_detail_page.dart:227-357`):
1. **Hero** (`DetailHero`): có ảnh thì 4:3, cao tối đa 220dp, nền blur, radius 24. Không có ảnh thì một hàng 80dp "icon danh mục + '+ Ảnh'" (`item_detail_widgets.dart:56-92, 136`).
2. **Tên** `titleLarge` + phụ đề "Hãng · Model · Phòng" (`item_detail_page.dart:162-169, 239-246`). Khi tên cuộn khuất, AppBar hiện tên (`:75-96, 193-195`).
3. **WarrantyMeter**: vòng 88dp nét 10 + icon trạng thái, `StatusBadge`, "Còn 1 năm 11 tháng" 20/28 bold, "Hết hạn: …". Semantics gộp thành một câu (`warranty_meter.dart:57-113`). Chưa có bảo hành thì có "Thêm bảo hành" (`:114-121`).
4. **Quick actions** tonal: "Mở hoá đơn" / "Gọi bảo hành", chỉ hiện khi có dữ liệu (`item_detail_page.dart:254-288`).
5. **Info card**: Ngày mua, Giá, Nơi mua, Số HĐ, Serial (ẩn + Hiện/Sao chép), Mã vạch, Người phụ trách (`:170-189, 289-292`).
6. **"Ảnh & giấy tờ (n)"** + nút "+", lưới 3 cột (`:293-315`).
7. **Card điều hướng**: Nhắc hạn (n sắp tới) [+], Hỗ trợ hãng › (`:318-346`).
8. **Ghi chú** (`:347-356`).

AppBar: Sửa (`AppIconButton`) + menu ⋮ (Nhân bản · Chia sẻ thông tin · divider · Xoá màu đỏ) (`:196-225`), đúng spec §8.7. Xoá không hỏi xác nhận, dùng snackbar Undo 5 giây + announcement (`undo_delete.dart:20-49`), đúng nguyên tắc "xác nhận hoặc Undo".

Hierarchy trả lời đúng câu hỏi chính ("còn bảo hành không / khi nào hết") ngay dưới hero. Màn gần như khớp mockup 07. Phần cần chỉnh: affordance của dòng Nhắc hạn, menu ⋮ chưa theo Comfort, và vài chi tiết copy/trạng thái.

### What Works Well
- WarrantyMeter: trạng thái luôn có icon + chữ + màu (vòng, badge, câu còn lại). Semantics gộp "Còn bảo hành. Còn 1 năm 11 tháng. Hết hạn: …" (`warranty_meter.dart:57-60`). Tone vòng lấy từ badge, không dùng màu ring của Home (comment `:39`).
- Hero không có ảnh là một hàng 80dp để thêm ảnh, không phải khối trang trí cao (`item_detail_widgets.dart:56-80`). Ảnh dùng `BoxFit.contain` trên nền blur nên không bị cắt hoá đơn (`:95-115`). Có `motionHero` tôn trọng reduce motion.
- Tiêu đề AppBar động theo vị trí tên (`item_detail_page.dart:75-96`): định hướng tốt khi cuộn dài.
- `DetailInfoRow` cao tối thiểu 48dp, xếp dọc từ 150% (130% với hàng có nút) (`item_detail_widgets.dart:221-266`). Giá trị dùng chữ số tabular.
- Serial ẩn mặc định, Hiện/Sao chép rõ ràng. Clipboard nhạy cảm tự xoá (`item_serial_row.dart:20-45`). Chia sẻ text cố ý bỏ serial/số HĐ/ghi chú (`item_share_text.dart:8`).
- Menu ⋮: Xoá tách bằng divider, chữ màu `error` (`item_detail_page.dart:215-222`). Undo vẫn chạy khi màn đã đóng (`undo_delete.dart:7-8`). `_leaving` giữ nội dung trong lúc xoá để không nháy "Không tìm thấy" (`item_detail_page.dart:101-102, 408`).
- Lưới tệp rỗng có ô "Thêm tệp" ngay trong lưới: một chạm để thêm tệp đầu tiên (`item_detail_widgets.dart:365-411`). Ô đang xử lý có semantics "Đang xử lý tệp" (`:413-432`).
- Loading / error (retry) / not found (Quay lại) đầy đủ (`item_detail_page.dart:104-121`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Interaction | Dòng "Nhắc hạn (n sắp tới)" có hai hành động: chạm dòng mở danh sách nhắc của đồ, `trailing` là nút "+" thêm nhắc (`item_detail_page.dart:321-337`). Không có caret ›. Dòng "Hỗ trợ hãng" ngay dưới lại có caret (`:338-344`). Spec §8.7 vẽ "Nhắc hạn (2 sắp tới) ›". | Hai dòng cạnh nhau, cùng là dòng điều hướng, nhưng affordance khác nhau. Dấu "+" kéo mắt, người dùng dễ không biết chạm dòng để xem nhắc. |
| P2 | Accessibility | Nút Sửa là `AppIconButton` (Comfort: icon + nhãn, 56dp) nhưng menu ⋮ là `PopupMenuButton` thường (`item_detail_page.dart:197-224`). | Ở Comfort View, cạnh "Sửa" có nhãn là một icon ⋮ không nhãn, khác chiều cao. Người dùng Comfort (đối tượng cần nhãn) không biết ⋮ chứa Xoá/Nhân bản. |
| P3 | Purpose/UX | Quick action luôn ghi "Gọi bảo hành" (`item_detail_page.dart:269-273`, `app_vi.arb:1213`), kể cả khi đồ đã hết hạn. Spec §8.7 dòng 532 nói hết hạn thì gợi ý khác. | Hứa "bảo hành" với đồ đã hết hạn. Người dùng có thể gọi với kỳ vọng sai. |
| P3 | Layout | Đang liệt kê tệp: hero là `SizedBox(height: 80)` trống (`item_detail_widgets.dart:53-55`). Có ảnh thì nhảy lên khung 4:3 tối đa 220dp (`:89-92`). | Trang giật một lần khi mở đồ có ảnh, đúng điều comment ở `:88` muốn tránh. Thường ngắn (DB local), nên chỉ là P3. |
| P3 | Purpose/UX | Tên danh mục không hiện ở đâu dưới dạng chữ: phụ đề chỉ có hãng/model/phòng (`item_detail_page.dart:162-169`). Danh mục chỉ là icon trong hero, và mất luôn khi có ảnh (`item_detail_widgets.dart:47-51, 81-87`). | Không kiểm được đồ đang nằm danh mục nào nếu không vào Sửa. Mockup 07 và spec cũng không có danh mục, nên ghi để **user quyết**. |
| P3 | Visual | Menu ⋮ chỉ có chữ, không icon (`item_detail_page.dart:206-223`). | Khó quét nhanh hơn, nhất là mục phá huỷ. M3 cho phép leading icon trong menu. |
| P3 | Visual | Chữ "còn lại" của meter dùng `fontSize: 20` rời trên `titleLarge` (`warranty_meter.dart:92-99`). Có lý do (design-tokens §2, vừa một dòng ở 360dp) nhưng là style ngoài `TextTheme`. | Không có token. Nơi khác muốn dùng lại cỡ 20/28 sẽ sao chép số. |
| P3 | Interaction | "Nhân bản" đưa sang trang chi tiết của bản sao (`item_detail_page.dart:398-402`). Thường nhân bản là để sửa ngay (serial, ngày mua khác). | Thêm một chạm "Sửa". Đây là đổi flow: **để user quyết**. |
| P3 | Interaction | Gọi hotline thất bại hiện `errGeneric` "Có lỗi xảy ra. Hãy thử lại." (`item_detail_page.dart:276-282`, `app_vi.arb:29`). | Máy không có app gọi điện thì thử lại vô ích. Thông báo không nói phải làm gì. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Dòng Nhắc hạn: `trailing` thành `Icon(AppIcons.caretRight)` như dòng Hỗ trợ. Thêm nhắc thực hiện trong trang `/item/:id/reminders`, trang này đã có nút thêm trên AppBar (`reminders_page.dart:262-265`). Nếu muốn giữ đường tắt "+", để user quyết. | Một mẫu dòng điều hướng thống nhất, khớp spec §8.7. | `item_detail_page.dart:330-335`. Có thể thêm `subtitle` "Nhắc lần tới: …" (đã có `nextReminderText`) để dòng có giá trị hơn con số đếm. |
| P2 | Menu ⋮ theo Comfort: dùng `MenuAnchor` + `AppIconButton(label: l.menuActionsFor(...) hoặc nhãn ngắn "Thêm", icon: dotsThreeVertical, onPressed: controller.open)`. | Cùng chiều cao và có nhãn như nút Sửa ở Comfort. Tooltip/semantics giữ nguyên. | `item_detail_page.dart:202-224`. `MenuAnchor` là widget M3 sẵn có, không thêm dependency. Mẫu này dùng lại được cho `household_page.dart:66` và `classifier_management_page.dart:65`. |
| P3 | Nhãn quick action theo trạng thái: `expired` → "Gọi hãng" (key mới, hoặc dùng `supportTitle`). Còn bảo hành → giữ "Gọi bảo hành". | Copy đúng thực tế, theo hướng spec §8.7. | `item_detail_page.dart:269-273`, dùng `info.status` đã có ở `:129`. 1 key ARB. |
| P3 | Hero khi đang liệt kê tệp: giữ khung 4:3 (max 220) trống màu `surfaceContainerHighest`, chỉ thu về 80dp khi biết chắc không có ảnh. | Giảm giật layout. | `item_detail_widgets.dart:53-55`. Chiều ngược lại (đồ không ảnh giật từ 220 xuống 80) cũng là giật, nên cách này chỉ đáng làm nếu đa số đồ có ảnh: assumption, **user quyết**. |
| P3 | (User quyết) Thêm danh mục vào phụ đề: "Hãng · Model · Danh mục · Phòng". | Thấy đủ phân loại không cần vào Sửa. | `item_detail_page.dart:162-169`, `category` đã có ở `:140-142`. |
| P3 | `PopupMenuItem` dùng `ListTile`/`leadingIcon` (`AppIcons.copy`, `shareNetwork`, `trash`). Icon xoá màu `error`. | Quét nhanh, mục phá huỷ nổi rõ. | `item_detail_page.dart:206-223`. Nếu chuyển sang `MenuAnchor` thì dùng `MenuItemButton(leadingIcon:)`. |
| P3 | Đưa style 20/28/700 tabular vào `typography.dart` (ví dụ gán cho role `headlineSmall` chưa dùng, hoặc một hằng `meterValue`), `WarrantyMeter` tham chiếu. | Có token, không số rời. | `lib/app/theme/typography.dart`, `warranty_meter.dart:92-99`. |
| P3 | Lỗi mở `tel:`: chuỗi riêng "Không mở được ứng dụng gọi điện" + hiện số để người dùng tự gọi/sao chép. | Thông báo dẫn tới hành động. | `item_detail_page.dart:276-282`. 1 key ARB. Có thể dùng chung với `support_page.dart:149-154`. |

Phần còn lại (hero, meter, info card, lưới tệp, xoá + Undo, serial): **KEEP — No meaningful change recommended.**

### Proposed Visual Direction
- **Layout**: KEEP thứ tự hero → tên → meter → quick actions → info → tệp → điều hướng → ghi chú. Dòng điều hướng thống nhất caret ›.
- **Colors**: KEEP (tone `StatusColors`, primaryContainer cho quick action, `error` cho Xoá).
- **Typography**: KEEP (`titleLarge` tên, `bodyMedium` nhãn/giá trị w600). Đưa cỡ 20/28 của meter thành token.
- **Components**: menu ⋮ theo Comfort (`MenuAnchor` + `AppIconButton`), menu item có icon.
- **Spacing**: KEEP (`Space.lg` giữa khối, `Space.xl` trước tiêu đề section, measured `item_detail_page.dart:238-316`, `item_detail_widgets.dart:153`).
- **Icons**: thêm `caretRight` cho Nhắc hạn, leading icon trong menu.
- **Interaction**: copy quick action theo trạng thái. Lỗi gọi điện có hướng dẫn.
- **Motion**: KEEP (`motionHero`).

### Before → After
**Current** → "Nhắc hạn (2 sắp tới) [+]" nằm cạnh "Hỗ trợ hãng ›". Ở Comfort, AppBar có "✎ Sửa" có nhãn cạnh "⋮" trơn. Đồ hết hạn vẫn có nút "Gọi bảo hành".
**Recommended** → "Nhắc hạn (2 sắp tới) ›" (có thể kèm "Nhắc lần tới: 13/12/2026"), cùng mẫu với "Hỗ trợ hãng ›". Ở Comfort, "⋮ Thêm" có nhãn, cùng chiều cao "Sửa". Đồ hết hạn hiện "Gọi hãng".

### Implementation Scope
Small — `lib/features/items/presentation/item_detail_page.dart`, `item_detail_widgets.dart` (hero placeholder nếu chọn), `lib/features/warranty/presentation/warranty_meter.dart` + `lib/app/theme/typography.dart` (token), ARB (1–2 key).
