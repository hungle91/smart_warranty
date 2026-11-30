# Audit UI/UX và đề xuất hiện đại hóa: Smart Warranty

Ngày audit: 2026-11-30. Nhánh `main`, commit `2ecd3b6`, cộng thay đổi có sẵn của người dùng ở `pubspec.yaml`.

**Chỉ audit, không sửa mã nguồn.** Tài liệu này bổ sung cho `UI_UX_DESIGN.md` và `design/design-tokens.md`, không thay thế chúng.

## 0. Phương pháp và giới hạn

### 0.1. Cách thu thập bằng chứng

| Nhãn | Nghĩa |
|---|---|
| **[Máy]** | Đã tái hiện trên emulator và kiểm tra bằng ảnh chụp hoặc cây `uiautomator` |
| **[Đo]** | Tính bằng công cụ: công thức contrast WCAG, pixel trên ảnh chụp, hoặc kích thước theo dp |
| **[Code]** | Đọc từ mã nguồn, **chưa** tái hiện trên máy |

- **Thiết bị:** AVD Pixel 10 Pro, Android API 37, bản debug flavor `dev`. Emulator chạy với `-read-only -no-snapshot`.
- **Cấu hình đã thử:** 427 × 952 dp và 360 × 803 dp; chữ 100% và 200%; light và dark; Comfort View. Ngôn ngữ chính khi thử là tiếng Việt.
- **Dữ liệu thử:** 10 đồ giả nhập bằng CSV và 1 ảnh hóa đơn giả.
- **Ngày trên thiết bị:** 2026-11-30. Mọi số ngày trong tài liệu tính theo ngày này.
- **Ảnh bằng chứng:** thư mục [`ui-audit-2026-11-30/`](ui-audit-2026-11-30/).

### 0.2. Chưa kiểm tra được

- **TalkBack, Switch Access và Voice Access:** chưa chạy thật. Các kết luận về trợ năng dựa trên cây accessibility của Android. Khi một nút không có hành động chạm, TalkBack có thể vẫn giả lập được cú chạm. Switch Access và Voice Access phụ thuộc nhiều hơn vào hành động này.
- **Paywall có gói giá:** Play Store trên emulator không trả gói. Chỉ xem được trạng thái đang tải và lỗi. Không thực hiện giao dịch nào.
- **Các màn chỉ đọc code:** màn khóa, quét mã bằng camera thật, tiến trình và kết quả sao lưu/khôi phục, màn lỗi cơ sở dữ liệu, màn mất khóa mã hóa, trình xem PDF, kết quả xuất PDF, bảng chọn danh mục, màn chẩn đoán.
- **Chưa thử:** tablet, màn hình gập, xoay ngang, RTL, thiết bị thật, hiệu năng bản release. Bản debug không dùng để kết luận về tốc độ khởi động hay độ mượt.
- **Nghiên cứu người dùng:** không có số liệu sử dụng (app không có analytics). Tần suất và mức ảnh hưởng được suy ra từ các job J1–J6 trong `UI_UX_DESIGN.md` §2.2.

### 0.3. Cách dùng `ui-ux-pro-max`

Skill đã được nạp và các script tìm kiếm cục bộ đã được chạy thật. Không dùng `--persist`.

| Tra cứu | Kết quả | Cách xử lý |
|---|---|---|
| `--design-system` | Flat Design, slate + xanh lá, font Inter, pattern landing page | **Không áp dụng** phần màu, font và landing page. Chúng không hợp với app mobile đã có nhận diện teal và cần font tốt cho tiếng Việt |
| `--domain product` | Inventory & Stock Management: flat + minimal, màu trung tính + đèn giao thông cho trạng thái | **Áp dụng**, hợp với hướng hiện tại |
| `--domain style` | `soft-ui-evolution`: rủi ro trợ năng thấp, bo 8–12, chuyển động 200–300 ms | **Áp dụng một phần**, giữ bo 16–24 đang dùng |
| `--domain color` | Productivity Tool: teal + cam hành động | **Giữ** palette hiện tại. Không dùng `#0D9488` làm primary vì contrast chữ trắng thấp hơn `#0F766E` |
| `--domain typography` | Vietnamese Friendly: Be Vietnam Pro | **Giữ** |
| `--domain ux` | Tên phân biệt không được cắt (Critical), badge nên giữ một dòng (High), Back phải dễ đoán (High), vật cố định không được che nội dung (Medium), phải có phản hồi thành công (Medium), target 48 dp trên Android (High) | **Áp dụng** |
| `--stack flutter` | Dùng `Semantics`, hỗ trợ chữ lớn qua `MediaQuery.textScalerOf`, lấy màu từ `ThemeData` | **Áp dụng** |
| Xác nhận khi bỏ thay đổi; bottom sheet trong Flutter | **Không có kết quả phù hợp** sau khi thử lại | Dựa vào Quick Reference của skill (`sheet-dismiss-confirm`), `UI_UX_DESIGN.md` §7 và mã nguồn |

---

## 1. Executive Summary

### 1.1. Overall UI/UX health

**Nền tảng thiết kế tốt, nhưng chưa nên thêm lớp "hiện đại hóa" trước khi sửa 3 lỗi P0.** Ba lỗi này làm app nói sai thông tin cốt lõi, không phản hồi khi Lưu thất bại, và mất kết quả quét hóa đơn. Phần nhìn chỉ cần tiến hóa, không cần thay nhận diện.

| Mức | Số nhóm | Ý nghĩa |
|---|---:|---|
| P0 | 3 | Sai thông tin cốt lõi, bế tắc khi lưu, mất dữ liệu |
| P1 | 13 | Nên sửa trong đợt gần nhất |
| P2 | 20 | Nhất quán, rõ ràng, độ hoàn thiện |
| P3 | 7 | Tinh chỉnh nhỏ |

### 1.2. Biggest strengths

1. **Nhận diện nhất quán và hợp sản phẩm:** teal, accent cam, Be Vietnam Pro, icon Phosphor. Không dùng emoji làm icon.
2. **Trạng thái trên thẻ đồ luôn có icon và chữ**, không chỉ có màu. Các cặp chữ/nền đã đo đều đạt ít nhất 4,5:1.
3. **Quick Add rõ ràng:** quét hóa đơn là lối chính, các cách khác nhẹ hơn. Số lượt quét hiện trước khi dùng.
4. **Tin cậy và riêng tư:** hóa đơn được mã hóa, serial được che, sao lưu nói rõ rủi ro về mật khẩu, xóa đồ có Hoàn tác.
5. **Form đồ có cấu trúc tốt:** nhóm hợp lý, mở dần chi tiết, có bản nháp, hỏi trước khi bỏ thay đổi.
6. **Có sẵn nền để sửa:** Comfort View, reduce motion, test trợ năng, golden test và token ngữ nghĩa.

### 1.3. Biggest problems

1. Tab Nhắc hạn ghi sai số ngày bảo hành còn lại (F01).
2. Bấm Lưu khi còn lỗi có thể không thấy phản hồi gì (F02).
3. Bấm Back ở màn kiểm tra hóa đơn làm mất kết quả, sau khi app đã trừ lượt quét (F03).
4. Tên đồ bị cắt ở cỡ màn hình phổ biến. Comfort View làm lỗi này nặng hơn (F05).
5. Nhiều nút không có hành động chạm trong cây trợ năng, kể cả nút chính của Comfort View (F09).

### 1.4. Biggest opportunities

- **Dùng một câu trả lời duy nhất** cho "đồ này còn bảo hành bao lâu?" ở Home, Nhắc hạn và Báo cáo.
- **Đưa danh sách đồ lên sớm hơn** ở Home, vì đây là nơi người dùng tìm và kiểm tra đồ (J2).
- **Hoàn thiện `ColorScheme`** để sửa hộp thoại, AppBar và nền tạm ngay từ theme.
- **Dùng chung một hàm mở sheet, một kiểu ô nhập và một kiểu nút chính** thay vì sửa từng màn.

---

## 2. Top 10 Improvements

Xếp theo tác động. Đây **không** phải bảng xếp hạng màn hình.

| # | Cải tiến | Finding | Mức | Phạm vi |
|---:|---|---|---|---|
| 1 | Nhắc hạn hiện đúng số ngày còn lại tính từ hôm nay, và tách ngày nhắc khỏi ngày hết hạn | F01 | P0 | Nhỏ |
| 2 | Lưu thất bại thì luôn cuộn và focus tới ô lỗi | F02 | P0 | Nhỏ |
| 3 | Hỏi trước khi thoát màn kiểm tra hóa đơn hoặc form nhắc đang sửa dở | F03, F12 | P0/P1 | Nhỏ |
| 4 | Thẻ đồ ưu tiên tên, đưa badge xuống dòng dưới | F05 | P1 | Trung bình |
| 5 | Home gọn hơn, không lặp đồ, đồ sắp hết đứng trước đồ đã hết | F06 | P1 | Trung bình |
| 6 | Thống nhất nghĩa của "còn hạn" giữa Home và Báo cáo | F04 | P1 | Nhỏ |
| 7 | Sửa hành động chạm, vai trò và trạng thái trong cây trợ năng | F09 | P1 | Nhỏ |
| 8 | Sheet phủ toàn màn, không để thanh điều hướng bấm được bên dưới | F07 | P1 | Nhỏ |
| 9 | Giữ đúng đường Back và không để bộ lọc "dính" ở tab Nhắc hạn | F08 | P1 | Trung bình |
| 10 | Không để chữ lớn, dark mode hay FAB làm mất nội dung hoặc chức năng | F10, F11, F13, F14 | P1 | Nhỏ |

---

## 3. Technology & Architecture Overview

Đã xác minh từ `pubspec.yaml`, `lib/`, `android/` và `.dart_tool/package_config.json`.

| Hạng mục | Thực tế |
|---|---|
| Ngôn ngữ, framework | Dart SDK `^3.14.0`, Flutter (CI dùng 3.50.1). Kotlin cho phần Android |
| Nền tảng | **Chỉ Android**, `minSdk 26`. Chưa có thư mục iOS |
| UI toolkit | Material 3 qua `package:material_ui` (đang dùng 1.11.1), **không** import `package:flutter/material.dart` |
| Kiến trúc | Feature-first: Presentation → Application → Domain ← Data |
| State | Riverpod viết tay (`Provider`, `Notifier`, `StreamProvider`, `FutureProvider`); Drift stream cập nhật UI |
| Điều hướng | `go_router`, `StatefulShellRoute.indexedStack` gồm 4 nhánh; các route toàn màn nằm ngoài shell |
| Theme | `buildTheme()`, `ColorScheme` sáng/tối, extension `StatusColors` và `ComfortMode`, màu động tùy chọn |
| Token | `Space`, `Radii`, `textTheme`, `StatusColors`, `ViewerColors`, helper reduce motion. **Chưa có** token elevation và motion đầy đủ |
| Icon, hình minh họa | Font Phosphor Regular qua `AppIcons`; SVG lấy màu theo theme qua `ThemedSvg` |
| i18n | 20 ngôn ngữ, ARB; mọi thay đổi chữ cần cập nhật cả 20 tệp |
| Kiểm thử UI | Widget test, guideline trợ năng, golden test (chỉ so trên Linux) |

### 3.1. Giới hạn kỹ thuật ảnh hưởng tới UI

- **Navigator trong shell:** `showModalBottomSheet` mặc định dùng navigator gần nhất. Trong một tab, sheet chỉ phủ nhánh đó và không phủ `NavigationBar`. `showDialog` mặc định dùng root navigator.
- **`ListView` hủy widget ở xa màn hình:** `GlobalKey.currentContext` của một ô đã bị hủy là `null`, nên không thể cuộn tới ô đó theo cách hiện tại.
- **`ColorScheme` viết tay chưa đủ token:** các token thiếu rơi về `surface`, `error` hoặc `primary` (xem F14, F17).
- **Icon dạng Fill:** `AppIcons` hiện chỉ dùng font `PhosphorRegular`. Muốn dùng icon Fill thì phải khai báo thêm glyph và xác nhận font đã được đóng gói. Không import API của `phosphor_flutter` 2.1.0 vì không build được với Flutter 3.50.
- **Golden:** sau mỗi thay đổi UI có golden, chạy workflow Update goldens. Không tạo baseline trên Windows.

Không cần đổi framework, kiến trúc hay thêm dependency cho bất kỳ đề xuất nào trong tài liệu này.

### 3.2. Cách app xử lý các trạng thái và tương tác

| Pattern | Cách làm hiện tại |
|---|---|
| Loading | Chủ yếu là `CircularProgressIndicator`; màn OCR có skeleton tĩnh; PDF, sao lưu và khôi phục có thanh tiến trình |
| Empty, error | Có `EmptyState` và `ErrorState`, nhưng một số màn chỉ hiện `Text` giữa màn (F22) |
| Dialog | `AlertDialog`; nhiều dialog tự viết lại cùng cấu trúc nút |
| Bottom sheet | 15 lời gọi `showModalBottomSheet<...>`, cấu hình khác nhau (F07, F21) |
| Feedback | SnackBar; xóa có Hoàn tác 5 giây; rung ở một số thao tác. Lưu thành công chưa có thông báo (F32) |
| Motion | Hero, mở rộng/thu gọn, vòng tiến trình, chấm onboarding; phần lớn có xét reduce motion |
| Gesture | Vuốt nhắc hạn (có nút thay thế), nhấn giữ thẻ đồ, kéo phóng ảnh, vuốt giữa các tệp |
| Form | Form đồ dùng ô có nền và nhãn phía trên; các form khác dùng kiểu Material mặc định (F19) |
| List, card, button | Bo góc khá nhất quán; chiều cao và hình dáng nút chưa thống nhất (F20) |
| Navigation | `NavigationBar` 4 mục, deep link từ thông báo; chưa có bố cục riêng cho màn từ 600 dp (F33) |

---

## 4. Phạm vi: màn hình, thành phần và luồng

Router có **24 route**: 23 route cho người dùng và 1 route chỉ có ở flavor `dev`.

### 4.1. Màn hình

| Nhóm | Màn hình và route | Bằng chứng |
|---|---|---|
| Bắt đầu | Onboarding 3 bước + Thiết lập nhanh `/onboarding` | [Máy] |
| Tab | Trang chủ `/`, Nhắc hạn `/reminders`, Báo cáo `/reports`, Cài đặt `/settings` | [Máy] |
| Đồ | Chi tiết `/item/:id`, thêm `/item/new`, sửa `/item/:id/edit` (dùng chung form) | [Máy] |
| Quét | Kiểm tra hóa đơn `/item/scan-review` | [Máy] |
| Quét | Quét mã `/item/scan-code` | [Code] |
| Tệp | Trình xem `/attachment/:id` | Ảnh [Máy], PDF [Code] |
| Hỗ trợ | Hỗ trợ hãng `/item/:id/support` | [Máy] |
| Nhắc | Thêm `/reminder/new`, sửa `/reminder/:id/edit` (dùng chung form) | Thêm [Máy], sửa [Code] |
| Báo cáo | Tùy chọn và xem trước PDF `/reports/export` | [Máy], chưa xuất PDF |
| Premium | Paywall `/paywall?reason=` | Đang tải, lỗi [Máy]; gói giá [Code] |
| Sao lưu | `/backup` | Bước 1–2 [Máy], bước 3 [Code] |
| Khôi phục | `/restore` | Bước chọn tệp [Máy], phần còn lại [Code] |
| Cài đặt | Danh mục & phòng `/settings/categories-rooms` | [Máy] |
| Cài đặt | Nhập CSV `/settings/csv-import` | [Máy], chưa chụp kết quả cuối |
| Cài đặt | Xuất CSV `/settings/csv-export` | [Code] |
| Cài đặt | Đã xóa gần đây `/settings/recently-deleted` | Trạng thái trống [Máy], danh sách [Code] |
| Cài đặt | Chẩn đoán `/settings/diagnostics` (ẩn) | [Code] |
| Chỉ có ở `dev` | Design gallery `/design-gallery` | Nằm ngoài phạm vi trải nghiệm người dùng |
| Lớp phủ | Màn khóa và lớp che riêng tư trong `LockGate` | [Code] và golden có sẵn |
| Flutter, hệ thống | Trang giấy phép, trình chọn ảnh/tệp/ngày/giờ, hộp thoại quyền, sinh trắc học, chia sẻ | App chỉ kiểm soát được cách gọi |

### 4.2. Sheet (15 lời gọi `showModalBottomSheet<...>`)

| Vị trí | Sheet |
|---|---|
| Mở từ shell, **chưa** dùng root navigator (10) | Quick Add; chọn ảnh/PDF lồng trong Quick Add; lọc danh mục/phòng; mốc nhắc; ngưỡng sắp hết; thời gian tự khóa; chủ đề; ngôn ngữ; tiền tệ; các dòng CSV lỗi |
| Mở từ shell, đã dùng root navigator (1) | Menu khi nhấn giữ thẻ đồ |
| Mở từ route ngoài shell (4) | Thêm tệp; đổi loại tệp; mã đã tồn tại; chọn quốc gia |

Hai sheet dùng chung được mở ở cả hai nơi. Sheet lọc danh mục/phòng cũng mở từ form đồ, và sheet mốc nhắc cũng mở từ form đồ. Vì vậy phải sửa ngay trong hàm mở sheet, không chỉ ở màn gọi.

### 4.3. Dialog, menu và banner

- **Dialog:** 21 lời gọi `showDialog<...>`:
  - **Form:** bản nháp, bỏ thay đổi, dùng mã làm serial.
  - **Quyền:** camera cho hóa đơn, camera cho mã, thông báo.
  - **Dữ liệu:** phục hồi cơ sở dữ liệu, đặt lại khóa, xóa toàn bộ, dừng sao lưu, tiến trình PDF.
  - **Khác:** tạo/đổi tên/xóa danh mục, nhập mã, App Lock, phản hồi, xác nhận nhắc, phóng to hóa đơn.
- **Menu:** sắp xếp ở Home, thao tác ở Chi tiết, nhắc tùy chỉnh, danh mục/phòng, gỡ tệp khỏi form, chọn tiền tệ, các dropdown.
- **Banner:** nhắc sao lưu, đặt lại khóa, thông báo đang tắt, cảnh báo và ghi chú của sao lưu, thẻ paywall.

### 4.4. Component dùng chung

`AppIconButton`, `EmptyState`, `ErrorState`, `PaywallCard`, `ProBadge`, `ThemedSvg`, `LabeledField`, `FormCard`, `MoneyField`, `DateField`, `PrimaryBar`, `CollapsibleSection`, `ItemCard`, `StatusBadge`, `WarrantyMeter`, `WarrantyRing`, `SettingsGroup`, `SettingsRow`, `SettingsSwitchRow`, `StepProgress`, `WarningCard`, `NoteCard`, `ReminderCard`, `ClassifierPickerSheet`, `AttachmentStrip`.

### 4.5. Trạng thái có trong mã nguồn

