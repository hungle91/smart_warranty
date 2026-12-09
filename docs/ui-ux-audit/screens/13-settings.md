## Settings (tab Cài đặt)
Files: `lib/features/settings/presentation/settings_page.dart`, `settings_group.dart`, `premium_section.dart`, `appearance_section.dart`, `comfort_preview.dart`, `language_tile.dart`, `currency_tile.dart`, `currency_picker.dart`, `support_section.dart`, `legal_section.dart`, `version_tile.dart`, `danger_zone.dart`, `key_reset_dialog.dart`; `lib/features/lock/presentation/security_section.dart`, `screen_lock_dialog.dart`. Mockup: `docs/design/12-settings.html`. Spec: `docs/UI_UX_DESIGN.md` §8.16.

### Current UX Assessment
Màn dài một cột, không AppBar: tiêu đề `headlineSmall` cuộn cùng nội dung (`settings_page.dart:45-52`), thẻ Premium, rồi 8 nhóm `SettingsGroup` theo đúng thứ tự spec §8.16 (Nhắc hạn → Bảo mật → Giao diện → Dữ liệu → Hỗ trợ → Pháp lý → [Gallery dev] → Vùng nguy hiểm, `settings_page.dart:54-72`). Tổng cộng khoảng 30 dòng + 1 thẻ preview Comfort (measured: Reminders 4, Security 2–3, Appearance 5 + preview, Data 7, Support 3, Legal 4, Danger 1). Dài nhưng nhóm rõ, mỗi nhóm ≤7 dòng, thứ tự theo tần suất dùng hợp lý (nhắc hạn trước, phá huỷ cuối). Component nhất quán: mọi dòng đi qua `SettingsRow`/`SettingsSwitchRow` cao tối thiểu 56dp (`settings_group.dart:6,106,212`), mọi picker đi qua `showAppSheet`.

Điểm yếu chính nằm ở nhóm Dữ liệu (7 dòng, không mô tả, trộn hai loại tác vụ, và chữ "Restore" trùng với "Restore purchases" ở đầu màn) và ở CTA của thẻ Premium (chỉ là chữ đậm, không có hình dạng nút).

