## Paywall (Premium)
Files: `lib/features/paywall/presentation/paywall_page.dart`, `lib/core/widgets/paywall_card.dart`, `lib/core/widgets/pro_badge.dart`, `lib/core/widgets/app_icon_button.dart` (nút đóng). Mockup: `docs/design/11-premium.html`. Spec: `docs/UI_UX_DESIGN.md` §8.15, §13.3.

Route: `/paywall?reason=<code>` (`lib/app/router.dart:166-170`), mở qua `openPaywall` (`paywall_card.dart:10-13`) từ `PaywallCard`, các gate `Blocked` (ví dụ `item_detail_page.dart:391`, `report_export_page.dart:85`, `security_section.dart:80`, `quick_add_sheet.dart:66`), Settings `premium_section.dart:58`, Reports `reports_page.dart:381`, backup wizard `backup_wizard_page.dart:286`.

### Current UX Assessment
Paywall “sạch”, không dark pattern: nút ✕ luôn ở góc (`paywall_page.dart:137-144`), không đếm ngược, gói năm chọn sẵn (`:31-38`), điều khoản dùng thử/gia hạn ghi ngay dưới CTA (`:103-107`, `:206-214`), Restore/Terms/Privacy luôn có kể cả khi offering lỗi (`:110-126`). CTA mua là điểm cam duy nhất trên màn (`:454-458`), đúng định hướng “cam chỉ cho CTA Premium”. Danh sách lợi ích đặt lý do mở paywall lên đầu (`benefitsFor(widget.reason)`, `:151`). Footer cố định ở text scale thường, cuộn theo list khi từ 130% (`:86`, `:176`, `:180`).

Điểm yếu: giá (thông tin quyết định) có hierarchy yếu; khi đang Restore thì nút Mua quay spinner với nhãn “Đang mua”; hai thẻ gói phụ đặt cạnh nhau không đổi layout khi chữ lớn; trạng thái lỗi offering là chữ trần; “đã sở hữu” bị báo như lỗi.