| Loại | Trạng thái |
|---|---|
| Loading | Dữ liệu, OCR (kèm skeleton), xử lý tệp, gói Premium, PDF, sao lưu, khôi phục |
| Trống | Chưa có đồ, không khớp bộ lọc, không có nhắc, chưa có báo cáo, chưa có đồ xóa, chưa có tệp, chưa chọn quốc gia |
| Lỗi | Không mở được cơ sở dữ liệu, mất khóa, không tải được, tệp hỏng, thiếu dung lượng, sai mật khẩu, tệp sao lưu không hợp lệ, không có mạng |
| Thành công | Xóa, khôi phục đồ, nhân bản, hoàn tất hoặc hoãn nhắc, sao lưu, khôi phục, nhập CSV, mua Premium |
| Bị chặn | Hết lượt quét, vượt giới hạn Free, cần Premium, bị từ chối quyền, chưa đặt khóa màn hình |
| Vô hiệu | Đang lưu hoặc xử lý, thiếu điều kiện, dữ liệu không mở được, tính năng cha đang tắt |

### 4.6. Luồng chính

| Luồng | Các bước | Finding chính |
|---|---|---|
| J1: Thêm đồ | Home → Quick Add → Quét/Nhập tay → Kiểm tra/Form → Lưu | F02, F03, F10, F32 |
| J2: Kiểm tra bảo hành | Home → Tìm/Lọc → Chi tiết | F04, F05, F06 |
| J3: Xử lý nhắc | Thông báo/Nhắc hạn → Chi tiết, Đã xong hoặc Hoãn | F01, F08, F23 |
| J4: Dùng hóa đơn | Chi tiết → Trình xem → Chia sẻ | F09, F13 |
| J5: Chuyển máy | Cài đặt → Sao lưu/Khôi phục | F15, F30, F36 |
| J6: Báo cáo bảo hiểm | Báo cáo → Tùy chọn → Xem trước → Premium/Chia sẻ | F04, F16, F28 |

---

## 5. Design Direction

### 5.1. Hướng đề xuất: "Calm Utility"

Phát triển tiếp **Soft UI trên Material 3** thay vì đổi phong cách. Giao diện phẳng hơn, ít lớp hơn. Thông tin hạn bảo hành và tên đồ được ưu tiên hơn phần trang trí.

| Khía cạnh | Quyết định |
|---|---|
| Nhóm sản phẩm | Tiện ích cá nhân theo dõi đồ và bảo hành. **Không** phải dashboard bán hàng hay kho hàng |
| Người dùng | Người quản lý đồ trong nhà, người mua đồ công nghệ, người lớn tuổi (`UI_UX_DESIGN.md` §2.1) |
| Tần suất | Vài lần mỗi tháng, thường khi đồ hỏng hoặc vừa mua. Giao diện phải hiểu ngay, không bắt người dùng nhớ cách dùng |
| Mật độ | Trung bình. Danh sách cần đọc lướt nhanh, nhưng không được cắt tên dùng để phân biệt đồ |
| Cảm xúc | Bình tĩnh, rõ ràng, đáng tin |
| Ưu tiên thông tin | 1. Tên đồ; 2. Trạng thái và số ngày còn lại; 3. Hóa đơn và cách liên hệ; 4. Thông tin phụ |
| Màu | Teal cho hành động, đèn giao thông cho trạng thái, cam **chỉ** cho Premium |
| Chiều sâu | Thẻ phẳng hoặc bóng rất nhẹ ở light; tách lớp bằng màu ở dark |
| Motion | Ngắn, chỉ để cho thấy nguyên nhân và kết quả. Không thêm motion trang trí |

### 5.2. Cái gì phổ quát, cái gì riêng cho nền tảng

| Nhóm | Áp dụng |
|---|---|
| **UX phổ quát** | Một nghĩa cho mỗi số liệu, không mất dữ liệu, lỗi phải thấy được, Back dễ đoán, không cắt tên |
| **Design system của app** | Teal/cam, `StatusColors`, Be Vietnam Pro, Phosphor, `Space`/`Radii`, hình minh họa |
| **Quy ước Android** | `NavigationBar`, Back hệ thống, ripple, SnackBar, target 48 dp, bottom sheet, M3 date/time picker |
| **Khả năng của Flutter** | `Semantics`, `TextScaler`, `PopScope`, `useRootNavigator`, `DialogThemeData` và `NavigationBarThemeData` |
| **iOS sau này** | Giữ chung màu, chữ, icon, nội dung và trạng thái. Cần thiết kế riêng vuốt ngang để Back, dialog, picker và tab bar. **Không** thêm nhánh iOS trước khi có target iOS |

### 5.3. Cần giữ

- Palette, cặp màu trạng thái và font Be Vietnam Pro.
- Bốn tab có nhãn, FAB "Thêm đồ" và Quick Add.
- `WarrantyMeter` ở Chi tiết và thứ tự nhóm trong form đồ.
- Wizard sao lưu, trình xem nền tối, hỗ trợ hãng.
- Màn khóa và lớp che riêng tư (theo code và golden).

### 5.4. Không nên làm

- Glassmorphism, gradient, bóng nổi nhiều lớp hoặc bento grid.
- Đổi sang slate + xanh lá hay Inter theo gợi ý tự động.
- Thêm biểu đồ, huy hiệu, ảnh trang trí hay animation để màn hình "đầy" hơn.
- Đổi `go_router`, Riverpod hoặc Material.

---

## 6. Danh sách finding

### 6.1. P0: Critical

#### F01. Nhắc hạn ghi sai số ngày bảo hành còn lại **[Máy]**

Ảnh: [`01-reminder-days.jpg`](ui-audit-2026-11-30/01-reminder-days.jpg)

| Đồ | Hết hạn | Còn lại, tính từ 30/11/2026 | Home | Nhắc hạn |
|---|---|---:|---|---|
| Tivi QLED | 20/12/2026 | 20 ngày | "Còn 20 ngày" | **"hết hạn sau 7 ngày"** |
| Điện thoại | 25/12/2026 | 25 ngày | "Còn 25 ngày" | **"hết hạn sau 7 ngày"** |
| Tủ lạnh | 15/03/2027 | 105 ngày | "Còn 3 tháng" | **"hết hạn sau 30 ngày"** |

- **Nguyên nhân:** `reminder_board.dart:74-75` tính `daysLeft` từ ngày muộn hơn giữa hôm nay và ngày sẽ nhắc. `ReminderCard` lại ghép số này vào câu "hết hạn sau {days} ngày", vốn được hiểu là tính từ hôm nay. Thiết kế §8.9 muốn lấy mốc gần nhất làm tiêu đề, nhưng cách viết hiện tại làm sai nghĩa.
- **Vấn đề đi kèm:**
  - Màu cảnh báo cũng dựa vào số này, nên đồ còn 20–25 ngày mang sắc thái như còn 7 ngày.
  - Với nhắc bảo hành, thẻ không hiện **ngày sẽ nhắc**.
  - Giờ nhắc 09:00 nằm ngay sau ngày hết hạn, dễ bị hiểu là giờ hết hạn.
  - Ngày không có năm.
- **Tác động:** người dùng có thể xử lý sai thời điểm hoặc mất tin vào app.
- **Đề xuất:**

  ```text
  Tivi QLED 55 inch
  Còn 20 ngày · Hết hạn 20/12/2026
  Nhắc lần tới: 13/12/2026, 09:00
  ```

- **Triển khai:** thêm số ngày tính từ hôm nay (`warrantyEnd - today`) vào `ReminderEntry`, dùng riêng cho hiển thị và màu. Giữ nguyên `fireDay`, lịch thông báo và quy tắc hoãn. Tái sử dụng `remainingText` thay vì viết thêm cách làm tròn.
- **Cần duyệt:** thay đổi này đi khác câu chữ của thiết kế §8.9.

#### F02. Bấm Lưu không có phản hồi nhìn thấy khi ô lỗi ở ngoài màn hình **[Máy]**

Ảnh: [`02-form-save-no-feedback.jpg`](ui-audit-2026-11-30/02-form-save-no-feedback.jpg)

| Màn | Cách tái hiện | Kết quả |
|---|---|---|
| Form đồ | Mở cả hai nhóm chi tiết, cuộn xuống cuối, để trống Tên, bấm Lưu | Cây UI trước và sau **giống hệt nhau**. Lỗi chỉ hiện khi tự cuộn lên đầu |
| Kiểm tra hóa đơn | Xóa Tên (ô thứ 8, gần cuối), đóng bàn phím, cuộn lên đầu, bấm Lưu | Cây UI trước và sau **giống hệt nhau** |

- **Nguyên nhân ở form đồ:** `_reveal` (`item_form_page.dart:413`) cần `_keys[field].currentContext`. Khi ô Tên ra ngoài vùng giữ của `ListView`, context này là `null` và hàm bỏ qua.
- **Nguyên nhân ở màn kiểm tra:** nhánh `SubmitInvalid` (`scan_review_page.dart:159-167`) chỉ gửi thông báo cho trình đọc màn hình, không cuộn và không focus.
- **Tác động:** người dùng tưởng nút Lưu hỏng ngay ở luồng J1.
- **Đề xuất:** luôn đưa ô lỗi đầu tiên vào vùng nhìn thấy, focus ô đó và hiện lỗi ngay bên dưới. Vẫn giữ thông báo cho trình đọc màn hình.
- **Triển khai:**
  - Với các form có số ô cố định này, thay `ListView` bằng `SingleChildScrollView` + `Column` để mọi ô luôn có context.
  - Dùng một `FocusNode` cho mỗi ô nhập. Với ô chọn ngày, focus vào chính ô đó, không tự mở lịch.
  - Dùng `motionDuration` cho animation cuộn.
  - Thêm widget test cho cả hai cách tái hiện.

#### F03. Back ở màn kiểm tra hóa đơn làm mất kết quả sau khi đã trừ lượt quét **[Máy]**

Ảnh: [`03-scan-review.jpg`](ui-audit-2026-11-30/03-scan-review.jpg)

- **Kết quả thử:** OCR điền được 6 trường. Sau khi sửa một ô và bấm Back, app về Home ngay mà không hỏi. Lượt quét miễn phí giảm từ **10 còn 9**.
- **Bản nháp:** khi mở Nhập tay ngay sau đó, app **không** đề nghị khôi phục. Đây mới là một lần quan sát, chưa rõ nguyên nhân. Form có hẹn lưu nháp sau 1 giây khi người dùng sửa ô, nên cần viết test để kiểm tra riêng. Dù có nháp chữ, mã nguồn hiện tại không lưu ảnh đã chọn trong nháp.
- **Nguyên nhân thoát ngay:** `ScanReviewPage` không có `PopScope`, khác với form đồ.
- **Tác động:** trái nguyên tắc P6 "Không bao giờ mất dữ liệu". Người dùng phải chụp lại và có thể mất thêm một lượt quét.
- **Đề xuất:** khi đã chọn ảnh, OCR đã điền ô hoặc người dùng đã sửa, hỏi "Bỏ thông tin đã quét?" với nút chính **"Tiếp tục sửa"** và nút phụ **"Bỏ"**.
- **Triển khai:** thêm `PopScope`, dựa trên `view.dirty`, `strip.hasChanges` và trạng thái đang đọc. Khi người dùng chọn bỏ, xử lý nháp và tệp tạm giống form đồ. **Không** đổi cách tính lượt quét.

### 6.2. P1: High

#### F04. "Còn hạn" có nghĩa khác nhau giữa Home và Báo cáo **[Máy]**

- Home ghi **44% còn hạn** và đọc là "44% đồ còn bảo hành" (4/9). Báo cáo ghi **"7 còn bảo hành"**. Trong 9 đồ có ngày hết hạn, có 4 đồ còn dài hạn và 3 đồ sắp hết, tức 7 đồ vẫn còn bảo hành (78%).
- **Vị trí:** `home_overview.dart:40` chỉ lấy `summary.active`, không tính `expiringSoon`.
- **Đề xuất:** lấy tử số là `active + expiringSoon`, và ghi rõ phạm vi: **"78% còn bảo hành · 7/9 đồ có hạn"**. Giữ trạng thái "Sắp hết" để lọc.
- **Triển khai:** sửa phép tính ở presentation, nội dung cho trình đọc màn hình và 20 tệp ARB. **Không** đổi enum trạng thái.

#### F05. Tên đồ và badge bị cắt ở màn hình phổ biến **[Máy]**

Ảnh: [`04-home-360dp-and-comfort.jpg`](ui-audit-2026-11-30/04-home-360dp-and-comfort.jpg)

- Ở 360 dp, chữ 100%: "Máy lạnh 1.5…", "Tivi QLED 5…", "Máy giặt cử…". Badge hết hạn cũng bị cắt: "Hết hạn 2 năm 5 thán…".
- Ở 427 dp: "Tủ lạnh Inverter …", "Laptop ThinkPa…", "Nồi chiên không …".
- **Comfort View nặng hơn:** Comfort phóng chữ 1,3 lần, nhưng thẻ chỉ xếp dọc từ 1,5 lần (`item_card.dart:82`).
- **Nguyên nhân:** `Expanded` (tên) và `Flexible` (badge) có cùng `flex: 1`, nên phần tên nhiều nhất chỉ được một nửa chỗ trống, kể cả khi badge ngắn.
- **Đề xuất:**
  - Tên dùng hết chiều ngang, tối đa 2 dòng ở chữ 100%. Từ 130% trở lên cho tối đa 3 dòng.
  - Dưới tên là `Wrap`: badge một dòng khi có thể, rồi tới "hãng · phòng".
  - Khi chật, đưa thông tin phụ xuống dòng riêng hoặc ẩn đi **trước khi** cắt hạn bảo hành.
- **Triển khai:** chỉ đổi bố cục `ItemCard`. Giữ semantics đầy đủ, Hero, cú chạm và nhấn giữ. Cập nhật golden và test ở 360 dp với chữ 100%, 130%, 200%.

#### F06. Home đẩy danh sách xuống thấp, lặp đồ và sắp xếp chưa hợp lý **[Máy]**

- **Danh sách nằm quá thấp:** ở 427 × 952 dp, thẻ tổng quan cao 429 dp và đồ đầu tiên bắt đầu ở 693 dp. Ở 360 × 803 dp, màn hình đầu tiên **không hiện thẻ đồ nào**.
- **Lặp đồ:** ba đồ trong "Cần chú ý" xuất hiện lại ở danh sách bên dưới.
- **Sắp xếp:** mặc định là `warrantyEnd ASC`, nên đứng đầu là đồ hết hạn từ 2 năm 5 tháng trước.
- **Kết quả lọc:** bộ lọc nằm ở cả chú giải và chip. "Còn bảo hành" có ở chú giải nhưng không có chip. Khi lọc theo mục này thì không chip nào được chọn. Kết quả nằm dưới thẻ tổng quan. Ở màn hình thấp, người dùng có thể phải cuộn mới thấy; phần này **suy ra từ bố cục đã đo**, chưa thử riêng ở 360 dp.
- **Đề xuất:**
  1. Rút thẻ tổng quan xuống khoảng 144–176 dp ở chữ 100%: một dòng kết luận và 3 ô trạng thái bấm để lọc. Giá trị tài sản chỉ để ở Báo cáo. Đây là mục tiêu thiết kế, cần thử với chữ lớn.
  2. Khi sắp theo hạn, dùng một danh sách gồm: còn hạn (sớm nhất trước), chưa có thông tin, rồi đã hết (mới nhất trước). Đồ cần chú ý chỉ xuất hiện một lần. Nếu muốn hiện các đồ mới hết hạn ở "Cần chú ý", đưa chúng lên nhóm này và loại khỏi nhóm "Đã hết".
  3. Dùng chung bộ lọc trạng thái. Sau khi lọc, rút gọn phần tổng quan hoặc cuộn kết quả vào vùng nhìn thấy.
- **Triển khai:** sửa presentation và `_ordering` trong `drift_item_repository.dart`. Nhánh `attention` đã có cách xếp còn hạn trước đồ đã hết, có thể tham khảo. Cần kiểm tra bộ chọn sắp xếp và test.
- **Cần duyệt:** đây là thay đổi quy tắc sắp xếp mặc định trong truy vấn, không chỉ là giao diện.

#### F07. Sheet mở trong tab vẫn để thanh điều hướng sáng và bấm được **[Máy]**

Ảnh: [`06-sheet-dark-dialog-fab.jpg`](ui-audit-2026-11-30/06-sheet-dark-dialog-fab.jpg)

- Khi Quick Add mở, lớp phủ chỉ tới đầu sheet. Bốn tab bên dưới vẫn sáng và có `clickable=true`.
- Sheet lồng trong Quick Add cũng bị. Mục 4.2 liệt kê 10 lời gọi mở từ shell mà chưa dùng root navigator. Trong đó đã thử Quick Add và sheet lồng trên máy, 8 mục còn lại xác định từ code. `item_card.dart:50` đã sửa đúng trường hợp này và có ghi lý do.
- **Tác động:** màn đang mở sheet không được cách ly. Người dùng có thể đổi tab trong khi sheet vẫn mở ở nhánh cũ.
- **Đề xuất:** mọi sheet mở từ tab phải phủ cả thanh điều hướng. Sau khi đóng, quay về đúng màn đã mở sheet.
- **Triển khai:** thêm một hàm mở sheet chung với `useRootNavigator: true`, `useSafeArea: true`, `showDragHandle: true`, rồi thay 10 lời gọi trên trước. Kiểm tra lại mỗi chỗ dùng `Navigator.pop` hay `context` sau `await`.

#### F08. Back và bộ lọc theo đồ ở tab Nhắc hạn không dễ đoán **[Máy]**

- Từ Chi tiết, chạm "Nhắc hạn (3 sắp tới)" rồi Back thì app về **Home**, không về Chi tiết.
- Mở lại tab Nhắc hạn, bộ lọc theo đồ vẫn còn. Badge toàn app báo "1 nhắc cần xử lý", nhưng nhắc đó nằm ngoài bộ lọc.
- **Nguyên nhân:** `context.go('/reminders?item=…')` (`item_detail_page.dart:290`) thay vị trí hiện tại và giữ bộ lọc trong trạng thái của tab.
- **Đề xuất:** mở "Nhắc hạn của đồ này" như một màn con, có AppBar và nút Back. Tab Nhắc hạn luôn hiện tất cả khi được mở từ thanh điều hướng, trừ khi người dùng chủ động lọc tại đó.
- **Triển khai:** thêm route ngoài shell, ví dụ `/item/:id/reminders`, tái sử dụng nội dung của `RemindersPage` và gọi bằng `push`. Giữ deep link từ thông báo.

#### F09. Nút thiếu hành động, vai trò hoặc trạng thái trong cây trợ năng **[Máy]**, một phần **[Code]**

