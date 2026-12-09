# Smart Warranty — UI/UX Audit & Modernization Report

Ngày audit: 2026-12-09 · Phiên bản code: `main` @ `ca68e32` (app `1.1.4+15`, `pubspec.yaml:19`) · Phạm vi: 25 màn hình/luồng, Android.
Đây là audit **read-only**: không file source, config hay dependency nào bị sửa. Chỉ tạo các file trong `docs/ui-ux-audit/`.

Tài liệu đi kèm:
- [01-inventory.md](01-inventory.md): danh sách màn, dialog/sheet/menu, component, trạng thái, flow, gesture.
- [screens/](screens/): 25 file review từng màn (bảng §6).

---

## 1. Executive Summary

**Sức khoẻ UI/UX tổng thể: tốt, mức trưởng thành cao.** Không có vấn đề P0. 6 vấn đề P1, 67 P2, 92 P3 trên 25 màn. Phần lớn P2/P3 là polish và nhất quán, không phải lỗi chặn tác vụ.

**Điểm mạnh lớn nhất**
- Design system có thật, tập trung và được tuân thủ: `buildTheme` (`lib/app/theme/app_theme.dart:11`), token `Space`/`Radii` (`spacing.dart`), `StatusColors` ThemeExtension (`status_colors.dart:14`), `Motion` + reduce motion (`motion.dart`). Grep toàn bộ `lib/features` chỉ thấy 10 chỗ hex hard-code ngoài theme, và phần lớn là bản sao một shadow.
- Accessibility vượt mức thường gặp: trạng thái luôn có icon + chữ (`status_presentation.dart:5-22`), 84 chỗ `Semantics`, custom semantics action thay cho long-press (`item_card.dart:105-110`), Comfort View cho người lớn tuổi (chữ ×1.3, target 56 dp, nhãn dưới icon: `comfort.dart`, `app_icon_button.dart`), bố cục tự xếp dọc khi chữ ≥130%, sàn chữ 14 sp (`typography.dart:42-47`).
- Mọi màn có đủ loading/empty/error, kể cả các trạng thái hiếm (DB mở lỗi, khoá bị mất, snapshot: `home_page.dart:318-436`). Hành động phá huỷ có Undo hoặc xác nhận.
- Không dark pattern ở paywall, thoát dễ (`22-paywall.md`).

**Vấn đề chính (theo nhóm)**
1. **Không gian nội dung khi chữ lớn**: header, search, segment, banner của Home và Reminders nằm ngoài vùng cuộn. Ở text scale 200%, vùng list bị ép mạnh, đúng với nhóm người dùng Comfort View (`home_page.dart:164-194`, `reminders_page.dart:271-350`).
2. **Hierarchy chữ trên ItemCard bị đảo**: "còn bao lâu" (câu trả lời chính) là chữ nhỏ nhất, 12 sp (`status_badge.dart:50`).
3. **Một số màn cũ hơn chưa theo pattern mới**: Restore wizard đặt CTA trong body (`restore_wizard_page.dart:98,175,242,334,377`), trong khi Backup dùng `PrimaryBar` docked.
4. **Token chưa phủ hết**: role `titleSmall` dùng ở 10 chỗ nhưng không định nghĩa (`typography.dart:6-57`); shadow e1 chép tay 4 nơi; nút xác nhận phá huỷ chép 4 lần; 3 kiểu hiển thị lỗi, 3 kiểu progress, 3 kiểu `SegmentedButton`.
5. **Vài lỗi tương tác cục bộ có tác động thật**: nút đèn ở Code scan có thể bị AppBar trong suốt chặn chạm (`mobile_camera_view.dart:47-49`, `code_scan_page.dart:90-103`); ô Giá còn ~76 dp ở 200% (`form_widgets.dart:267-285`); dòng xem trước hạn bảo hành luôn hiện màu "còn hạn" kể cả khi đã hết (`item_form_page.dart:598-600,756-769`).

**Cơ hội**
Phần lớn cải thiện là **siết hệ thống hiện có**, không phải redesign: định nghĩa đủ type role, gom shadow/banner/nút phá huỷ thành component, và đưa header vào vùng cuộn. Chi phí thấp đến trung bình, không cần dependency mới, không đổi business logic.

---

## 2. Top Improvements

Sắp theo tác động thực (tần suất × mức độ × số người bị ảnh hưởng). Đây không phải xếp hạng màn tốt/xấu.

| # | Priority | Cải thiện | Bằng chứng | Màn |
| --- | --- | --- | --- | --- |
| 1 | P1 | Cho header (greeting/tiêu đề tab), banner và segment **cuộn cùng list** ở Home và Reminders; search có thể giữ cố định | `home_page.dart:164-194`; `reminders_page.dart:271-350` | [01](screens/01-home.md), [09](screens/09-reminders.md) |
| 2 | P1 | Nâng chữ "thời gian còn lại" trên `StatusBadge` từ `labelMedium` 12 sp lên `labelLarge` 14/600 | `status_badge.dart:50` (measured 12 sp) vs metadata 14 sp `item_card.dart:180` | [01](screens/01-home.md) |
| 3 | P1 | Đưa nút đèn Code scan ra khỏi vùng AppBar (`SafeArea` hoặc thanh đáy) | `mobile_camera_view.dart:47-49` (top 16 dp) dưới `extendBodyBehindAppBar` `code_scan_page.dart:90-103` | [03](screens/03-code-scan.md) |
| 4 | P1 | `MoneyField` xếp dọc khi `textScaleAtLeast(context, 1.3)`, như các cặp khác; dùng sheet tiền tệ có tìm kiếm (`currency_picker.dart`) thay dropdown ~160 mã | `form_widgets.dart:249-285`; pattern xếp dọc `form_widgets.dart:430`, `item_form_page.dart:560` | [05](screens/05-item-form.md) |
| 5 | P1 | Restore wizard theo khung Backup: `PrimaryBar` docked (có secondary Quay lại/Huỷ), heading bước `titleLarge`, màn thành công cùng hero với Backup | `restore_wizard_page.dart:98-102,175-185,242-246,334-357,363-382`; mẫu `backup_wizard_page.dart:57-116,197,629-642` | [25](screens/25-restore-wizard.md) |
| 6 | P2 | Dòng xem trước hạn bảo hành dùng đúng tone theo ngày tính ra (`warrantyInfoOf` + `statusPresentation`), không cố định "active" | `item_form_page.dart:598-600,756-769` | [05](screens/05-item-form.md) |
| 7 | P2 | Định nghĩa `titleSmall` trong `typography.dart` (14/20/600, proposed) để 10 header nhóm/section theo token | 10 chỗ: `home_page.dart:313`, `scan_review_page.dart:385`, `reminder_form_page.dart:334`, `reports_page.dart:376`, `report_export_page.dart:190,227`, `attachment_strip.dart:374`, `csv_export_page.dart:73`, `security_section.dart:168` (+ gallery) | §5, §7 |
| 8 | P2 | Gom component lặp: `Shadows.e1/e2` (4 bản sao), nút xác nhận phá huỷ (4 bản sao), một `NoticeCard` cho banner hệ thống (2 bản sao, không icon) | `form_widgets.dart:171-184,461-468`, `quick_setup.dart:13-16`, `reminder_card.dart:98-125`; `danger_zone.dart:142-146`, `key_reset_dialog.dart:75-79`, `classifier_dialogs.dart:28-32`, `household_page.dart:128-132`; `backup_reminder_banner.dart:19-49`, `key_reset_banner.dart:20-50` | §7 |
| 9 | P2 | Thông báo TalkBack khi tác vụ dài kết thúc (backup, restore, OCR đọc xong) | `backup_wizard_page.dart:638-642`, `step_progress.dart:82-84`, `restore_wizard_page.dart:325-331,365-369`, `04-scan-review.md` | [24](screens/24-backup-wizard.md), [25](screens/25-restore-wizard.md), [04](screens/04-scan-review.md) |
| 10 | P2 | Hàng chip Home: chip Sort hiển thị giá trị đang chọn; đưa Sort/Danh mục/Phòng lên trước 3 chip trạng thái (trùng chức năng với tile overview) | `home_filter_bar.dart:116-151,280-288` | [01](screens/01-home.md) |

