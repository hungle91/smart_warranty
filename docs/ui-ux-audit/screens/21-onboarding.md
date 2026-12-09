## Onboarding (3 bước giới thiệu + Thiết lập nhanh)
Files: `lib/features/onboarding/presentation/onboarding_page.dart`, `lib/features/onboarding/presentation/quick_setup.dart`, `lib/core/widgets/themed_svg.dart`, `lib/core/widgets/pro_badge.dart`, `lib/features/settings/presentation/comfort_preview.dart` (chỉ dùng lại). Assets: `assets/illustrations/onboarding_receipts.svg`, `onboarding_reminders.svg`, `onboarding_privacy.svg`. Mockups: `docs/design/01-onboarding.html`, `01b-onboarding-reminders.html`, `01c-onboarding-privacy.html`, `01d-onboarding-quick-setup.html`. Spec: `docs/UI_UX_DESIGN.md` §8.1.

Route: `/onboarding` (router redirect tới đây cho tới khi `onboardingDoneProvider` true, `lib/app/router.dart:66-70`), bọc `ReadingWidth` qua `_reading` (`lib/app/router.dart:52-58`).

### Current UX Assessment
Onboarding bám sát mockup và spec §8.1: 3 trang `PageView` (illustration `ThemedSvg` theo theme, `headlineSmall` + `bodyLarge`), dots, nút chính 56dp `primaryActionStyle`, dòng note có icon dưới đáy, rồi trang Quick Setup (tiền tệ + Comfort View có preview). Không xin quyền ở onboarding (đúng spec). Back hệ thống lùi từng trang (`onboarding_page.dart:74-78`). Text scale lớn được tính tới: mỗi trang là `CustomScrollView` + `SliverFillRemaining`, illustration `FittedBox(scaleDown)` co lại trước khi chữ bị cắt (`onboarding_page.dart:234-248`).

Điểm yếu nhỏ: TalkBack không được báo khi sang trang mới; Skip bỏ qua luôn Quick Setup và link khôi phục; Quick Setup lặp lại shadow e1 hard-code và vài số rời.