| Thành phần | Bằng chứng | Cách sửa |
|---|---|---|
| `AppIconButton` trong Comfort View (`app_icon_button.dart:23`) | Nút Sửa, Thêm tệp và Quốc gia có vai trò `Button` nhưng `clickable=false` | Thêm `onTap: onPressed` vào `Semantics`, giữ `enabled` đúng |
| Ô tệp và ô thêm tệp (`item_detail_widgets.dart:248,304`) | `clickable=false` | Thêm `onTap` vào `Semantics` |
| "+ Ảnh", "+ Hóa đơn" (`attachment_strip.dart:274`) | `clickable=false` | Thêm `onTap` vào `Semantics` |
| `SettingsRow` (`settings_group.dart:99`) | Hàng bấm được là `View`, không phải `Button`. Hàng "Tự khóa sau" bị tắt nhưng không báo trạng thái; trạng thái `disabled button` lại gắn vào tiêu đề "Bảo mật" | Đặt `MergeSemantics` bên ngoài và `Semantics` bên trong, rồi kiểm tra lại cây |
| `PremiumSection` (`premium_section.dart:43`) | Thẻ bấm được là `View` | Cùng hướng sửa với `SettingsRow` |

- **Tiêu đề bị gộp:** trong Comfort View, "Ảnh & giấy tờ (1)" bị gộp với nút "Thêm tệp". Sau khi sửa, cần kiểm tra chúng là hai mục riêng.
- **Giới hạn của test hiện có:** guideline về kích thước chạm và nhãn chưa chắc phát hiện được mọi nút **thiếu hẳn** hành động. Cần test riêng `SemanticsAction.tap`, vai trò và `enabled` cho từng component trên.

#### F10. Quick Add bị tràn ở 360 dp với chữ 200% **[Máy]**

Ảnh: [`05-text-200-percent.jpg`](ui-audit-2026-11-30/05-text-200-percent.jpg)

- Flutter báo **"BOTTOM OVERFLOWED BY 66 PIXELS"**. Nút "Chọn ảnh/PDF có sẵn" không còn trong cây UI.
- **Đề xuất:** cho sheet cuộn được. Từ mức chữ 130%, xếp dọc hai ô "Quét mã" và "Nhập tay", và đặt "Còn N lượt" dưới mô tả.
- **Triển khai:** dùng `SingleChildScrollView`, vẫn giữ tiêu đề và nút Đóng luôn dễ tới. Thêm widget test ở 360 dp với chữ 200%.

#### F11. FAB che menu của mục cuối trong Danh mục & phòng **[Máy]**

Ảnh: [`06-sheet-dark-dialog-fab.jpg`](ui-audit-2026-11-30/06-sheet-dark-dialog-fab.jpg)

- **Số đo:** nút ⋮ của mục cuối là `[1064–1208, 2388–2532]`, FAB là `[1064–1232, 2328–2496]`. Nút ⋮ chỉ còn hở 36 px, tức 12 dp.
- **Mức ảnh hưởng:** danh mục vừa tạo nằm cuối, nên menu đổi tên, ẩn hoặc xóa của nó bị che.
- **Đề xuất:** thêm khoảng trống dưới danh sách ít nhất 88 dp (FAB 56 + khoảng cách 16 + đệm 16). Có thể dùng 96 dp như Home.
- **Triển khai:** thêm padding dưới cho `ListView` ở cả hai tab (`classifier_management_page.dart:55`).

#### F12. Form nhắc tùy chỉnh thoát mà không hỏi khi đã sửa **[Máy]**

- Đã gõ tiêu đề, bấm Lưu để hiện lỗi, rồi bấm Back. App thoát ngay và mất phần đã gõ.
- **Đề xuất:** so với giá trị ban đầu, gồm cả ngày, giờ, lặp lại và món đồ. Chỉ hỏi khi có thay đổi. Khi lưu thất bại, focus ô lỗi đầu tiên.
- **Triển khai:** thêm trạng thái ban đầu và `PopScope` vào `ReminderFormPage`; tái sử dụng hộp thoại bỏ thay đổi như F03.

#### F13. Bảng thông tin ở Chi tiết lệch hàng khi chữ lớn **[Máy]**

Ảnh: [`05-text-200-percent.jpg`](ui-audit-2026-11-30/05-text-200-percent.jpg)

- Ở chữ 200%, mỗi dòng bắt đầu ở một vị trí ngang khác nhau. `DetailInfoRow` chuyển sang xếp dọc từ 150%.
- **Nguyên nhân:** `Column` trong `DetailInfoCard` (`item_detail_widgets.dart:115`) dùng căn giữa mặc định.
- **Liên quan:** ở Comfort View, serial bị ngắt thành "••••••9 / 871" vì hai nút chữ vẫn nằm cùng hàng.
- **Đề xuất:** kéo mọi hàng đầy chiều ngang và căn đầu dòng. Với serial, xếp dọc từ mức chữ 130%, hai nút nằm dưới giá trị.
- **Triển khai:** dùng `CrossAxisAlignment.stretch`, hạ ngưỡng xếp dọc của hàng serial. Test ở 130%, 150% và 200%.

#### F14. Hộp thoại dark mode gần như không có ranh giới **[Máy] [Đo]**

Ảnh: [`06-sheet-dark-dialog-fab.jpg`](ui-audit-2026-11-30/06-sheet-dark-dialog-fab.jpg)

- **Số đo:** nền hộp thoại `#0B1514`, thẻ phía sau lớp phủ `#090F0E`, contrast **1,04:1**.
- **Nguyên nhân:** `darkColorScheme` thiếu `surfaceContainerHigh`, nên token này rơi về `surface`. Đã xác minh trong `material_ui` 1.11.1.
- **Đề xuất:** ở dark, nền hộp thoại là `#223533` với viền 1 dp `#6E8C88`. Viền đạt 5,31:1 với thẻ phía sau và 3,55:1 với nền hộp thoại. Chữ chính đạt 11,28:1. Ở light, dùng nền trắng và bóng `e3`.
- **Triển khai:** thêm token và `DialogThemeData` trong `color_schemes.dart` và `app_theme.dart`. Kiểm tra luôn sheet và picker. `barrierColor` cũng cần được cấu hình riêng, vì `ColorScheme.scrim` không tự đổi lớp phủ của các modal đang dùng mặc định.

#### F15. Khôi phục thất bại chỉ có nút "Xong" **[Code]**

- Khi khôi phục lỗi, kể cả thiếu dung lượng, nút duy nhất là "Xong" và nút này đóng màn (`restore_wizard_page.dart:226-240`).
- **Đề xuất:** nút chính **"Thử lại"** khi có thể thử lại an toàn, nút phụ **"Đóng"**. Nếu tệp hỏng, dùng "Chọn tệp khác". Nếu thiếu dung lượng, nói rõ cần giải phóng bộ nhớ trước.
- **Triển khai:** trước tiên cần xác nhận `RestoreWizardController` còn giữ được tệp và mật khẩu hay không. Nếu phải quay lại bước chọn tệp, đặt lại trạng thái qua controller. Không tự chạy lại restore.

#### F16. Paywall chỉ hiện điều kiện gia hạn khi gói có dùng thử **[Code]**

- `paywall_page.dart:147-152` chỉ hiện dòng điều khoản khi `chosen.hasTrial`. Gói tháng hoặc năm không có dùng thử chỉ hiện giá theo kỳ, không nói sẽ tự gia hạn hay cách hủy.
- **Đề xuất:** đặt ngay gần nút mua:
  - **Gói thuê bao:** giá, chu kỳ, tự động gia hạn, cách hủy.
  - **Gói trọn đời:** "Thanh toán một lần".
- **Triển khai:** hiện theo `PremiumPlan`, thêm ARB và golden. Trước khi phát hành, đối chiếu với chính sách Google Play hiện hành và gói thật trong RevenueCat. Audit này **không** kết luận app vi phạm chính sách.

### 6.3. P2: Medium

| ID | Vấn đề | Bằng chứng | Đề xuất và hướng triển khai |
|---|---|---|---|
| F17 | AppBar ám xanh `#DCEAE8` khi cuộn. Chi tiết mất tên đồ khi cuộn xuống | [Máy], `app_bar.dart` của `material_ui` | Đặt `surfaceTint: Colors.transparent` và nền AppBar khi cuộn. Ở Chi tiết, hiện tên khi tiêu đề chính ra khỏi màn |
| F18 | FAB Home thu gọn, bung ra rồi thu gọn khi cuộn xuống đều (60 → 130 → 60 dp) | [Máy] | **Nghi ngờ** thông báo cuộn của hàng chip ngang gây lỗi. `_onScroll` chưa lọc theo trục. Chỉ xử lý cuộn dọc và thêm test để xác nhận |
| F19 | Có 3 kiểu ô: có nền, gạch chân, viền ngoài. Form nhắc dùng ít nhất 2 kiểu cạnh nhau | [Máy], các `InputDecoration` | Dùng `LabeledField` + `boxDecoration` cho form. Riêng ô tìm kiếm giữ kiểu riêng. Nền ô nên sáng hơn ở light để không giống bị khóa |
| F20 | Nút chính cao 48 hoặc 56 dp, hình viên thuốc hoặc bo 16. Nút trong thẻ nhắc khai báo cao 44 dp; vùng chạm thực tế vẫn 48 dp | [Máy] [Code] | Nút chính ở cuối màn: 56 dp, bo 16. Nút trong nội dung: 48 dp, bo 12. Bỏ chiều cao khai báo 44 dp |
| F21 | Một số sheet thiếu tay kéo, tiêu đề hoặc nút Đóng. Bảng chọn danh mục chỉ dùng màu để báo mục đang chọn | [Code] | Dùng khung sheet chung. Thêm dấu chọn cho mục hiện tại và chừa khoảng an toàn phía dưới |
| F22 | Nhắc hạn, trình xem, Đã xóa, chẩn đoán, chi tiết không tìm thấy và xem trước PDF chỉ hiện chữ khi lỗi | [Code] | Dùng `ErrorState` khi tải lại được. Nếu không tìm thấy, có đường quay lại. Xem trước PDF lỗi thì có nút Thử lại |
| F23 | Đã xong hoặc Hoãn đều phải xác nhận, **rồi** vẫn có Hoàn tác | [Máy]. Cố ý thêm ở commit `2ea4556` | Khuyên bỏ bước xác nhận cho thao tác có Hoàn tác. Nếu cần tránh vuốt nhầm, chỉ giữ xác nhận cho cú vuốt. **Cần duyệt** |
| F24 | Thanh Lưu ở màn kiểm tra hóa đơn bị lồng hai lớp lề, tạo thành hộp nổi | [Máy], `scan_review_page.dart:229` | Dùng `PrimaryBar(docked: true)` trực tiếp. Đưa "Thêm chi tiết" vào nút phụ và kiểm tra ở chữ lớn |
| F25 | Ô Tên bắt buộc nằm thứ 8 ở màn kiểm tra. Nhãn "Từ hóa đơn" vẫn còn sau khi người dùng xóa giá trị | [Máy] | Đưa Tên lên đầu. Ngay sau đó là hạn bảo hành và ngày mua, rồi tới thông tin phụ. Chỉ hiện nhãn khi giá trị vẫn đúng với kết quả từ hóa đơn |
| F26 | Màn quét mã không có đèn pin. Chữ chưa có nền bảo vệ khi nền camera sáng. Từ chối quyền camera thì không vào được chỗ nhập mã bằng tay | [Code], `code_scan_page.dart`, `code_camera.dart` | Thêm đèn pin khi camera hỗ trợ và đặt lớp nền sau chữ. Cho nhập mã bằng tay trước khi xin quyền |
| F27 | Chữ khóa Premium đè lên biểu đồ làm mờ, khó đọc hơn ở chữ lớn | [Máy], `reports_page.dart:336` | Bỏ lớp chữ nằm trên biểu đồ. Dùng thẻ giải thích ngắn hoặc để biểu đồ mẫu thấp và chữ ở bên dưới |
| F28 | "12 tháng tới" tính từ đầu tháng hiện tại, nên có cả đồ đã hết hạn ngày 02/11 | [Máy], `drift_report_repository.dart:45-46` | **Cần duyệt:** chỉ đếm từ hôm nay, hoặc đổi tên thành "12 tháng từ tháng này". Phải khớp cả biểu đồ và bảng |
| F29 | "Khôi phục giao dịch" nằm trong Dữ liệu, dễ nhầm với "Khôi phục" từ bản sao lưu. Hai lỗi khôi phục dùng chung chuỗi | [Máy] [Code] | Chuyển vào khu vực Premium. Tách chuỗi lỗi mua hàng và khôi phục dữ liệu |
| F30 | Onboarding và công tắc Khóa ứng dụng không báo đây là tính năng Premium. Người chuyển máy không có lối vào khôi phục ở màn đầu | [Máy] | Ghi "Premium" ở cả hai nơi. Thêm lối "Khôi phục bản sao lưu" ở Thiết lập nhanh hoặc Home trống, nhưng giữ Thêm đồ là nút chính |
| F31 | Nền tab đang chọn gần như trùng thanh điều hướng: 1,02:1 ở light, 1,11:1 ở dark. Icon không đổi sang Fill như thiết kế | [Đo] [Máy] | Dùng icon Fill cho tab đang chọn và giữ nhãn đậm. Không dựa riêng vào màu nền. Cần bổ sung và kiểm tra font Fill |
| F32 | Lưu đồ hoặc nhắc xong chỉ đóng màn. Đồ mới về Home thay vì Chi tiết như thiết kế §13.1 | [Code] | Thêm "Đã lưu ‹tên›" và nút "Xem". Với đồ mới có hạn, nêu mốc nhắc nếu nhắc đang bật. Không báo "sẽ gửi thông báo" khi quyền đang tắt |
| F33 | Chưa có `NavigationRail`, lề 24 dp hay bố cục hai cột từ 600 dp như thiết kế. Chỉ màn khóa giới hạn 720 dp | [Code] | Trước mắt giới hạn bề rộng form và nội dung đọc ở 720 dp. Làm rail/hai cột sau khi thử tablet. Đừng thêm nhiều khung riêng lẻ |
| F34 | Nhiều nhãn chỉ 11–12 sp, như nhãn OCR, nhãn ô trong form, chú thích và điều khoản. Tài liệu đặt mục tiêu từ 14 sp cho chữ phụ | [Code] | Nội dung và điều khoản từ 14 sp. Chỉ giữ 12 sp cho badge ngắn hoặc nhãn trục. Cho xuống dòng khi phóng chữ |
| F35 | Xóa danh mục dùng nút teal, trong khi các thao tác xóa khác dùng đỏ. Menu ⋮ chỉ đọc "Hiển thị menu", không nêu mục | [Máy] [Code] | Dùng cặp màu `error` và `onError`. Nhãn menu: "Thao tác cho ‹tên›" |
| F36 | Dung lượng sao lưu hiện "~0 KB". Nút Tiếp tục bị khóa mà không nói còn thiếu gì. Khi đang sao lưu, "Hủy" là nút chính | [Máy] [Code] | Khi ước tính bằng 0, hiện "< 1 KB" nếu đúng, nếu không hiện "Chưa ước tính". Nêu điều kiện còn thiếu. Dùng nút Hủy dạng viền |

### 6.4. P3: Low

| ID | Đề xuất |
|---|---|
| F37 | Thống nhất chữ: "Số serial" thay cho "Số sê-ri"; "Chưa có **đồ** nào bị xóa"; "Chưa có phòng" trong ô Phòng; "Lặp theo số ngày" thay cho "Mỗi n ngày" |
| F38 | Căn tiêu đề các tab. Nhắc hạn đang thấp hơn Báo cáo và Cài đặt 8 dp (240 px so với 216 px). Bỏ nút Cài đặt trùng ở Home; nếu giữ, dùng icon bánh răng |
| F39 | Ở Chi tiết, rút ngắn ảnh giữ chỗ khi chưa có ảnh, hoặc biến nó thành lối Thêm ảnh. Nếu có ảnh thật, cho chạm để mở trình xem. Nếu chỉ có một nút nhanh, kéo nút đầy chiều ngang |
| F40 | Trình xem nên dùng loại tệp làm tiêu đề và tên tệp làm dòng phụ. "37.png" ít có ý nghĩa với người dùng |
| F41 | Chuỗi trống ở Nhắc hạn nên tách thành tiêu đề ngắn và mô tả. "Trong 30 ngày tới" cần khớp dữ liệu, vì tab có cả nhắc xa hơn |
| F42 | Đưa thời lượng và độ cong chuyển động vào token. Chỉ rung khi thao tác đã thành công |
| F43 | Hỗ trợ hãng: nếu đồ bị xóa hoặc không có hãng thì hiện thông báo thay vì chờ mãi. Chừa lề 16 dp bên phải nhãn "Quốc gia" trong Comfort View |

---

## 7. Screen-by-Screen Findings

Mỗi màn chỉ nêu finding riêng và finding chung ảnh hưởng trực tiếp. Chi tiết và cách sửa nằm ở mục 6. "Implementation Scope" liệt kê tệp **có khả năng** phải sửa, dựa trên mã nguồn đã đọc.

## Onboarding và Thiết lập nhanh

### Current UX Assessment

Mục tiêu là giới thiệu giá trị, riêng tư và cách thiết lập ban đầu. **Bố cục chính: KEEP — No meaningful change recommended.** Nút chính dễ hiểu và nằm gần ngón cái; nút Bỏ qua đủ lớn nhưng không cạnh tranh. Người dùng hiểu từng bước nhanh. Cần bổ sung thông tin Premium và lối khôi phục.

### What Works Well

- Mỗi bước nói một ý, có hình minh họa cùng phong cách và nút cao 56 dp.
- Có xem trước Comfort View. Không xin quyền thông báo sớm.
- Nội dung cuộn được khi chữ lớn, chuyển động có xét reduce motion (theo code).

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Content | Nhắc tới khóa bằng sinh trắc học nhưng không nói cần Premium (F30) | Kỳ vọng sai |
| P2 | Flow | Không có lối khôi phục khi chuyển máy (F30) | Khó tìm trong J5 |
| P1 | Preview | Thẻ xem trước dùng `ItemCard`, nên vẫn cắt thông tin (F05) | Comfort View không chứng minh được lợi ích |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Ghi "Premium" trong lời giới thiệu tính năng khóa | Minh bạch trước khi dùng | Đổi chuỗi ghi chú trong ARB |
| P2 | Thêm nút chữ "Khôi phục bản sao lưu" ở bước cuối | Người chuyển máy không phải tự tìm trong Cài đặt | Cho redirect của router cho phép vào `/restore`; nếu không, đặt nút ở Home trống. Không tự đánh dấu hoàn tất khi người dùng chỉ mở rồi thoát |
| P1 | Dùng `ItemCard` mới trong phần xem trước | Cho thấy đúng kết quả | Sửa F05, không viết thẻ riêng |

### Proposed Visual Direction

- **Layout, spacing:** giữ lề 24; nội dung chính ở giữa, nút ở dưới; các nhóm cách nhau 24.
- **Colors, typography:** giữ teal, hình minh họa; tiêu đề 24/32, nội dung 16/24.
- **Components, icons:** giữ chấm tiến trình và chip tiền tệ; thêm dấu chọn cho tiền tệ đang chọn.
- **Interaction, motion:** giữ vuốt và nút. Chuyển trang khoảng 250 ms, tối đa 100 ms khi reduce motion.

### Before → After

**Current**

→ Ba bước giới thiệu rồi đến tiền tệ và Comfort View. Không có lối khôi phục.