---

## 3. Technology & Architecture Overview

Tất cả đã xác minh từ manifest và source.

| Mục | Giá trị | Bằng chứng |
| --- | --- | --- |
| Ngôn ngữ / framework | Dart `^3.14.0`, Flutter (CI 3.50.1) | `pubspec.yaml:21`, `CLAUDE.md` |
| UI toolkit | Material 3 (`useMaterial3: true`) qua package `material_ui` (re-export Material) | `pubspec.yaml:32`, `app_theme.dart:28`, mọi file presentation import `package:material_ui/material_ui.dart` |
| Nền tảng | Android only (chỉ có `android/`), `minSdk = 26`, `compileSdk = 37` | `android/app/build.gradle.kts:33,44` |
| Kiến trúc | Feature-first + layered (presentation → application → domain ← data), mỗi feature có `providers.dart` | `lib/features/*/`, `CLAUDE.md` |
| State | Riverpod 3 (`flutter_riverpod ^3.5.0`), provider viết tay; UI là `ConsumerWidget`/`ConsumerStatefulWidget`, `AsyncValue` cho loading/error | `pubspec.yaml:37`, ví dụ `home_page.dart:91-106` |
| Navigation | `go_router ^18.1.4`, `StatefulShellRoute.indexedStack` 4 tab trong `AppShell` (`NavigationBar`), route modal/full ngoài shell, redirect onboarding, deep link notification `sw://` | `router.dart:60-220`, `app_shell.dart:26-52`, `notification_links.dart` |
| Theme | Light/dark, theme mode từ settings, dynamic color tuỳ chọn (chỉ nhóm primary), Comfort View | `app.dart:24-67`, `app_theme.dart:11-26` |
| Typography | Be Vietnam Pro 400/500/600/700 đóng gói | `pubspec.yaml:111-118`, `typography.dart` |
| Icon | Phosphor qua `AppIcons` (codepoint chép tay vì `phosphor_flutter` 2.1.0 không compile trên Flutter 3.50) | `lib/app/theme/phosphor_icons.dart`, `CLAUDE.md` Gotchas |
| Illustration | SVG tô màu theo theme | `themed_svg.dart`, `assets/illustrations/*.svg` (4 file) |
| l10n / a11y hooks | 20 ngôn ngữ ARB, `Semantics` (84 chỗ), `MediaQuery.textScalerOf`, `disableAnimationsOf`, `SemanticsService.sendAnnouncement` | `lib/app/l10n/`, `motion.dart:14-15`, `undo_delete.dart:44-48` |

**ui-ux-pro-max: có dùng.** Skill có ở `~/.claude/skills/ui-ux-pro-max/`. Đã chạy:
- `--design-system "warranty tracker household utility privacy"`: trả về style "Minimalism & Swiss Style" (xác nhận hướng hiện tại). Palette navy `#1E3A5F` + accent `#22C55E` và font Outfit/Work Sans **không áp dụng** (lý do ở §4).
- `--domain ux`: "form validation error summary" (focusable error summary, announce lỗi: củng cố đánh giá `revealField` + announce ở Item form), "destructive action confirmation undo" (xác nhận Undo/confirm pattern), "loading skeleton progressive" (loading theo thời gian chờ, tránh spinner nháy: dùng cho §5 Components). "swipe action discoverability list" không có match trong database, nên đánh giá swipe dựa trên Quick Reference `swipe-clarity`/`gesture-alternative` của skill.
- `--stack flutter "accessibility semantics tap target"`: `Semantics`, test TalkBack, `MediaQuery.textScalerOf` (khớp code hiện tại).
- Quick Reference §1–§9 của skill dùng làm checklist khi review từng màn.

---

## 4. Design Direction

**Định hướng: "Calm, trustworthy household utility": tiến hoá Soft UI trên Material 3 hiện có, không thay identity.**

Cơ sở chọn:
- **Product category**: tiện ích quản lý tài sản gia đình, local-first, privacy-first. Cần cảm giác đáng tin, gọn, dễ đọc; không cần visual "vibrant".
- **Người dùng**: hộ gia đình, có cả người lớn tuổi (Comfort View tồn tại vì lý do này: `comfort.dart:5-7`, `docs/design/design-tokens.md` §5).
- **Tần suất**: thưa (mua đồ mới, có nhắc hạn, đồ hỏng). Mỗi màn phải hiểu được trong vài giây, không dựa vào gesture ẩn.
- **Mật độ**: trung bình. Màn quan trọng nhất là danh sách đồ + trạng thái, nên ưu tiên quét nhanh: tên → trạng thái (icon + chữ) → thời gian còn lại → metadata.
- **Nền tảng**: Android. iOS dự kiến.
- **Maintainability**: theme tập trung, core widgets dùng chung. Hướng đi là siết token, không thêm thư viện.

Không áp dụng palette/font của ui-ux-pro-max vì app đã có identity teal `#0F766E` + Be Vietnam Pro (hỗ trợ dấu tiếng Việt tốt, dùng cả cho PDF), contrast đạt (§5). Đổi sẽ tốn công, phá nhận diện, và accent xanh lá sẽ va với màu trạng thái `active`. Không có bằng chứng lợi ích UX.