### What Works Well
- Hierarchy rõ: 1 primary CTA/màn (`onboarding_page.dart:118-127`), Skip là `TextButton` thấp hơn, “Khôi phục bản sao lưu” chỉ hiện ở trang cuối, dưới CTA (`onboarding_page.dart:128-132`).
- Reduce motion: `animateToPage` và dots dùng `motionDuration` (`onboarding_page.dart:34-38`, `:162`).
- Title mỗi trang có `Semantics(header: true)` (`onboarding_page.dart:249-253`, `quick_setup.dart:52-59`); illustration bị loại khỏi semantics (`themed_svg.dart:45`).
- Dots có label “Trang x / y” thay vì đọc từng chấm (`onboarding_page.dart:163-165`).
- Chip tiền tệ: target `minHeight: 48` (`quick_setup.dart:247-248`), trạng thái chọn có cả viền `primary` + nền `primaryContainer`, `Semantics(selected:)` (`quick_setup.dart:231-243`).
- Hàng Comfort View: cả hàng tap được, `MergeSemantics` để Switch đọc kèm nhãn (`quick_setup.dart:145-176`); preview phản hồi tức thì.
- `ProBadge` ở note bước 3 (App Lock) cho Free: thành thật về tính năng trả phí, không dùng icon khoá mang nghĩa phạt (`onboarding_page.dart:137`, `pro_badge.dart:6-7`).
- Illustration đổi màu theo `ColorScheme` nên dark mode không bị “ảnh sáng” (`themed_svg.dart:34-54`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Accessibility | Bấm “Tiếp tục” đổi trang nhưng không có gì được announce: Semantics của `_Dots` không có `liveRegion` (`onboarding_page.dart:163-165`); `namesRoute` trên title (`:249-251`) không kích hoạt announcement vì đây không phải route mới. Trong khi `StepProgress` cùng repo đã có `liveRegion` cho đúng tình huống này (`lib/core/widgets/step_progress.dart:83-84`). | Người dùng TalkBack giữ focus ở nút “Tiếp tục”, không biết nội dung đã đổi; phải tự vuốt ngược lên để đọc. |
| P2 | Visual | Shadow e1 hard-code lần thứ 3 trong repo: `_cardShadow` (`quick_setup.dart:13-16`) trùng `FormCard` (`lib/core/widgets/form_widgets.dart:173-184`) và `reminder_card.dart:115,120`. `_Card` (`quick_setup.dart:120-131`) là bản sao của `FormCard` chỉ khác là không có title. | Đổi elevation token phải sửa nhiều chỗ; dễ lệch giữa các card “trắng nổi” trong app. |
| P3 | Purpose/UX | “Bỏ qua” gọi `_finish` (`onboarding_page.dart:94-97`), bỏ qua cả Quick Setup lẫn link khôi phục (`:128-132`). Mockup Skip trỏ tới Quick Setup (`docs/design/01-onboarding.html` link `href="01d-onboarding-quick-setup.html"`). Đã giảm nhẹ vì Home empty state vẫn có link khôi phục (`lib/features/items/presentation/home_empty_state.dart:54-57`) và tiền tệ đoán theo locale. | Người đổi máy bấm Skip mất một điểm vào khôi phục ngay lúc cần nhất; người cần Comfort View (người lớn tuổi) bỏ lỡ preview. |
| P3 | Visual | Số rời ngoài token: padding badge `horizontal: 10` (`quick_setup.dart:37`, không thuộc lưới 4dp), `SizedBox(height: 20)` (`quick_setup.dart:67`), icon note `size: 16` + `top: 2` (`onboarding_page.dart:207-208`). | Nhỏ; khó bảo trì khi token đổi. |
| P3 | Visual | Nhãn “Xem trước” dùng `bodySmall` (`quick_setup.dart:94-99`), trong repo `bodySmall` = 14/400 (`lib/app/theme/typography.dart:44-48`), bằng cỡ dòng hint ngay trên (`quick_setup.dart:161-166`). Mockup là eyebrow 12/600 (`01d-onboarding-quick-setup.html`, “Preview”). | Nhãn section trông như câu body, ranh giới giữa toggle và preview mờ. |
| P3 | Layout | Chip tiền tệ là `Row` các `Expanded` (`quick_setup.dart:197-210`); với 4 chip (khi locale không thuộc VND/USD/EUR, `:193-196`) ở text scale 200%, “VND ₫” trong ~70dp sẽ xuống 2 dòng. Repo đã có pattern chuyển layout ở `textScaleAtLeast(context, 1.3)` (`lib/core/widgets/form_widgets.dart:430`). (Assumption: chưa render thử.) | Chip cao không đều, chữ gãy; vẫn dùng được. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Announce trang mới khi đổi trang. | Ngang hàng với wizard (`StepProgress` đã làm); TalkBack cần biết nội dung đổi. | Thêm `liveRegion: true` vào `Semantics` của `_Dots` (`onboarding_page.dart:163`), label đã có dạng “Trang 2 / 3”. Trang Quick Setup không có dots: bọc title (`quick_setup.dart:52`) bằng `Semantics(liveRegion: true)`, hoặc gọi `SemanticsService.sendAnnouncement` trong `onPageChanged` (`onboarding_page.dart:102`) như `lib/core/widgets/undo_delete.dart:44`. |
| P2 | Gom shadow e1 thành một token dùng chung. | Một nguồn cho elevation “card trắng” light theme. | Thêm vào `lib/app/theme/` một hằng (ví dụ `const elevationE1 = [BoxShadow(...), BoxShadow(...)]`, giá trị giữ nguyên `0x0F0F172A`, offset 1/2, blur 2/8), dùng trong `quick_setup.dart:13-16`, `form_widgets.dart:173-184`, `reminder_card.dart:115,120`. Có thể cho `FormCard.title` nullable để `_Card` dùng lại `FormCard`. |
| P3 | Cho user quyết: “Bỏ qua” nhảy tới trang Quick Setup thay vì kết thúc ngay. | Khớp mockup; giữ điểm vào khôi phục và Comfort View ở chỗ người mới hay đổi máy nhìn thấy. Đổi flow nên để user chốt. | `onPressed: () => _go(steps.length)` thay vì `_finish` ở `onboarding_page.dart:95`. Nút “Bắt đầu” ở trang cuối vẫn hoàn tất. |
| P3 | Nhãn “Xem trước” dùng `labelMedium` (12/600) + `onSurfaceVariant`. | Đây là nhãn section, không phải nội dung; 12sp hợp lệ cho label (sàn 14sp chỉ áp cho nội dung). | Đổi `bodySmall` thành `labelMedium` ở `quick_setup.dart:96`. |
| P3 | Thay số rời bằng token. | Lưới 4dp + `Space`. | `horizontal: 10` thành `Space.md` (12) hoặc `Space.sm` (8) ở `quick_setup.dart:37`; `20` thành `Space.xl` (24) hoặc `Space.lg` (16) ở `quick_setup.dart:67`. |
| P3 | Chip tiền tệ chuyển sang `Wrap` khi text scale từ 1.3 trở lên. | Tránh gãy chữ ở 200%. | Trong `_CurrencyChipsState.build` (`quick_setup.dart:197`): nếu `textScaleAtLeast(context, 1.3)` dùng `Wrap(spacing: Space.sm, runSpacing: Space.sm)` với chip `minWidth` cố định, ngược lại giữ `Row`. |

### Proposed Visual Direction
- Layout: KEEP. Cấu trúc illustration → title → body → dots → CTA → note giữ nguyên.
- Colors: KEEP. Teal primary cho CTA/dots; cam chỉ xuất hiện trong illustration và `ProBadge`.
- Typography: KEEP `headlineSmall`/`bodyLarge`; riêng nhãn “Xem trước” dùng `labelMedium`.
- Components: `_Card` dùng lại `FormCard`/token e1 chung.
- Spacing: dùng `Space.*` thay `10`/`20`.
- Icons: KEEP (Phosphor qua `AppIcons`, note 16dp).
- Interaction: tuỳ user chốt, Skip có thể dẫn tới Quick Setup.
- Motion: KEEP (`motionDuration`, reduce motion).

### Before → After
**Current** → Đổi trang im lặng với TalkBack; Skip vào thẳng Home; Quick Setup có shadow và số rời riêng.
**Recommended** → Mỗi lần đổi trang đọc “Trang 2 / 3” (live region); Skip tuỳ chọn dừng ở Quick Setup; card Quick Setup dùng chung token e1 với `FormCard`.

### Implementation Scope
Small — `lib/features/onboarding/presentation/onboarding_page.dart`, `lib/features/onboarding/presentation/quick_setup.dart`, `lib/core/widgets/form_widgets.dart` (nếu gom token e1), một file token trong `lib/app/theme/`.