**Recommended**

→ Giữ các bước. Tính năng trả phí được ghi rõ, bước cuối có lối khôi phục phụ và thẻ xem trước đọc được.

### Implementation Scope

**Small change**, chưa tính F05. Khả năng cần sửa `onboarding_page.dart`, `quick_setup.dart`, có thể cả `router.dart` hoặc `home_empty_state.dart`, và ARB.

---

## Trang chủ

### Current UX Assessment

Mục tiêu chính là tìm đồ cần chú ý hoặc kiểm tra một đồ. Hành động chính "Thêm đồ" rõ. Các hành động phụ là tìm, lọc và mở đồ. Phần tổng quan đẹp nhưng chiếm chỗ của danh sách. Con số 44% làm người dùng hiểu sai thay vì hiểu ngay.

### What Works Well

- Thanh tìm kiếm luôn thấy, có nút xóa và chờ 300 ms trước khi lọc.
- FAB rõ, danh sách có khoảng trống 96 dp phía dưới và giữ được vị trí cuộn.
- Có màn riêng cho chưa có đồ, không khớp bộ lọc, lỗi tải và lỗi dữ liệu.
- Phần tổng quan và lọc có semantics; trạng thái trên thẻ dùng icon và chữ.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Information | 44% không gồm đồ sắp hết, mâu thuẫn với Báo cáo (F04) | Sai kết luận |
| P1 | Cards | Tên và badge bị cắt, Comfort View càng nặng hơn (F05) | Khó phân biệt đồ |
| P1 | Layout, sorting | Danh sách thấp, đồ bị lặp, đồ hết hạn cũ đứng đầu (F06) | Làm chậm J2 |
| P1 | Navigation | Sheet mở từ Home không che thanh điều hướng (F07) | Dễ đổi màn ngoài ý muốn |
| P2 | Motion | FAB nhấp nháy khi cuộn (F18) | Gây mất tập trung |
| P2 | Layout | Hàng chip thụt 32 dp trong khi thẻ thụt 16 dp. Hàng chip dùng lề khác khi không có kết quả | Các trạng thái lệch nhau |
| P3 | Interaction | Nhấn giữ để Sửa/Xóa khó tự phát hiện, nhưng Chi tiết đã có cách khác | Tác động thấp |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Đổi kết luận thành "78% còn bảo hành · 7/9 đồ có hạn" (với dữ liệu thử) | Con số, nhãn và Báo cáo khớp nhau | F04, `home_overview.dart` và ARB |
| P1 | Rút thẻ tổng quan về mục tiêu 144–176 dp ở chữ 100%; dùng 3 ô trạng thái bấm được | Hiện đồ ngay màn đầu ở 360 dp | Thay bố cục vòng + 3 hàng trong `OverviewCard`. Vẫn cho tự cao lên khi phóng chữ |
| P1 | Mỗi đồ chỉ xuất hiện một lần; đồ đã hết không chen lên đầu | Ưu tiên việc cần làm | F06, cần duyệt quy tắc sắp xếp |
| P1 | Dùng bố cục tên trước, badge và thông tin phụ sau | Tên đồ luôn phân biệt được | F05, `item_card.dart` |
| P2 | Chỉ theo dõi cuộn dọc cho FAB | Hành vi ổn định khi cuộn tiếp | F18, lọc `notification.metrics.axis` và thêm test |
| P2 | Căn hàng chip theo nội dung, cho cuộn tới sát mép màn và giữ vị trí cuộn ngang | Các trạng thái không nhảy | Chỉ một bên chịu trách nhiệm về lề. Cân nhắc `PageStorageKey` cho hàng chip |

### Proposed Visual Direction

- **Layout:** đầu trang gọn, tìm kiếm, tổng quan, bộ lọc, các nhóm đồ. Khi chữ lớn, 3 ô trạng thái xếp dọc.
- **Colors:** nền trắng/neutral; màu trạng thái chỉ nằm ở icon, chữ và nền nhỏ. Mục chọn có thêm dấu chọn.
- **Typography:** lời chào 24/32, kết luận 16/24 đậm, tên đồ 16/24 đậm, badge 12/16.
- **Components:** 3 ô trạng thái, chip có nút xóa khi lọc, `ItemCard` mới. Không cần thêm thẻ lồng thẻ.
- **Spacing:** lề 16; giữa các thẻ 8; trong nhóm 8–12; giữa các nhóm 20–24.
- **Icons:** Phosphor 20–24 dp và icon trạng thái cùng kiểu.
- **Interaction, motion:** giữ cú chạm, nhấn giữ và giữ vị trí cuộn. Thu FAB trong 150–200 ms.

### Before → After

**Current**

→ Thẻ tổng quan 429 dp, "44% còn hạn", ba đồ cần chú ý rồi lại danh sách gồm cả ba đồ đó. Ở 360 dp, màn đầu chưa có đồ nào.

**Recommended**

→ "7/9 còn bảo hành", ba ô lọc gọn, đồ cần chú ý thấy ngay ở màn đầu. Mỗi đồ hiện một lần, tên dễ đọc, đồ đã hết ở cuối.

### Implementation Scope

**Medium change.** Khả năng cần sửa `home_page.dart`, `home_overview.dart`, `home_filter_bar.dart`, `home_header.dart`, `item_card.dart`, `drift_item_repository.dart`, ARB, test và golden.

---

## Thêm đồ nhanh (Quick Add)

### Current UX Assessment

Đây là điểm bắt đầu của J1. Người dùng thấy ngay quét hóa đơn là hành động chính; quét mã, nhập tay và chọn tệp là phụ. Phần nhìn ở chữ thường: **KEEP — No meaningful change recommended.** Cần sửa vùng phủ và khả năng phóng chữ.

### What Works Well

- Cấp độ các lựa chọn rõ, giải thích ngắn, số lượt còn lại dễ thấy.
- Có nút Đóng, tay kéo và chặn bấm hai lần liên tiếp.
- Nếu bộ đếm lượt lỗi, app vẫn cho quét thay vì chặn người dùng.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Accessibility | Tràn 66 px ở 360 dp với chữ 200%, mất lối chọn tệp (F10) | Không dùng được một chức năng |
| P1 | Modal | Thanh điều hướng vẫn bấm được (F07) | Trạng thái dễ gây nhầm |
| P2 | Consistency | Chọn ảnh/PDF mở thêm một sheet không có tay kéo hay tiêu đề (F21) | Không rõ đang ở lớp nào |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Cho cuộn và xếp dọc các ô từ chữ 130% | Mọi lựa chọn luôn có thể dùng | F10, `quick_add_sheet.dart` |
| P1 | Dùng hàm mở sheet chung ở root navigator | Phủ đúng toàn màn | F07, vẫn kiểm tra kết quả `await` và cách đóng hai sheet |
| P2 | Đưa Ảnh và PDF thành hai lựa chọn trong sheet chính | Không phải chồng sheet, ít thao tác hơn | Dùng lại `_pick(PickSource...)`, giữ cách kiểm tra lượt quét hiện tại |

### Proposed Visual Direction

- **Layout, spacing:** giữ ô quét lớn; hai ô phụ khi đủ chỗ, một cột khi chữ lớn; khoảng cách 12–16.
- **Colors, typography, icons:** giữ teal, tiêu đề 22/28, icon Phosphor 24. Mỗi ô phải xuống dòng được.
- **Components:** giữ Material và InkWell; nhãn lượt nằm dưới mô tả khi phóng chữ.
- **Interaction, motion:** vuốt để đóng hoặc bấm Đóng; dùng chuyển động sheet mặc định và tôn trọng reduce motion.

### Before → After

**Current**

→ Hình thức rõ ở chữ 100%, nhưng không che thanh điều hướng và bị tràn ở 200%.

**Recommended**

→ Giữ hình thức, phủ toàn màn, cuộn được và thấy đủ mọi lựa chọn ở mọi cỡ chữ.

### Implementation Scope

**Small change.** Khả năng cần sửa `quick_add_sheet.dart`, hàm mở sheet chung và test. Nếu gộp Ảnh/PDF, cần cập nhật ARB.

---

## Kiểm tra thông tin hóa đơn

### Current UX Assessment

Mục tiêu là xác nhận nhanh thông tin OCR, đặt tên, hạn bảo hành rồi lưu. Có ảnh để đối chiếu và nhãn báo nguồn dữ liệu, nhưng thứ tự ô đẩy tên bắt buộc xuống gần cuối. Nút Lưu nổi bật nhưng có thể không phản hồi; Back có thể làm mất công đã quét.

### What Works Well

- Có ảnh để phóng to, đếm số thông tin đã tìm và cho chọn giá trị khi OCR khác dữ liệu hiện tại.
- Có skeleton khi đang đọc, có lối chụp lại hoặc nhập tay khi đọc thất bại.
- Giá trị OCR sửa được trực tiếp; hành động phụ "Thêm chi tiết" có ý nghĩa.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P0 | Interaction | Lưu thất bại có thể không hiện gì (F02) | Tưởng nút Lưu hỏng |
| P0 | Data safety | Back mất kết quả sau khi trừ lượt, không hỏi (F03) | Mất công và lượt quét |
| P2 | Hierarchy | Tên bắt buộc nằm ở ô thứ 8 (F25) | Trái trọng tâm J1 |
| P2 | Visual | Thanh Lưu lồng hai lớp và ô nhập gạch chân trên nền màu (F19, F24) | Khác form đồ, nhiều lớp |
| P2 | Accessibility | Nhãn OCR nhỏ. Chữ trên ảnh mờ khi đang đọc chưa có lớp nền bảo vệ **[Code]** | Khó đọc, tùy theo ảnh |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P0 | Hiện, cuộn và focus ô lỗi đầu tiên | Biết cần sửa gì ngay | F02, gắn key và focus cho mọi ô bắt buộc |
| P0 | Hỏi trước khi bỏ ảnh, kết quả hoặc thay đổi | Không mất dữ liệu ngoài ý muốn | F03, `PopScope`; không đổi cách tính lượt |
| P2 | Thứ tự mới: ảnh → Tên → ngày mua/hạn → giá → chi tiết khác | Thông tin cần để lưu đứng trước | F25. Giữ cùng controller và hàm lưu. Đưa số tháng chọn sẵn 6, 12, 24, 36 và ô nhập tay cho khớp form đồ |
| P2 | Dùng ô nhập chung, nhãn "Từ hóa đơn" gọn và thanh Lưu cố định | Dễ đọc lướt và nhất quán | F19, F24 |
| P2 | Đặt lớp nền bán trong suốt phía sau chữ "Đang đọc…" | Dễ đọc trên mọi ảnh | `_ReceiptImage`, kiểm tra contrast trên cả ảnh sáng và tối |

### Proposed Visual Direction

- **Layout:** ảnh cao khoảng 140–160 dp; nhóm "Cần xác nhận" ở trên; nhóm chi tiết thu gọn ở dưới.
- **Colors:** nền màu nhẹ cho nhãn nguồn, không phủ cả ô; lỗi dùng viền và chữ đỏ.
- **Typography:** nhãn 14/20, nội dung 16/24, nhãn nguồn từ 12 sp trở lên.
- **Components:** `LabeledField`, chip tháng, thanh Lưu cố định.
- **Spacing, icons:** 4–8 trong một ô, 12–16 giữa các ô, 24 giữa các nhóm. Icon OCR 16 dp chỉ là phần phụ của chữ.
- **Interaction, motion:** focus rõ, không tự cuộn khi đang gõ. Rung chỉ khi lưu thành công.

### Before → After

**Current**

→ Ảnh, 7 nhóm thông tin, rồi mới tới Tên. Lưu lỗi ngoài màn hình thì không thấy gì; Back mất dữ liệu ngay.

**Recommended**

→ Tên và hạn bảo hành ở trên. Lưu lỗi đưa thẳng tới ô cần sửa. Trước khi bỏ kết quả, app luôn hỏi.

### Implementation Scope

**Small change** cho P0, **Medium change** nếu sắp xếp lại cả form. Khả năng cần sửa `scan_review_page.dart`, `item_form_controller.dart` hoặc khu vực lưu nháp nếu test cho thấy cần, `form_widgets.dart`, ARB và test.

---

## Quét mã

### Current UX Assessment

**[Code]** Mục tiêu là đưa mã vào khung và mở đồ đã có hoặc tạo đồ mới. Nút phụ "Nhập mã thủ công" hữu ích nhưng không tới được khi chưa có quyền camera. Vùng quét nhìn rõ, nhưng thiếu đèn pin.

### What Works Well

- Camera toàn màn, khung quét và hướng dẫn rõ.
- Xử lý từng mã một, rung khi nhận mã và có lựa chọn khi mã đã tồn tại.
- Quyền camera được giải thích trước khi xin.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Alternative | Không có camera thì không tới được ô nhập mã (F26) | Mất đường tra cứu thay thế |
| P2 | Readability | Chữ và nút trên camera không có lớp nền bảo vệ (F26) | Khó đọc khi nền sáng |
| P2 | Interaction | Không có đèn pin như thiết kế (F26) | Khó quét khi thiếu sáng |
| P2 | Consistency | Sheet mã trùng thiếu tay kéo và cách đóng thống nhất (F21) | Modal không nhất quán |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Cho chọn "Nhập mã thủ công" trước khi xin quyền camera | Luôn có cách thay thế | Tách việc xin camera khỏi phần nhập mã. Vẫn dùng `handleCode` |
| P2 | Thêm lớp nền tối sau tiêu đề và hướng dẫn | Giữ contrast trên mọi hình ảnh | Đo bằng hình sáng và tối |
| P2 | Thêm nút đèn pin có trạng thái bật/tắt | Dễ quét hơn khi thiếu sáng | Dùng khả năng của `mobile_scanner` đang có, ẩn hoặc khóa khi thiết bị không hỗ trợ |

### Proposed Visual Direction

- **Layout, spacing:** camera tràn màn, khung ở giữa, điều khiển trong vùng an toàn. Nút lớn ít nhất 48 dp.
- **Colors, typography:** lớp nền tối, chữ trắng 16/24, khung teal.
- **Components, icons:** AppBar trong suốt có lớp nền, nút đèn pin Phosphor, nút nhập mã.
- **Interaction, motion:** rung một lần khi nhận mã. Không chạy vạch quét liên tục.

### Before → After

**Current**

→ Phải có quyền camera mới nhập được mã. Không có đèn pin.

**Recommended**

→ Quét hoặc nhập tay là hai cách ngang nhau. Chữ dễ đọc và có đèn pin khi máy hỗ trợ.

### Implementation Scope

**Small to medium change.** Khả năng cần sửa `code_scan_page.dart`, `code_camera.dart`, `mobile_camera_view.dart`, `code_flow.dart`, ARB và test.

---

## Form đồ (thêm và sửa)

### Current UX Assessment

Mục tiêu là lưu thông tin cần thiết mà không bắt điền mọi ô. Form chia nhóm rõ, chi tiết ít dùng được thu gọn và nút Lưu luôn dễ bấm. Phần nhìn chính nên giữ. Cần sửa lỗi Lưu không phản hồi và khả năng đọc khi chữ lớn.

### What Works Well

- Chỉ bắt buộc nhập tên, tự xem trước ngày hết hạn và có lối nhập nhanh số tháng.
- Giữ nháp, hỏi khi bỏ thay đổi và chặn bấm Lưu nhiều lần.
- Ô nhập có nhãn nhìn thấy được; lỗi hiện gần ô kèm icon và chữ.
- Giới hạn Free được báo trước khi người dùng điền form.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P0 | Interaction | Lưu lỗi khi ô đã bị hủy thì không có phản hồi (F02) | Kẹt ở cuối form |
| P1 | Accessibility | Nút thêm tệp không có hành động chạm. Nút Đóng cũng thiếu khi bật Comfort View, theo code dùng chung (F09) | Khó dùng bằng công nghệ hỗ trợ |
| P2 | Typography | Nhiều nhãn chỉ 12 sp, có kiểu nhãn khác nhau trong cùng form (F34) | Khó đọc lướt |
| P2 | Layout | Danh mục và Phòng vẫn chia đôi ở chữ lớn, chỉ còn "Chư…" | Không biết mục đã chọn |
| P2 | Visual | Nền xám ở ô nhập gần giống trạng thái bị khóa (F19) | Trông nặng và kém rõ ràng |
| P2 | Feedback | Lưu xong không có thông báo (F32) | Khó biết thao tác đã thành công |
| P3 | Content | "Phòng" trống nhưng ghi "Chưa phân loại" (F37) | Sai ngữ cảnh |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P0 | Giữ mọi ô trong cây, cuộn và focus ô lỗi | Không có lỗi ẩn | F02, `item_form_page.dart` |
| P1 | Sửa hành động chạm của ô thêm tệp | Dùng được qua cây trợ năng | F09 |
| P2 | Xếp Danh mục và Phòng thành hai hàng từ chữ 130%; nhãn 14/20 | Thấy đủ nội dung | Dựa vào `textScaler` và chiều rộng thực tế |
| P2 | Dùng nền trắng cho ô ở light, giữ viền có contrast đạt 3:1 | Nhìn ra ô nhập ngay | Đổi `boxDecoration` tập trung. Trên nền trắng, viền `#6B7F7C` đạt 4,24:1 |
| P2 | Báo đã lưu và cho xem đồ | Xác nhận rõ kết quả | F32. Chỉ hiện sau khi lưu và gắn tệp xong, gộp cảnh báo tệp lỗi nếu có |

### Proposed Visual Direction

- **Layout:** giữ các thẻ Mua hàng, Bảo hành, Nhắc hạn và các nhóm thu gọn.
- **Colors:** ô sáng trên nền sáng; ô dùng `surfaceContainer` trên nền tối; primary cho focus.
- **Typography:** tiêu đề nhóm 16/24 đậm, nhãn 14/20, giá trị 16/24.
- **Components, spacing:** ô 56 dp, bo 12; giữa các ô 12–16; giữa các nhóm 20–24; thanh Lưu cố định.
- **Icons:** Phosphor 20–24, không thêm icon trang trí.
- **Interaction, motion:** focus ô lỗi; mở nhóm trong 220 ms, tối đa 100 ms khi reduce motion.

### Before → After

**Current**

→ Form tốt, nhưng bấm Lưu từ cuối màn có thể không có phản hồi. Chữ lớn làm mất tên danh mục.

**Recommended**

→ Giữ cấu trúc. Lỗi được cuộn và focus, mọi lựa chọn đọc được, lưu xong có xác nhận.

### Implementation Scope

**Small change** cho F02 và F09; **Medium change** cho phần hình thức. Khả năng cần sửa `item_form_page.dart`, `attachment_strip.dart`, `form_widgets.dart`, ARB và golden.

---

## Chi tiết đồ

### Current UX Assessment

Mục tiêu là biết còn bảo hành bao lâu và lấy được hóa đơn, serial hoặc cách liên hệ. `WarrantyMeter` trả lời tốt câu hỏi đầu tiên. Nút mở hóa đơn rõ khi có tệp. Ảnh giữ chỗ lớn và thiếu tên khi cuộn làm giảm hiệu quả; chữ lớn làm bố cục lệch.