### What Works Well
- Escape route rõ: ✕ `AppIconButton` (48dp, Comfort có nhãn dưới icon), `context.pop(false)`; chỉ khoá khi đang gọi store (`paywall_page.dart:130-131`, `:142`), hợp lý vì sheet của Google Play là modal.
- Thẻ gói: trạng thái chọn có viền 2dp `primary` + nền `primaryContainer` + icon check, không chỉ màu (`paywall_page.dart:370-377`, `:401-405`); `Semantics(button, selected)` (`:365-368`).
- Loading có chữ đi kèm spinner (`paywall_page.dart:154-164`); lỗi có Retry (`:165-168`, `:287`).
- Spinner của nút Mua có `semanticsLabel` (`paywall_page.dart:461-466`), ít chỗ khác trong repo làm điều này.
- Kết quả mua: thành công tự đóng và trả `true` để màn gọi chạy tiếp (`paywall_page.dart:52-53`, đúng §13.3); huỷ không làm phiền (`:54-55`); pending có thông báo (`:56-57`).
- `ProBadge` có label semantics “Premium” và không dùng icon khoá (`pro_badge.dart:6-19`).
- `PaywallCard` inline, không pop-up (`paywall_card.dart:15`), CTA tonal không cạnh tranh với primary của màn chứa nó.

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Interaction | `_busy` dùng chung cho mua và khôi phục (`paywall_page.dart:29`, `:65`). Khi bấm “Khôi phục giao dịch”, `_BuyButton` nhận `busy: _busy` (`:97-101`) và hiện spinner với `semanticsLabel: l.paywallBuying` (`:460-466`); nút Restore chỉ bị disable, không có tiến trình (`:113-116`). | Người dùng thấy nút cam quay như đang trừ tiền dù chỉ bấm Restore; TalkBack đọc “Đang mua”. Gây lo ở đúng khoảnh khắc nhạy cảm nhất (tiền). |
| P2 | Visual | Giá trong thẻ gói là `Text(_priceLine(...))` không style, rơi về `bodyMedium` 14/400 (`paywall_page.dart:390`), thấp hơn tên gói `titleMedium` (`:389`) và ngang dòng trial `bodySmall` 14 (`:391-397`, `typography.dart:44-48`). Chữ trên thẻ được chọn vẫn là `onSurface` mặc định trên nền `primaryContainer` (`:370`), mockup dùng `onPrimaryContainer`. | Giá là thông tin quyết định nhưng mắt phải đọc kỹ mới thấy; ba dòng trong thẻ gần như cùng trọng lượng. |
| P2 | Layout | Hai gói phụ (tháng / trọn đời) luôn là `Row` 2 `Expanded` (`paywall_page.dart:322-335`). Ở text scale 200% mỗi thẻ còn khoảng 126dp bên trong padding 16 (`:382`), tên gói + giá + trial xuống nhiều dòng. Repo đã có quy ước xếp dọc từ `textScaleAtLeast(context, 1.3)` (`backup_wizard_page.dart:312-314`, `form_widgets.dart:430`). (Assumption: chưa render.) | Thẻ cao, chữ gãy giữa giá; khó so sánh gói với người dùng chữ lớn, đúng nhóm mục tiêu của app. |
| P2 | Visual | Lỗi tải offering chỉ là `Text` trần + `OutlinedButton` (`paywall_page.dart:283-289`): không icon, không style, không dùng `ErrorState`/`WarningCard` như các màn khác. | Trạng thái lỗi trông như layout bị vỡ; không nói rõ “không trừ tiền, kiểm tra mạng”. |
| P2 | Purpose/UX | `PurchaseAlreadyOwned` được báo chung với lỗi: `_say(l.paywallFailed)` (`paywall_page.dart:58-59`). | Người đã mua (đổi máy, cài lại) nhận “thất bại” thay vì được dẫn tới Khôi phục; dễ mua trùng hoặc bỏ cuộc. |
| P3 | Accessibility | Thẻ gói là nhóm chọn một nhưng semantics chỉ `button + selected` (`paywall_page.dart:366-368`), không có `inMutuallyExclusiveGroup`/`checked`. | TalkBack không đọc như nhóm radio; vẫn dùng được. |
| P3 | Layout | Header là `Row` avatar 64dp + title `headlineSmall` (`paywall_page.dart:225-250`); ở 200% “Smart Warranty Premium” (48sp) trong ~248dp gãy 3-4 dòng cạnh avatar. (Assumption.) | Header chiếm nửa màn đầu, đẩy gói giá xuống dưới. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Tách trạng thái bận của Mua và Khôi phục. | Feedback phải đúng hành động; không gợi ý “đang trừ tiền” khi chỉ khôi phục. | Thay `_busy` bằng enum nhỏ trong state (ví dụ `_Busy { none, buying, restoring }`). `_BuyButton` spinner chỉ khi `buying`; nút Restore (`paywall_page.dart:113`) hiện spinner 16dp + `semanticsLabel` khi `restoring`; mọi control vẫn disable khi khác `none`. |
| P2 | Nâng hierarchy của giá. | Giá là thông tin quyết định. | Ở `_PlanCard` (`paywall_page.dart:389-397`): giá dùng `titleMedium` + `FontFeature.tabularFigures()`; tên gói `labelLarge`; dòng trial `bodySmall` + `onSurfaceVariant`. Thẻ được chọn: chữ `onPrimaryContainer` (thêm `DefaultTextStyle.merge(style: TextStyle(color: selected ? scheme.onPrimaryContainer : null))`). |
| P2 | Gói phụ xếp dọc khi chữ lớn. | Đồng bộ quy ước repo, tránh gãy giá. | Trong `_Plans.build` (`paywall_page.dart:322`): `textScaleAtLeast(context, 1.3)` thì `Column(spacing: Space.md)`, ngược lại giữ `Row`. |
| P2 | Lỗi offering dùng component lỗi chung. | Nhất quán với các màn khác, giảm cảm giác “hỏng”. | Thay `_OfferingError` (`paywall_page.dart:275-291`) bằng `ErrorState` hoặc `WarningCard(text: l.paywallOfferingError, action: OutlinedButton(...))` (`lib/features/backup/presentation/backup_widgets.dart:13-53`); bổ sung một câu “Chưa có khoản nào bị trừ” nếu copy cho phép. |
| P2 | “Đã sở hữu” dẫn tới khôi phục. | Đúng ngữ cảnh, tránh mua trùng. | Ở `paywall_page.dart:58`: tách `PurchaseAlreadyOwned()` ra, gọi `_restore()` trực tiếp hoặc SnackBar có `SnackBarAction(label: l.paywallRestore, onPressed: _restore)`. Cần chuỗi l10n mới nếu muốn nói “Bạn đã sở hữu Premium”. |
| P3 | Semantics nhóm radio cho thẻ gói. | TalkBack đọc “đã chọn, 1 trong 3”. | `Semantics(inMutuallyExclusiveGroup: true, checked: selected, ...)` ở `paywall_page.dart:366`. |
| P3 | Header xếp dọc khi chữ lớn. | Giữ gói giá trong màn đầu. | `paywall_page.dart:225`: từ `textScaleAtLeast(context, 1.3)` dùng `Column` (avatar trên, title dưới) hoặc ẩn avatar. |

### Proposed Visual Direction
- Layout: KEEP thứ tự ✕ → header → lợi ích → gói năm → 2 gói phụ → CTA cố định → điều khoản → link. Chỉ thêm biến thể xếp dọc khi chữ lớn.
- Colors: KEEP. Cam `secondary` chỉ cho CTA mua; badge “Tiết kiệm” `primary` (`paywall_page.dart:406-422`); thẻ chọn `primaryContainer` + chữ `onPrimaryContainer`.
- Typography: giá `titleMedium` tabular; tên gói `labelLarge`; trial `bodySmall` muted.
- Components: lỗi offering dùng `WarningCard`/`ErrorState`; spinner riêng cho Restore.
- Spacing: KEEP (`Space.lg` padding thẻ, `Space.md` giữa thẻ).
- Icons: KEEP (`shieldCheck`, `check`, `x`).
- Interaction: trạng thái bận tách theo hành động; “đã sở hữu” dẫn tới Restore.
- Motion: KEEP (không có animation đáng kể).

### Before → After
**Current** → Bấm Restore thì nút cam quay “Đang mua”; giá 14/400 ngang dòng trial; 2 gói phụ chật ở chữ lớn; lỗi offering là chữ trần.
**Recommended** → Restore có spinner riêng, nút Mua đứng yên; giá nổi bật nhất trong thẻ; gói phụ xếp dọc ở 130%+; lỗi dùng `WarningCard` có hành động thử lại.

### Implementation Scope
Small — `lib/features/paywall/presentation/paywall_page.dart` (state bận, `_PlanCard`, `_Plans`, `_OfferingError`, `_Header`), thêm 1-2 chuỗi trong `lib/app/l10n/app_*.arb` nếu đổi copy “đã sở hữu”.