### (a) Nguyên tắc UX phổ quát
- Trạng thái luôn có icon + chữ, không chỉ màu (giữ).
- Một primary CTA mỗi màn; secondary cam tối đa 1 chỗ/màn (`design-tokens.md` §1.1).
- Thông tin trả lời câu hỏi chính của màn phải nổi nhất về type, không nhỏ hơn metadata.
- Nội dung chính không bị phần cố định chiếm quá nửa viewport ở text scale 200%.
- Hành động phá huỷ: Undo cho xoá mềm, dialog xác nhận cho xoá vĩnh viễn, màu `error` cho mục/nút phá huỷ.
- Feedback sau mọi thao tác ghi; tác vụ dài có tiến trình **và** thông báo khi xong (cả cho TalkBack).
- Không có hành động chỉ làm được bằng gesture.
- Progressive disclosure cho form dài.

### (b) Design system dùng chung
Giữ nền: teal primary, cam secondary hạn chế, Be Vietnam Pro, lưới 4 dp, card radius 16 + e1 (light) / phân lớp `surfaceContainer*` (dark), sheet/dialog radius 24, Phosphor Regular (Fill cho active). Việc cần làm là siết: đủ type role, hằng số shadow, component cho banner/nút phá huỷ/section header/CTA đáy màn (§5).

### (c) Quy ước nền tảng (Android / M3)
`NavigationBar` 4 tab có label; `AppBar` chuẩn (không cần large title); predictive back qua `PopScope`; target 48 dp; snackbar cho feedback; bottom sheet modal có drag handle; FAB cho hành động tạo chính ở Home.

Khi làm iOS (định hướng, chưa có code để đánh giá):
- **Giữ thống nhất (brand)**: màu, chữ, card, status badge, icon, illustration, cấu trúc màn.
- **Theo nền tảng**: back swipe, haptic mapping, kiểu menu phá huỷ (action sheet), cân nhắc thay FAB extended bằng nút "+" trên app bar.

### (d) Toolkit làm được gì
Mọi đề xuất dùng widget Flutter Material có sẵn: `ThemeData`/`TextTheme`/`ThemeExtension`, `Card`, `ListTile`, `CustomScrollView`/`SliverAppBar`/`SliverList`, `FilterChip`/`ChoiceChip`, `SegmentedButton`, `Badge`, `showModalBottomSheet` (qua `showAppSheet`), `AnimatedSize`/`AnimatedSwitcher`, `Semantics`, `AutofillGroup`, `MediaQuery.textScalerOf`. **Không cần dependency mới.**

---

## 5. Global Design System

Ánh xạ vào cách repo tổ chức UI: `lib/app/theme/*.dart` (token), `lib/core/widgets/*.dart` (component dùng chung). Đa số mục là **KEEP**; thay đổi được đánh dấu rõ.

### 5.1 Color

Giá trị **measured** từ `lib/app/theme/color_schemes.dart` và `status_colors.dart`. Contrast tính theo WCAG từ hex (script tính, không đo trên ảnh).

| Role | Light | Dark | Contrast (measured) | Ghi chú |
| --- | --- | --- | --- | --- |
| primary / onPrimary | `#0F766E` / `#FFFFFF` | `#5EEAD4` / `#042F2E` | L 5.47:1 · D primary trên surface 12.54:1 | KEEP |
| secondary / onSecondary | `#C2410C` / `#FFFFFF` | `#FDBA74` / `#2B1404` | L 5.18:1 · D 10.34:1 | KEEP, chỉ cho CTA Premium/nhấn |
| background (`surface`) | `#F6FAF9` | `#0B1514` | — | KEEP |
| surface card (`surfaceContainerLowest`) | `#FFFFFF` | `#13201F` | — | KEEP |
| surface variant (`surfaceContainer`) | `#EEF4F3` | `#1A2B29` | — | KEEP |
| dialog/sheet (`surfaceContainerHigh`) | `#FFFFFF` | `#223533` | D chữ chính 11.28:1, chữ phụ 5.88:1 | KEEP |
| text primary (`onSurface`) | `#0F172A` | `#E6F2F0` | ≥16:1 | KEEP |
| text secondary (`onSurfaceVariant`) | `#475569` | `#9FB3B0` | L 7.58:1 trên card · D 7.61:1 | KEEP |
| border control (`outline`) | `#6B7F7C` | `#6E8C88` | L 4.24:1 · D 4.60:1 | KEEP: dùng cho viền control tương tác |
| divider (`outlineVariant`) | `#CBD5D3` | `#2A3D3B` | L 1.50:1 · D 1.46:1 | **Chỉ cho divider**. Đang làm viền tile tương tác ở `home_overview.dart:197`, dưới 3:1 non-text. Proposed: đổi sang `outline` cho viền control (tile đã có chữ nên đây là P3) |
| success = `StatusColors.active` | `#166534` / `#DCFCE7` | `#86EFAC` / `#14352A` | L 6.49:1 · D 9.51:1 | KEEP |
| warning = `StatusColors.expiringSoon` | `#92400E` / `#FEF3C7` | `#FCD34D` / `#3A2E10` | L 6.37:1 · D 9.23:1 | KEEP |
| error | `#B91C1C` (container `#FEE2E2`) | `#FCA5A5` (container `#3B1A1A`) | L 6.47:1 trên card | KEEP |
| info | `primaryContainer` `#E3F4F1` / `onPrimaryContainer` `#0B4F4A` | `#14352F` / `#B5F3EA` | L 8.28:1 | KEEP. Proposed dùng cho `NoticeCard` (banner hệ thống) |
| ring active / expiring / expired | `#16A34A` / `#D97706` / `#DC2626` | `#34D399` / `#FBBF24` / `#F87171` | L 3.30 / 3.19 / 4.83 trên card · D ≥6:1 | KEEP: đạt 3:1 non-text, luôn có chú giải chữ |
| scrim | `#0F172A` @40% | như light | — | KEEP |

Trạng thái tương tác: dùng state layer M3 mặc định (hover/pressed/focus) qua `InkWell`/button theme. KEEP.
Lưu ý: `secondaryContainer` cố ý bằng `primaryContainer` (`color_schemes.dart:13-15`) để chip/indicator không chuyển cam. Hệ quả: hai nền swipe Done/Snooze trùng màu (`reminder_card.dart:264,273`). Proposed: dùng tone `StatusColors.active.bg` cho Done và `expiringSoon.bg` cho Snooze, kèm icon + chữ như hiện tại (chi tiết ở `09-reminders.md`).

**Không đổi palette.** Không có cặp màu chữ nào dưới 4.5:1.

### 5.2 Typography

Family: Be Vietnam Pro (`typography.dart:3`). Đơn vị Flutter là logical pixel (sp được `TextScaler` nhân). `height` = line height / size.