### What Works Well

- Trạng thái, số ngày và ngày hết hạn nằm cùng một nhóm, có icon và chữ.
- Serial được che, có nút Hiện và Sao chép; xóa tách khỏi các thao tác khác.
- Tệp có loại và ảnh xem trước. Hỗ trợ hãng chỉ hiện khi có dữ liệu cần thiết.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Navigation | Nhắc hạn mở bằng `go`, Back không về đây (F08) | Mất ngữ cảnh |
| P1 | Accessibility | Nút Sửa trong Comfort View và ô tệp không có hành động chạm (F09) | Khó dùng công nghệ hỗ trợ |
| P1 | Text scaling | Các hàng bị lệch, serial bị ngắt (F13) | Khó đọc và đối chiếu |
| P2 | Hierarchy | Khi cuộn, AppBar không còn tên đồ và bị ám xanh (F17) | Mất ngữ cảnh |
| P2 | States | Không tìm thấy đồ chỉ hiện chữ (F22) | Không có hành động tiếp theo |
| P3 | Layout | Ảnh giữ chỗ cao 140 dp chỉ là trang trí; một nút nhanh chỉ chiếm nửa hàng (F39) | Tốn chỗ, nhìn lệch |
| P3 | Interaction | Có nút + và ô Thêm tệp cùng lúc khi chưa có tệp | Trùng hành động |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Mở nhắc hạn thành màn con, Back về đồ này | Người dùng không mất chỗ đang xem | F08 |
| P1 | Kéo đầy các hàng và sửa semantics của mọi nút | Đọc và thao tác được ở mọi cỡ chữ | F09, F13 |
| P2 | Hiện tên trong AppBar sau khi tiêu đề ra ngoài màn; bỏ ám xanh | Luôn biết đang xem đồ nào | F17. Dùng theo dõi cuộn đơn giản, chưa cần chuyển toàn màn sang sliver |
| P2 | Đưa hạn bảo hành và nút mở hóa đơn/gọi hỗ trợ lên trước bảng thông tin | Đúng thứ tự J2 và J4 | Giữ trình tự hiện có, rút ngắn ảnh giữ chỗ để phần này lên cao hơn |
| P3 | Nếu không có ảnh, dùng hàng Thêm ảnh khoảng 72–88 dp hoặc ẩn ảnh; nút nhanh duy nhất rộng hết hàng | Ít khoảng trống hơn, thao tác rõ hơn | F39. Nếu ẩn ảnh, kiểm tra lại hiệu ứng Hero |

### Proposed Visual Direction

- **Layout:** tên và thông tin chính, bảo hành, nút nhanh, thông tin mua, tệp, nhắc/hỗ trợ, ghi chú.
- **Colors, typography:** màu trạng thái chỉ ở thẻ hạn và icon; tên 22/28, số ngày 20/28, bảng 14–16.
- **Components:** giữ `WarrantyMeter`, `DetailInfoCard` và lưới tệp.
- **Spacing:** giữa các nhóm lớn 24, trong nhóm 12–16.
- **Icons, interaction:** icon Phosphor 20–24. Ảnh thật chạm để mở trình xem.
- **Motion:** giữ Hero khi có ảnh; tắt theo reduce motion.

### Before → After

**Current**

→ Ảnh giữ chỗ 140 dp, tiêu đề, hạn, bảng thông tin. Cuộn xuống thì không còn tên và AppBar bị ám xanh.

**Recommended**

→ Ảnh gọn hơn, hạn và nút lấy hóa đơn lên cao, AppBar giữ tên khi cuộn. Back và bố cục chữ lớn ổn định.

### Implementation Scope

**Medium change.** Khả năng cần sửa `item_detail_page.dart`, `item_detail_widgets.dart`, `item_serial_row.dart`, `router.dart`, `app_theme.dart`, test và golden.

---

## Trình xem ảnh và PDF

### Current UX Assessment

Mục tiêu là đọc hoặc chia sẻ giấy tờ. Nền tối giúp tập trung, Chia sẻ là hành động chính trong ngữ cảnh đến trung tâm bảo hành. Giao diện ảnh trên máy ổn. Phần PDF và chữ 200% mới chỉ xem code. **Thiết kế nền tối: KEEP — No meaningful change recommended.**

### What Works Well

- Phóng ảnh mà không xung đột với vuốt đổi tệp: app tắt vuốt khi đang phóng (theo code).
- PDF có vị trí trang, giới hạn bộ nhớ và cách tải dần (theo code).
- Có ghi chú bảo mật, xóa có Hoàn tác, màu không phụ thuộc theme.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Error state | Lỗi tải chỉ hiện chữ, không có nút Thử lại (F22) **[Code]** | Phải thoát để thử lại |
| P2 | Text scaling | Ba nút có chữ nằm cùng hàng và tiêu đề hai dòng nằm trong AppBar mặc định **[Code]** | Có nguy cơ tràn, cần thử ở 200% |
| P3 | Content | Tên tệp hệ thống như "37.png" là tiêu đề chính (F40) | Khó nhận biết giấy tờ |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Thêm cách thử lại hoặc quay lại phù hợp từng lỗi | Có đường xử lý ngay tại màn | Dùng lại `EmptyState` với màu riêng hoặc nội dung tương đương hợp `ViewerColors` |
| P2 | Thử AppBar và thanh nút ở 360 dp, chữ 200%; nếu tràn thì cho xuống hàng | Không mất Chia sẻ hoặc Xóa | `Wrap` và chiều cao AppBar theo nội dung |
| P3 | Đặt loại tệp làm tiêu đề, tên tệp làm dòng phụ | Nhận ra giấy tờ nhanh hơn | Dùng `attachmentKindLabel` hiện có |

### Proposed Visual Direction

- **Layout, colors:** giữ nền `#0B0F14`, thanh `#131A22`; nội dung là trọng tâm.
- **Typography, components:** tiêu đề là loại tệp, dòng phụ là tên và vị trí. Ba nút dưới vẫn có nhãn.
- **Spacing, icons:** target ít nhất 48 dp, khoảng cách ít nhất 8, icon Phosphor 20–24.
- **Interaction, motion:** giữ thao tác phóng và vuốt; không thêm animation.

### Before → After

**Current**

→ Trình xem rõ, nhưng tên tệp kỹ thuật nổi bật hơn loại giấy tờ. Lỗi ít cách xử lý.

**Recommended**

→ Giữ nền tối, tiêu đề cho biết "Hóa đơn" hoặc "Phiếu bảo hành". Lỗi có đường thử lại hoặc quay lại.

### Implementation Scope

**Small change.** Khả năng cần sửa `attachment_viewer_page.dart`, `attachment_pages.dart`, test.

---

## Nhắc hạn

### Current UX Assessment

Mục tiêu là biết việc cần làm và xử lý nhanh. Ba nhóm trạng thái và hai nút trên thẻ dễ hiểu. Tuy nhiên tiêu đề nói sai số ngày, hành động chính lặp trên mọi thẻ và bộ lọc theo đồ có thể che việc cần xử lý.

### What Works Well

- Chia theo hôm nay, tuần, tháng; gộp các mốc của cùng một đồ và có số lượng.
- Vuốt được nhưng luôn có nút thay thế; giải thích rõ khi thông báo đang tắt.
- Có Hoàn tác và thông báo cho trình đọc màn hình.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P0 | Information | Sai số ngày, thiếu ngày sẽ nhắc, giờ nằm cạnh ngày hết hạn (F01) | Có thể xử lý sai thời điểm |
| P1 | Navigation | Back và bộ lọc theo đồ không dễ đoán (F08) | Nhắc cần xử lý bị ẩn |
| P2 | Interaction | Xác nhận trước, rồi vẫn có Hoàn tác (F23) | Thừa bước |
| P2 | Visual | Mỗi thẻ có một nút teal đặc | Danh sách dài có nhiều hành động chính cùng lúc |
| P2 | Error | Lỗi tải chỉ là chữ, không có nút Thử lại (F22) **[Code]** | Không tự xử lý được |
| P3 | Content, layout | Trạng thái trống nói "30 ngày tới" chưa chắc khớp dữ liệu; tiêu đề tab thấp hơn (F38, F41) | Chưa nhất quán |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P0 | Tên đồ → số ngày còn lại/hạn → ngày nhắc tiếp theo | Mỗi dòng trả lời một câu hỏi | F01, `reminder_board.dart` và `reminder_card.dart` |
| P1 | Tách "Nhắc của đồ này" khỏi trạng thái của tab chính | Badge và danh sách khớp nhau, Back đúng chỗ | F08 |
| P2 | Nút "Đã xong" dạng tonal, "Hoãn" dạng viền; đều ít nhất 48 dp | Vẫn rõ hành động mà danh sách nhẹ hơn | Dùng kiểu nút chung; giữ nút chính đặc cho màn chỉ có một việc |
| P2 | Bỏ bước xác nhận cho thao tác có thể Hoàn tác, trừ khi muốn giữ cho vuốt | Nhanh hơn mà vẫn an toàn | F23, **cần duyệt** vì đây là quyết định ở `2ea4556` |
| P2 | Dùng `ErrorState` khi tải lỗi | Người dùng thử lại ngay tại chỗ | Làm mới `scheduledRemindersProvider` |

### Proposed Visual Direction

- **Layout:** tiêu đề, nhóm trạng thái, cảnh báo thông báo nếu cần, rồi danh sách. Ở chữ lớn, nhóm trạng thái có thể cuộn ngang hoặc xếp dọc để tránh tràn.
- **Colors:** màu trạng thái dựa trên số ngày thật. Tên đồ vẫn dùng `onSurface`.
- **Typography:** tên 16/24 đậm, hạn 14–16, ngày nhắc 14/20. Luôn có năm khi ngày thuộc năm khác.
- **Components, icons:** `ReminderCard`, nút 48 dp, icon 20 dp.
- **Spacing:** thẻ cách nhau 8, trong thẻ 12–16, nhóm cách nhau 16–24.
- **Interaction, motion:** giữ vuốt và nút. Chỉ rung khi thao tác thành công. Không để thẻ biến mất mà không có phản hồi.

### Before → After

**Current**

→ "Tivi hết hạn sau 7 ngày", trong khi thực tế còn 20 ngày. Không biết khi nào app sẽ nhắc.

**Recommended**

→ "Tivi · Còn 20 ngày · Hết hạn 20/12/2026 · Nhắc 13/12/2026, 09:00". Màu đúng với 20 ngày.

### Implementation Scope

**Small change** cho P0; **Medium change** cho F08 và F23. Khả năng cần sửa `reminder_board.dart`, `reminder_card.dart`, `reminders_page.dart`, `router.dart`, `item_detail_page.dart`, ARB và test.

---

## Form nhắc tùy chỉnh (thêm và sửa)

### Current UX Assessment

Mục tiêu là chọn đồ, việc, ngày, giờ và kiểu lặp. Form ngắn và nút Lưu dễ thấy ở chữ thường. Tuy nhiên thoát ra là mất dữ liệu, và các ô khác kiểu nhau làm màn rời rạc.

### What Works Well

- Các trường tối thiểu, lỗi hiện gần ô sau khi Lưu.
- Có giờ mặc định theo cài đặt, số ngày lặp chỉ hiện khi cần.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Data safety | Back không hỏi khi đã sửa (F12) | Mất phần đã nhập |
| P2 | Consistency | Trộn ô viền, ô gạch chân và hàng chữ; nút Lưu không cố định (F19, F20) | Khó nhận biết cách nhập |
| P2 | Prevention | Cho chọn ngày quá khứ rồi mới báo lỗi **[Code]** | Phải sửa lại |
| P2 | Feedback | Lưu thành công chỉ đóng màn **[Code]** (F32) | Khó biết kết quả |
| P3 | Content | "Mỗi n ngày" giống câu kỹ thuật (F37) | Thiếu tự nhiên |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Hỏi trước khi bỏ thay đổi; focus ô lỗi đầu tiên | Không mất dữ liệu, sửa nhanh | F12, áp dụng cho cả thêm và sửa |
| P2 | Dùng ô chung cho đồ, tiêu đề, ngày, giờ; nút Lưu cố định 56 dp | Cùng cách dùng với form đồ | Thêm ô giờ có nhãn bên ngoài, tái sử dụng `LabeledField` và `PrimaryBar` |
| P2 | Với nhắc mới, không cho chọn trước hôm nay | Ngăn lỗi ngay từ đầu | Thêm `firstDate` cho `DateField`. Khi sửa nhắc cũ, vẫn phải mở được ngày cũ |
| P2 | Hiện thông báo đã lưu và ngày nhắc | Người dùng kiểm tra lại được | Chỉ hiện khi lưu thật sự thành công |

### Proposed Visual Direction

- **Layout:** một cột; nhóm "Việc cần nhắc", rồi nhóm "Thời gian"; Lưu cố định phía dưới.
- **Colors, typography:** ô, nhãn và lỗi giống form đồ.
- **Components, spacing:** ô ít nhất 56 dp, cách nhau 12–16; chọn lặp bằng `SegmentedButton`.
- **Icons, interaction:** icon lịch và giờ, vùng chạm là cả ô. Lỗi có thông báo và được focus.
- **Motion:** ô nhập số ngày mở ra trong 180–220 ms và tôn trọng reduce motion.

### Before → After

**Current**

→ Ba kiểu ô, Lưu nằm trong nội dung và Back mất dữ liệu ngay.

**Recommended**

→ Một kiểu ô, Lưu luôn dễ bấm. Back chỉ hỏi khi có thay đổi.

### Implementation Scope

**Small to medium change.** Khả năng cần sửa `reminder_form_page.dart`, `form_widgets.dart`, ARB và test.

---

## Báo cáo

### Current UX Assessment

Mục tiêu là hiểu giá trị, số đồ còn bảo hành và các đồ sắp hết hạn; hành động chính là xuất PDF. Giá trị lớn, hai biểu đồ và nút cam có thứ bậc rõ. Cần khớp số với Home và sửa phần khóa Premium.

### What Works Well

- Giá trị tách theo tiền tệ, không quy đổi sai.
- Biểu đồ cột có số trực tiếp và bảng thay thế. Số thẳng cột khi thay đổi.
- Nút PDF và nhãn PRO nhìn rõ.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Information | Số 7 đúng nghĩa hơn nhưng mâu thuẫn với 44% ở Home (F04) | Mất tin cậy |
| P2 | Visual | Chữ Premium đè lên phần làm mờ (F27) | Khó đọc, nhất là chữ lớn |
| P2 | Data | "12 tháng tới" gồm cả ngày đã qua trong tháng này (F28) | Nhãn không đúng |
| P2 | Text scaling | Ở 360 dp với chữ 200%, ký hiệu tiền rơi xuống dòng | Khó đọc, dù chưa mất nội dung |
| P3 | Empty | Màn chưa có dữ liệu nói về thêm đồ, chưa nói rõ lợi ích báo cáo **[Code] [Máy]** | Lời nhắc chưa hợp ngữ cảnh |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Thống nhất số đồ còn bảo hành với Home | Một số chỉ có một nghĩa | F04. Giữ phép đếm hiện có của Báo cáo |
| P2 | Tách chữ và nút Premium khỏi hình mẫu bị làm mờ | Đọc được ngay | F27. Không đưa dữ liệu thật của người dùng vào bản mẫu |
| P2 | Chọn rõ khoảng thời gian rồi sửa dữ liệu hoặc nhãn | Biểu đồ, bảng và chữ khớp nhau | F28, **cần duyệt** |
| P2 | Khi chật, xuống dòng giữa phần nhãn và giá trị, giữ số liền ký hiệu tiền | Số tiền dễ đọc | Có thể dùng bố cục riêng hoặc thu nhỏ có giới hạn, không cắt số |
| P3 | Khi trống, dùng "Chưa có dữ liệu báo cáo" và nói cần thêm đồ/giá | Trả lời đúng câu hỏi của màn | Đổi chuỗi và icon, giữ nút Thêm đồ |

### Proposed Visual Direction

- **Layout:** giá trị → còn bảo hành → theo phòng/danh mục → timeline → xuất PDF.
- **Colors:** thẻ giá trị teal nhạt, một màu cho biểu đồ cột, cam chỉ cho nút Premium.
- **Typography:** số tiền 36/44 khi đủ chỗ, số chính trong biểu đồ 12–14, chữ thường 14–16.
- **Components, spacing:** giữ thẻ và biểu đồ; bỏ chữ đè; lề 16, giữa thẻ 16, trong thẻ 16–20.
- **Icons:** Phosphor 20–24 khi cần. Không thêm hình trang trí.
- **Interaction, motion:** giữ nút chuyển Phòng/Danh mục và bảng. Dữ liệu hiện ngay, không cần animation khi vào màn.

### Before → After

**Current**

→ Báo cáo ghi 7 đồ còn bảo hành, Home ghi 44%. Chữ Premium đè lên biểu đồ, timeline gồm cả đồ đã hết trong tháng.

**Recommended**

→ Cả hai màn ghi 7/9 đồ. Chữ Premium có vùng riêng. Nhãn và khoảng thời gian trong biểu đồ khớp nhau.

### Implementation Scope

**Small change** cho UI; **Medium change** nếu sửa cách lọc thời gian. Khả năng cần sửa `reports_page.dart`, `home_overview.dart`, `drift_report_repository.dart`, ARB và test.

---

## Xuất báo cáo PDF

### Current UX Assessment

Mục tiêu là chọn phạm vi, kiểm tra bản xem trước và xuất. Đây là luồng tốt: người dùng thấy kết quả trước khi bị yêu cầu mua Premium. Cần làm gọn cách chọn và cho thử lại khi xem trước lỗi.

### What Works Well

- Có xem trước thật, che serial mặc định và có tùy chọn giấy tờ.
- Khi đang tạo có tiến trình và nút Hủy; sau khi mua, quay lại tiếp tục.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Consistency | Ô gạch chân, dropdown và nút 48 dp khác form chính (F19, F20) | Chưa nhất quán |
| P2 | Error | Bản xem trước lỗi chỉ hiện chữ (F22) **[Code]** | Phải đổi tùy chọn để thử lại |
| P2 | Completeness | Phạm vi trạng thái chỉ có Sắp hết và Đã hết **[Code]** | Không thể xuất riêng nhóm "Còn bảo hành" dù Home hỗ trợ |
| P3 | Hierarchy | PRO nằm trước chữ của nút dễ cạnh tranh với động từ chính | Nhãn chưa thật gọn |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Dùng ô chung và `PrimaryBar` cố định 56 dp | Dễ thao tác, giống các luồng có xem trước | `report_export_page.dart` |
| P2 | Thêm Thử lại trong vùng xem trước | Không mất các tùy chọn đã chọn | Cho controller chạy lại preview |
| P2 | Thêm trạng thái "Còn bảo hành" hoặc giải thích vì sao không có | Đúng kỳ vọng so với Home | Cần kiểm tra truy vấn báo cáo. Nếu có thay đổi nghiệp vụ thì phải duyệt trước |
| P3 | Viết "Xuất & chia sẻ", đặt PRO ở sau | Thấy hành động trước | Chỉ hiện badge cho Free |