### What Works Well
- `SettingsGroup` là một khối duy nhất cho mọi nhóm: tiêu đề `labelLarge` + `onSurfaceVariant` có `Semantics(header: true)` (`settings_group.dart:29-37`), card `surfaceContainerLowest` radius `Radii.lg` 16, divider `outlineVariant` 1dp (`settings_group.dart:39-56`). Đúng token.
- `SettingsRow` đẩy `value` xuống dưới title khi không đủ chỗ (`Wrap` `spaceBetween`, `settings_group.dart:120-142`), nên text scale 200% không cắt chữ. `MergeSemantics` + `button: true` + `enabled` (`settings_group.dart:99-104`).
- Dòng phụ thuộc bị làm mờ 0.38 và khoá khi công tắc tắt (giờ nhắc, mốc nhắc: `settings_page.dart:103,121`; thời gian tự khoá: `security_section.dart:47`), kèm câu giải thích nằm ngoài dòng bị mờ (`security_section.dart:64-72`).
- Vùng nguy hiểm ở cuối, icon + title màu `error` đậm w600 (`danger_zone.dart:23-27`, `settings_group.dart:114,127-132`), dialog gõ từ xác nhận, `barrierDismissible: false`, `PopScope` chặn back khi đang chạy, xử lý trạng thái lỗi sau khi DB đã đóng (`danger_zone.dart:28-32,90-150`). Rất tốt.
- Feedback cho xem trước nội dung gửi đi (`support_section.dart:72-96`) và fallback copy email + SnackBar khi không có app mail (`support_section.dart:101-106`): minh bạch, hợp privacy-first.
- Thẻ Premium tự xếp chồng CTA khi text scale ≥1.3 (`premium_section.dart:40,82-89`).
- Picker ngôn ngữ/tiền tệ/theme/timeout dùng cùng mẫu `ListTile` + `selected` + icon check (`appearance_section.dart:79-84`, `language_tile.dart:81-86`, `currency_picker.dart:64-71`, `security_section.dart:134-139`). Currency có ô tìm kiếm và empty "No results" (`currency_picker.dart:51-59`).
- Comfort View có preview thật bằng `ItemCard` (`comfort_preview.dart:33-49`), loại khỏi semantics và chặn tap (`comfort_preview.dart:25-26`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Purpose/UX | Nhóm Dữ liệu có 7 dòng chỉ có title, không mô tả (`settings_page.dart:203-253`). Mockup có subtitle cho Backup/Restore/Import/Export (`docs/design/12-settings.html`, ví dụ "Bring items back from a backup", "Add items from a spreadsheet"). "Restore" (`settings_page.dart:215`) trùng động từ với "Restore purchases" ở đầu màn (`premium_section.dart:103-106`). Nhóm trộn 4 tác vụ di chuyển dữ liệu (backup/restore/import/export) với 3 mục tổ chức (danh mục & phòng, thành viên, đã xoá). | Người dùng mở Settings vài lần/năm (`UI_UX_DESIGN.md` J5) phải đoán Restore khác Import CSV ra sao, và Restore nào là khôi phục mua hàng. Nhóm dài nhất màn lại khó quét nhất. |
| P2 | Visual | CTA "Upgrade"/"Manage" của thẻ Premium chỉ là `Text` `labelLarge` w700 cùng màu `onPrimaryContainer` với phần còn lại (`premium_section.dart:41-47,89`). Không có hình dạng nút. Design direction dành cam `secondary` cho CTA Premium, nhưng thẻ hoàn toàn teal. | CTA chuyển đổi duy nhất của màn trông như một nhãn. Cả thẻ có tap được, nhưng không có affordance để thấy điều đó. |
| P3 | Layout | "Restore purchases" là `TextButton` đứng lẻ bên phải, ngoài mọi nhóm (`premium_section.dart:101-107`). Nó hiện cả khi đã Premium. Mockup đặt nó thành một dòng card. | Phần tử mồ côi làm vỡ nhịp card/nhóm. Với người đã Premium thì đây là nhiễu. |
| P3 | Purpose/UX | Ngôn ngữ và Tiền tệ nằm trong nhóm "Appearance" (`appearance_section.dart:62-63`, nhãn `app_en.arb:1139`). Spec và mockup cũng đặt như vậy. | Tìm "Tiền tệ" dưới "Giao diện" không trực giác. Đây là vấn đề nhỏ vì nhóm vẫn ngắn. |
| P3 | Visual | Preview Comfort là `ItemCard` (một `Card` `surfaceContainerLowest` elevation 1, `item_card.dart:98`, `app_theme.dart:87-92`) đặt trong card nhóm cùng màu `surfaceContainerLowest` (`settings_group.dart:40`, `appearance_section.dart:51-54`). Kết quả là card trắng nằm trong card trắng, chỉ tách bằng bóng e1, chen giữa hai dòng switch. (Assumption: chưa xem render thật.) | Nhóm Giao diện mất nhịp "dòng – divider – dòng". Ở dark (elevation 0) preview có thể hoà vào nền. |
| P3 | Layout | Vùng nguy hiểm dùng cùng khoảng cách trên `Space.xl` 24 như mọi nhóm (`settings_group.dart:23-28`). Không có gì tách nó khỏi Pháp lý ngoài tiêu đề và dòng đỏ (`danger_zone.dart:20-34`). Spec yêu cầu "tách riêng, cuối trang" (§8.16 mục 8). | Tách bạch thị giác yếu hơn mức cần cho hành động không hoàn tác. |
| P3 | Accessibility | `VersionTile` là `SettingsRow` có `onTap`, nên luôn có `button: true` và ripple (`version_tile.dart:42-47`, `settings_group.dart:100-104`). Một lần tap không làm gì; chỉ 7 lần tap trong 3 giây mới mở Diagnostics (`version_tile.dart:10-37`). | TalkBack đọc "Version 1.0.0, button" nhưng double-tap không có phản hồi. Đây là một dead control. |
| P3 | Visual | Câu giải thích khi khoá tắt dùng `bodyMedium` màu mặc định `onSurface` (`security_section.dart:68-71`), trong khi mọi text phụ khác trong nhóm dùng `onSurfaceVariant` (`settings_group.dart:137-147`, `202-204`). | Câu hint nặng ngang title. |
| P3 | Visual | `_EnableDialog` dùng `titleSmall` cho nhãn "Auto-lock" (`security_section.dart:166-169`). `typography.dart` không định nghĩa role này, nên nó rơi về M3 default 14/500, lệch với `labelLarge` 14/600 mà nhóm dùng làm tiêu đề phụ. | Nhỏ, chỉ là không nhất quán. |
| P3 | Purpose/UX | Khi DB mở lỗi, 6 dòng lặp cùng subtitle "Can't open your data" (`settings_page.dart:206,216,223,236,243,250`). | Trạng thái hiếm, nhưng lặp 6 lần gây nhiễu. Home đã có màn khởi động lại riêng. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Thêm subtitle ngắn cho Backup, Restore, Import CSV, Export CSV như mockup. Với Backup, nối tuổi bản sao lưu vào subtitle ("Save your items to a file · 12 days ago") thay cho `value`. Tuỳ user quyết: tách nhóm thành "Backup & transfer" (4 dòng) và "Organize" (Categories & rooms, Household, Recently deleted). | Infrequent user cần mô tả để chọn đúng. Subtitle cũng phân biệt "Restore" với "Restore purchases". Nhóm ≤4 dòng quét nhanh hơn. | `SettingsRow.subtitle` đã có (`settings_group.dart:70,143-147`). Thêm 4 key ARB (en/vi + 18 locale máy dịch, kiểm `test/i18n/`). Khi DB lỗi, subtitle lỗi thay subtitle mô tả (logic `unavailable` hiện có, `settings_page.dart:198`). Nếu tách nhóm: thêm một `SettingsGroup` trong `_DataGroup`, không đổi route. |
| P2 | Biến CTA của thẻ Premium (khi free) thành pill: nền `colorScheme.secondary`, chữ `onSecondary` `labelLarge`, padding `Space.md`×`Space.sm` (proposed), radius `Radii.full`. Giữ cả thẻ là một tap target, không lồng nút. Khi Premium, giữ "Manage" là chữ. | Tạo affordance rõ cho CTA duy nhất, khớp design direction "cam chỉ cho CTA Premium" và màu nút paywall (§8.15). Lưu ý: người dùng free đã thấy `ProBadge` cam ở App lock và Export CSV (`security_section.dart:41`, `settings_page.dart:230`). Badge là nhãn nhỏ, nên pill vẫn là CTA cam duy nhất. | `premium_section.dart:41-47`: bọc `action` bằng `DecoratedBox`/`Container` khi `!premium`. Giữ `MergeSemantics`/`button: true` (`premium_section.dart:52-54`). Contrast `#C2410C` trên trắng cần kiểm (assumption ≈5:1, đạt AA cho 14sp bold). |
| P3 | Chỉ hiện "Restore purchases" khi free. Có thể đặt nó thành dòng đầu của một nhóm như mockup, hoặc giữ `TextButton` nhưng căn `start` sát thẻ. | Giảm nhiễu cho người đã Premium, bớt phần tử mồ côi. | `premium_section.dart:97-109`: điều kiện `if (!premium)`. |
| P3 | Đổi `VersionTile` thành dòng không phải nút với accessibility: `Semantics(button: false)`, hoặc thêm thông số `SettingsRow.semanticButton`. Giữ gesture 7 lần tap. | Không quảng cáo một hành động không tồn tại. | `version_tile.dart:42-47`, `settings_group.dart:100-102`. |
| P3 | Tăng khoảng cách trên của nhóm Vùng nguy hiểm lên `Space.xxl` 32 hoặc `Space.xxxl` 48 (proposed, theo thang `Space`). | Tách bạch hành động phá huỷ theo spec §8.16. | Thêm `SizedBox(height: Space.lg)` trước `DangerZone()` ở `settings_page.dart:72`, hoặc thêm tham số `topGap` cho `SettingsGroup`. |
| P3 | Preview Comfort: bỏ nền/bóng card riêng, hoặc đặt preview trên `surfaceContainer` với padding `Space.md` để nó trông như "khung xem trước" chứ không phải card thứ hai. | Bớt card-in-card. | `appearance_section.dart:51-54` (bọc `ColoredBox(scheme.surfaceContainer)`), hoặc ghi đè `cardTheme` elevation 0 trong `local` ở `comfort_preview.dart:23`. |
| P3 | Hint khoá: `bodyMedium` + `onSurfaceVariant`. `_EnableDialog`: `labelLarge` thay `titleSmall`. | Đúng role đã định nghĩa, đúng thứ bậc. | `security_section.dart:70,168`. |
| P3 | Khi DB lỗi: một dòng/banner duy nhất đầu nhóm Dữ liệu thay cho 6 subtitle lặp. | Bớt lặp. | `settings_page.dart:198-253`. |

Language/Currency trong "Appearance": giữ nguyên trừ khi user muốn đổi nhãn nhóm thành "Display & language". Spec đã chốt, và lợi ích nhỏ.

### Proposed Visual Direction
- Layout: giữ một cột, tiêu đề cuộn cùng nội dung, Premium đầu và Danger cuối. Nhóm Dữ liệu có subtitle (và có thể tách 2 nhóm). Danger cách xa hơn.
- Colors: teal cho icon dòng. Cam `secondary` chỉ ở pill Upgrade (và `ProBadge` sẵn có). `error` chỉ trong Danger zone.
- Typography: giữ `headlineSmall` / `labelLarge` / `bodyLarge` / `bodyMedium`. Bỏ `titleSmall`.
- Components: `SettingsGroup`/`SettingsRow`/`SettingsSwitchRow` giữ nguyên, chỉ thêm subtitle.
- Spacing: token `Space` hiện có. Padding trên 20 (`settings_page.dart:40`) giống Reminders (`reminders_page.dart:277`) và Reports (`reports_page.dart:45`), nên giữ cho nhất quán giữa các tab.
- Icons: Phosphor Regular, giữ nguyên.
- Interaction: không đổi flow.
- Motion: KEEP.

### Before → After
**Current** → Thẻ Premium teal với chữ "Upgrade" thường; nút "Restore purchases" lẻ; nhóm Data 7 dòng chỉ có title ("Back up · 12 days ago", "Restore", "Import CSV"…); Danger zone cách 24dp như mọi nhóm.
**Recommended** → Thẻ Premium teal với pill cam "Upgrade"; "Restore purchases" chỉ hiện khi free; dòng Data có mô tả một câu ("Restore — Bring items back from a backup"), có thể tách "Backup & transfer" / "Organize"; Danger zone cách 32–48dp.

### Implementation Scope
Small — `settings_page.dart`, `premium_section.dart`, `version_tile.dart`, `settings_group.dart` (nếu thêm tham số), `security_section.dart`, `appearance_section.dart`/`comfort_preview.dart`, ARB `lib/app/l10n/app_*.arb` (4 subtitle mới). `test/goldens/ui_goldens_test.dart` không có golden Settings, nên không phải cập nhật baseline. Widget test của Settings (nếu có) có thể phải sửa theo subtitle mới.