| Role | Size / line height | Weight | Letter spacing | Trạng thái |
| --- | --- | --- | --- | --- |
| display (`displaySmall`) | 36 / 44 | 700 | M3 default | measured `typography.dart:7-11`, KEEP |
| headline (`headlineSmall`) | 24 / 32 | 700 | default | measured, KEEP (tiêu đề tab/màn) |
| title (`titleLarge`) | 22 / 28 | 600 | default | measured, KEEP |
| title (`titleMedium`) | 16 / 24 | 600 | default | measured, KEEP |
| **title (`titleSmall`)** | **14 / 20** | **600** | 0.1 | **proposed**: hiện không định nghĩa (rơi về M3 14/20/500). Dùng cho header nhóm/section (10 chỗ). 600 để khớp thang weight 600/700 của repo |
| body (`bodyLarge` / `bodyMedium`) | 16 / 24 · 14 / 20 | 400 | default | measured, KEEP |
| caption (`bodySmall`) | 14 / 20 | 400 | default | measured (nâng từ 12), KEEP |
| label (`labelLarge`) | 14 / 20 | 600 | default | measured, KEEP. Proposed dùng cho chữ `StatusBadge` trên list |
| label (`labelMedium` / `labelSmall`) | 12 / 16 | 600 / 500 | default | measured. Chỉ cho badge rất ngắn (PRO, đếm), nhãn trục, nav label |

Số trong giá, ngày, đếm: `FontFeature.tabularFigures()` (đã dùng: `form_widgets.dart:244,352`, `home_overview.dart:223`). KEEP.
Hai fontSize rời trong widget: `warranty_meter.dart:95` (20, ngoại lệ có ghi ở `design-tokens.md` §2) và `warranty_ring.dart:76` (28). Proposed: giữ giá trị nhưng lấy từ role gần nhất (`titleLarge.copyWith(fontSize: 20)`), hoặc ghi lý do bằng comment. P3.

### 5.3 Spacing

Thang hiện có, giữ nguyên: `Space` 4 / 8 / 12 / 16 / 24 / 32 / 48 + `fabClearance` 96 (`spacing.dart:2-14`).
- Lề màn 16, giữa section 24, giữa item list 8 (`design-tokens.md` §3.1). KEEP.
- Literal lặp lại cần token hoá: top tiêu đề tab `20` ở `reminders_page.dart:277`, `reports_page.dart:45`, `settings_page.dart:42` (Home viết `Space.xl - Space.xs` ở `home_header.dart:32`). Proposed: hằng số `Space.pageTop = 20` dùng chung cho 4 tab (giữ 20 để không đổi layout).
- Padding dọc `14` (`reminder_card.dart:134`, `backup_widgets.dart:101`, `backup_wizard_page.dart:669`) và `10` (`item_card.dart:118`): proposed `Space.md` (12), hoặc giữ kèm lý do. P3.

### 5.4 Shape

`Radii` sm 8 / md 12 / lg 16 / xl 24 / full 999 (`spacing.dart:16-22`). KEEP.
- Small 8: chip, badge chữ nhật. Medium 12: input, nút trong nội dung, tile. Large 16: card, nút chính 56 dp. XL 24: sheet, dialog, hero card. Full: FAB, search, status badge.
- Lệch: `reminder_card.dart:148` radius 10 → proposed `Radii.md`. Badge lượt OCR `Radii.sm` (`quick_add_sheet.dart:217`) khác `StatusBadge`/`ProBadge` dùng `Radii.full` → proposed `Radii.full` cho mọi pill badge. Radius 3 của thanh `StepProgress` (`step_progress.dart:38`) là nửa chiều cao bar 6 dp, KEEP.

### 5.5 Elevation

Theo `design-tokens.md` §3.3: e1 card, e2 thanh dính/FAB, e3 sheet/dialog; dark không bóng.
- Card theme: elevation 1 + shadow color `0x290F172A` (`app_theme.dart:87-96`). KEEP.
- **Proposed**: thêm `abstract final class Shadows { static const e1 = [...]; static const e2 = [...]; }` cạnh `spacing.dart` (hoặc trong `app_theme.dart`), thay 4 bản sao: `form_widgets.dart:173-184` (FormCard), `form_widgets.dart:461-468` (PrimaryBar e2), `quick_setup.dart:13-16`, `reminder_card.dart:113-123`. Hoặc đổi `ReminderCard` sang `Card` như `ItemCard`.

### 5.6 Components

| Component | Chuẩn đề xuất | Hiện trạng |
| --- | --- | --- |
| Button | Filled = primary CTA (1/màn); Tonal = hành động phụ trong nội dung/empty state; Outlined = secondary cạnh primary; Text = huỷ/thoát. 48 dp, radius 12; nút chính đáy màn `primaryActionStyle` 56 dp radius 16 | KEEP (`app_theme.dart:55-64,180-187`) |
| Nút phá huỷ | **Proposed** helper `destructiveButtonStyle(ColorScheme)` hoặc `FilledButton` tone error trong `lib/core/widgets/`, thay 4 bản sao | 4 bản sao (§7) |
| CTA đáy màn | `PrimaryBar(docked: true)` cho mọi form/wizard nhiều bước | Restore, CSV import Result, Reminder form, Report export dùng kiểu khác (§7) |
| Card | `Card` theme (radius 16, e1/dark phẳng). Overview/hero radius 24 | `ReminderCard` tự dựng `Container` |
| Banner hệ thống | **Proposed** `NoticeCard` (icon + `primaryContainer` hoặc `errorContainer`, action tonal, nút đóng 48 dp) | 2 banner trắng không icon + `WarningCard`/`NoteCard` riêng của backup |
| Input | `LabeledField` (label tĩnh trên ô, `*` + "(bắt buộc)"), filled, radius 12, lỗi icon + chữ (`fieldError`) dưới ô | KEEP. Gom 3 kiểu hiển thị lỗi về `fieldError` |
| Chip | `FilterChip` cho lọc/chọn nhiều, `ChoiceChip` cho chọn một trong ít lựa chọn; chip filter hiện giá trị đang chọn | `_MonthChip` tự viết (`item_form_page.dart:959-1018`), chip Sort không hiện giá trị |
| Chọn một trong nhiều (>5) | Sheet `ListTile` + check (có tìm kiếm khi >15 mục) | Dropdown tiền tệ không tìm kiếm ở form |
| Segmented | `SegmentedButton` full width, xếp dọc khi chữ ≥130% (theo Reminders) | 3 kiểu (§7) |
| List item | `ListTile` min 48 dp (56 Comfort, `app_theme.dart:142-144`); mục phá huỷ trong menu màu `error` | Màu mục Xoá không đồng nhất (§7) |
| Dialog | Title bắt buộc; actions: Text (huỷ) + Filled (xác nhận); xác nhận phá huỷ dùng nút phá huỷ | 4 biến thể (§7) |
| Bottom sheet | `showAppSheet` (drag handle, title, close). Tránh sheet chồng sheet | KEEP; trừ Quick Add → Ảnh/PDF (`quick_add_sheet.dart:76`) |
| App bar | `AppBar` chuẩn, scrolledUnder → `surfaceContainer` (`app_theme.dart:76-85`); action bằng `AppIconButton`, menu ⋮ có nhãn ở Comfort | `PopupMenuButton` thiếu nhãn Comfort ở 4 chỗ |
| Navigation | `NavigationBar` 4 tab, label luôn hiện, `Badge` ở Reminders | KEEP (`app_shell.dart`) |
| FAB | Extended ở Home, ẩn khi empty | KEEP |
| Empty / error | `EmptyState` / `ErrorState` / `DeadEndState` | KEEP; scan review và paywall dùng chữ trần (§7) |
| Loading | Toàn màn: `CircularProgressIndicator` giữa màn là chấp nhận được vì dữ liệu local, thường tức thì. Tác vụ có tiến độ: `LinearProgressIndicator(value:)`. Trong nút: spinner 20 dp có `semanticsLabel` | KEEP; thêm `semanticsLabel` cho spinner trong `PrimaryBar` (`form_widgets.dart:401-406`). Không đề xuất skeleton toàn app (không có bằng chứng chờ >1 s) |