### Proposed Visual Direction

- **Layout:** nhóm Phạm vi, Nội dung, Người sở hữu, rồi xem trước; thanh xuất ở dưới.
- **Colors, typography:** giữ neutral/teal; chữ phụ ít nhất 14 sp.
- **Components, spacing:** ô và switch dùng chung; mỗi nhóm cách nhau 24. Khung xem trước không quá nặng.
- **Icons:** icon chia sẻ 20 dp, badge nhỏ phía sau khi cần.
- **Interaction, motion:** giữ ảnh cũ mờ khi tạo bản xem trước mới; không làm màn nhảy. Có tiến trình khi xuất.

### Before → After

**Current**

→ Luồng xem trước tốt, nhưng dùng nhiều kiểu ô và không có nút thử lại khi bản xem trước lỗi.

**Recommended**

→ Giữ luồng và bản xem trước. Thống nhất ô, đặt nút cố định và cho thử lại ngay trong vùng xem trước.

### Implementation Scope

**Small to medium change.** Khả năng cần sửa `report_export_page.dart`, `report_export_controller.dart`, ARB và test.

---

## Premium (Paywall)

### Current UX Assessment

Mục tiêu là hiểu lợi ích, so sánh gói, mua hoặc khôi phục giao dịch. Nút đóng dễ thấy, không có bộ đếm gây áp lực. Vì chưa tải được gói giá trên emulator, đánh giá phần chọn gói dựa vào code và golden.

### What Works Well

- Lợi ích liên quan tới lý do mở paywall đứng đầu.
- Gói được chọn có màu, viền và dấu chọn; mức tiết kiệm dựa trên gói thật.
- Có thử lại, khôi phục giao dịch, điều khoản và quyền riêng tư.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Trust | Gói không có dùng thử thiếu thông tin tự gia hạn và hủy (F16) **[Code]** | Thiếu rõ ràng trước khi mua |
| P2 | Loading | Spinner đứng một mình, lúc thử vẫn còn sau 6 giây. Sau 30 giây thì có lỗi và nút Thử lại **[Máy]** | Không rõ đang chờ gì |
| P2 | Typography | Điều kiện dùng thử và giá dùng 12 sp (F34) **[Code]** | Điều khoản khó đọc |
| P2 | Text scaling | Vùng nút phía dưới không cuộn cùng nội dung **[Code]** | Có nguy cơ chật ở 200%, cần thử với gói thật |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Hiện thông tin tính phí và gia hạn cho **mọi** gói | Minh bạch trước khi mua | F16, ghi rõ giá và chu kỳ. Nút là "Mua gói năm", "Mua gói tháng" hoặc "Mua trọn đời" |
| P2 | Dùng chữ "Đang tải các gói…" và khung chờ cho thẻ giá | Biết phần nào đang tải, bố cục ít nhảy | Chỉ thay phần gói đang tải. Chỉ thêm timeout nếu xác nhận hành vi của RevenueCat và xử lý được kết quả đến muộn |
| P2 | Điều khoản 14/20; khi phóng chữ, cho toàn trang cuộn hoặc giới hạn chiều cao vùng dưới | Không mất nút quan trọng | Thử 360 dp, 200%, cả tiếng Việt và ngôn ngữ dài |

### Proposed Visual Direction

- **Layout:** nút đóng, lợi ích theo ngữ cảnh, gói, điều kiện, nút mua và liên kết phụ.
- **Colors:** cam chỉ cho nút mua và nhãn Premium; teal cho gói đang chọn.
- **Typography:** tiêu đề 24/32, giá 16/24 đậm, điều khoản 14/20.
- **Components, spacing:** thẻ gói bo 16; giữa các thẻ 12; nút 56 dp.
- **Icons:** icon khiên và dấu tích là trang trí cạnh chữ. Không thêm icon khóa.
- **Interaction, motion:** chọn gói có phản hồi ngay. Khi đang mua thì khóa nút, hiện chữ "Đang xử lý…" cho mọi người, không chỉ spinner.

### Before → After

**Current**

→ Giá có chu kỳ, nhưng gói không có dùng thử thiếu dòng gia hạn. Lúc tải chỉ có spinner.

**Recommended**

→ Mỗi gói ghi rõ số tiền, chu kỳ và gia hạn ngay trên nút mua. Tải gói có khung chờ và lỗi có thể thử lại.

### Implementation Scope

**Small to medium change.** Khả năng cần sửa `paywall_page.dart`, ARB, test và golden. Cần kiểm tra thêm với RevenueCat và Play Store.

---

## Cài đặt

### Current UX Assessment

Mục tiêu là tìm và đổi đúng cài đặt. Nhóm chức năng rõ, giá trị hiện tại dễ thấy và vùng nguy hiểm ở cuối. Đây là màn dài nhưng **cấu trúc chung: KEEP — No meaningful change recommended**. Nên sửa vị trí khôi phục giao dịch, nhãn PRO và semantics.

### What Works Well

- Hàng cao ít nhất 56 dp, giá trị xuống hàng khi thiếu chỗ, nhóm có tiêu đề.
- Comfort View có xem trước. Màu động giữ nguyên màu trạng thái.
- Xóa toàn bộ phải nhập từ xác nhận và giải thích rõ dữ liệu nào còn lại.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Accessibility | Hàng không có vai trò nút, trạng thái bị tắt gắn nhầm vào tiêu đề (F09) | Công nghệ hỗ trợ đọc sai |
| P1 | Modal | Các sheet trong Cài đặt dùng cùng cách gọi chưa phủ thanh điều hướng (F07) **[Code]** | Có thể đổi tab khi sheet mở |
| P2 | Information | Khôi phục giao dịch nằm cạnh khôi phục dữ liệu (F29) | Dễ chọn nhầm |
| P2 | Premium | Khóa ứng dụng không có nhãn PRO như Xuất CSV (F30) | Kỳ vọng không nhất quán |
| P2 | Text scaling | Thẻ Premium giữ bố cục ngang ở 200%, từ bị cắt giữa chừng **[Máy]** | Khó đọc |
| P2 | Wayfinding | Hàng thời gian tự khóa mờ nhưng không nói cần bật khóa trước **[Máy]** | Không rõ vì sao bị tắt |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Sửa vai trò, hành động và trạng thái của hàng | Đúng với thứ đang nhìn thấy | F09, `settings_group.dart`, `premium_section.dart` và test cây |
| P1 | Dùng cách mở sheet chung | Không lộ thanh điều hướng | F07 |
| P2 | Đưa khôi phục giao dịch vào Premium | Phân biệt gói đã mua với dữ liệu | F29, chuyển `SettingsRow` |
| P2 | Thêm nhãn PRO cho khóa khi dùng Free, và giải thích hàng tự khóa | Biết điều kiện trước khi bấm | `SettingsSwitchRow` cần thêm vị trí cho nhãn; hàng tự khóa thêm mô tả ngắn |
| P2 | Ở chữ lớn, đặt "Nâng cấp" dưới thông tin gói | Không cắt giữa từ | Dùng `textScaler` hoặc `Wrap` trong `PremiumSection` |

### Proposed Visual Direction

- **Layout:** giữ các nhóm, Premium trước và Vùng nguy hiểm cuối.
- **Colors, typography:** icon teal, nội dung trung tính, vùng nguy hiểm màu đỏ. Tiêu đề 16/24 và mô tả 14/20.
- **Components, spacing:** `SettingsRow` chung, đường kẻ mảnh hoặc chỉ dùng khoảng cách, thẻ bo 16.
- **Icons:** Phosphor 24; mũi tên cho điều hướng trong app, icon liên kết ngoài giữ như hiện tại.
- **Interaction, motion:** không thêm vuốt. Giữ phản hồi switch và ripple.

### Before → After

**Current**

→ Nhóm rõ ràng, nhưng hai nghĩa của "Khôi phục" nằm chung nhóm. Một số nút bị mô tả sai trong cây trợ năng.

**Recommended**

→ Giữ các nhóm. Mỗi loại khôi phục nằm đúng chỗ, nhãn PRO rõ ràng và mọi nút có hành động, vai trò, trạng thái đúng.

### Implementation Scope

**Small to medium change.** Khả năng cần sửa các tệp trong `settings/presentation/`, `security_section.dart`, ARB, test và golden.

---

## Danh mục & phòng

### Current UX Assessment

Mục tiêu là thêm, đổi tên, ẩn hoặc xóa. Hai tab dễ hiểu và FAB "Tạo mới" là hành động chính. Nút nổi che đúng menu của mục cuối, nên không hoàn toàn dùng được chức năng đó.

### What Works Well

- Danh sách gọn, icon nhận diện danh mục dễ, menu chứa thao tác phụ.
- Danh mục hệ thống không thể xóa. Hộp thoại xóa cho biết số đồ bị ảnh hưởng (theo code).

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Interaction | FAB che nút ⋮ của mục cuối (F11) | Khó sửa hoặc xóa mục mới |
| P2 | Accessibility | Mọi menu có cùng nhãn (F35) | Không biết đang thao tác với mục nào |
| P2 | Visual | Nút xóa dùng teal (F35) **[Code]** | Chưa báo đúng mức độ rủi ro |
| P2 | States | Ẩn hoặc xóa thất bại không có phản hồi **[Code]** | Không rõ dữ liệu có thay đổi không |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Thêm 96 dp phía dưới danh sách ở cả hai tab | Nút luôn bấm được | F11 |
| P2 | Đặt nhãn "Thao tác cho ‹tên›" | Phân biệt từng nút | `PopupMenuButton.tooltip`, thêm ARB có biến |
| P2 | Dùng nút xóa đỏ và báo khi thao tác lỗi | Đúng mức độ rủi ro, biết kết quả | Dùng `error/onError`; xử lý `Result` khi ẩn và xóa |

### Proposed Visual Direction

- **Layout, spacing:** danh sách một cột, lề 16; 96 dp dưới cùng.
- **Colors, typography:** teal cho FAB, đỏ chỉ cho Xóa; tên 16/24, trạng thái ẩn 14/20.
- **Components, icons:** giữ tab, hàng và icon Phosphor; target 48 dp, Comfort View 56 dp.
- **Interaction, motion:** menu nêu đúng tên mục; không thêm animation.

### Before → After

**Current**

→ Nút ⋮ của mục vừa thêm bị FAB che, chỉ hở 12 dp.

**Recommended**

→ Mục cuối cuộn lên trên FAB. Menu đọc tên mục và nút Xóa dùng màu đỏ.

### Implementation Scope

**Small change.** Khả năng cần sửa `classifier_management_page.dart`, `classifier_dialogs.dart`, ARB và test.

---

## Nhập CSV

### Current UX Assessment

Mục tiêu là chọn tệp, kiểm tra cách ghép cột rồi nhập. Đây là luồng rõ: có số dòng, tự nhận dạng, dữ liệu mẫu và nút chính cố định. **Phần ghép cột: KEEP — No meaningful change recommended.** Nên làm rõ bước chọn tệp và kết quả.

### What Works Well

- Mỗi cột có dữ liệu mẫu, cột thiếu được báo và nút chính ghi rõ số dòng.
- Có xem trước dữ liệu đã đọc, phần bố cục xếp dọc khi chữ lớn (theo code).
- Có báo trùng, lỗi và vượt giới hạn (theo code).

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Guidance | Bước chọn tệp trống và không có thông tin về định dạng hoặc tệp mẫu **[Máy]** | Khó bắt đầu |
| P2 | Result | Kết quả chỉ là một câu đặc, không có icon thành công hay "Xem đồ đã nhập" **[Code]** | Khó đọc nhanh |
| P2 | Sheet | Bảng lỗi dùng cách mở sheet chưa phủ thanh điều hướng (F07, F21) **[Code]** | Không nhất quán |
| P3 | Content | Tên trường có "Số sê-ri" khác "Số serial" (F37) **[Máy]** | Khó đối chiếu |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Nêu trường tên là bắt buộc và app sẽ xem trước, không ghi dữ liệu ngay | Yên tâm trước khi chọn tệp | Thêm chữ ngắn; chỉ thêm tải tệp mẫu nếu được duyệt |
| P2 | Tách kết quả thành Đã thêm, Trùng và Lỗi, mỗi dòng có icon và chữ; thêm "Xem đồ" | Kết quả dễ hiểu và có bước tiếp theo | Tái sử dụng dữ liệu hiện có, hành động về Home |
| P2 | Dùng sheet chung cho các dòng lỗi | Phủ đúng và dễ đóng | F07, F21 |

### Proposed Visual Direction

- **Layout:** giữ thẻ tệp, danh sách cột, xem trước và thanh nhập; kết quả ngắn theo thứ tự quan trọng.
- **Colors, typography:** teal cho nhận dạng, màu cảnh báo chỉ khi có vấn đề; tên cột 16/24, chữ phụ 14/20.
- **Components, spacing:** dùng thẻ bo 12 trong danh sách; các hàng cách nhau 8, các nhóm 24.
- **Icons:** icon tệp, tích, cảnh báo của Phosphor.
- **Interaction, motion:** chọn cột bằng dropdown, hiển thị tiến trình khi nhập; không thêm hiệu ứng ăn mừng.

### Before → After

**Current**

→ Chọn tệp đơn giản nhưng ít hướng dẫn. Kết quả gói trong một câu.

**Recommended**

→ Nói trước cột bắt buộc, giữ phần xem trước và tách rõ số đã thêm, trùng, lỗi.

### Implementation Scope

**Small change.** Khả năng cần sửa `csv_import_page.dart`, ARB và test.

---

## Xuất CSV

### Current UX Assessment

**[Code]** Mục tiêu là chọn dấu phân cách rồi chia sẻ tệp. Chỉ có một quyết định và một nút chính, nên cấu trúc đơn giản. **Cấu trúc: KEEP — No meaningful change recommended.**

### What Works Well

- Chọn dấu phân cách mặc định theo ngôn ngữ.
- Kiểm tra Premium cả trước khi mở và trước khi xuất.
- Khóa nút khi đang tạo tệp, có thông báo khi lỗi.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Feedback | Khi đang xuất, nút chỉ mờ đi, không có tiến trình hay chữ | Khó phân biệt đang chạy với bị khóa |
| P2 | Readability | Giải thích dùng 12 sp (F34) | Khó đọc |
| P2 | Consistency | Nút không theo kiểu thanh chính (F20) | Khác các màn tương tự |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Dùng `PrimaryBar` với trạng thái "Đang xuất…" và spinner | Luôn biết app đang chạy | Mở rộng `PrimaryBar` nếu cần chữ cạnh spinner |
| P2 | Ghi chú 14/20 và nói dấu nào hợp với Excel theo vùng | Chọn đúng nhanh hơn | Chỉ sửa chữ, không tự đoán ứng dụng trên máy |

### Proposed Visual Direction

- **Layout, spacing:** một cột, lề 16, thanh nút cuối màn.
- **Colors, typography:** teal cho nút, chữ giải thích 14/20.
- **Components, icons:** giữ `SegmentedButton`, icon tải lên hoặc chia sẻ 20 dp.
- **Interaction, motion:** chọn một lần chạm, tiến trình không chặn Back nếu việc xuất không thể hủy.

### Before → After

**Current**

→ Nút nằm trong nội dung và chỉ bị mờ khi đang xuất.

**Recommended**

→ Nút cố định, có "Đang xuất…" khi chạy. Phần giải thích dễ đọc.

### Implementation Scope

**Small change.** Khả năng cần sửa `csv_export_page.dart`, `form_widgets.dart`, ARB và test.

---

## Đã xóa gần đây

### Current UX Assessment

Trạng thái trống đã xem trên máy; danh sách đánh giá từ code. Mục tiêu là khôi phục trước khi quá 30 ngày. Nút Khôi phục gần đúng món đồ và có tên riêng cho trình đọc màn hình.

### What Works Well

- Nói rõ thời gian giữ 30 ngày và số ngày còn lại.
- Mỗi nút Khôi phục có nhãn đầy đủ cho trình đọc màn hình.
- Không cần hộp thoại vì khôi phục là thao tác an toàn.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Error | Lỗi tải chỉ là chữ (F22) **[Code]** | Không thể thử lại tại chỗ |
| P2 | Text scaling | Nút nằm ở cuối hàng, có thể chật với tên dài **[Code]** | Cần thử ở 200% |
| P3 | Content | Chữ "Đồ" viết hoa giữa câu (F37) **[Máy]** | Thiếu nhất quán |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Dùng `ErrorState` có nút Thử lại | Người dùng tự xử lý được | Làm mới `deletedItemsProvider` |
| P2 | Từ chữ 130%, đặt Khôi phục dưới thông tin đồ | Không làm hẹp tên | Đổi bố cục hàng theo `textScaler` và thử trước khi chọn ngưỡng cuối |
| P3 | Sửa thành "Chưa có đồ nào bị xóa" | Đúng giọng chung | ARB, rà các bản dịch |

### Proposed Visual Direction

- **Layout, spacing:** hàng thông tin ở trên, nút ở cuối hoặc bên dưới; lề 16.
- **Colors, typography:** số ngày dùng chữ, chỉ thêm màu khi thật sự sắp hết hạn; tên 16/24, phụ 14/20.
- **Components, icons:** giữ danh sách, icon thùng rác ở trạng thái trống.
- **Interaction, motion:** khôi phục ngay, SnackBar xác nhận; không cần animation riêng.

### Before → After

**Current**

→ Nội dung và nút cùng hàng. Lỗi tải chỉ có chữ.

**Recommended**

→ Hàng tự xếp dọc khi chữ lớn. Lỗi có nút Thử lại.

### Implementation Scope

**Small change.** Khả năng cần sửa `recently_deleted_page.dart`, ARB và test.

---

## Sao lưu

### Current UX Assessment

Mục tiêu là tạo bản sao lưu an toàn. Wizard nói rõ số bước, nội dung và rủi ro khi quên mật khẩu. Đây là mẫu tốt cho luồng nhiều bước. **Cấu trúc và thứ tự bước: KEEP — No meaningful change recommended.**

### What Works Well

- Có tiến trình, thông tin sao lưu gần nhất, giải thích mã hóa và nút cố định.
- Ô mật khẩu có hiện/ẩn, gợi ý cho trình quản lý mật khẩu và độ mạnh có chữ sau khi nhập.
- Có màn kết quả và chia sẻ; dừng giữa chừng phải xác nhận (theo code).

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Information | 10 đồ nhưng dung lượng là "~0 KB" (F36) **[Máy]** | Dễ tưởng không có dữ liệu |
| P2 | Validation | Tiếp tục bị khóa mà không nói hết điều kiện còn thiếu (F36) **[Máy]** | Khó biết phải làm gì |
| P2 | Hierarchy | Khi đang chạy, Hủy là nút đặc (F36) **[Code]** | Nhấn mạnh sai hành động |
| P2 | Visual | Cảnh báo lỗi có thể dùng cả mảng đỏ, vì thiếu `errorContainer` **[Code]** | Quá mạnh và khác kiểu cảnh báo |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Không hiện 0 KB khi dữ liệu đã có | Không làm người dùng nghi ngờ bản sao | F36. Cần kiểm tra hàm ước tính trước khi chọn chữ |
| P2 | Khi khóa Tiếp tục, hiện điều kiện chưa đạt ngay gần nút | Biết bước tiếp theo | Dùng trạng thái mật khẩu hiện có và vị trí `above` của `PrimaryBar` |
| P2 | Dùng nút viền cho Hủy khi đang chạy | Không khuyến khích dừng nhầm | Giữ hộp xác nhận. Có thể thêm kiểu nút cho `PrimaryBar` |
| P2 | Thêm cặp `errorContainer` và `onErrorContainer` | Thông báo lỗi nhẹ hơn, vẫn đạt contrast | Xem mục 8.1 |

### Proposed Visual Direction

- **Layout, components:** giữ 3 đoạn tiến trình, thẻ số liệu, cảnh báo và thanh nút.
- **Colors:** cảnh báo màu vàng, lỗi nền đỏ nhạt và chữ đỏ đậm, ghi chú teal nhạt.
- **Typography:** tiêu đề bước 22/28, nội dung 14–16, số liệu 24/32.
- **Spacing, icons:** giữa nhóm 16–24; icon 24, dấu tích lớn chỉ ở kết quả.
- **Interaction, motion:** Back quay lại bước trước. Khi ghi tệp, chỉ hiện tiến trình thật.

### Before → After

**Current**

→ Wizard rõ ràng, nhưng có "~0 KB", lý do nút bị khóa chưa rõ và Hủy có thể là nút chính.

**Recommended**

→ Giữ wizard. Dung lượng không gây hiểu nhầm, lý do nút bị khóa rõ ràng và nút Hủy nhẹ hơn.

### Implementation Scope

**Small change.** Khả năng cần sửa `backup_wizard_page.dart`, `backup_widgets.dart`, `form_widgets.dart`, `color_schemes.dart`, ARB và test.

---

## Khôi phục

### Current UX Assessment

Bước chọn tệp đã xem trên máy; các bước còn lại đánh giá từ code. Luồng xem trước trước khi áp dụng là đúng và an toàn. Tuy nhiên cách trình bày khác hẳn Sao lưu, không cho biết còn mấy bước. Khi lỗi lại chỉ có nút "Xong".

### What Works Well

- Có bước nhập mật khẩu và xem trước thay đổi trước khi áp dụng.
- Phân biệt sai mật khẩu, sai loại tệp, phiên bản mới hơn và tệp hỏng.
- Mặc định không ghi đè đồ đã có.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Recovery | Khôi phục lỗi chỉ có "Xong" (F15) **[Code]** | Phải tự bắt đầu lại |
| P2 | Progress | Không có tiến trình bước như Sao lưu **[Máy] [Code]** | Khó biết còn bao lâu |
| P2 | Consistency | Nút nằm trong nội dung, khác hình dạng và chiều cao nút của Sao lưu (F20) | Hai luồng rời rạc |
| P2 | Navigation | Back trong bước mật khẩu hoặc xem trước đóng cả màn **[Code]** | Phải chọn tệp và nhập lại mật khẩu |
| P2 | Readability | Xem trước gom nhiều số trong một tiêu đề **[Code]** | Khó đọc khi quyết định |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Đưa ra Thử lại, Chọn tệp khác hoặc hướng giải phóng bộ nhớ theo lỗi | Có cách tiếp tục rõ ràng | F15. Không chạy lại trước khi kiểm tra trạng thái của controller |
| P2 | Dùng `StepProgress`: Tệp → Mật khẩu → Kiểm tra → Khôi phục | Biết mình đang ở đâu | Ánh xạ `RestoreStage` và dùng `PrimaryBar` |
| P2 | Back về bước trước, trừ khi đang khôi phục | Không mất công đã làm | Thêm hành động quay lại trong controller. Dọn mật khẩu và tệp tạm đúng lúc |
| P2 | Tách xem trước thành Mới, Đã có và Tệp bị thiếu; ghi rõ dữ liệu nào sẽ đổi | Người dùng quyết định dễ hơn | Trình bày từ `preview`, không đổi quy tắc gộp |

### Proposed Visual Direction

- **Layout:** cùng khung với Sao lưu; tiến trình, tiêu đề bước, nội dung và thanh nút dưới.
- **Colors, typography:** cảnh báo và lỗi theo bảng mới; tiêu đề 22/28, số liệu 16/24.
- **Components, spacing:** `StepProgress`, thẻ tóm tắt, `PrimaryBar`; giữa nhóm 16–24.
- **Icons:** tệp, khóa, kiểm tra, hoàn tất theo Phosphor.
- **Interaction, motion:** quay lại từng bước. Không cho thoát khi đang ghi dữ liệu. Tiến trình dựa trên số liệu thật.

### Before → After

**Current**

→ Màn chọn tệp trống, không có số bước. Khi khôi phục lỗi, chỉ có "Xong".

**Recommended**

→ Luồng bốn bước cùng kiểu Sao lưu. Back về bước trước, lỗi luôn có cách xử lý tiếp.

### Implementation Scope

**Medium change.** Khả năng cần sửa `restore_wizard_page.dart`, `restore_wizard_controller.dart`, `backup_widgets.dart`, ARB và test. Không đổi định dạng hoặc quy tắc khôi phục.

---

## Hỗ trợ hãng

### Current UX Assessment

Mục tiêu là gọi hoặc mở kênh hỗ trợ đúng hãng. Nút Gọi nổi bật, có trang web, ngày xác minh và nguồn dữ liệu. **Cấu trúc: KEEP — No meaningful change recommended.**

### What Works Well

- Hành động hữu ích nhất ở đầu màn và đủ lớn.
- Có ngày xác minh và ngày cập nhật.
- Có trạng thái riêng cho thiếu quốc gia, không có dữ liệu và mất mạng (theo code).

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Accessibility | Nút Quốc gia trong Comfort View không có hành động chạm (F09) **[Máy]** | Khó đổi quốc gia bằng công nghệ hỗ trợ |
| P2 | Consistency | Nút gọi hình viên thuốc, khác nút chính bo 16 (F20) | Chưa thống nhất |
| P3 | Edge case | Đồ bị xóa hoặc không còn hãng thì màn chờ mãi (F43) **[Code]** | Đường cụt hiếm gặp |
| P3 | Layout | Nhãn Quốc gia sát mép phải trong Comfort View (F43) **[Máy]** | Trông bị cắt |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Sửa `AppIconButton` dùng chung | Sửa cùng lúc mọi màn liên quan | F09 |
| P2 | Dùng kiểu nút chính chung | Đồng bộ với màn khác | Sửa theme, không viết riêng ở màn này |
| P3 | Xử lý đồ hoặc hãng không còn, và thêm lề bên phải | Không đứng ở spinner | F43. Nếu không còn đồ, hiện thông báo và có nút quay lại |

### Proposed Visual Direction

- **Layout, spacing:** giữ cấu trúc; lề 16 cả hai bên.
- **Colors, typography:** Gọi là nút teal; thông tin nguồn ít nhất 14 sp và có màu phụ.
- **Components, icons:** nút 56 dp bo 16; thẻ web/email và icon Phosphor 24.
- **Interaction, motion:** gọi và mở web qua ứng dụng hệ thống; không cần motion riêng.

### Before → After

**Current**

→ Nội dung rõ, nhưng nút Quốc gia bị lỗi trợ năng trong Comfort View và nằm sát mép.

**Recommended**

→ Giữ nội dung, sửa nút và lề. Nếu không có dữ liệu thì nói rõ và có đường quay lại.

### Implementation Scope

**Small change.** Khả năng cần sửa `app_icon_button.dart`, `support_page.dart`, `app_theme.dart`, ARB và test.

---

## Khóa ứng dụng và lớp che riêng tư

### Current UX Assessment

**[Code], có golden.** Mục tiêu là che dữ liệu và mở khóa. Có một nút chính, lời giải thích và lớp che khi rời app. **KEEP — No meaningful change recommended.** Chưa kiểm tra trên thiết bị có sinh trắc học thật.

### What Works Well

- Tự gọi xác thực, có nút thử lại, cuộn khi chữ lớn và giới hạn 720 dp.
- Nội dung phía sau không vẽ khi đang khóa; semantics bị loại khi có lớp che.
- Nếu máy không còn khóa màn hình, có giải thích và lối tới cài đặt bảo mật.

### Problems Found

Không tìm thấy vấn đề riêng cần sửa trong phạm vi đã kiểm tra. Cần kiểm tra thêm:

- TalkBack sau khi mở khóa hoặc xác thực thất bại.
- Nội dung có lộ khi chuyển app trên thiết bị thật không. Đây là vấn đề bảo mật, không thể kết luận chỉ từ audit giao diện này.

### Recommended Improvements

Không đề xuất thay đổi giao diện. Chỉ cập nhật golden nếu kiểu nút chung thay đổi.

### Proposed Visual Direction

- **Layout, spacing:** giữ biểu tượng và nội dung ở giữa, nút dưới cùng, lề 24.
- **Colors, typography, icons:** giữ teal, tiêu đề 24/32, nội dung 16/24 và icon khiên/vân tay.
- **Components, interaction:** giữ nút 56 dp, hộp thoại hệ thống và thử lại thủ công.
- **Motion:** lớp che phải hiện ngay, không thêm hiệu ứng có thể làm lộ nội dung.

### Before → After

**Current**

→ Màn khóa rõ ràng với một nút và lớp che riêng tư.

**Recommended**

→ Giữ nguyên. Kiểm tra thêm trên thiết bị thật trước khi phát hành.

### Implementation Scope

**No UI change.** Không có tệp nào cần sửa dựa trên bằng chứng hiện tại.

---

## Chẩn đoán (màn ẩn)

### Current UX Assessment

**[Code]** Màn chỉ đọc, mở bằng 7 lần chạm vào phiên bản, phục vụ việc tìm lỗi. Dùng ít và đúng là thông tin phụ, không nên đưa ra điều hướng chính.

### What Works Well

- Thông tin ngắn, không hiện nội dung đồ hay giấy tờ.
- Màn ẩn không làm Cài đặt phức tạp hơn.

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P2 | Error | Lỗi đọc dữ liệu lại hiện chuỗi của "không có lỗi" (F22) | Người hỗ trợ có thể hiểu nhầm |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Dùng `ErrorState` có Thử lại | Không nhầm giữa "không có lỗi" và "không đọc được" | Làm mới `diagnosticsProvider` |

### Proposed Visual Direction

- **Layout, components:** giữ danh sách `ListTile`; thêm trạng thái lỗi chung.
- **Colors, typography, icons:** màu trung tính, icon cảnh báo khi không đọc được; giá trị 14–16 sp.
- **Spacing, interaction, motion:** giữ khoảng cách Material, màn chỉ đọc, không có motion riêng.

### Before → After

**Current**

→ Không đọc được dữ liệu vẫn hiện giống "không có lỗi".

**Recommended**

→ Hai trạng thái tách biệt, có nút Thử lại khi không đọc được.

### Implementation Scope

**Small change.** Khả năng cần sửa `diagnostics_page.dart` và test.

---

## Màn phục hồi dữ liệu và các modal nghiêm trọng

### Current UX Assessment

**[Code].** Khi dữ liệu không mở được, Home thay bằng màn giải thích và lựa chọn phù hợp. Nội dung tốt vì không đẩy người dùng vào thao tác phá hủy dữ liệu. **Luồng: KEEP — No meaningful change recommended.** Không tái hiện các lỗi này vì cần làm hỏng dữ liệu hoặc khóa.

### What Works Well

- Phân biệt lỗi tạm thời, migration, dữ liệu hỏng và mất khóa.
- Hộp thoại xóa toàn bộ bắt gõ từ xác nhận, nêu rõ dữ liệu nào mất và còn. Phần này đã xem trên máy.
- Không cho đóng ngoài ý muốn khi đang xử lý (theo code).

### Problems Found

| Priority | Area | Problem | Impact |
| --- | --- | --- | --- |
| P1 | Visual | Hộp thoại dark mode không tách khỏi nền (F14) **[Máy]**; cùng dùng theme hộp thoại | Cảnh báo quan trọng kém nổi bật |
| P2 | Semantics | Nút đỏ chỉ đổi nền, chưa đặt `onError` **[Code]** | Cặp màu có thể sai với màu động |

### Recommended Improvements

| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P1 | Dùng nền và viền hộp thoại chung ở dark | Cảnh báo quan trọng phải nổi bật | F14 |
| P2 | Dùng `error` với `onError` trong mọi nút phá hủy | Contrast không phụ thuộc primary động | Tạo kiểu nút phá hủy chung |

### Proposed Visual Direction

- **Layout, spacing:** giữ tiêu đề, hậu quả, phần dữ liệu còn lại và lựa chọn.
- **Colors, typography:** đỏ chỉ cho thao tác phá hủy, văn bản 16/24 không cắt.
- **Components, icons:** `AlertDialog`, icon cảnh báo khi thật sự cần.
- **Interaction, motion:** không tự chọn phương án phá hủy và không chạy animation có thể gây hiểu lầm về tiến trình.

### Before → After

**Current**

→ Nội dung an toàn, nhưng hộp thoại dark mode bị chìm. Nút đỏ chưa dùng đủ cặp màu.

**Recommended**

→ Giữ nội dung và các bước an toàn. Hộp thoại nổi lên rõ ràng và nút đỏ có contrast đúng.

### Implementation Scope

**Small change.** Khả năng cần sửa `app_theme.dart`, `color_schemes.dart`, `danger_zone.dart`, `key_reset_dialog.dart`, test và golden. Không thay đổi logic phục hồi.

---

## 8. Global Design System Recommendation

### 8.1. Color System

Giữ teal, cam và màu trạng thái. Chỉ **bổ sung token còn thiếu** và phân vai trò rõ hơn. Không cần thay palette.

| Vai trò | Light | Dark | Ghi chú |
|---|---|---|---|
| Primary / On primary | `#0F766E` / `#FFFFFF` (5,47:1) | `#5EEAD4` / `#042F2E` | Giữ |
| Primary container / On | `#E3F4F1` / `#0B4F4A` | `#14352F` / `#B5F3EA` | Giữ, dùng cho mục chọn và ghi chú |
| Secondary / On | `#C2410C` / `#FFFFFF` (5,18:1) | `#FDBA74` / `#2B1404` (10,34:1) | Giữ, chỉ cho Premium |
| Background, surface | `#F6FAF9` | `#0B1514` | Giữ |
| Card: `surfaceContainerLowest` | `#FFFFFF` | `#13201F` | Giữ |
| Low | `#F2F7F6` **mới** | `#172625` **mới** | Nền phụ và sheet thường |
| Surface variant: `surfaceContainer` | `#EEF4F3` | `#1A2B29` | Giữ, dùng cho thanh điều hướng |
| High | `#E7EFEE` **mới** | `#223533` **mới** | Dialog ở dark, picker |
| Highest | `#DFE9E7` **mới** | `#2B403D` **mới** | Skeleton, nền tạm, rãnh |
| Text primary | `#0F172A` (16,97:1) | `#E6F2F0` (16,19:1) | Giữ |
| Text secondary | `#475569` | `#9FB3B0` | Giữ. Trên High/Highest: 6,49/6,12:1 ở light, 5,88/5,02:1 ở dark |
| Outline | `#6B7F7C` | `#6E8C88` | Giữ. Trên `#F6FAF9` đạt **4,03:1**, trên trắng đạt **4,24:1** |
| Divider: `outlineVariant` | `#CBD5D3` | `#2A3D3B` | Giữ, chỉ để phân cách, không làm viền điều khiển |
| Success | `#166534` / `#DCFCE7` (6,49:1) | `#86EFAC` / `#14352A` (9,51:1) | Dùng lại trạng thái còn bảo hành |
| Warning | `#92400E` / `#FEF3C7` (6,37:1) | `#FCD34D` / `#3A2E10` (9,23:1) | Dùng lại trạng thái sắp hết |
| Error / On error | `#B91C1C` / `#FFFFFF` | `#FCA5A5` / `#3B1A1A` | Giữ, dùng cho hành động phá hủy |
| Error container / On | `#FEE2E2` / `#7F1D1D` (8,2:1) **mới** | `#3B1A1A` / `#FECACA` (10,76:1) **mới** | Banner lỗi |
| Info | `#0B4F4A` / `#E3F4F1` | `#B5F3EA` / `#14352F` | Dùng lại primary container, không thêm màu xanh dương |
| Surface tint | Trong suốt **mới** | Trong suốt **mới** | Tránh phủ teal ngoài ý muốn |

**Hộp thoại:**

- Light: nền `surfaceContainerLowest`, bóng `e3`.
- Dark: nền `surfaceContainerHigh`, viền 1 dp `outline`, không có bóng.
- Lớp phủ: đặt màu trong theme hoặc khi gọi modal. Kiểm tra trên nền thật vì chỉ khai báo `ColorScheme.scrim` là chưa đủ.

**Trạng thái tương tác:**

- Giữ ripple và lớp trạng thái của Material. Chỉ thêm khi có thiếu sót được chứng minh.
- Trạng thái chọn phải có ít nhất một dấu hiệu ngoài màu: dấu tích, icon Fill hoặc chữ đậm.
- Trạng thái bị tắt cần cả semantics và lý do khi người dùng có thể tự giải quyết.
- Khi bật màu động, dùng cặp `onX` đi cùng nền tương ứng. Kiểm tra riêng icon `primary` trên `primaryContainer`, vì cả hai có thể đổi theo hệ thống.

### 8.2. Typography

Giữ **Be Vietnam Pro** đã đóng gói. Cỡ dưới đây tính bằng **sp** và trong Flutter được khai báo bằng `fontSize`, `height`.

| Cấp | Vai trò M3 | Size / line height | Weight | Dùng cho |
|---|---|---:|---:|---|
| Display | `displaySmall` | 36 / 44 | 700 | Số tiền chính khi đủ chỗ |
| Headline | `headlineSmall` | 24 / 32 | 700 | Tiêu đề tab, số liệu lớn |
| Title lớn | `titleLarge` | 22 / 28 | 600 | AppBar, tên ở Chi tiết, tiêu đề bước |
| Title | `titleMedium` | 16 / 24 | 600 | Tên đồ, tiêu đề thẻ |
| Body lớn | `bodyLarge` | 16 / 24 | 400 | Nội dung, giá trị ô nhập |
| Body phụ | `bodyMedium` | 14 / 20 | 400 | Mô tả, thông tin phụ, điều khoản |
| Label | `labelLarge` | 14 / 20 | 600 | Nút, nhãn ô nhập |
| Caption | `labelMedium` | 12 / 16 | 600 | Badge, nhãn trục ngắn |