### 5.7 Icons

Một family: **Phosphor** qua `AppIcons` (`lib/app/theme/phosphor_icons.dart`). Regular (nét 1.5) mặc định, Fill cho trạng thái active (nav: `app_shell.dart:31-50`). Size token theo `design-tokens.md` §3.4: 16 (trong badge), 20 (trong nút), 24 (mặc định), 32 (empty nhỏ), 48 (trong vòng empty 96). Đo được 16 ×7, 20 ×7, 48 ×3, 32 ×2 (grep), khớp spec. Không có emoji làm icon. KEEP.
Lệch nhỏ: dấu "+" là ký tự trong chuỗi ở `attachment_strip.dart:66,70`, `item_detail_widgets.dart:72` và lặp với icon ở `classifier_picker.dart:139-140`, `member_picker.dart:58-59`. Proposed: dùng `AppIcons.plus`, bỏ "+" khỏi chuỗi (cần sửa ARB 20 locale). P3.

### 5.8 Motion

Token: fast 120 ms `easeOut`, base 220 ms `easeOutCubic`, page 300 ms (`motion.dart:4-10`); reduce motion cắt về ≤100 ms và bỏ Hero (`motion.dart:12-27`). KEEP.
- Page transition: mặc định Android của Flutter (không đặt `pageTransitionsTheme`), có predictive back. KEEP.
- Hero item list → detail (`item_card.dart:123`, `item_detail_widgets.dart:122`). KEEP.
- `design-tokens.md` §4 có `motion.stagger` (40 ms/item) nhưng code không triển khai (grep không thấy). **Đề xuất không triển khai**: list mở thưa, stagger không mang ý nghĩa nhân quả và làm chậm việc quét. Cập nhật spec thay vì code.
- Haptic: chỉ 4 chỗ (`item_form_page.dart:731`, `item_saved.dart:31`, `code_flow.dart:31`, `scan_review_page.dart:396`). Spec §4 yêu cầu `lightImpact` khi đánh dấu xong. Proposed: thêm cho Done ở Reminders. P3.
- Micro-interaction còn thiếu: FAB extended đổi rộng (assumption cần xác minh), kết quả OCR xuất hiện. Dùng `AnimatedSize`/`AnimatedSwitcher` với `motionDuration`. P3.

---

## 6. Screen-by-Screen Findings

| # | Screen | P0 | P1 | P2 | P3 | Nhận định | File |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 01 | Home | 0 | 2 | 5 | 5 | Tốt và kỹ. Badge 12 sp nhỏ hơn metadata; header cố định ăn chỗ ở 200%; hàng chip dài đẩy Sort/Danh mục/Phòng khỏi màn | [01-home.md](screens/01-home.md) |
| 02 | Quick Add sheet | 0 | 0 | 4 | 3 | Hierarchy tile tốt. Sheet chồng sheet, dialog mẹo mỗi lần quét, hết lượt OCR thì bỏ qua lặng lẽ, không có busy feedback | [02-quick-add-sheet.md](screens/02-quick-add-sheet.md) |
| 03 | Code scan | 0 | 1 | 2 | 2 | Gọn, có lối nhập tay. Nút đèn có thể bị AppBar trong suốt chặn chạm | [03-code-scan.md](screens/03-code-scan.md) |
| 04 | Scan review (OCR) | 0 | 0 | 6 | 4 | Các state OCR tốt. Nhãn `titleSmall`, chip thiếu đơn vị, không có preview hết hạn, không announce khi đọc xong | [04-scan-review.md](screens/04-scan-review.md) |
| 05 | Item form | 0 | 1 | 6 | 5 | Rất kỹ (wizard 3 bước, reveal + announce, draft). Ô Giá ở 200%, dropdown tiền tệ, preview hạn sai tone, bàn phím cho mã máy | [05-item-form.md](screens/05-item-form.md) |
| 06 | Item detail | 0 | 0 | 2 | 7 | Hierarchy đúng câu hỏi chính, khớp mockup. Affordance dòng Nhắc hạn và menu ⋮ ở Comfort | [06-item-detail.md](screens/06-item-detail.md) |
| 07 | Attachment viewer | 0 | 0 | 1 | 3 | Vững. Thiếu double-tap zoom | [07-attachment-viewer.md](screens/07-attachment-viewer.md) |
| 08 | Support directory | 0 | 0 | 2 | 3 | Gọn, CTA rõ. Không thấy quốc gia đang xem; "không có contact" là ngõ cụt | [08-support-directory.md](screens/08-support-directory.md) |
| 09 | Reminders | 0 | 1 | 7 | 7 | Kỹ, bám spec. Header/segment/banner cố định; highlight "hôm nay" chồng 3 tín hiệu | [09-reminders.md](screens/09-reminders.md) |
| 10 | Reminder form + Offsets | 0 | 0 | 4 | 5 | Hành vi tốt. Field Time, nhãn Repeat, segmented lệch kiểu; chưa có đồ thì dead end | [10-reminder-form.md](screens/10-reminder-form.md) |
| 11 | Reports | 0 | 0 | 3 | 6 | Data viz accessible (nhãn giá trị, text alternative, bảng, tabular figures). Timeline thiếu heading, rủi ro `DataTable` ở 200% | [11-reports.md](screens/11-reports.md) |
| 12 | Report export | 0 | 0 | 3 | 7 | Luồng đầy đủ. Dropdown không có tên accessible, nhãn section không phải heading, lỗi không có Retry | [12-report-export.md](screens/12-report-export.md) |
| 13 | Settings | 0 | 0 | 2 | 8 | Nhóm tốt. Nhóm Dữ liệu thiếu subtitle ("Khôi phục" dễ nhầm "Khôi phục giao dịch"); CTA Premium thiếu affordance | [13-settings.md](screens/13-settings.md) |
| 14 | Categories & Rooms | 0 | 0 | 1 | 3 | Ổn. Dòng không chạm được, đổi tên phải qua ⋮ | [14-categories-rooms.md](screens/14-categories-rooms.md) |
| 15 | Household | 0 | 0 | 1 | 3 | Ổn. Empty state không giải thích công dụng, không có CTA | [15-household.md](screens/15-household.md) |
| 16 | Recently deleted | 0 | 0 | 0 | 1 | KEEP — No meaningful change recommended. | [16-recently-deleted.md](screens/16-recently-deleted.md) |
| 17 | CSV import | 0 | 0 | 2 | 2 | Bước ghép cột rất tốt. Bước chọn tệp chỉ chữ trơn; CTA đổi chỗ giữa các bước | [17-csv-import.md](screens/17-csv-import.md) |
| 18 | CSV export | 0 | 0 | 0 | 1 | KEEP — No meaningful change recommended. | [18-csv-export.md](screens/18-csv-export.md) |
| 19 | Diagnostics | 0 | 0 | 0 | 0 | KEEP — No meaningful change recommended. | [19-diagnostics.md](screens/19-diagnostics.md) |
| 20 | Legal | 0 | 0 | 0 | 2 | KEEP — No meaningful change recommended. | [20-legal.md](screens/20-legal.md) |
| 21 | Onboarding + Quick setup | 0 | 0 | 2 | 4 | Tốt, sát mockup. Thiếu announce khi đổi trang; shadow e1 hard-code | [21-onboarding.md](screens/21-onboarding.md) |
| 22 | Paywall | 0 | 0 | 5 | 2 | Không dark pattern, thoát dễ. Hierarchy giá yếu; bấm Restore làm nút Mua quay spinner | [22-paywall.md](screens/22-paywall.md) |
| 23 | Lock screen | 0 | 0 | 0 | 1 | KEEP — No meaningful change recommended. | [23-lock-screen.md](screens/23-lock-screen.md) |
| 24 | Backup wizard | 0 | 0 | 3 | 5 | Chỉn chu, đủ state. Thiếu announce khi xong, thiếu `AutofillGroup`, checklist "còn thiếu" là chữ trơn | [24-backup-wizard.md](screens/24-backup-wizard.md) |
| 25 | Restore wizard | 0 | 1 | 6 | 3 | Xử lý lỗi tốt nhưng UI kém Backup rõ rệt: CTA trong body, không heading bước, màn thành công sơ sài | [25-restore-wizard.md](screens/25-restore-wizard.md) |
| | **Tổng** | **0** | **6** | **67** | **92** | | |