- Giữ chữ số có độ rộng bằng nhau cho tiền, ngày và tiến trình.
- Không cắt tên để cho mọi thẻ cao bằng nhau. Xem trước ở chữ 100%, 130%, 150% và 200%.
- Không giới hạn phóng chữ của hệ thống để giấu lỗi bố cục.
- Chữ trên ảnh chụp trông hơi thưa. **Cần kiểm tra** letter spacing đang kế thừa từ Material, rồi thử `0` cho body. Chưa đổi khi chưa so sánh ảnh và các ngôn ngữ.
- Với 20 ngôn ngữ, kiểm tra chữ Ả Rập, Devanagari, Nhật, Hàn, Thái và Trung qua font dự phòng của Android. Đừng suy ra kết quả từ tiếng Việt.

### 8.3. Spacing

Giữ lưới 4 dp, bổ sung tên cho giá trị đang được dùng lặp lại:

| Token | dp | Dùng cho |
|---|---:|---|
| `xs` | 4 | Icon và chữ, tiêu đề và dòng phụ |
| `sm` | 8 | Giữa thẻ, giữa chip |
| `md` | 12 | Bên trong thẻ, giữa các ô liên quan |
| `lg` | 16 | Lề màn hình, đệm thẻ |
| `lgPlus` **mới** | 20 | Lề trong thẻ lớn và đầu trang |
| `xl` | 24 | Giữa các nhóm |
| `xxl` | 32 | Vùng nội dung lớn |
| `xxxl` | 48 | Khoảng cách lớn |

- Có FAB nổi: chừa ít nhất 88 dp dưới danh sách, nên dùng 96 dp như Home. Nếu FAB không nằm trên thanh điều hướng, cộng thêm vùng an toàn.
- Dùng khoảng cách 8 dp giữa các target ở cùng hàng.
- Điện thoại: lề 16. Từ 600 dp: lề 24 và giới hạn nội dung đọc hoặc form ở 720 dp.
- Chỉ dùng số 10 hoặc 14 dp khi có lý do riêng. Không cần thay máy móc mọi giá trị không thuộc bảng.

### 8.4. Shape

| Token | dp | Dùng cho |
|---|---:|---|
| Small | 8 | Chip, nhãn chữ nhật |
| Medium | 12 | Ô nhập, nút trong nội dung, ảnh nhỏ |
| Large | 16 | Thẻ, nút chính, banner |
| Extra large | 24 | Sheet, dialog, thẻ nổi bật ở Chi tiết hoặc Báo cáo |
| Full | 999 | Thanh tìm kiếm, badge dạng viên thuốc, chấm trạng thái |

FAB giữ hình mặc định của M3. Không cần ép mọi phần tử thành cùng một bán kính. Các thanh tiến trình cao 6 dp có thể dùng bán kính bằng nửa chiều cao.

### 8.5. Components

| Component | Chuẩn đề xuất | Ánh xạ trong dự án |
|---|---|---|
| Nút chính cuối màn | Cao 56, bo 16, rộng hết hàng, một hành động đặc | `PrimaryBar(docked: true)`; kiểu chung cho màn không có thanh cố định |
| Nút trong nội dung | Cao 48 (Comfort 56), bo 12; tonal, viền hoặc chữ theo mức ưu tiên | `FilledButtonThemeData` và các kiểu dùng chung |
| Nút Premium | Cam, mỗi màn tối đa một nút nổi bật | Một kiểu dùng chung cho Paywall, Báo cáo và Sao lưu |
| Nút phá hủy | Nền `error`, chữ `onError`, nhãn nêu rõ việc sẽ làm | Kiểu chung cho xóa danh mục, xóa dữ liệu và đặt lại khóa |
| Card | Bo 16, đệm 16, bóng `e1` hoặc phẳng; không lồng thẻ không cần thiết | Thống nhất `Card`, `FormCard` và `ReminderCard` |
| Ô nhập | Nhãn trên, cao tối thiểu 56, nền rõ, viền đạt 3:1, lỗi/trợ giúp bên dưới | `LabeledField` + `boxDecoration` |
| Chip | Vùng chạm 48 hoặc 56; mục đã chọn có icon hoặc dấu tích | Chip Material; `_MonthChip` và chip tiền tệ giữ riêng nếu cần |
| List item | Cao tối thiểu 56, nội dung xuống dòng, nút cuối không bóp chữ | `ListTile`, `SettingsRow` |
| Dialog | Bo 24, hậu quả rõ, hành động ngắn; nền riêng ở dark | `DialogThemeData`, dùng lại hộp hỏi bỏ thay đổi |
| Sheet | Root navigator khi mở từ shell, tay kéo, tiêu đề, cách đóng, cuộn, vùng an toàn | Một hàm mở và một khung nội dung dùng chung |
| AppBar | Không ám màu. Màn con luôn có tiêu đề; Chi tiết hiện tên khi cuộn | `AppBarThemeData` + `AppBar` |
| Navigation | 4 mục có nhãn; mục chọn dùng icon Fill và chữ đậm | `AppShell`, `NavigationBarThemeData`, `AppIcons` |
| FAB | Chỉ cho hành động thêm chính, không che nội dung | Giữ `FloatingActionButton` |
| Empty | Icon hoặc hình minh họa, tiêu đề, một câu, tối đa một nút chính | `EmptyState`, riêng Home giữ SVG |
| Error | Nói việc gì đã lỗi và có Thử lại, Quay lại hoặc cách xử lý | `ErrorState`; mở rộng khi có ít nhất hai nơi cùng cần |
| Loading | Dưới khoảng 300 ms: tránh nhấp nháy. Lâu hơn: spinner có ngữ cảnh hoặc skeleton. Việc dài có tiến trình thật và cách hủy nếu an toàn | Thay đổi theo từng luồng, không tạo skeleton cho mọi màn |

Không cần thư viện component mới. Chỉ tạo hàm hoặc widget chung khi có nhiều nơi dùng thật, như sheet, nút và ô nhập.

### 8.6. Icons

- Giữ một bộ **Phosphor**: Regular cho mặc định, Fill cho tab đang chọn.
- Icon 16 trong badge, 20 trong nút, 24 ở vị trí thường, 32–48 ở trạng thái trống.
- Icon cạnh chữ có cùng nghĩa thì loại khỏi semantics. Icon đứng một mình phải có nhãn, vai trò và hành động.
- Dùng thống nhất: bánh răng cho Cài đặt, phễu hoặc thanh trượt cho lọc, khiên cho bảo hành, đồng hồ cho sắp hết, thùng rác cho xóa.
- Dùng Fill qua `AppIcons` và `IconData`, kiểm tra font có trong APK trước. Không cần dependency mới.

### 8.7. Motion

| Tình huống | Đề xuất | Reduce motion |
|---|---|---|
| Nhấn, bật/tắt | 100–120 ms, `easeOut` | Tối đa 100 ms |
| Mở nhóm, chip, FAB | 180–220 ms, vào `easeOutCubic`; ra khoảng 150 ms | Tối đa 100 ms |
| Chuyển màn | Giữ transition Android/M3 hiện tại. Chỉ chọn 250–300 ms nếu sau này phải tùy chỉnh | Dùng hiệu ứng nhẹ hơn, không trượt xa |
| Sheet và dialog | Mặc định M3, khoảng 250–300 ms nếu phải tùy chỉnh | Bỏ trượt hoặc phóng lớn khi API hỗ trợ |
| Hero ảnh | Giữ transition hiện có, chỉ dùng với nội dung chung thật sự | Đã tắt qua `motionHero` |
| Loading | Skeleton không cần shimmer; tiến trình phản ánh số thật | Không chạy shimmer |
| Feedback | Chuyển màu hoặc icon và rung nhẹ khi đã thành công | Vẫn giữ chữ hoặc thông báo |

Các số này phần lớn dựa trên token đã có. Khi triển khai, kiểm tra trên máy cấu hình trung bình và bản release. Không kết luận về hiệu năng từ emulator debug.

---

## 9. Consistency Audit

| Component / Pattern | Current Variations | Recommended Standard |
| --- | --- | --- |
| Nghĩa của "còn hạn" | Home 4/9 (44%), Báo cáo 7 đồ, Nhắc hạn đếm từ ngày sẽ nhắc | Còn bảo hành gồm cả Sắp hết. Số ngày hiển thị luôn tính từ hôm nay |
| Ngày tháng | Có năm ở Chi tiết, không có ở Nhắc hạn | Luôn có năm ở ngày hết hạn và khi ngày thuộc năm khác |
| Nút chính | 48 và 56 dp; hình viên thuốc và bo 16; trong nội dung và cố định | 56/bo 16 ở cuối màn; 48/bo 12 trong nội dung |
| Nút phá hủy | Xóa dữ liệu màu đỏ, xóa danh mục màu teal | Luôn dùng `error/onError` |
| Card | `Card`, `FormCard`, `ReminderCard`, thẻ Thiết lập nhanh; 3 widget tự khai báo cùng bóng | Một kiểu bóng `e1`, bo 16; riêng thẻ nổi bật bo 24 |
| Ô nhập | Form đồ, Sao lưu, CSV dùng ô có nền; OCR, Nhắc, Khôi phục, PDF dùng gạch chân; chọn đồ có viền | `LabeledField` + `boxDecoration`; chỉ ô tìm kiếm được khác |
| AppBar, tiêu đề tab | AppBar ám xanh khi cuộn; tab Nhắc hạn lệch xuống 8 dp | AppBar màu trung tính; tiêu đề tab cùng vị trí |
| Bottom Sheet | 1/15 có `useRootNavigator`; 4 sheet không có tay kéo; không phải sheet nào cũng có tiêu đề | Hàm và khung chung, có tay kéo, tiêu đề và cách đóng |
| Mục đang chọn | Có màu + dấu tích, chỉ màu, hoặc chỉ dấu tích | Màu và một dấu hiệu khác, có `selected` trong semantics |
| Navigation | Màn con thường quay lại đúng chỗ; Nhắc hạn theo đồ lại đổi tab | Màn theo một món đồ dùng `push`; tab dùng cho vị trí cấp cao |
| Back khi đang sửa | Form đồ có hỏi; OCR và nhắc tùy chỉnh không hỏi | Chỉ hỏi khi có dữ liệu sẽ mất |
| Lỗi form | Form đồ cố cuộn; OCR và nhắc không cuộn tới lỗi | Hiện lỗi bên dưới, cuộn, focus và thông báo |
| Empty, error, loading | `ErrorState` ở một số màn, màn khác chỉ có chữ; phần lớn dùng spinner | Có hành động phù hợp; skeleton chỉ khi biết trước cấu trúc |
| Success | Wizard có màn kết quả; lưu đồ/nhắc chỉ đóng màn | Xác nhận ngắn, có bước tiếp theo khi hữu ích |
| Xác nhận và Hoàn tác | Xóa đồ chỉ có Hoàn tác; nhắc có cả hai | Ưu tiên Hoàn tác. Chỉ xác nhận việc không thể đảo ngược, trừ khi bạn muốn giữ cho vuốt nhầm |
| Icon lọc, cài đặt | Home dùng icon thanh trượt cho Cài đặt, tab dùng bánh răng | Một icon cho một ý nghĩa |
| Tab đang chọn | Nền gần trùng thanh; icon vẫn Regular, chữ đậm hơn | Icon Fill, chữ đậm; màu nền chỉ là dấu hiệu phụ |
| Premium | PDF và Xuất CSV có PRO; App Lock và onboarding không ghi | Luôn báo trước khi bấm nếu tính năng yêu cầu Premium |
| Khôi phục | Khôi phục dữ liệu và giao dịch cùng nhóm, có chuỗi dùng chung | Tách nhóm và tên lỗi theo mục đích |
| Chữ | "serial"/"sê-ri", "đồ"/"Đồ", "chưa phân loại" cho phòng | Theo `UI_UX_DESIGN.md` §12 và `I18N_GLOSSARY.md` |
| Chữ lớn | Các ngưỡng 130%, 150% và một số màn không đổi bố cục | Theo không gian thực tế và nội dung, kiểm tra ở 100/130/150/200% |
| Thiết kế và code | Tài liệu có Fill, rail, hai cột, đèn pin; code hiện tại chưa có | Làm khi được duyệt hoặc cập nhật tài liệu là "chưa triển khai" |

**Những khác biệt nên giữ:**

- Trình xem giấy tờ luôn nền tối.
- Thanh tìm kiếm có hình riêng.
- Xóa toàn bộ dữ liệu cần gõ xác nhận, nhưng xóa đồ chỉ cần Hoàn tác.
- Thẻ hạn bảo hành và thẻ tổng giá trị có thể bo 24 để nổi bật hơn thẻ thường.

---

## 10. Redesign Roadmap

Impact và effort là ước lượng tương đối, tính cả việc cập nhật 20 tệp ARB, test và golden.

### Phase 1 — UX Critical

| Hạng mục | Impact | Effort | Dependencies |
|---|---|---|---|
| F01: ngày và nội dung đúng trong Nhắc hạn | High | Low | Duyệt chữ khác với §8.9; ARB; test ngày |
| F02: cuộn và focus lỗi khi Lưu | High | Low | Không có |
| F03, F12: bảo vệ dữ liệu khi Back | High | Low | Thống nhất chữ hộp thoại; test nháp và tệp tạm |
| F04: thống nhất "còn hạn" | High | Low | Duyệt nội dung hiển thị; ARB; golden |
| F09: hành động, vai trò và trạng thái trợ năng | High | Low | Test semantics; kiểm tra TalkBack trên máy thật |
| F10, F11, F13, F14: chữ lớn, vùng bị che, dark dialog | High | Low | Token màu của F14; golden |
| F07: sheet phủ thanh điều hướng | High | Low | Hàm mở sheet chung |
| F08: nhắc hạn theo đồ và Back | High | Medium | Duyệt route mới; deep link; test điều hướng |
| F15: khôi phục lỗi | High | Medium | Kiểm tra controller còn giữ dữ liệu gì |
| F16: điều kiện mua | High | Low | Kiểm tra gói thật và chính sách Google Play |

**Tiêu chí hoàn thành:** mỗi lỗi đã tái hiện có test hoặc bằng chứng kiểm tra lại. Không còn ngày mâu thuẫn, mất dữ liệu ngoài ý muốn hoặc nút không phản hồi. Kiểm tra Android Back, light/dark và chữ 200%. Các mục chỉ đọc từ code phải được kiểm tra riêng trước khi coi là xong.

### Phase 2 — Design System

| Hạng mục | Impact | Effort | Dependencies |
|---|---|---|---|
| Hoàn thiện `ColorScheme`, AppBar, dialog và trạng thái lỗi | High | Low | Phần F14 có thể làm trước ở Phase 1 |
| Chuẩn nút, ô nhập và thẻ | Medium | Medium | Duyệt hình dạng ô nhập và nút |
| Khung sheet, tiêu đề và cách đóng | Medium | Medium | Hàm từ F07 |
| Chữ, khoảng cách, token bóng và motion | Medium | Medium | So ảnh các ngôn ngữ chính |
| Bổ sung icon Fill và mục chọn | Low | Medium | Kiểm tra font và kích thước APK |
| Empty, error, loading và success | Medium | Medium | Xác định mỗi màn cần nút gì |

### Phase 3 — Screen Redesign

| Hạng mục | Impact | Effort | Dependencies |
|---|---|---|---|
| `ItemCard`, kể cả Comfort View | High | Medium | Chữ và token Phase 2; golden |
| Trang chủ: tổng quan, lọc, danh sách | High | High | `ItemCard`, F04, F07; **duyệt sắp xếp** |
| Nhắc hạn và form nhắc | High | Medium | F01, F08, F12, nút và ô nhập; duyệt F23 |
| Kiểm tra hóa đơn và form đồ | High | Medium | F02, F03, ô nhập |
| Chi tiết đồ và Trình xem | Medium | Medium | F08, F09, F13, AppBar |
| Báo cáo, Xuất PDF và Paywall | Medium | Medium | F04, F16; duyệt F28; gói Premium thật |
| Sao lưu và Khôi phục | Medium | Medium | F15, khung wizard |
| Cài đặt, CSV, Danh mục, Hỗ trợ hãng | Medium | Medium | Component chung |
| Quét mã | Medium | Medium | Thử camera thật và quyền camera |

Làm theo từng màn hoặc nhóm nhỏ. Mỗi nhóm phải có kiểm tra trước/sau, không trộn thay đổi chức năng và trang trí vào một đợt.

### Phase 4 — Polish

| Hạng mục | Impact | Effort | Dependencies |
|---|---|---|---|
| F18: FAB ổn định và motion dùng chung | Medium | Low | Kiểm tra thông báo cuộn |
| Nội dung P3, biểu tượng, ảnh giữ chỗ, vị trí tiêu đề | Low | Low | ARB |
| TalkBack, Switch Access, RTL, 130–200% trên máy thật | High | Medium | Phase 1 và 3; dùng `docs/QA_TALKBACK.md` |
| Giới hạn 720 dp, rail và hai cột cho tablet | Medium | High | Duyệt phạm vi tablet; thử thiết bị thật |
| Rà 20 ngôn ngữ và golden cuối | Medium | Medium | Nội dung đã chốt; người bản ngữ khi có thể |

---

## 11. Recommended Next Step

### 11.1. Đề xuất bắt đầu

Không nên bắt đầu bằng việc vẽ lại Home. Làm **gói Phase 1A** trước:

1. **F01:** thẻ Nhắc hạn.
2. **F02:** xử lý lỗi khi Lưu ở form đồ và màn kiểm tra hóa đơn.
3. **F03 và F12:** hỏi trước khi mất dữ liệu.

| Tiêu chí | Lý do |
|---|---|
| UX impact | Sửa 3 nhóm P0: sai hạn, Lưu không phản hồi, mất kết quả quét |
| Tần suất | Thuộc J1 và J3, là các luồng cốt lõi |
| Dependency | Không cần chờ design system mới |
| Effort | Ba thay đổi có phạm vi rõ, có thể kiểm thử riêng |

Sau khi sửa và kiểm tra lại, màn hình đầu tiên nên redesign là **`ItemCard` trước, rồi Trang chủ**. `ItemCard` được dùng ở danh sách, phần cần chú ý và xem trước Comfort View, nên sửa một lần có lợi cho nhiều nơi.

### 11.2. Các quyết định cần bạn duyệt

| # | Quyết định | Khuyến nghị |
|---:|---|---|
| 1 | Đổi cách trình bày mốc trong thẻ Nhắc hạn (F01, khác §8.9) | Đồng ý |
| 2 | Sắp đồ còn hạn trước, đồ đã hết ở sau (F06) | Đồng ý |
| 3 | Bỏ xác nhận khi đã có Hoàn tác (F23, khác commit `2ea4556`) | Đồng ý cho nút. Có thể giữ xác nhận cho vuốt |
| 4 | Biểu đồ 12 tháng tính từ hôm nay (F28) | Đồng ý, để khớp với chữ "tới" |
| 5 | Thêm route nhắc hạn cho từng đồ (F08) | Đồng ý |

Chỉ quyết định 1 cần trước gói Phase 1A. Các quyết định còn lại có thể chờ đến khi làm phần tương ứng.

**Audit dừng tại đây. Không thay đổi code cho đến khi bạn xác nhận màn hình hoặc gói sửa cần làm trước.**