Phân bổ UI/UX: phần lớn finding thuộc UI (layout, typography, spacing, component, icon, visual), phần UX là flow/feedback/a11y hành vi. Tỉ lệ xấp xỉ mục tiêu 70/30. Không đếm chính xác từng dòng, vì nhiều finding nằm giữa hai loại (ví dụ header cố định vừa là layout vừa là a11y).

---

## 7. Consistency Audit

Chỉ chuẩn hoá ở nơi có lợi thực. Component khác mục đích không cần giống nhau.

| Component / Pattern | Current Variations (with file:line) | Recommended Standard |
| --- | --- | --- |
| Header nhóm/section | `titleSmall` (không định nghĩa) ở 10 chỗ (§2 #7); `labelLarge` ở `form_widgets.dart:105,522`, `reminders_page.dart:193`; `titleMedium` ở `form_widgets.dart:193`, `item_detail_widgets.dart:157` | Định nghĩa `titleSmall` 14/20/600 (§5.2) cho header nhóm trong list/form; `titleMedium` cho tiêu đề card; `labelLarge` cho nhãn field. Thêm `Semantics(header: true)` đồng đều (thiếu ở Timeline `reports_page.dart:464`) |
| Shadow e1/e2 | Card theme `app_theme.dart:87-96`; chép tay `form_widgets.dart:173-184,461-468`, `quick_setup.dart:13-16`, `reminder_card.dart:113-123` | Hằng số `Shadows.e1/e2` (§5.5); `ReminderCard` dùng `Card` |
| Card container | `Card` (`item_card.dart:98`, `paywall_card.dart:33`) vs `Container` tự dựng (`reminder_card.dart:98-125`) vs `DecoratedBox` (`form_widgets.dart:167`) | `Card` cho nội dung; `FormCard` giữ cho form nhưng dùng `Shadows.e1` |
| Banner hệ thống | Card trắng không icon `backup_reminder_banner.dart:19-49`, `key_reset_banner.dart:20-50` (trùng nhau); `WarningCard`/`NoteCard`/`_Banner` có icon + tone `backup_widgets.dart:13-72` | Một `NoticeCard` trong `lib/core/widgets/` (icon + tone, action, dismiss) |
| Nút xác nhận phá huỷ | `FilledButton.styleFrom(error)` chép ở `danger_zone.dart:142-146`, `key_reset_dialog.dart:75-79`, `classifier_dialogs.dart:28-32`, `household_page.dart:128-132` | Một helper style dùng chung |
| Dialog xác nhận | 2 `TextButton` `backup_wizard_page.dart:34-43`; lựa chọn an toàn là Filled `discard_dialog.dart:15-22`; phá huỷ Filled error `key_reset_dialog.dart:71-80`; Text + Filled `screen_lock_dialog.dart:21-31`, `home_page.dart:354-363`; không title `camera_primer.dart:41` | Title bắt buộc. Text (huỷ) + Filled (hành động). Phá huỷ dùng nút phá huỷ. Discard giữ "Tiếp tục sửa" là Filled (an toàn là mặc định: hợp lý, KEEP) |
| Mục phá huỷ trong menu/sheet | Màu error `item_detail_page.dart:218-221`; danger viewer `attachment_viewer_page.dart:286`; chữ thường `household_page.dart:77`, `item_card.dart:66-70` | Icon + chữ `colorScheme.error` (viewer giữ `ViewerColors.danger`) |
| Hiển thị lỗi | Chữ đỏ trơn `csv_import_page.dart:80,97-100,234-238`, `danger_zone.dart:126`, `key_reset_dialog.dart:65`, `member_dialog.dart:93`, `paywall_page.dart:283-289`; icon + chữ `fieldError` `form_widgets.dart:11-20`, `csv_import_page.dart:23-26`; `InputDecoration.errorText` `classifier_dialogs.dart:100` | `fieldError` (icon + chữ) cho lỗi inline; `ErrorState` cho lỗi toàn màn; `errorText` chấp nhận trong dialog một field |
| CTA đáy màn | `PrimaryBar` docked: `backup_wizard_page.dart:57-116`, `csv_import_page.dart:69-83`, Item form; inline `primaryActionStyle`: `restore_wizard_page.dart:98,175,242,334,377`, `csv_import_page.dart:103-109,239-254`, `csv_export_page.dart:86-96`, `reminder_form_page.dart:372`, `offsets_sheet.dart:123`; `bottomNavigationBar` tự dựng `report_export_page.dart:246-257` | `PrimaryBar(docked: true)` cho form/wizard nhiều bước (Restore, CSV import Result, Report export). Màn một nút ngắn (CSV export) và sheet (Offsets) có thể giữ inline |
| Progress | Circular giữa màn (≈30 chỗ); inline 20 dp `danger_zone.dart:115-118`, `csv_export_page.dart:90-93`; linear không xác định `key_reset_dialog.dart:61`, `csv_import_page.dart:113`; spinner có `semanticsLabel` chỉ ở `paywall_page.dart:461-466` | Giữ 3 loại theo ngữ cảnh (toàn màn / trong nút / có tiến độ), nhưng mọi spinner trong nút có `semanticsLabel` |
| Chọn một | Sheet `ListTile` + check `appearance_section.dart:79-84`, `language_tile.dart:81-86`, `currency_picker.dart:64-71`, `security_section.dart:134-139`; `ChoiceChip` trong sheet `settings_page.dart:172-176`; `ChoiceChip` trong dialog `security_section.dart:175-179` (cùng lựa chọn timeout có 2 control); dropdown `form_widgets.dart:249`, `report_export_page.dart:303,346`; `DropdownMenu` `reminder_form_page.dart:275` | ≤5 lựa chọn ngắn: `ChoiceChip`/`SegmentedButton`. Nhiều hơn: sheet `ListTile` + check (+ tìm kiếm khi >15). Timeout khoá dùng một control ở cả hai nơi |
| `SegmentedButton` | Full width, xếp dọc ≥1.3 `reminders_page.dart:307-342`; mặc định `reminder_form_page.dart:336-348`, `reports_page.dart:227-241` | Theo Reminders: full width + xếp dọc khi chữ lớn |
| Chip chọn | `_MonthChip` tự viết `item_form_page.dart:959-1018`; `FilterChip` `offsets_sheet.dart:90`; `ChoiceChip` `attachment_strip.dart:383` | `ChoiceChip` (chọn một) / `FilterChip` (nhiều). `_MonthChip` chỉ giữ nếu cần layout đặc biệt (xem `05-item-form.md`) |
| Snackbar | `deleteWithUndo`, `showSavedSnackBar`, `_tellUser` (`reminders_page.dart:38-60`), `_say` ×2, SnackBar trơn ≈30 chỗ; `clearSnackBars()` không đồng đều (`recently_deleted_page.dart:28`, `saved_snack_bar.dart:9`, `undo_delete.dart:22,30`) | Helper `showAppSnackBar(messenger, text, {action})` gồm `clearSnackBars` + 5 s; `deleteWithUndo` dùng cho mọi xoá có Undo |
| Ngưỡng xếp dọc theo text scale | `textScaleAtLeast(context, 1.3)` (`comfort.dart:27-28`) ở `form_widgets.dart:430`, `premium_section.dart:40`, `recently_deleted_page.dart:119`; `scale(14)/14 >= comfortTextFactor` `home_overview.dart:54-55`, `item_card.dart:86-87`; `scale(1) > 1.3` không có độ dư `csv_import_page.dart:29-30`; không xếp dọc `form_widgets.dart:267-285` (MoneyField), `paywall_page.dart:322`, `quick_setup.dart:197` | Một helper `textScaleAtLeast` cho mọi chỗ |
| Icon button có nhãn ở Comfort | `AppIconButton` (`item_detail_page.dart:197`, `app_sheet.dart:63`) vs `PopupMenuButton` không nhãn `item_detail_page.dart:202`, `household_page.dart:66`, `classifier_management_page.dart:65`, `attachment_strip.dart:188`; `IconButton.filledTonal` cố định 48 dp `reminders_page.dart:232-246` | Mọi icon button trên AppBar/card theo `AppIconButton` (cần biến thể mở menu) |
| Lề cuối AppBar actions | `Space.lg` `support_page.dart:42`; `Space.sm` `reminders_page.dart:264`; không có `item_detail_page.dart:196-225` | `Space.xs` (icon button đã có padding nội 48 dp), một giá trị cho mọi AppBar |
| Top tiêu đề tab | `20` literal `reminders_page.dart:277`, `reports_page.dart:45`, `settings_page.dart:42`; `Space.xl - Space.xs` `home_header.dart:32` | `Space.pageTop` (§5.3) |
| Pill badge radius | `Radii.full` `status_badge.dart:35`, `pro_badge.dart:27`; `Radii.sm` `quick_add_sheet.dart:217` | `Radii.full` |
| Viền tile tương tác | `outline` `quick_add_sheet.dart:296`, `home_filter_bar.dart:83`; `outlineVariant` `home_overview.dart:197` | `outline` cho viền control; `outlineVariant` chỉ cho divider |
| Viewer ảnh | `Dialog.fullscreen` tự dựng `scan_review_page.dart:613-635`; viewer chuẩn `attachment_pages.dart:118` | Tái dùng widget ảnh có zoom của viewer (ít ưu tiên) |
| Màn thành công | Vòng 88 dp `StatusColors` `backup_wizard_page.dart:629-642`; icon 64 dp primary `restore_wizard_page.dart:363-369` | Một hero thành công dùng chung |
| Empty state | `EmptyState` `empty_state.dart:26-40`; chữ + nút `scan_review_page.dart:292-299`; Household không CTA | `EmptyState` (có icon, mô tả, CTA khi có hành động) |
| Tooltip FAB | Chuỗi chung "+ Tạo mới" `app_en.arb:12` cho `classifier_management_page.dart:94`, `household_page.dart:54` | Tooltip theo ngữ cảnh ("Thêm phòng", "Thêm thành viên") |
| Màu CTA xuất PDF | `secondary` `reports_page.dart:593`; `primary` `report_export_page.dart:249` | Cam ở điểm vào (upsell, theo spec 1 chỗ/màn), primary ở màn export. Cần user xác nhận khi đã Premium (xem `11-reports.md`) |

---

## 8. Redesign Roadmap

Effort dựa trên kiến trúc thật: theme tập trung, core widgets dùng chung, golden test (`test/goldens/`, chỉ so trên Linux qua workflow Update goldens) và `test/widget_test.dart` phải cập nhật khi Home đổi. Không ước lượng theo giờ.

### Phase 1: UX critical
| Hạng mục | Impact | Effort | Phụ thuộc |
| --- | --- | --- | --- |
| Header/banner/segment cuộn cùng list ở Home và Reminders (P1) | High | Med | Cập nhật `widget_test.dart`, goldens Home/Reminders |
| `StatusBadge` lên `labelLarge` (P1) | High | Low | Ảnh hưởng `warranty_meter.dart:89`; goldens |
| Nút đèn Code scan ra khỏi vùng AppBar (P1) | Med | Low | Xác minh trên máy thật (test dùng fake camera) |
| `MoneyField` xếp dọc khi chữ ≥130% (P1) | Med | Low | — |
| Restore wizard: `PrimaryBar` docked + nút Quay lại/Huỷ (P1) | Med | Med | — |
| Preview hạn bảo hành đúng tone (P2, tín hiệu sai) | Med | Low | Dùng `warrantyInfoOf` có sẵn |
| Paywall: tách trạng thái busy của Mua và Restore (P2) | Med | Low | — |

### Phase 2: Design system
| Hạng mục | Impact | Effort | Phụ thuộc |
| --- | --- | --- | --- |
| `titleSmall` trong `typography.dart` | Med | Low | Goldens |
| `Shadows.e1/e2`, `ReminderCard` → `Card` | Low | Low | Goldens Reminders |
| `NoticeCard`, nút phá huỷ dùng chung, `showAppSnackBar` | Med | Low–Med | — |
| Gom ngưỡng text scale về `textScaleAtLeast` | Med | Low | — |
| `Space.pageTop`, literal → token, pill badge `Radii.full`, viền control `outline` | Low | Low | — |
| `AppIconButton` cho menu ⋮ (nhãn ở Comfort) | Med | Med | Cần biến thể mở `MenuAnchor`/`PopupMenuButton` |

### Phase 3: Screen redesign (theo thứ tự)
1. **Home**: chip Sort hiện giá trị + thứ tự chip, group header theo token, banner `NoticeCard`, Xoá màu error. Impact High, Effort Med. Phụ thuộc Phase 1–2.
2. **Reminders**: đơn giản hoá highlight "hôm nay", nền swipe theo tone, `namesRoute`. High / Med.
3. **Item form**: sheet tiền tệ có tìm kiếm, bàn phím cho field mã (`autocorrect: false`, `TextCapitalization.characters`). Med / Med.
4. **Restore wizard** (phần còn lại): heading bước, màn thành công dùng chung. Med / Med.
5. **Quick Add + Scan review**: bỏ sheet chồng sheet (đổi flow, user quyết), báo khi hết lượt OCR, busy feedback, chip có đơn vị. Med / Med.
6. **Settings, Report export, Paywall, CSV import**: subtitle nhóm Dữ liệu, CTA Premium, nhãn accessible dropdown, Retry, hierarchy giá, CTA docked. Med / Low–Med.

### Phase 4: Polish
Announce TalkBack khi tác vụ dài xong (backup/restore/OCR/onboarding đổi trang), `AutofillGroup` cho mật khẩu backup, haptic cho Done, double-tap zoom ở viewer, animation FAB/kết quả OCR, "+" → icon, cập nhật `design-tokens.md` (bỏ `motion.stagger`, thêm `titleSmall`, `Shadows`). Impact Low–Med, Effort Low.

---

## 9. Recommended Next Step

**Redesign màn Home trước** (kèm hai việc design system nhỏ làm tiền đề: định nghĩa `titleSmall` và `NoticeCard`).

Lý do:
- **UX impact**: Home chứa 2/6 vấn đề P1 (hierarchy badge, header cố định), và cả hai ảnh hưởng trực tiếp câu hỏi chính của app ("còn bảo hành không / khi nào hết").
- **Tần suất**: tab mặc định, mọi phiên đều mở. Mọi thay đổi ở đây chạm tới 100% người dùng.
- **Phụ thuộc**: `StatusBadge` và `NoticeCard` dùng lại ở Item detail (`warranty_meter.dart:89`) và Reminders. Làm Home trước tạo component cho các màn sau. Pattern "header cuộn cùng list" dùng lại cho Reminders.
- **Effort**: Medium. Thay đổi gói trong `home_page.dart`, `home_filter_bar.dart`, `item_card.dart`, `status_badge.dart`, `home_overview.dart` và 2 file banner. Không đổi business logic hay provider. Phải cập nhật `test/widget_test.dart` và goldens.

Lựa chọn thay thế nếu muốn rủi ro thấp nhất: **Restore wizard** (P1 nhưng tần suất thấp, khuôn đã có sẵn ở Backup wizard, effort Med, không chạm golden Home).

---

## 10. Assumptions & Limitations

- **Không chạy app, không build, không xem render.** Mọi số đo là `measured` từ code (có citation) hoặc `proposed`. Chiều cao phần cố định ở 200% (Home ~250–300 dp list còn lại, Reminders ~130 dp), bề ngang hàng chip (~410 dp), ô Giá ~76 dp là **ước tính tính tay** từ token và giả định máy 360×640 dp.
- Contrast tính từ hex của theme bằng công thức WCAG, không đo trên ảnh; không áp dụng cho nội dung ảnh/camera.
- Nút đèn Code scan bị chặn chạm là **suy luận** từ thứ tự paint/hit-test của `Scaffold` với `extendBodyBehindAppBar` + `flexibleSpace`; cần xác minh trên thiết bị.
- Hành vi TalkBack thực tế, Android Autofill, Gboard, gesture viewer (pinch vs `PageView`), `DataTable` tràn, hiệu ứng FAB extended chưa xác minh trên máy.
- Review từng màn do 5 reviewer song song thực hiện theo cùng một brief và design direction. Tôi đã đọc trực tiếp theme, core widgets, router, Home, ItemCard và kiểm lại một số finding then chốt (nút đèn `mobile_camera_view.dart:47-49`, literal `20` ở tiêu đề tab, `titleSmall`, contrast). Các finding còn lại dựa trên citation trong từng file `screens/`.
- Đề xuất đổi flow (bỏ sheet chồng sheet ở Quick Add, Nhân bản mở thẳng form sửa, giữ tên phòng ở Comfort View, hành vi badge Reminders, thứ tự khối Free ở Reports, màu CTA khi đã Premium) đều ghi là **user quyết**, không phải việc chắc chắn làm.
- Đề xuất thêm/sửa chuỗi (subtitle nhóm Dữ liệu, mô tả empty Household, bỏ "+" trong chuỗi, tooltip FAB theo ngữ cảnh) cần key ARB mới cho 20 locale; 18 locale là bản máy dịch chưa được người bản ngữ duyệt.
- iOS: không có code, mọi ghi chú iOS là định hướng.
- Design gallery (`/design-gallery`, flavor `dev`) không thuộc phạm vi.
