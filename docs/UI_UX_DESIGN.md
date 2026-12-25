# Smart Warranty – UI/UX Design

Phiên bản: 1.1 (2026-11-25, đối chiếu lại với code)
Nền tảng: Flutter · Material 3 · Android trước, iOS sau
Tài liệu nguồn: `SYSTEM_DESIGN.md` (kiến trúc, dữ liệu, FR), `APK_FEATURE_ANALYSIS.md` đã xóa, xem git history (bài học từ KeepSure, My Warranty, Inventar & Garantie)
Công cụ: skill `ui-ux-pro-max` (tra cứu product/style/color/typography/UX/Flutter). Contrast WCAG đã được tính cho từng token (§4.1).

Mục tiêu thiết kế: **dễ dùng, thân thiện, hiện đại**. Đây là app tiện ích cá nhân, người dùng mở vài lần mỗi tháng. Vì vậy mỗi lần mở phải hiểu ngay "đồ nào cần chú ý", và thêm đồ mới phải nhanh.

---

## 1. Nguyên tắc thiết kế

| # | Nguyên tắc | Nghĩa là | Ví dụ áp dụng |
|---|---|---|---|
| P1 | **Một việc chính mỗi màn hình** | Mỗi màn chỉ có 1 CTA chính, hành động phụ nhẹ hơn | Home: FAB "Thêm đồ". Form: nút "Lưu" cố định ở đáy |
| P2 | **Chụp trước, gõ sau** | Mọi luồng thêm đồ bắt đầu bằng camera/scan; chỉ bắt buộc nhập tên | Quick Add sheet: Quét hóa đơn · Chọn ảnh/PDF · Nhập tay |
| P3 | **Hạn bảo hành là nhân vật chính** | Trạng thái và số ngày còn lại luôn thấy được, luôn có icon + chữ, không chỉ màu | Badge "Còn 12 ngày" màu cam + icon đồng hồ |
| P4 | **Tiết lộ dần** | Mỗi lúc chỉ hiện một nhóm trường; chi tiết để ở bước sau (Thêm); khi sửa, các nhóm xếp liền nhau trên một trang | Wizard 3 bước (§8.6); Chi tiết item chia theo nhóm (§8.7) |
| P5 | **Riêng tư nhìn thấy được** | Nói rõ dữ liệu nằm trên máy và được mã hóa, đúng lúc người dùng cần biết | Onboarding màn 3, màn Backup, serial ẩn `••••1234` |
| P6 | **Không bao giờ mất dữ liệu** | Xóa có Undo; rời form chưa lưu phải xác nhận; backup có wizard | Snackbar "Đã xóa · Hoàn tác" 5 giây |
| P7 | **Ai cũng dùng được** | Contrast AA, chữ phóng 200% không vỡ, chế độ Comfort View cho người lớn tuổi | Học từ Comfort View của KeepSure |

---

## 2. Người dùng & hành trình

### 2.1. Persona

| Persona | Bối cảnh | Nhu cầu chính | Nỗi đau |
|---|---|---|---|
| **Lan, 34, nội trợ / quản lý gia đình** | Nhà có nhiều đồ điện tử, gia dụng | Biết đồ nào còn bảo hành khi hỏng; tìm hóa đơn nhanh | Hóa đơn giấy phai mực, thất lạc; quên hạn |
| **Minh, 28, dân văn phòng thích công nghệ** | Mua laptop, điện thoại, tai nghe thường xuyên | Nhập nhanh bằng scan; xuất báo cáo khi bán lại hoặc cần bảo hiểm | Ghét nhập tay, không muốn tạo tài khoản |
| **Ông Hùng, 62, nghỉ hưu** | Dùng điện thoại chữ to | Được nhắc bảo dưỡng máy lạnh, máy lọc nước; gọi trung tâm bảo hành | Chữ nhỏ, nút nhỏ, menu nhiều tầng |

### 2.2. Jobs-to-be-done → mức ưu tiên UX

| Job | Tần suất | Mục tiêu UX | Màn chính |
|---|---|---|---|
| J1. Thêm đồ mới vừa mua | Vài lần/tháng | < 30 giây (G1) | Quick Add → Scan → Review → Lưu |
| J2. Kiểm tra đồ có còn bảo hành không | Khi đồ hỏng | Tìm thấy trong ≤ 2 thao tác | Home search → Item detail |
| J3. Nhận nhắc sắp hết hạn và xử lý | Theo lịch | Hành động ngay từ notification | Notification → Item detail |
| J4. Lấy hóa đơn để đi bảo hành | Khi đồ hỏng | Mở hóa đơn toàn màn hình, chia sẻ | Item detail → Viewer |
| J5. Backup / chuyển máy | Vài lần/năm | Wizard 3 bước, không mơ hồ | Settings → Backup |
| J6. Xuất báo cáo cho bảo hiểm | Hiếm | 1 màn tùy chọn + preview | Báo cáo → PDF |

---

## 3. Định hướng phong cách

### 3.1. Lựa chọn

**Soft UI Evolution trên nền Material 3.** Đặc điểm:
- Bề mặt sáng, góc bo lớn (16–24 dp).
- Bóng đổ mềm nhưng rõ lớp.
- Màu trạng thái kiểu "đèn giao thông" (xanh/cam/đỏ) kèm icon.

Lý do chọn:

| Căn cứ | Kết quả tra cứu `ui-ux-pro-max` |
|---|---|
| Product type gần nhất: *Inventory & Stock Management* | Flat + Minimalism; palette "functional neutral + status traffic-light + scanner accent" |
| Style cho "friendly soft modern mobile utility" | `soft-ui-evolution`: accessibility risk thấp, radius 8–12+, animation 200–300 ms, focus rõ |
| Color "trustworthy calm productivity" | *Productivity Tool*: teal + action orange |
| Typography cho app tiếng Việt | *Vietnamese Friendly*: **Be Vietnam Pro** (hỗ trợ dấu tiếng Việt rất tốt) |

**Phương án bị loại:** design-system tổng quát gợi ý **Glassmorphism**. Không dùng vì:
- App chủ yếu là danh sách và dữ liệu.
- Blur nền làm giảm contrast chữ và tốn GPU trên máy tầm trung (NFR-04).
- Kết quả gợi ý đó dành cho landing page, không hợp app tiện ích.

Chỉ dùng hiệu ứng blur cho **scrim của modal/bottom sheet**, đúng quy tắc `blur-purpose`.

### 3.2. Tính cách thương hiệu

- **Giọng:** bình tĩnh, đáng tin, ấm áp. Như một người bạn cẩn thận, không phải nhân viên ngân hàng.
- **Hình ảnh:** illustration nét mảnh 2 màu (teal + cam), hình đồ gia dụng. Không dùng ảnh stock.
- **Icon:** bộ Phosphor, style **Regular** (nét 1.5) cho UI thường, **Fill** cho trạng thái active (tab đang chọn). Không dùng emoji làm icon. Trong code dùng `AppIcons` (`lib/app/theme/phosphor_icons.dart`, lấy font từ gói `phosphor_flutter`), không import API của `phosphor_flutter`.

---

## 4. Design tokens

### 4.1. Màu sắc

Token đặt theo vai trò Material 3 (`ColorScheme`) cộng extension `StatusColors`. Không viết hex trực tiếp trong widget.

**Light**

| Token | Hex | Dùng cho | Contrast (đã đo) |
|---|---|---|---|
| `primary` | `#0F766E` (Teal 700) | Nút chính, link, tab active | Chữ trắng trên nền: **5.47:1** ✅ |
| `onPrimary` | `#FFFFFF` | Chữ/icon trên primary | |
| `primaryContainer` | `#E3F4F1` | Chip chọn, nền thẻ tổng quan | `primary` trên nền: **4.82:1** ✅ |
| `onPrimaryContainer` | `#0B4F4A` | | |
| `secondary` (accent) | `#C2410C` (Orange 700) | CTA nhấn (Premium, xuất PDF) – tối đa 1 chỗ/màn | Chữ trắng: **5.18:1** ✅ |
| `onSecondary` | `#FFFFFF` | | |
| `surface` / `background` | `#F6FAF9` | Nền app | |
| `surfaceContainerLowest` | `#FFFFFF` | Card | |
| `surfaceContainer` | `#EEF4F3` | Bottom bar, field fill | |
| `onSurface` | `#0F172A` | Chữ chính | **16.97:1** ✅ |
| `onSurfaceVariant` | `#475569` | Chữ phụ, label | **7.2:1** trên nền ✅ |
| `outline` | `#6B7F7C` | Viền input, viền nút outline (non-text ≥ 3:1) | **4.24:1** ✅ |
| `outlineVariant` | `#CBD5D3` | Divider (trang trí) | 1.5:1 – chỉ để phân cách |
| `error` | `#B91C1C` | Lỗi, xóa | **6.47:1** ✅ |
| `onError` | `#FFFFFF` | Chữ/icon trên `error` | |
| `scrim` | `#0F172A` @ 40% | Nền modal, bottom sheet | |

**Dark** (giảm bão hòa, không đảo màu)

| Token | Hex | Contrast (đã đo) |
|---|---|---|
| `primary` | `#5EEAD4` | Trên surface: **11.32:1**; chữ trên nút `#042F2E`: **9.78:1** ✅ |
| `onPrimary` | `#042F2E` | |
| `primaryContainer` | `#14352F` | |
| `onPrimaryContainer` | `#B5F3EA` | |
| `secondary` | `#FDBA74` | |
| `onSecondary` | `#2B1404` | Chữ trên nút cam |
| `surface` | `#0B1514` | Chữ `#E6F2F0`: **16.19:1** ✅ |
| `surfaceContainerLowest` (card) | `#13201F` | Chữ: **14.61:1** ✅ |
| `surfaceContainer` | `#1A2B29` | Bottom bar, field fill |
| `onSurface` | `#E6F2F0` | |
| `onSurfaceVariant` | `#9FB3B0` | **7.61:1** ✅ |
| `outline` | `#6E8C88` | **4.6:1** ✅ |
| `outlineVariant` | `#2A3D3B` | Divider |
| `error` | `#FCA5A5` | |
| `onError` | `#3B1A1A` | Chữ/icon trên `error` |
| `scrim` | `#0F172A` @ 40% | Giống light |

**Màu trạng thái bảo hành** (`StatusColors` extension) – luôn đi kèm icon và chữ (`color-not-only`).

| Trạng thái | Icon (Phosphor) | Light: chữ / nền chip | Dark: chữ / nền chip | Contrast |
|---|---|---|---|---|
| `ACTIVE` – Còn bảo hành | `ShieldCheck` | `#166534` / `#DCFCE7` | `#86EFAC` / `#14352A` | 6.49 / 9.51 ✅ |
| `EXPIRING_SOON` – Sắp hết | `Clock` | `#92400E` / `#FEF3C7` | `#FCD34D` / `#3A2E10` | 6.37 / 9.23 ✅ |
| `EXPIRED` – Đã hết | `ShieldSlash` | `#991B1B` / `#FEE2E2` | `#FCA5A5` / `#3B1A1A` | 6.8 / 8.2 ✅ |
| `NONE` – Chưa có thông tin | `Question` | `#334155` / `#E2E8F0` | `#CBD5E1` / `#243231` | 8.4 / 8.98 ✅ |

Màu xanh và đỏ cũng phân biệt được bằng icon và chữ, nên an toàn với người mù màu đỏ–lục.

**Màu biểu đồ vòng** (vòng "Tổng quan bảo hành" ở Trang chủ, §8.2). Là màu đồ họa, cần ≥ 3:1 so với nền thẻ; mỗi đoạn luôn có chú giải chữ bên cạnh.

| Token | Light | Dark | Nghĩa |
|---|---|---|---|
| `ringActive` | `#16A34A` | `#34D399` | Còn bảo hành |
| `ringExpiring` | `#D97706` | `#FBBF24` | Sắp hết |
| `ringExpired` | `#DC2626` | `#F87171` | Đã hết |

**Màu trình xem hóa đơn** (§8.8). Luôn nền tối, không đổi theo theme: nền `#0B0F14`, thanh dưới `#131A22`, chữ `#F1F5F9`, chữ phụ `#CBD5E1`, nút xóa `#FCA5A5`, giấy hóa đơn `#F8FAFC`.

Dynamic color (Material You) mặc định **tắt** để màu trạng thái và thương hiệu ổn định. Settings có tùy chọn bật (`dynamic_color`); khi bật, chỉ nhóm `primary` (`primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`) đổi theo hình nền, còn `StatusColors` giữ nguyên.

### 4.2. Typography

Font: **Be Vietnam Pro** (Google Fonts, đóng gói vào asset, không tải runtime). Fallback: Roboto trên Android, SF Pro trên iOS.
- Chữ số trong giá, ngày, đếm ngược dùng tabular figures: `FontFeature.tabularFigures()`.
- Tối thiểu 14 sp cho chữ phụ, 16 sp cho body.

| Role (M3) | Size / Line height | Weight | Dùng cho |
|---|---|---|---|
| `displaySmall` | 36 / 44 | 700 | Số lớn (tổng giá trị, số đồ) |
| `headlineSmall` | 24 / 32 | 700 | Tiêu đề màn hình |
| `titleLarge` | 22 / 28 | 600 | AppBar, tên item ở detail |
| `titleMedium` | 16 / 24 | 600 | Tên item trong list, tiêu đề card |
| `bodyLarge` | 16 / 24 | 400 | Nội dung, input |
| `bodyMedium` | 14 / 20 | 400 | Mô tả phụ, metadata |
| `labelLarge` | 14 / 20 | 600 | Nút, nhãn ô nhập, nhãn ngắn trong thẻ |
| `labelMedium` | 12 / 16 | 600 | Badge, chip (luôn kèm icon; không dùng cho câu dài) |
| `bodySmall` | 14 / 20 | 400 | Chú thích, điều khoản, lỗi và gợi ý của ô nhập (thay mặc định 12 của Material) |
| `labelSmall` | 12 / 16 | 500 | Badge ngắn, nhãn trục |

12 sp chỉ dùng cho badge ngắn và nhãn trục. Ngoại lệ: nhãn thanh điều hướng dưới giữ 12 sp để 4 nhãn không bị ngắt dòng.

Ngoại lệ: cụm "Còn 1 năm 11 tháng" ở Chi tiết đồ dùng 20 / 28 để không xuống dòng trên màn 360 dp. Be Vietnam Pro đóng gói thêm Medium 500.

Quy tắc:
- Tôn trọng text scale của hệ thống tới 200%. Layout dùng `Wrap`/`Flexible`, không cố định chiều cao dòng chữ.
- Ưu tiên xuống dòng hơn cắt chữ. Tên item trong list tối đa 2 dòng + ellipsis; tên đầy đủ hiện ở detail.

### 4.3. Spacing, radius, elevation

| Nhóm | Token |
|---|---|
| Spacing (4 dp grid) | `xs 4` · `sm 8` · `md 12` · `lg 16` · `xl 24` · `2xl 32` · `3xl 48` |
| Lề màn hình | 16 dp (phone) · 24 dp (≥ 600 dp) · max content width 720 dp |
| Khoảng giữa section | 24 dp; giữa item trong list 8 dp |
| Radius | `sm 8` (chip, badge) · `md 12` (input, nút nhỏ) · `lg 16` (card, nút chính) · `xl 24` (bottom sheet, thẻ hero) · `full 999` (FAB, avatar, search bar) |
| Elevation (soft) | `e0` phẳng · `e1` card: `0 1 2 rgba(15,23,42,.06), 0 2 8 rgba(15,23,42,.06)` · `e2` thanh dính, FAB: `0 4 16 rgba(15,23,42,.10)` · `e3` sheet/dialog: `0 8 32 rgba(15,23,42,.16)` |
| Dark mode elevation | Không dùng bóng; phân lớp bằng màu `surfaceContainer*` sáng dần |
| Touch target | ≥ 48 × 48 dp (Comfort View: 56 dp); khoảng cách giữa các target ≥ 8 dp |
| Icon size | `16` (inline badge) · `20` (trong nút) · `24` (mặc định) · `32` (empty state nhỏ) · `96` (illustration) |

### 4.4. Motion

| Token | Thời lượng | Easing | Dùng cho |
|---|---|---|---|
| `motion.fast` | 120 ms | `easeOut` | Pressed state, toggle, checkbox |
| `motion.base` | 220 ms | `Curves.easeOutCubic` (vào) / 150 ms `easeIn` (ra) | Mở rộng section, chip chọn, crossfade |
| `motion.exit` | 150 ms | `easeIn` | Chiều ra của `motion.base` (`Motion.exit`, `Motion.exitCurve`) |
| `motion.page` | 300 ms | `easeOutCubic` | Animation trong một màn (cuộn, mở rộng, đổi nội dung, giọt của bottom bar §5.2). Không dùng cho chuyển màn |
| `motion.loadingDelay` | 300 ms | không | Chờ trước khi hiện spinner của dữ liệu cục bộ (`DelayedProgress`) |
| `motion.reduced` | 100 ms | `easeOut` | Mọi thời lượng khi Reduce motion bật |
| `motion.celebrate` | 2000 ms | tuyến tính (chuyển động do vật lý hạt, 1,2 s đường bay phát chậm trong 2 s) | `ConfettiBurst` (tầng Ăn mừng) |
| `motion.wiggle` | 500 ms | dao động sin tắt dần | Lắc nhẹ để gọi chú ý (chuông Reminders) |
| `motion.draw` | 600 ms | `easeInOutCubic` | `DrawnCheck`: vòng tròn 0–60%, dấu tick 60–100% |
| `motion.shimmer` | 1200 ms | `easeInOut` | Vệt sáng chạy qua nút mua trên paywall một lần, sau `motion.page` chờ chuyển trang xong |

Chuyển màn và Hero theo nền tảng: thời lượng route Android (450 ms, FadeForwards) và predictive back, qua `MotionPageTransitionsBuilder`. Hero bay theo thời lượng của route, không có token riêng. Khi Reduce motion bật, `MotionPageTransitionsBuilder(reduced: true)` chuyển màn bằng crossfade 100 ms.

Helper (`lib/app/theme/motion.dart`):
- `motionDuration(context, d)`: trả `d`, hoặc `motion.reduced` khi Reduce motion bật và `d` dài hơn.
- `motionStyle(context)`: `AnimationStyle` cho widget framework (enter `motion.base`, leave `motion.exit`); khi Reduce motion bật là `Motion.reducedStyle`.
- `motionHero(context, tag:, child:)`: `Hero`, bỏ khi Reduce motion bật hoặc `tag` null.
- `AppHaptics.select/success/destructive`: haptic theo mục Haptic bên dưới.

Ba tầng hiệu ứng phản hồi:

| Tầng | Hiệu ứng | Khi nào | Reduce motion |
|---|---|---|---|
| Ăn mừng | `ConfettiBurst` (hạt bắn một lần từ giữa cạnh trên, `motion.celebrate`) | Mua Pro, restore thành công, sao lưu thành công, mỗi item mới; không khi có dữ liệu bị bỏ sót | Không vẽ gì |
| Xác nhận | `DrawnCheck` (vòng tròn rồi dấu tick tự vẽ, `motion.draw`) + `AppHaptics.success` | Backup, CSV import, lưu item | Icon `checkCircle` tĩnh, fade 100 ms; haptic giữ nguyên |
| Vi mô | Nhấn, đổi icon, `CountUp` (đếm số, `motion.page`) | Thao tác thường ngày; tối đa 220 ms, trừ `CountUp` | Hiện trạng thái cuối ngay |

Component (`lib/core/widgets/`):
- `ConfettiBurst`: bắn khi mount; muốn bắn lại thì caller đổi `key`. Lấp đầy widget cha (đặt bằng `Positioned.fill` trong `Stack`), `IgnorePointer`, `RepaintBoundary`. Màu: `primary`, `secondary`, `tertiary` của `ColorScheme` và `StatusColors.ringActive`.
- `DrawnCheck`: mặc định 72 dp, màu `StatusColors.active.fg`. Không có semantics riêng: câu chữ đi kèm báo kết quả cho TalkBack. Widget không tự rung; caller gọi `AppHaptics.success()` tại chỗ thao tác thành công.
- `PressScale`: thu nhỏ con về 0,95 khi ngón tay đang nhấn (`motion.fast`). Chỉ nghe pointer nên không chặn thao tác. Chỉ dùng cho FAB Home và CTA chính (nút mua, nút chính của onboarding, nút thêm item ở empty state Home); nút Lưu và nút destructive không dùng. Reduce motion: không thu nhỏ.
- `ToggleIcon`: icon của nút hai trạng thái (hiện/ẩn mật khẩu): crossfade, icon mới xoay từ −1/8 vòng về 0 (`motion.fast`). Reduce motion: chỉ crossfade.
- Nút Done của reminder: icon tròn chuyển thành tick (`motion.fast`), card trượt ra và co lại (`motion.exit`), rồi mới đánh dấu Done; lỗi thì card hiện lại. Reduce motion: card chỉ mờ dần.
- `CountUp`: số nguyên (tiền tính bằng minor unit) với hàm format. Lần đầu đếm từ 0; giá trị đổi sau đó đếm từ số cũ sang số mới; cùng giá trị thì không đếm lại. TalkBack chỉ đọc giá trị cuối; chữ số dùng tabular figures.

Quy tắc:
- Không hiệu ứng nào lặp vô hạn (WCAG 2.2.2).
- Không ăn mừng khi app không chắc thành công (ví dụ CSV export qua share sheet).
- Không âm thanh. Không thêm công tắc riêng trong Cài đặt: chỉ theo Reduce motion của hệ thống.
- Exit nhanh hơn enter (~ 65%).
- Mọi animation phải ngắt được; không chặn thao tác.
- Khi `MediaQuery.disableAnimations` là true (Reduce motion): bỏ Hero, chỉ giữ crossfade ≤ 100 ms.
- Không dùng animation overshoot (`back.out`) cho list dữ liệu.

**Haptic** (`HapticFeedback`):
- `lightImpact`: chọn chip, đánh dấu Done.
- `mediumImpact`: lưu thành công (không rung khi có tệp đính kèm thất bại), tra được mã đã quét.
- `heavyImpact`: chỉ dùng trước hành động xóa vĩnh viễn.

### 4.5. Ánh xạ sang Flutter

```dart
// lib/app/theme/app_theme.dart (rút gọn)
ThemeData buildTheme(
  Brightness brightness, {
  bool comfort = false,
  ColorScheme? dynamicScheme, // màu động: chỉ thay nhóm primary
}) {
  var scheme = dark ? darkColorScheme : lightColorScheme; // §4.1
  if (comfort) scheme = scheme.copyWith(onSurfaceVariant: scheme.onSurface);
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: fontFamily, // 'BeVietnamPro'
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: comfort ? const VisualDensity(horizontal: 1, vertical: 2) : VisualDensity.standard,
    extensions: [dark ? StatusColors.dark : StatusColors.light, ComfortMode(comfort)],
  );
  return base.copyWith(
    textTheme: base.textTheme.merge(textTheme), // §4.2
    // Comfort View: nút, icon button, ListTile tối thiểu 56 dp
  );
}
```

- Comfort View (`lib/app/theme/comfort.dart`) nhân `TextScaler` thêm × 1.3 (tối đa 2.0), tăng `visualDensity` và touch target lên 56 dp, hiện label dưới mọi icon.
- Theme: `ThemeMode.system | light | dark` (lưu `theme_mode`).

---

## 5. Kiến trúc thông tin & điều hướng

### 5.1. Cấu trúc

```mermaid
flowchart TB
  subgraph Tabs["Bottom NavigationBar (4 tab) + FAB"]
    H["Trang chủ<br/>House"]
    R["Nhắc hạn<br/>Bell"]
    V["Báo cáo<br/>ChartBar"]
    S["Cài đặt<br/>Gear"]
  end
  FAB(("+ Thêm đồ")) --> QA["Quick Add sheet"]
  QA --> SR["Quét hóa đơn"] --> OCR["Xem lại kết quả"] --> F["Form item"]
  QA --> PK["Chọn ảnh/PDF có sẵn"] --> OCR
  F --> SB["Quét mã (bước 3)"] --> F
  QA --> MN["Nhập tay"] --> F
  QA --> SW["Thêm nhanh theo phòng"]
  H --> D["Chi tiết item"]
  D --> F
  D --> AV["Xem hóa đơn/ảnh"]
  D --> SH["Lịch sử sửa chữa (v1.1)"]
  D --> MP["Bảo dưỡng"]
  D --> SP["Hỗ trợ hãng (v1.2)"]
  V --> PDF["Xuất PDF bảo hiểm"]
  S --> BK["Sao lưu & khôi phục"]
  S --> AB["Sao lưu tự động"]
  S --> CSV["Nhập/Xuất CSV"]
  S --> CAT["Danh mục & phòng"]
  S --> LK["Khóa ứng dụng"]
  S --> PW["Premium"]
```

**Điều chỉnh so với `SYSTEM_DESIGN.md` §7.1:**
- "Add" chuyển từ tab sang **FAB**, vì Add là hành động chứ không phải nơi đến (`bottom-nav-top-level`).
- Thêm tab **Báo cáo** để tổng giá trị và PDF dễ tìm. Đây cũng là điểm bán Premium.

### 5.2. Quy tắc điều hướng

- Bottom bar có 4 mục, luôn kèm icon + label (`nav-label-icon`). Tab active: icon Fill + giọt 64×32 sau icon, màu `primary` 16% (`primaryContainer` quá sát nền bar).
- Bottom bar là viên thuốc nổi: cao 72, bo 28, cách hai bên 16 dp, cách đáy `max(16, inset hệ thống + 8)`, rộng tối đa 720 dp. Không ẩn khi cuộn. Viền 1 dp `outlineVariant` ở cả hai chế độ. Light: nền `surfaceContainerLowest` (trắng như card), bóng elevation 6. Dark: nền `surfaceContainerHigh`, không bóng.
- Đổi tab: giọt giãn về phía tab đích rồi co lại trong `motion.page` (mép trước chạy 0–65%, mép sau 35–100%, `easeOutCubic`, không overshoot); bấm tab khác giữa chừng thì đi tiếp từ vị trí hiện tại. Reduce motion: giọt hiện ngay ở tab đích, fade 100 ms.
- Trang có thanh hành động dính đáy (`PrimaryBar`) nằm ngoài shell để không chồng lên bottom bar.
- Badge số trên tab "Nhắc hạn" = số reminder quá hạn + đến hạn hôm nay. Badge đếm tới khi reminder được Đã xong hoặc Hoãn.
- Back:
  - Hỗ trợ Android predictive back.
  - Quay về giữ nguyên vị trí cuộn, filter và search (`state-preservation`).
  - Bấm lại tab đang active thì cuộn lên đầu.
- Bottom sheet: có grabber, vuốt xuống để đóng, và nút "Đóng" rõ ràng cho TalkBack.
- Deep link từ notification mở thẳng `Chi tiết item` với back stack `Trang chủ → Chi tiết`, không mở một trang lẻ không có đường về.
- Màn ≥ 600 dp: dùng `NavigationRail`. Màn ≥ 840 dp: **list–detail 2 cột** ở Trang chủ (§9).

---

## 6. Component library

| Component | Mô tả | Trạng thái & quy tắc |
|---|---|---|
| **ItemCard** | Thumbnail 56 dp (bo 12) · tên (titleMedium, 2 dòng) · dòng phụ "Samsung · Phòng khách" · `StatusBadge` bên phải · chevron | Toàn card là 1 vùng chạm, ripple; long-press mở menu (Sửa, Nhân bản, Xóa) – có cả nút "⋮" thay cho long-press (`gesture-alternative`) |
| **StatusBadge** | Pill: icon 16 + chữ ("Còn 1 năm 2 tháng", "Còn 12 ngày", "Hết hạn 3 tháng trước", "Chưa có bảo hành") | Màu theo `StatusColors`; Semantics đọc đầy đủ "Bảo hành còn 12 ngày, hết hạn ngày 3 tháng 12" |
| **WarrantyMeter** | Vòng tiến trình (detail) hiển thị % thời gian bảo hành đã qua + số ngày còn lại ở giữa | Không phải biểu đồ; luôn kèm chữ ngày hết hạn bên dưới |
| **WarrantyRing** | Vòng chia đoạn ở thẻ Tổng quan bảo hành (Home): % còn hạn ở giữa | Chú giải bên dưới chạm để lọc nhanh (ví dụ "Sắp hết · 3" → list đã lọc) |
| **FilterChips** | Hàng chip cuộn ngang: Danh mục ▾ · Phòng ▾ · Người phụ trách ▾ (chỉ hiện khi có thành viên; chọn một) · ‹kiểu sắp xếp› ▾ · Còn dài hạn · Sắp hết · Đã hết | Chip trạng thái được chọn có icon check, chạm lần nữa để bỏ lọc; chip Sắp xếp ghi kiểu đang dùng; chip dropdown mở bottom sheet chọn nhiều; nút "Xóa lọc" xuất hiện khi có lọc |
| **SearchBar** | M3 `SearchAnchor` ở đầu Home | Gợi ý tìm gần đây; tìm theo tên, brand, model, serial |
| **AttachmentStrip** | Hàng thumbnail ảnh/hóa đơn + ô "+ Thêm" | Badge "Hóa đơn" trên ảnh loại RECEIPT; PDF hiện icon `FilePdf` + tên file |
| **FormSection** (`FormCard`) | Card có tiêu đề, biểu tượng tròn cạnh tiêu đề, dòng gợi ý và control ở cuối hàng tiêu đề (đều tùy chọn) | Dùng ở form thêm/sửa và Chi tiết item, cùng tiêu đề và biểu tượng ở cả hai; không thu gọn |
| **TextField** | M3 filled, label luôn hiển thị, helper text, counter khi có giới hạn | Validate khi rời field; lỗi hiện ngay dưới field, có icon `WarningCircle` |
| **MoneyField** | Số dùng bàn phím `numberWithOptions(decimal: true)`, ký hiệu tiền theo `currency`, format theo locale khi rời field | `1.250.000 ₫`, `$1,250.00` |
| **DateField** | Mở `showDatePicker` M3; có nút xóa | Không cho chọn ngày tương lai với ngày mua |
| **WarrantyField** | Segmented button "Số tháng / Ngày hết hạn" + quick chips `6 · 12 · 24 · 36 tháng` | Hiện xem trước "Hết hạn: 15/11/2027" ngay bên dưới |
| **PrimaryBar** | Thanh dính ở đáy form: nút "Lưu" full-width (FilledButton) | Khi đang lưu: spinner trong nút và disable; nằm trên safe area |
| **Snackbar** | Thông báo ngắn + action (Hoàn tác, Xem) | 4–5 s; không chiếm focus; TalkBack đọc nhờ `SemanticsService.announce` |
| **InfoBanner** | Banner trong trang: thông tin (teal), cảnh báo (cam), lỗi (đỏ), có nút hành động và nút đóng | Ví dụ: "Thông báo đang tắt · Bật lại" |
| **EmptyState** | Illustration 96 dp + tiêu đề + 1 câu + 1 nút | Mỗi màn có nội dung riêng (§8.13) |
| **Skeleton** | Khung xám nhấp nháy nhẹ cho list/detail khi chờ > 300 ms | Tắt nhấp nháy khi Reduce motion |
| **ConfirmDialog** | Tiêu đề rõ hậu quả + nút hủy + nút hành động màu `error` | Chỉ dùng cho hành động không hoàn tác được (xóa vault, ghi đè khi restore) |
| **PaywallCard** | Card nhỏ inline giải thích lợi ích + nút "Xem Premium" (secondary/cam) | Hiện ngay tại chỗ bị chặn, không hiện popup khi vừa mở app |
| **ProBadge** | Pill nhỏ "PRO" cạnh tính năng Premium | Không dùng icon khóa gây cảm giác bị phạt |

---

## 7. Mẫu UX xuyên suốt

| Chủ đề | Quy tắc |
|---|---|
| Lưu | Form có nút "Lưu" rõ ràng (không auto-save ngầm). Bản nháp được giữ khi app bị kill (khôi phục khi mở lại form "Bạn có bản nháp chưa lưu"). |
| Xóa | Xóa item → snackbar "Đã xóa ‹tên› · Hoàn tác" (soft delete 30 ngày, §SYSTEM_DESIGN 4.1). Không hỏi xác nhận cho xóa có Undo. |
| Rời form | Có thay đổi → dialog "Bỏ thay đổi?" với nút "Tiếp tục sửa" (mặc định) / "Bỏ". |
| Quyền | Xin quyền theo ngữ cảnh, có màn giải thích trước (camera khi bấm Quét; thông báo khi lưu item đầu tiên có bảo hành, hoặc thêm nhắc hạn hay kế hoạch bảo dưỡng đầu tiên). Bị từ chối → banner hướng dẫn, không chặn tính năng khác. |
| Loading | < 300 ms: không hiện gì. 300 ms – 2 s: skeleton/spinner trong nút. > 2 s (PDF, backup): progress có % và nút Hủy. |
| Lỗi | Nêu nguyên nhân + cách sửa: "Bộ nhớ gần đầy. Xóa bớt ảnh hoặc giải phóng dung lượng rồi thử lại." Luôn có hành động (Thử lại / Mở cài đặt). |
| Offline | App không cần mạng. Chỉ màn Premium và Hỗ trợ hãng hiện "Cần kết nối mạng" kèm nút Thử lại. |
| Premium gate | Cho người dùng thấy và bắt đầu dùng tính năng, chặn ở bước tạo kết quả (ví dụ xem preview PDF → nút "Xuất PDF" mở paywall). Không chặn xem dữ liệu đã có. |
| Số & ngày | Theo locale: `vi` → `15/11/2027`, `1.250.000 ₫`; `en-US` → `Nov 15, 2027`, `$1,250.00`. Thời gian tương đối: "Còn 12 ngày", "Còn 1 năm 2 tháng", "Hết hạn hôm qua". |
| Serial | Mặc định hiện `••••••1234` + nút mắt "Hiện"; sao chép bằng nút "Sao chép" (snackbar "Đã sao chép số serial"). |

---

## 8. Đặc tả màn hình

Ký hiệu wireframe: `[ ]` nút, `( )` chip, `▸` mở rộng, `▢` ảnh.

### 8.1. Onboarding (3 bước + mồi quyền)

```text
┌─────────────────────────────┐
│                    Bỏ qua   │
│      [illustration 200dp]    │
│                              │
│  Mọi hóa đơn, một chỗ        │  headlineSmall
│  Chụp hóa đơn và phiếu bảo   │  bodyLarge
│  hành, tìm lại trong 2 giây. │
│                              │
│          ● ○ ○               │
│  [        Tiếp tục        ]  │  FilledButton
└─────────────────────────────┘
```

| Bước | Tiêu đề | Nội dung |
|---|---|---|
| 1 | Mọi hóa đơn, một chỗ | Chụp hóa đơn, phiếu bảo hành, tìm lại trong 2 giây |
| 2 | Không bỏ lỡ hạn bảo hành | Nhắc trước 30 ngày, 7 ngày và đúng ngày hết hạn |
| 3 | Riêng tư trên máy bạn | Không cần tài khoản. Hóa đơn, số serial và ghi chú được mã hóa, chỉ nằm trên điện thoại này |

Sau bước 3:
- Màn "Thiết lập nhanh" chọn **tiền tệ** (đoán sẵn theo locale) và bật **Comfort View** nếu muốn (có preview).
- Sau đó vào Trang chủ với empty state, hoặc mở thẳng "Thêm nhanh theo phòng" (§8.18).

Không xin quyền thông báo ở onboarding. Xin khi người dùng lưu item đầu tiên có bảo hành, hoặc thêm nhắc hạn hay kế hoạch bảo dưỡng đầu tiên, kèm mồi: "Bật thông báo để Smart Warranty nhắc bạn trước khi hết hạn?" [Bật] [Để sau].

### 8.2. Trang chủ

```text
┌─────────────────────────────┐
│ Chào buổi sáng, Lan         │  headlineSmall; Cài đặt chỉ ở thanh dưới
│ ┌─────────────────────────┐ │
│ │ 🔍 Tìm đồ, hãng, serial… │ │  SearchBar
│ └─────────────────────────┘ │
│ ┌──────────┬──────────────┐ │
│ │ 24       │ ⏱ 3 sắp hết  │ │  SummaryTile ×3 (chạm = lọc)
│ │ đồ vật   │ ⛔ 2 đã hết   │ │
│ │          │ 💰 58,4 tr ₫ │ │
│ └──────────┴──────────────┘ │
│ Cần chú ý                    │  Section chỉ hiện khi có
│ ▢ Máy lạnh Daikin  (⏱Còn 12 ngày)│
│ ▢ Tai nghe Sony    (⏱Còn 20 ngày)│
│ ─────────────────────────── │
│ (Danh mục▾)(Phòng▾)(Hết hạn sớm nhất▾)(Còn dài hạn)(Sắp hết)(Đã hết) │
│ ▢ Laptop Dell XPS            │
│   Dell · Phòng làm việc (✓Còn 1 năm)│
│ ▢ Tủ lạnh LG …               │
│                        ( + ) │  FAB "Thêm đồ" (extended khi cuộn lên)
├─────────────────────────────┤
│ Trang chủ  Nhắc hạn  Báo cáo  Cài đặt │
└─────────────────────────────┘
```
*(Biểu tượng trong wireframe chỉ minh họa vị trí; bản thật dùng icon Phosphor, không dùng emoji.)*

- **Tổng quan bảo hành:** vòng chia đoạn Còn bảo hành / Sắp hết / Đã hết (màu `ring*`, §4.1), mỗi đoạn có chú giải chữ bên cạnh.
- **Cần chú ý:** tối đa 3 item sắp hết hoặc vừa hết hạn trong 30 ngày, kèm link "Xem tất cả".
- Tổng giá trị theo tiền tệ mặc định. Item khác tiền tệ không quy đổi; tile hiện "+ 2 tiền tệ khác".
- FAB: extended "Thêm đồ" khi ở đầu trang, thu thành tròn khi cuộn xuống.
- Sắp xếp mặc định: **Hết hạn sớm nhất** trước, item không có bảo hành cuối cùng.
- Banner nhắc backup (§SYSTEM_DESIGN 6.6) nằm dưới thẻ Tổng quan bảo hành, đóng được, mỗi 30 ngày hiện lại tối đa 1 lần. Khi sao lưu tự động đang lỗi hoặc tạm dừng sau khi đặt lại khóa, thẻ báo của nó chiếm chỗ này và không đóng được (§8.25).

### 8.3. Quick Add (bottom sheet từ FAB)

```text
┌─────────────────────────────┐
│            ───               │
│ Thêm đồ mới                  │
│ ┌─────────────────────────┐ │
│ │ ▣ Quét hóa đơn       PRO*│ │  Khuyên dùng (viền primary)
│ │   Tự điền tên, ngày, giá │ │
│ └─────────────────────────┘ │
│ ┌───────────┐ ┌───────────┐ │
│ │ ▢ Chọn    │ │ ✎ Nhập tay │ │
│ │ ảnh/PDF   │ │           │ │
│ └───────────┘ └───────────┘ │
│ ┌─────────────────────────┐ │
│ │ ⌂ Thêm nhanh theo phòng  │ │  §8.18
│ └─────────────────────────┘ │
└─────────────────────────────┘
```
\* Free còn X lượt OCR/tháng, hiện "Còn 7 lượt miễn phí tháng này" thay cho badge PRO.

Nhãn trong hai ô được xuống dòng; chữ lớn thì hai ô xếp dọc.

### 8.4. Quét hóa đơn → Xem lại kết quả OCR

1. MVP: mở camera (hoặc chọn ảnh có sẵn), có khung căn và gợi ý "Đặt hóa đơn trên nền tối, đủ sáng". Từ v1.1, document scanner (FR-17) thay cho camera.
2. Màn chờ: ảnh mờ + "Đang đọc hóa đơn…" (skeleton các trường).
3. **Màn Xem lại:**

```text
┌─────────────────────────────┐
│ ← Kiểm tra thông tin         │
│ ▢▢ (ảnh hóa đơn, chạm phóng)  │
│ Đã tìm thấy 4 thông tin       │  bodyMedium
│ Hãng      Samsung        ✓   │  trường tìm thấy: nền primaryContainer,
│ Model     QA55Q60D       ✓   │  icon Sparkle "Từ hóa đơn"
│ Ngày mua  12/11/2026     ✓   │
│ Giá       14.990.000 ₫   ✓   │
│ Số HĐ     —  (chạm để nhập)  │
│                              │
│ Tên đồ *  [ Tivi Samsung 55" ]│  gợi ý = brand + loại
│ Bảo hành  (12)(24)(36) tháng │
│ [   Lưu   ]  Thêm chi tiết › │
└─────────────────────────────┘
```

- Chỉ điền vào trường trống. Trường đã có giá trị thì hiện so sánh "Hóa đơn ghi: … [Dùng]".
- Mỗi trường sửa trực tiếp được. Ảnh hóa đơn tự động đính kèm loại "Hóa đơn".
- "Thêm chi tiết" mở wizard (§8.6) ở bước 1 với dữ liệu đã điền.
- Không đọc được gì: "Không đọc được chữ trên hóa đơn. Bạn vẫn có thể nhập tay – ảnh đã được đính kèm." Kèm [Chụp lại] [Nhập tay].
- Thời gian mục tiêu từ lúc bấm Quét đến lúc Lưu: < 30 s (G1).
- Free: chỉ trừ Lượt quét hóa đơn khi điền được ≥ 1 trường. Đọc thất bại thì không mất lượt. Lượt đặt lại ngày 1 mỗi tháng.
- Hóa đơn đầu tiên của mỗi đồ không tính vào giới hạn 3 tệp của Free, nên ảnh hóa đơn tự đính kèm không bao giờ bị chặn.

### 8.5. Quét mã

- Mở từ nút "Quét mã" trong nhóm Chi tiết sản phẩm của form (§8.6), quét xong quay lại form.
- Camera toàn màn hình, khung ngắm bo góc, hướng dẫn "Hướng camera vào mã vạch hoặc QR". Có nút đèn flash và nút "Nhập mã thủ công" (cho người không quét được).
- Quét được (haptic medium):
  - Mã được ghi đè vào `barcode`; nếu giống serial thì hỏi "Dùng làm số serial?".
  - Mã trùng đồ khác: sheet "Bạn đã lưu ‹Laptop Dell›" [Mở đồ đã có] (giữ bản nháp) [Vẫn dùng mã này].

### 8.6. Form item (thêm / sửa)

**Thêm** là wizard 3 bước. Bước 1 đủ để lưu một món có tên và hạn bảo hành, nên người dùng chỉ cần tên và bảo hành là bấm Lưu được:

```text
┌─────────────────────────────┐
│ ✕  Thêm đồ                   │  bước 2, 3: ←
│ ▬▬▬▬  ────  ────             │  StepProgress, chạm để nhảy bước
│ Cơ bản  Mua hàng  Chi tiết…  │  tên từng bước dưới vạch, bước hiện tại đậm
│ ┌ (▢) Sản phẩm ───────────┐ │
│ │ Chỉ cần tên và thời hạn…  │ │  dòng gợi ý
│ │ Tên đồ *                  │ │
│ │ [                      ]  │ │
│ └─────────────────────────┘ │
│ ┌ (📷) Tệp đính kèm ──────┐ │  AttachmentStrip
│ │ [+ Ảnh]  [+ Hóa đơn]      │ │
│ └─────────────────────────┘ │
│ ┌ (🛡) Bảo hành ───────────┐ │
│ │ Ngày mua   [          📅] │ │
│ │ [Số tháng | Ngày hết hạn] │ │
│ │ (6) (12) (24) (36)        │ │
├─────────────────────────────┤
│ [          Tiếp          ]   │  PrimaryBar
│            Lưu               │  bước 3 chỉ có Lưu
└─────────────────────────────┘
```

| Bước | Nội dung |
|---|---|
| 1. Cơ bản | tên, ảnh/tệp, bảo hành (ngày mua, số tháng hoặc ngày hết hạn) |
| 2. Mua hàng | giá, nơi mua, số hóa đơn; danh mục, phòng, người phụ trách |
| 3. Chi tiết sản phẩm | Quét mã, hãng, model, serial, mã vạch, ghi chú; nhắc nhở |

Mỗi bước là các `FormCard` có biểu tượng. Bước 1 có dòng gợi ý ("Chỉ cần tên và thời hạn bảo hành là đủ để lưu", "Ảnh hóa đơn giúp bạn yêu cầu bảo hành dễ hơn"); bước 2 và 3 ghi "Không bắt buộc. Bạn có thể điền sau."

**Sửa** giữ một trang cuộn, dùng cùng các thẻ theo thứ tự: Sản phẩm (tên) · Tệp đính kèm · Bảo hành · Mua hàng · Danh mục & phòng · Chi tiết sản phẩm · Nhắc hạn. Không có thanh bước và không có dòng gợi ý; Chi tiết sản phẩm luôn mở, không thu gọn.

- Lưu đồ mới chưa có thời hạn bảo hành: hỏi một lần [Thêm bảo hành] (về bước 1) / [Vẫn lưu].
- Mở từ nút "Thêm" của một nhóm ở Chi tiết item (§8.7): route `/item/:id/edit?focus=<field>`, form cuộn tới field đó và đặt focus, theo cùng cách cuộn tới field lỗi. Ô chọn (danh mục, ngày) chỉ cuộn tới, không bật bàn phím.
- Chỉ **Tên đồ** là bắt buộc (dấu `*` + chữ "bắt buộc" đọc cho TalkBack).
- Danh mục và Phòng: bottom sheet có tìm kiếm, icon theo danh mục, dòng cuối "+ Tạo mới" để tạo ngay tại chỗ.
- "Nhắc trước ✎" mở sheet chọn mốc (chip 60 · 30 · 14 · 7 · 1 · 0 ngày) với toggle "Dùng mặc định".
- Bảo hành chế độ "Số tháng" cần ngày mua. Thiếu ngày mua: lỗi dưới field Ngày mua "Cần ngày mua để tính hạn". Chế độ "Ngày hết hạn" không cần ngày mua.
- Mỗi đồ có một hạn bảo hành. Gia hạn (mua thêm bảo hành mở rộng) thì sửa hạn; chi tiết ghi vào Ghi chú.
- Validation khi rời field và khi bấm Lưu. Lỗi hiện dưới field; khi bấm Lưu thì chuyển tới bước chứa field lỗi đầu tiên và cuộn tới đó. "Tiếp" không bị lỗi chặn.
- Back ở bước 2, 3 lùi một bước, giữ dữ liệu. Back hoặc ✕ ở bước 1 đóng form; có thay đổi thì hỏi "Bỏ thay đổi?".
- Khôi phục bản nháp thì mở ở bước 1. Mã quét trùng với chính đồ đang sửa không tính là trùng.
- Bàn phím: `TextInputAction.next` chuyển field; số tiền dùng bàn phím số.
- Item thứ 26 ở Free: ngay khi mở form hiện `PaywallCard` "Bạn đã dùng 25/25 đồ miễn phí". Không để người dùng nhập xong mới chặn.

### 8.7. Chi tiết item

Mockup: `docs/design/07-item-detail.html` (đủ thông tin), `07b-item-detail-empty.html` (món chỉ có tên).

```text
┌─────────────────────────────┐
│ ←                    ✎   ⋮  │
│ [ ảnh chính 4:3 ≤220dp, Hero]│
│  (chưa có ảnh: hàng "+ Ảnh" 80 dp)
│ Tivi Samsung 55"             │  titleLarge
│ Samsung · QA55Q60D · Phòng khách
│ ┌─────────────────────────┐ │
│ │ (vòng 60%)  Còn 1 năm    │ │  WarrantyMeter
│ │   ✓        2 tháng       │ │
│ │ Hết hạn 12/11/2028       │ │
│ └─────────────────────────┘ │
│ [📄 Mở hóa đơn] [☎ Gọi bảo hành]│  2 hành động nhanh (tonal)
│ ┌ (🧾) Mua hàng ──────────┐ │
│ │ Ngày mua · Giá · Nơi mua · Số HĐ│
│ ┌ (🏷) Danh mục & phòng ───┐ │
│ │ Danh mục · Phòng · Người phụ trách│
│ ┌ (▮) Chi tiết sản phẩm ───┐ │
│ │ Hãng · Model · Serial ••••••1234 [Hiện][Sao chép] · Mã vạch│
│ ┌ (📷) Ảnh & giấy tờ (3)  + ┐ │
│ │ [ảnh] [hóa đơn] [phiếu BH]│ │
│ ┌ Nhắc hạn (2 sắp tới)    ›┐ │
│ │ Lịch sử sửa chữa (v1.1) ›│ │
│ ┌ (📄) Ghi chú ────────────┐ │  chỉ hiện khi có ghi chú
└─────────────────────────────┘
```

- Các nhóm Mua hàng, Danh mục & phòng, Chi tiết sản phẩm dùng cùng tiêu đề, biểu tượng và thứ tự với các thẻ của form (§8.6). Hàng nào chưa có giá trị thì không vẽ.
- Nhóm chưa có hàng nào vẫn hiện, với một dòng "Chưa điền thông tin · Thêm". Cả dòng là một nút (một nút TalkBack, đọc kèm tên nhóm) mở form Sửa tại field đầu của nhóm: Mua hàng → Giá, Danh mục & phòng → Danh mục, Chi tiết sản phẩm → Hãng. "Thêm bảo hành" ở WarrantyMeter mở form Sửa tại Ngày mua. Icon ✎ trên thanh tiêu đề vẫn mở form Sửa từ đầu trang.
- Ảnh & giấy tờ nằm trong thẻ, nút + ở cuối hàng tiêu đề; khi chưa có tệp, thẻ có một ô "Thêm tệp".
- Menu ⋮: Nhân bản · Chia sẻ thông tin (text) · Xóa (màu đỏ, tách khỏi mục khác).
- "Gọi bảo hành" chỉ hiện khi có nhà cung cấp dịch vụ hoặc thông tin hỗ trợ của hãng (v1.1/v1.2).
- Đã hết hạn: WarrantyMeter đổi sang trạng thái "Hết hạn 3 tháng trước". Gợi ý "Ghi lại sửa chữa" thay cho "Gọi bảo hành".

### 8.8. Trình xem ảnh/hóa đơn

- Toàn màn hình nền tối, pinch-zoom, vuốt ngang giữa các file. Nút: Chia sẻ · Đổi loại (Ảnh/Hóa đơn/Phiếu BH/HDSD) · Xóa.
- PDF: trang cuộn dọc, số trang.
- Ghi chú dưới cùng: "Tệp được mã hóa trên máy. Khi chia sẻ, một bản sao giải mã sẽ được gửi đi."

### 8.9. Nhắc hạn

```text
┌─────────────────────────────┐
│ Nhắc hạn                 +   │  + = nhắc tùy chỉnh
│ (Sắp tới 5)(Quá hạn 1)(Đã xong)│  SegmentedButton
│ ⚠ Thông báo đang tắt. [Bật]  │  InfoBanner nếu cần
│ Tuần này                     │
│ ┌─────────────────────────┐ │
│ │ ⏱ Máy lạnh               │ │
│ │   Còn 20 ngày ·          │ │
│ │   Hết hạn 20/12/2026     │ │
│ │   Nhắc lần tới:          │ │
│ │   13/12/2026, 09:00      │ │
│ │   Các lần nhắc sau:      │ │
│ │   20/12/2026             │ │
│ │ [Đã xong] [Hoãn 7 ngày]  │ │
│ └─────────────────────────┘ │
│ Tháng 12                     │
│ ...                          │
└─────────────────────────────┘
```

- Nhóm theo: Hôm nay · Tuần này · Tháng này · Sau đó.
- Vuốt phải = Đã xong, vuốt trái = Hoãn 7 ngày. Luôn có nút tương ứng hiển thị sẵn (`swipe-clarity`, `gesture-alternative`).
- Hoãn không vượt hạn bảo hành. Còn ≤ 7 ngày: nút đổi thành "Hoãn đến ngày cuối". Mốc ngày cuối không có nút Hoãn.
- Card nhắc bảo hành: tiêu đề là tên đồ. Dòng 2 là thời gian còn lại tính từ hôm nay, cùng chữ và cách làm tròn như Trang chủ, kèm ngày hết hạn ("Còn 3 tháng · Hết hạn 15/3/2027"). Dòng 3 là ngày giờ của mốc gần nhất ("Nhắc lần tới: 13/12/2026, 09:00"); ở "Quá hạn" đổi thành "Đã nhắc: …" kèm icon cảnh báo, ở "Đã xong" bỏ dòng này. Màu theo trạng thái bảo hành như Trang chủ (ngưỡng "Sắp hết" trong Cài đặt), ở mọi tab kể cả "Quá hạn"; nhắc tùy chỉnh dùng màu trung tính. Ngày luôn có năm.
- Mỗi đồ chỉ hiện 1 card trong "Sắp tới": card lấy mốc gần nhất cho dòng "Nhắc lần tới", dòng nhỏ bên dưới liệt kê các mốc còn lại ("Các lần nhắc sau: 19/11/2026 · 26/11/2026"; Comfort View ẩn dòng này). Nút và vuốt chỉ tác động lên mốc gần nhất; "Đã xong" xong thì card chuyển sang mốc kế tiếp. Số "Sắp tới N" đếm số đồ. Nhắc tùy chỉnh không gộp. Mốc sau đến thì mốc trước tự đóng (không vào "Đã xong"), nên "Quá hạn" không chồng nhiều nhắc của cùng một đồ. Tab "Đã xong" giữ mỗi mốc một dòng.
- "Đã xong" chỉ đóng nhắc đó; các mốc sau vẫn nhắc. Muốn dừng hẳn: toggle "Nhắc hạn" trong đồ.
- Sửa hạn bảo hành thì các mốc nhắc được mở lại theo hạn mới.
- Empty: mỗi tab có tiêu đề ngắn và mô tả đúng phạm vi: sắp tới ("Chưa có nhắc sắp tới"), quá hạn ("Không có nhắc quá hạn"), đã xong ("Chưa có nhắc hoàn thành").

### 8.10. Báo cáo

MVP gồm: Tổng giá trị, Bảo hành theo thời gian, CTA xuất PDF. Phân bổ theo phòng/danh mục thêm ở v1.1 (FR-19, Premium).

- Thẻ **Tổng giá trị** (số lớn, theo tiền tệ), số đồ, số đồ còn bảo hành.
- **Phân bổ theo phòng / danh mục** (v1.1, Premium): horizontal bar chart (dễ đọc label dài, không dùng pie). Nút chuyển Phòng | Danh mục. Chỉ một tiền tệ (tiền tệ chính, không quy đổi), dòng ghi chú số đồ ở tiền tệ khác. Top 5 theo giá trị, phần còn lại gộp "Khác (n)", nhóm "Chưa có phòng" / "Chưa phân loại" luôn cuối, màu trung tính. Mỗi bar có nhãn giá trị rút gọn; TalkBack đọc tên, số tiền đầy đủ và số đồ của từng bar. Free: bản mẫu làm mờ + PRO + "Xem Premium" (issue #79).
- **Chi phí sở hữu** (Premium, #284): thẻ chỉ hiện khi có đồ có cả giá lẫn ngày mua, hoặc đã ghi chi phí; tổng đã chi theo từng tiền tệ và nút "Xem chi tiết". Free thấy thẻ khóa. Trang chi tiết: tổng đã chi, tỷ lệ còn bảo hành, giá trị ước tính (ghi rõ "ước tính"), chi tiêu theo năm và danh mục, danh sách đồ theo chi phí mỗi năm; chạm một đồ xem dòng tiền. Khi tiền sửa từ 50% giá mua, hiện gợi ý sửa hay thay.
- **Bảo hành theo thời gian**: timeline 12 tháng tới, đếm số đồ hết hạn mỗi tháng.
- CTA **"Xuất báo cáo PDF cho bảo hiểm"** (PRO). Màn tùy chọn:
  - Phạm vi: tất cả / theo phòng / theo danh mục / theo trạng thái.
  - Kèm ảnh đồ vật, kèm ảnh hóa đơn ở phụ lục.
  - Che số serial.
  - Tên chủ sở hữu.
  - Preview trang 1 → [Xuất & chia sẻ]. Có progress "Đang tạo PDF… 12/24 đồ" và nút Hủy.

### 8.11. Sao lưu & khôi phục (wizard)

Tạo backup – 3 bước, có thanh tiến trình bước (`multi-step-progress`):

1. **Nội dung:** thẻ số liệu "24 đồ vật · 61 ảnh & giấy tờ · ~180 MB" kèm "Lần sao lưu gần nhất". Có tùy chọn "Chỉ giữ ảnh thu nhỏ" ghi rõ dung lượng còn lại. Hiện tại hóa đơn cũng chỉ còn ảnh thu nhỏ (issue #80 sẽ giữ bản gốc cho hóa đơn). Ghi chú: tệp được mã hóa bằng mật khẩu ở bước sau.
   - Free: sao lưu không gồm tệp đính kèm, ô MB là dung lượng thật của bản không kèm tệp. Cảnh báo màu hổ phách: "Bản sao lưu này không gồm 61 ảnh và hóa đơn. Hóa đơn là bằng chứng khi đi bảo hành – Premium sao lưu đầy đủ." với nút "Xem Premium" (`secondary`) ngay trong khối cảnh báo (mockup 13b), không dùng `PaywallCard`; vẫn tiếp tục được với bản không kèm tệp.
2. **Mật khẩu:**
   - Ô mật khẩu có nút hiện/ẩn, đo độ mạnh, ô xác nhận; cho phép password manager và paste.
   - Cảnh báo nổi bật: "Smart Warranty không thể khôi phục mật khẩu này. Hãy lưu ở nơi an toàn."
   - Checkbox "Tôi đã lưu mật khẩu" bắt buộc.
3. **Lưu tệp:** mở trình chọn nơi lưu (Drive, Files…). Progress → màn thành công "Đã sao lưu 24 đồ", thẻ tệp (tên, số đồ, số tệp, dung lượng) + gợi ý "Lưu file ở nơi khác điện thoại này". Nút "Chia sẻ" gửi tệp vừa tạo; tệp tạm bị xóa khi rời wizard. Dưới gợi ý có nút chữ "Bật sao lưu tự động" (§8.25), ẩn khi đã bật.

Các nút điều hướng của wizard nằm trên thanh dính ở đáy (`PrimaryBar` docked): "Hủy | Tiếp tục", "Quay lại | Tiếp tục", "Chia sẻ | Xong".

Khôi phục:
1. Chọn file → nhập mật khẩu.
2. Màn xem trước: "18 đồ mới · 6 đồ đã có (bỏ qua) · 2 ảnh bị thiếu", có tùy chọn "Cập nhật đồ đã có nếu bản sao lưu mới hơn". Bản sao lưu Free ghi rõ "Bản sao lưu không gồm ảnh và hóa đơn".
   - Khôi phục luôn đủ mọi đồ, kể cả khi vượt 25 đồ của Free. Khi đó chỉ chặn thêm đồ mới.
3. Bấm [Khôi phục] → progress → kết quả.

Lỗi thường gặp:
- Sai mật khẩu: lỗi dưới ô mật khẩu, không tiết lộ lý do kỹ thuật khác.
- File hỏng: "Tệp sao lưu bị hỏng hoặc không đầy đủ. Không có dữ liệu nào bị thay đổi."

### 8.12. Nhập / Xuất CSV

- Import:
  1. Chọn file → nhận dạng cột tự động.
  2. Màn **ghép cột** (mockup `16-csv-import`): thẻ tóm tắt tệp (số dòng, số cột, "đã nhận dạng tự động"); danh sách "Cột trong tệp → Trường Smart Warranty" (dropdown), mỗi cột kèm giá trị mẫu; preview dòng đầu tiên có nội dung (giá trị đã đọc như khi nhập, kèm lỗi nếu có); nút "Nhập N dòng" (chỉ kiểm tra file, chưa ghi).
  3. Xem trước: "Sẽ thêm 40 · Trùng 5 · Lỗi 2 [Xem dòng lỗi]", nút [Lưu] [Xong]. "Lưu" ghi các dòng "Sẽ thêm" (tắt khi bằng 0); dòng trùng và lỗi bị bỏ qua. Lưu xong thì nhãn đổi thành "Đã thêm" và chỉ còn [Xong].
  4. "Xong" hoặc back khi còn đồ chưa lưu: hỏi "Bỏ dữ liệu chưa lưu?" rồi về Cài đặt.
  - Free: thẻ Premium cho số vượt giới hạn hiện ngay ở bước xem trước; nâng cấp thì đếm lại.
- Export (PRO): chọn dấu phân cách (`,` / `;`) → chia sẻ.

### 8.13. Empty & error states

| Màn | Tiêu đề | Mô tả | Nút |
|---|---|---|---|
| Trang chủ (chưa có đồ) | Bắt đầu với món đồ đắt nhất | Chụp hóa đơn – chúng tôi sẽ tự điền phần còn lại | [Quét hóa đơn] · Nhập tay · Thêm nhanh theo phòng |
| Tìm kiếm không có kết quả | Không tìm thấy "‹từ khóa›" | Thử tên khác hoặc bỏ bớt bộ lọc | [Xóa bộ lọc] |
| Item không có ảnh | Chưa có ảnh hay hóa đơn | Hóa đơn là bằng chứng khi đi bảo hành | [Thêm hóa đơn] |
| Nhắc hạn trống | Chưa có nhắc sắp tới | Nhắc bảo hành và nhắc tự tạo sẽ hiện ở đây | — |
| Báo cáo trống | Chưa có dữ liệu để báo cáo | Thêm giá mua để thấy tổng giá trị tài sản | [Thêm đồ] |
| Mất khóa mã hóa (DB còn, DEK mất) | Mất khóa mã hóa | Không còn đọc được số serial, số hóa đơn, ghi chú và tệp đính kèm. Phần còn lại vẫn giữ được. | [Đặt lại khóa] → hộp thoại liệt kê phần bị xóa và phần giữ lại; sau đó banner gợi ý khôi phục từ bản sao lưu |
| Không mở được dữ liệu (DB lỗi, đang chạy tạm trong RAM) | Không mở được dữ liệu | Dữ liệu của bạn vẫn còn trên máy, nhưng ứng dụng chưa mở được. Khởi động lại ứng dụng để thử lại. | [Khởi động lại ứng dụng]; sao lưu, khôi phục và nhập CSV bị khóa |

### 8.14. Khóa ứng dụng

- Màn khóa (mockup `17-app-lock`): biểu tượng khiên có ổ khóa trong vòng tròn `primaryContainer` + "Smart Warranty đang khóa" (`headlineSmall`) + mô tả "Dùng vân tay, khuôn mặt hoặc mã khóa màn hình để mở. Nội dung được ẩn khỏi màn hình đa nhiệm." (`bodyLarge`, `onSurfaceVariant`) + nút [Mở khóa] full-width ở đáy (cao 56, icon vân tay). Màn tự gọi prompt hệ thống khi xuất hiện. Nội dung phía sau bị che hoàn toàn và `FLAG_SECURE` bật.
- Prompt hệ thống nhận cả sinh trắc học lẫn mã khóa màn hình (máy không có sinh trắc học thì vào thẳng ô nhập mã). Vì vậy màn khóa chỉ có một nút, không có link "Dùng mã khóa màn hình" như mockup: `local_auth` không có chế độ chỉ dùng mã máy, nên link đó sẽ mở lại đúng prompt của nút chính.
- Bật trong Settings:
  1. Xác thực một lần.
  2. Giải thích: "Thông báo sẽ không hiện tên đồ vật khi khóa đang bật".
  3. Chọn thời gian tự khóa: Ngay lập tức · 1 phút · 5 phút.
- Thiết bị chưa có khóa màn hình: giải thích và nút [Mở cài đặt bảo mật].
- Khóa màn hình bị gỡ sau khi đã bật khóa ứng dụng: lần mở khóa kế tiếp tự tắt khóa ứng dụng và hiện hộp thoại "Đã tắt khóa ứng dụng" ("Điện thoại không còn khóa màn hình nên khóa ứng dụng đã được tắt. Hãy đặt khóa màn hình rồi bật lại trong Cài đặt.").
- Khi app rời màn hình (mở recent apps, kéo thanh thông báo) và khóa đang bật: lớp che (nền + cùng biểu tượng khiên của màn khóa) phủ ngay, để nội dung không lộ trước khi màn khóa hiện ra.

### 8.15. Premium (paywall)

```text
┌─────────────────────────────┐
│ ✕                            │
│ [illustration khiên + hóa đơn]│
│ Smart Warranty Premium       │
│ Bảo vệ trọn vẹn tài sản gia đình│
│ ✓ Không giới hạn đồ vật       │
│ ✓ Báo cáo PDF cho bảo hiểm    │
│ ✓ Sao lưu tự động, giữ nhiều phiên bản│
│ ✓ Khóa ứng dụng               │
│ ✓ Quét hóa đơn không giới hạn │
│ ┌ Năm ── Tiết kiệm 40% ──────┐│  gói khuyên dùng chọn sẵn
│ │ 299.000 ₫/năm · 7 ngày thử ││
│ └────────────────────────────┘│
│ ( Tháng 39.000 ₫ )  ( Trọn đời 699.000 ₫ )│
│ [  Dùng thử miễn phí 7 ngày  ]│  secondary (cam)
│ Khôi phục giao dịch · Điều khoản · Quyền riêng tư│
└─────────────────────────────┘
```
*(Giá chỉ minh họa; giá thật lấy từ offering RevenueCat theo store.)*

- Dòng đầu tiên trong danh sách lợi ích là lý do khiến paywall mở (`reason`). "Sao lưu kèm ảnh và hóa đơn" không nằm trong danh sách mặc định, chỉ hiện ở đầu khi lý do là `backup_full`.
- Nói rõ điều khoản dùng thử: "Sau 7 ngày, 299.000 ₫/năm. Hủy bất cứ lúc nào trên Google Play."
- Có nút ✕ đóng ngay, không dùng đếm ngược hay dark pattern.

### 8.16. Cài đặt

Nhóm (list M3, mỗi nhóm một tiêu đề):

1. **Premium** – trạng thái gói / nút nâng cấp.
2. **Nhắc hạn** – bật/tắt · mốc mặc định (30, 7, 0) · giờ nhắc (09:00) · ngưỡng "sắp hết" (30 ngày) · bản tin hằng tháng (§8.21).
3. **Bảo mật** – Khóa ứng dụng · thời gian tự khóa.
4. **Giao diện** – Chủ đề (Hệ thống/Sáng/Tối) · Comfort View (preview) · Màu động · Ngôn ngữ · Tiền tệ.
5. **Dữ liệu** – Sao lưu · Sao lưu tự động (nhãn PRO cho Free, §8.25) · Khôi phục · Nhập CSV · Xuất CSV · Danh mục & phòng.
6. **Hỗ trợ** – Gửi phản hồi (email kèm thông tin thiết bị, cho xem trước nội dung) · Đánh giá ứng dụng · Giới thiệu bạn bè.
7. **Pháp lý** – Chính sách quyền riêng tư · Giấy phép mã nguồn mở · Phiên bản.
8. **Vùng nguy hiểm** (tách riêng, cuối trang, chữ đỏ) – Xóa toàn bộ dữ liệu. Dialog xác nhận yêu cầu gõ "XÓA". Nhắc rằng file sao lưu đã xuất vẫn còn.

### 8.17. Màn v1.1 – v1.2 (tóm tắt)

Hỗ trợ hãng: đồ đã xóa hoặc chưa có hãng thì hiện thông báo kèm nút quay lại.

| Màn | Thiết kế |
|---|---|
| Lịch sử sửa chữa | Timeline dọc: ngày · chẩn đoán · chi phí (tabular) · badge "Có chứng từ"/"Tự ghi"; tổng chi phí sửa ở đầu |
| Ghi lại sửa chữa | Form theo section: Ngày & người sửa · Công việc · Chi phí (nhân công + phụ tùng) · Bảo hành sửa chữa · Chứng từ |
| Bảo dưỡng | Thẻ như tab Nhắc hạn cho từng việc: hạn tới, chu kỳ, [Xong], [Hoãn], menu Sửa/Xóa; dưới là gợi ý theo danh mục có nhãn "Gợi ý – bạn có thể đổi", mỗi dòng một nút [Thêm]; thanh dưới "Thêm việc khác" |
| Hỗ trợ hãng | Thẻ hãng: website, hotline (nút gọi lớn), email, "Xác minh ngày …"; nguồn dữ liệu ghi rõ |
| Thành viên gia đình | Danh sách tên + vai trò; ghi chú "Chỉ lưu trên máy này, chưa đồng bộ" |

---

### 8.18. Thêm nhanh theo phòng (#274)

```text
┌─────────────────────────────┐
│ ✕  Thêm nhanh theo phòng     │
│ Đã dùng 18/25 đồ miễn phí    │  Premium: "Đã thêm 8 món"
│ ▓▓▓▓▓▓▓▓▓▓▓░░░░░             │
│ (⌂ Phòng khách ▾)            │  Chip đổi phòng
│ ┌─────────────────────────┐ │
│ │        Chụp ảnh          │ │  Chạm lại để chụp lại
│ └─────────────────────────┘ │
│ (Tivi)(Điện thoại)(Máy tính) │  Chip danh mục
│ Tên đồ * [Tivi             ] │  Tự điền theo danh mục
├─────────────────────────────┤
│ [ Xong ]  [ Món tiếp theo ]  │
└─────────────────────────────┘
```

- Bước đầu là chọn phòng. Chỉ phòng được giữ lại giữa hai món.
- Chọn danh mục sẽ tự điền tên nếu người dùng chưa gõ tên. Danh mục "Khác" không điền.
- Mỗi món lưu ngay. "Xong" lưu cả món đang nhập; thiếu tên thì báo lỗi tại ô tên.
- Không hỏi "sẽ không nhắc". Thay vào đó, màn kết thúc liệt kê món vừa thêm; món chưa có bảo hành ghi "Thêm bảo hành", chạm để mở form sửa đúng ô thời hạn.
- Đủ 25 món: phần nhập được thay bằng thẻ Premium, nút "Xong" vẫn dùng được.
- Thoát khi món đang nhập có dữ liệu thì hỏi trước khi bỏ.

### 8.19. Món cùng hóa đơn (#275)

```text
┌─────────────────────────────┐
│ ✕  Thêm món cùng hóa đơn     │
│ ┌─ Mua hàng ──────────────┐ │
│ │ Ngày mua      01/06/2026 │ │  Chỉ đọc
│ │ Nơi mua    Điện Máy Xanh │ │
│ │ Giá của Tivi [30.000.000]│ │  Sửa được
│ │ Giá này có thể là tổng…  │ │
│ └─────────────────────────┘ │
│ ┌─ Sản phẩm ──────────────┐ │
│ │ Tên đồ *  [            ] │ │
│ │ Giá       [            ] │ │
│ │ Số tháng BH [          ] │ │
│ └─────────────────────────┘ │
├─────────────────────────────┤
│ [ Xong ]  [ Món tiếp theo ]  │
└─────────────────────────────┘
```

- Mở bằng nút "Thêm món cùng hóa đơn" ở trang chi tiết, chỉ hiện khi món có Hóa đơn.
- Món gốc thiếu ngày mua: thêm ô "Ngày mua" trong thẻ Sản phẩm, giữ nguyên giữa các món.
- "Xong" lưu cả món đang nhập rồi quay về món gốc, báo "Đã thêm N món". Không có màn tổng kết.
- Đủ 25 món: thẻ Sản phẩm được thay bằng thẻ Premium; giá món gốc và "Xong" vẫn dùng được.
- Thoát khi có dữ liệu chưa lưu thì hỏi trước khi bỏ. Không lưu nháp.

### 8.20. Quét nhãn máy và Đọc lại (#276)

```text
┌─────────────────────────────┐
│ Thông tin đọc được        ✕ │
│ So từng mã với bản in: 0 và │
│ O, 1 và I rất dễ nhầm.      │
│ ☑ Model  [UA55AU7700K     ] │  Ô trống: chọn sẵn
│ ☐ Serial [0AB123          ] │  Khác giá trị đã lưu
│   Hiện có: 0AB128           │
│ ☐ Tổng hóa đơn [14.990.000] │  Không bao giờ chọn sẵn
│ [         Áp dụng         ] │
└─────────────────────────────┘
```

- "Quét nhãn máy" ở thẻ Sản phẩm của trang chi tiết (chỉ khi thiếu serial hoặc model) và ở form, dưới nút quét mã. Chọn chụp ảnh hoặc ảnh có sẵn, không có PDF.
- "Đọc lại" ở trình xem tệp, chỉ với Hóa đơn và Phiếu bảo hành.
- Sửa một ô thì ô đó tự được chọn. "Áp dụng" tắt khi không có ô nào được chọn.
- Không đọc được: báo lỗi, quét nhãn có thêm nút "Chụp lại". Đọc được nhưng đã lưu hết: báo "Không có gì mới". Cả hai đều không trừ lượt.

### 8.21. Hồ sơ đầy đủ và Bản tin tháng (#277)

```text
┌─────────────────────────────┐
│ 7/9 đồ có hạn còn bảo hành ◯│
│ [5 Còn dài][2 Sắp hết][2 Hết]│
│ Hồ sơ đầy đủ 66%           ›│
│ 1 món thiếu bảo hành        │
└─────────────────────────────┘
```

- Dòng cuối của thẻ Tổng quan nêu điểm và một mục thiếu, theo thứ tự bảo hành, hóa đơn, ảnh. Dòng ẩn khi không thiếu gì. Chạm vào thì xóa các bộ lọc khác và lọc đúng những món được đếm.
- Chip "Còn thiếu" đứng sau Người phụ trách, mở bảng chọn: Tất cả, Thiếu bảo hành, Thiếu hóa đơn, Thiếu ảnh, Thiếu số serial, kèm số món. Kết hợp được với các bộ lọc khác.
- Khi đang lọc "Còn thiếu", chạm một món mở thẳng form sửa ở chỗ thiếu: ngày mua (hoặc số tháng nếu đã có ngày mua), Tệp đính kèm, hoặc serial. Lưu xong quay lại danh sách đã lọc.
- Cài đặt, nhóm Nhắc hạn: công tắc "Bản tin hằng tháng", mờ đi khi tắt nhắc hạn.
- Chạm Thông báo bản tin mở Trang chủ và xóa các bộ lọc đang bật (giữ cách sắp xếp), để thấy thẻ Tổng quan. Các Thông báo khác không đổi bộ lọc. Số "sắp hết" ở đó theo ngưỡng người dùng chọn nên có thể khác số 60 ngày trong bản tin.

### 8.22. Kiểm tra trước khi hết bảo hành (#278)

```text
┌─────────────────────────────┐
│ ‹                           │
│ Kiểm tra trước khi hết      │
│ bảo hành                    │
│ Tivi Sony                   │
│ Còn 20 ngày                 │
│ ┌ Loa rõ, không rè ───────┐ │
│ │ [✓ Ổn] [⚠ Có vấn đề]    │ │
│ └─────────────────────────┘ │
│ …                           │
│ [          Ổn cả          ] │
└─────────────────────────────┘
```

- Mở từ Thông báo bảo hành của một món (chạm hoặc nút "Kiểm tra"), hoặc từ dòng cùng tên ở trang chi tiết khi Đồ còn trong Hạn bảo vệ. Back về trang chi tiết.
- Năm mục, mỗi mục chọn "Ổn" hoặc "Có vấn đề", ban đầu chưa chọn gì. Phải trả lời hết thì "Ổn cả" mới bấm được; dòng gợi ý phía trên nút nói lý do.
- Có một "Có vấn đề" thì nút đổi thành "Yêu cầu bảo hành", mở trang "Đồ hỏng?" (8.23) với mô tả điền sẵn các mục có vấn đề.
- "Ổn cả" quay về, báo "Đã đánh dấu xong" kèm Hoàn tác nếu có Nhắc hạn được đóng, không thì "Mọi thứ đều ổn".
- Câu miễn trừ luôn hiện ở cuối danh sách. Rời trang thì mất câu trả lời.

---

### 8.23. Đồ hỏng? (Yêu cầu bảo hành, #279)

```text
┌─────────────────────────────┐
│ ‹                        🗑 │
│ Đồ hỏng?                    │
│ Tivi Sony                   │
│ ┌ Còn bảo hành không? ────┐ │
│ │ Còn 20 ngày             │ │
│ │ Đang trong bảo hành chính│ │
│ └─────────────────────────┘ │
│ ┌ Giấy tờ ────────────────┐ │
│ │ ✓ Hóa đơn        Đã có ›│ │
│ │ ⚠ Phiếu bảo hành  Thiếu +│ │
│ │ ⚠ Số serial       Thiếu +│ │
│ └─────────────────────────┘ │
│ ┌ Liên hệ ────────────────┐ │
│ │ ☎ Gọi 1800 1503         │ │
│ │ 🎧 Hỗ trợ hãng         ›│ │
│ └─────────────────────────┘ │
│ ┌ Mô tả lỗi ──────────────┐ │
│ │ [ Màn hình sọc dọc…   ] │ │
│ │ Ảnh lỗi (1/5)  [▣] [+]  │ │
│ │ [         Lưu         ] │ │
│ └─────────────────────────┘ │
│ ┌ Ghi lại yêu cầu ────────┐ │
│ │ Chưa gửi                │ │
│ │ Ngày gửi   [24/12/2026] │ │
│ │ Mã phiếu   [          ] │ │
│ │ Nhắc tôi theo dõi   (●) │ │
│ │ Ngày nhắc  [31/12/2026] │ │
│ │ [   Đánh dấu đã gửi   ] │ │
│ └─────────────────────────┘ │
└─────────────────────────────┘
```

- Mở từ dòng "Đồ hỏng?" ở trang chi tiết (luôn có), hoặc từ "Yêu cầu bảo hành" của trang Kiểm tra (8.22). Back về trang trước; chữ đã gõ được lưu, không hỏi.
- Một trang cuộn. Người đang vội bấm thẳng "Gọi" mà không phải đi qua bước nào.
- Giấy tờ: biểu tượng và chữ "Đã có" / "Còn thiếu", không chỉ dùng màu. Dòng đã có mở file; dòng thiếu mở sheet thêm file (loại chọn sẵn) hoặc form sửa ở ô serial.
- Không có hotline và email trong danh bạ đã tải: "Mua tại <nơi mua>" và lời khuyên liên hệ nơi mua.
- Hãng có trang tra cứu: thêm dòng "Tra cứu bảo hành trên web hãng" với biểu tượng mở ra ngoài; có serial thì dòng phụ "Số serial sẽ được chép sẵn".
- Thẻ "Ghi lại yêu cầu" chỉ hiện khi yêu cầu đã được lưu. Sau "Đánh dấu đã gửi": nút đổi thành "Lưu", công tắc nhắc ẩn đi, thêm hai nút "Đã xong" và "Bị từ chối". Đóng thì quay về, snackbar "Đã đóng yêu cầu" kèm Hoàn tác.
- Yêu cầu đã đóng: mô tả, ảnh lỗi, trạng thái, ngày gửi, mã phiếu, tất cả chỉ đọc; thùng rác vẫn còn.
- Thùng rác hỏi "Xóa yêu cầu này và ảnh lỗi của nó?" trước khi xóa.
- Cuối trang, khi yêu cầu đã được lưu: nút viền "Xuất hồ sơ", với huy hiệu PRO cho người dùng Free (mở paywall), biểu tượng PDF cho Pro (mở 8.24).

---

### 8.24. Hồ sơ yêu cầu bảo hành (Claim Pack, #279)

```text
┌─────────────────────────────┐
│ ‹ Hồ sơ yêu cầu bảo hành    │
│ ┌─────────────────────────┐ │
│ │                         │ │
│ │   (ảnh trang 1, A4)     │ │
│ │                         │ │
│ └─────────────────────────┘ │
│ ⚠ File này có số serial,    │
│   hóa đơn và ảnh lỗi. Chỉ   │
│   gửi cho hãng hoặc nơi bán.│
│ ✓ Số serial          Đã có  │
│ ✓ Hóa đơn            Đã có  │
│ ⊖ Phiếu bảo hành  Còn thiếu │
│ ✓ Ảnh lỗi            Đã có  │
│ [ Lưu vào máy ] [ Chia sẻ ] │
└─────────────────────────────┘
```

- Chỉ Pro. File được dựng ngay khi mở trang; trong lúc đó khung xem trước hiện vòng chờ và hai nút chưa bấm được.
- Đây là bước xác nhận: chưa có gì rời app cho tới khi bấm "Chia sẻ" (share sheet) hoặc "Lưu vào máy" (hộp lưu của hệ thống). Lưu xong báo "Đã lưu"; thoát hộp lưu thì không báo gì.
- Danh sách nói thứ gì có trong file bằng biểu tượng và chữ. Muốn bổ sung thì quay lại trang "Đồ hỏng?".
- Chữ CJK mà máy chưa có font: hỏi tải font như trang xuất PDF bảo hiểm; từ chối thì quay về.
- Dựng lỗi: khung báo "Không tạo được PDF" kèm "Thử lại". Có ảnh bị bỏ: snackbar nêu số ảnh.

---

### 8.25. Sao lưu tự động (#283)

```text
┌─────────────────────────────┐
│ ‹ Sao lưu tự động           │
│ ┌ ⚠ Bản sao lưu nằm trên ─┐ │  chỉ khi thư mục ở bộ nhớ máy
│ │   chính điện thoại này  │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ Sao lưu tự động     (●) │ │
│ │ ─────────────────────── │ │
│ │ Lần sao lưu gần nhất:   │ │
│ │ Hôm nay                 │ │
│ │ 3 bản … trong thư mục · 5 MB│
│ │ [    Sao lưu ngay     ] │ │
│ └─────────────────────────┘ │
│ Lịch và nội dung            │
│ │ Tần suất      Hằng ngày ›│ │
│ │ Số bản giữ lại        3 ›│ │
│ │ Chỉ giữ ảnh thu nhỏ (○) │ │
│ Thư mục và mật khẩu         │
│ │ Thư mục   SmartWarranty ›│ │
│ │ Kiểm tra mật khẩu       ›│ │
│ │ Đổi mật khẩu            ›│ │
└─────────────────────────────┘
```

**Vào trang.** Cài đặt, ngay dưới "Sao lưu". Dòng phụ là trạng thái: lần gần nhất, "Đang tạm dừng" hoặc "Đang không chạy". Free chưa bật thì mở paywall (`auto_backup`) trước; đã bật từ trước thì vẫn vào được. Ngoài ra vào từ thẻ ở Trang chủ, thông báo lỗi và màn kết quả của wizard sao lưu.

**Bật.** Hai bước, thanh tiến trình như wizard sao lưu:
1. Mật khẩu: dùng chung khối với wizard (`BackupPasswordForm`): cảnh báo không khôi phục được, hai ô, độ mạnh, ô xác nhận.
2. Thư mục: hai gợi ý (tạo thư mục riêng; chọn thẻ nhớ hoặc thư mục được app khác đồng bộ), rồi trình chọn của hệ thống. Không chọn gì thì ở lại bước này.

Bật xong, bản đầu tiên chạy ngay, để thư mục không ghi được lộ ra lúc người dùng còn ở đây.

**Trên trang.**
- "Sao lưu ngay" báo kết quả bằng snackbar: "Đã lưu bản sao lưu", "Đã là bản mới nhất", hoặc lỗi. Trong lúc chạy: "Đang sao lưu…", công tắc và các dòng thư mục, đổi mật khẩu bị khóa.
- Số bản giữ lại kèm ước lượng "Khoảng 12 MB mỗi bản × 3 bản". Không ước lượng được thì ẩn, không ghi 0.
- "Kiểm tra mật khẩu": hộp thoại trả lời đúng hoặc sai ngay, không cần khôi phục.
- "Đổi mật khẩu" nói rõ các bản đã có vẫn mở bằng mật khẩu cũ. "Đổi thư mục" hỏi trước và nói rõ các bản cũ ở lại chỗ cũ.
- Tắt thì hỏi trước: các bản đã lưu ở lại, bật lại phải đặt mật khẩu và chọn thư mục lần nữa.

**Trạng thái cần xử lý** (thẻ đầu trang, mỗi lúc một thẻ):

| Trạng thái | Tiêu đề | Hành động | Thẻ ở Trang chủ |
|---|---|---|---|
| Sau khi đặt lại khóa | Đã tạm dừng sau khi đặt lại khóa mã hóa | Tiếp tục sao lưu | Có |
| Hết Premium quá 30 ngày | Đã tạm dừng vì Premium đã hết | Nâng cấp | Không; lời nhắc sao lưu thủ công quay lại |
| Mất thư mục | Không vào được thư mục sao lưu | Chọn thư mục | Có |
| Mất khóa | Hãy đặt lại mật khẩu sao lưu | Đổi mật khẩu | Có |
| Lỗi tạm kéo dài 3 ngày | Sao lưu tự động đang không chạy | Không có nút riêng, dùng "Sao lưu ngay" | Có |

Lỗi tạm chưa đủ 3 ngày chỉ có một dòng nhẹ trên trang: "Ứng dụng sẽ tự thử lại".

**Câu chữ.** Không gọi tính năng này là sao lưu "lên đám mây": app chỉ ghi vào thư mục người dùng chọn. Không nêu tên app đám mây cụ thể khi chưa thử trên máy thật. Không có danh sách phiên bản: khôi phục qua wizard Khôi phục (§8.11), chọn tệp trong thư mục.

---

## 9. Responsive & thích ứng

| Kích thước | Bố cục |
|---|---|
| < 600 dp (phone) | Bottom NavigationBar, 1 cột, lề 16 |
| 600–839 dp (phone ngang, tablet nhỏ, foldable) | NavigationRail, lề 24; Home dùng lưới ItemCard 2 cột |
| ≥ 840 dp (tablet) | NavigationRail mở rộng; Home **list–detail 2 cột** (list 360 dp + detail); form trong dialog toàn màn hoặc pane phải |
| Ngang trên phone | Camera scan full; form vẫn 1 cột, PrimaryBar thu gọn |
| Text scale 200% | ItemCard chuyển badge xuống dòng dưới tên; thẻ Tổng quan xếp dọc (tiêu đề, vòng, chú giải) |

Tất cả thanh cố định tôn trọng `SafeArea`. Trong 4 tab, nội dung cuộn chạy bên dưới bottom bar nổi; list cộng inset đáy bằng `withBottomInset` (`lib/app/theme/spacing.dart`) để item cuối không bị che, FAB nằm trên bar. Trạng thái rỗng, lỗi, đang tải không cuộn nên canh giữa trong vùng phía trên bar. Snackbar dạng nổi, lề 16 dp, hiện phía trên bar.

**Trạng thái triển khai (issue #119):** mới làm giai đoạn đầu. Form và trang đọc rộng tối đa 720 dp, căn giữa (`ReadingWidth`); thanh điều hướng dưới, camera và trình xem tệp vẫn tràn màn. **Chưa làm:** `NavigationRail`, lề 24 dp, lưới 2 cột, list–detail 2 cột và form trong dialog/pane. Các phần này chỉ làm sau khi chốt phạm vi và thử trên tablet, kể cả quy tắc `NavigationRail` ở §5.

---

## 10. Notification UI

| Loại | Tiêu đề | Nội dung | Action |
|---|---|---|---|
| Bảo hành, 30 ngày | Sắp hết bảo hành | Tivi Samsung 55" hết bảo hành ngày 12/11/2028 (còn 30 ngày). Kiểm tra trước nhé? | Kiểm tra · Hoãn 7 ngày · Không cần nhắc nữa |
| Bảo hành, 7 ngày | Còn 7 ngày bảo hành | Tivi Samsung 55" – kiểm tra máy và gửi bảo hành nếu cần | Kiểm tra · Đã xong · Hoãn đến ngày cuối |
| Bảo hành, đúng ngày | Hôm nay là ngày cuối bảo hành | Tivi Samsung 55" – kiểm tra ngay hôm nay | Kiểm tra |
| Bảo dưỡng | Tên việc, ví dụ: Vệ sinh lưới lọc | Máy lạnh Daikin | Xem · Xong · Hoãn 7 ngày |
| Sao lưu tự động hỏng, cần xử lý | Sao lưu tự động đang không chạy | Mở ứng dụng để chọn lại thư mục sao lưu hoặc nhập mật khẩu sao lưu. | Không có; chạm mở trang 8.25 |
| Sao lưu tự động hỏng quá 3 ngày | Sao lưu tự động đang không chạy | Đã 3 ngày không lưu được bản sao lưu nào. Mở ứng dụng để kiểm tra thư mục sao lưu. | Không có; chạm mở trang 8.25 |
| Khi App Lock bật | Smart Warranty | Một bảo hành sắp hết hạn. Mở ứng dụng để xem. | Như khi không khóa |

- Icon notification là silhouette khiên đơn sắc; accent color `primary`.
- Nhiều nhắc trong cùng ngày được gộp: "3 bảo hành sắp hết hạn" (InboxStyle).
- "Không cần nhắc nữa" tắt nhắc hạn của đồ đó (`reminders_enabled = 0`). "Hoãn" không vượt hạn bảo hành (§8.9).
- Chạm "Xem" → `Chi tiết item` (back stack có Trang chủ). Chạm Thông báo bảo hành hoặc "Kiểm tra" → trang Kiểm tra (8.22) trên `Chi tiết item`. Action "Đã xong"/"Hoãn" chạy nền và cập nhật badge.

---

## 11. Accessibility

| Hạng mục | Yêu cầu cụ thể |
|---|---|
| Contrast | Mọi cặp token đã đo ở §4.1: chữ ≥ 4.5:1, viền control ≥ 3:1, cả light và dark |
| Màu không là tín hiệu duy nhất | StatusBadge luôn có icon + chữ; chart có nhãn giá trị |
| Screen reader | `Semantics` cho ItemCard ("Tivi Samsung 55 inch, phòng khách, bảo hành còn 12 ngày, nút"); icon trang trí cạnh chữ dùng `ExcludeSemantics`; icon-button có `tooltip` (làm label) |
| Thứ tự focus | Theo thứ tự thị giác; sau khi đổi màn, focus vào tiêu đề màn |
| Thông báo động | Snackbar, kết quả quét, lỗi lưu: `SemanticsService.announce`, không cướp focus |
| Text scale | Hỗ trợ tới 200%; test ở 100/130/200% |
| Touch | ≥ 48 dp (Comfort 56 dp), khoảng cách ≥ 8 dp |
| Thao tác cử chỉ | Mọi swipe/long-press có nút thay thế |
| Reduce motion | Tắt Hero/shimmer; giữ crossfade ngắn |
| Form | Label luôn hiển thị, helper text, lỗi nêu cách sửa, focus vào field lỗi đầu tiên sau khi bấm Lưu |
| Xác thực | Mật khẩu backup cho phép paste và password manager (`autofillHints: [AutofillHints.newPassword]`) |
| Ngôn ngữ | Văn bản ngắn gọn, tránh thuật ngữ ("Serial" kèm giải thích "Số máy, thường in trên tem sau máy") |

**Comfort View** (cho persona ông Hùng):
- Chữ × 1.3, touch target 56 dp.
- Label luôn hiện dưới icon.
- ItemCard bỏ hãng, giữ tên + trạng thái và tên phòng trên dòng riêng (để phân biệt đồ trùng tên).
- Không dùng thao tác vuốt làm hành động chính.
- Contrast tăng: `onSurfaceVariant` → `onSurface`.

---

## 12. Microcopy

### 12.1. Giọng văn

- Xưng "bạn", không xưng "quý khách". Câu ngắn, chủ động, nói lợi ích trước.
- Nút là động từ: "Lưu", "Quét hóa đơn", "Khôi phục". Không dùng "OK" mơ hồ.
- Lỗi không đổ lỗi cho người dùng: "Không đọc được hóa đơn" thay vì "Ảnh của bạn không hợp lệ".
- Không dùng chữ IN HOA toàn câu, không dùng dấu chấm than liên tiếp.

### 12.2. Từ vựng thống nhất

| Dùng | Không dùng |
|---|---|
| Đồ / đồ vật | Tài sản (chỉ dùng trong báo cáo bảo hiểm), sản phẩm, item |
| Hóa đơn | Biên lai, receipt |
| Phiếu bảo hành | Thẻ BH, warranty card |
| Hết hạn bảo hành | Hết BH, expired |
| Sao lưu / Khôi phục | Backup / Restore (chỉ trong tên tệp) |
| Nhắc hạn (mốc hẹn lưu trong app) | Reminder, thông báo nhắc nhở |
| Thông báo (thứ hệ điều hành hiện ra từ một nhắc hạn) | Dùng "thông báo" để chỉ nhắc hạn |

### 12.3. Định dạng thời gian còn lại

| Còn lại | Hiển thị |
|---|---|
| > 365 ngày | "Còn 1 năm 2 tháng" |
| 31–365 ngày | "Còn 5 tháng" |
| 2–30 ngày | "Còn 12 ngày" |
| 1 ngày | "Còn 1 ngày" |
| 0 (ngày cuối, vẫn còn bảo hành) | "Hôm nay là ngày cuối bảo hành" |
| < 0 | "Hết hạn 3 tháng trước" ("Hết hạn hôm qua" khi -1) |

| Không có dữ liệu | "Chưa có thông tin bảo hành" |

Hạn bảo hành tính cả ngày cuối: ngày đó trạng thái vẫn là Sắp hết, từ hôm sau mới là Đã hết.

Quy tắc làm tròn: từ 31 ngày trở lên tính theo tháng lịch và làm tròn xuống, chỉ hiện năm/tháng khác 0 (đúng 12 tháng hiện "Còn 1 năm"; 1 năm 0 tháng không hiện "0 tháng"). Quá hạn dùng cùng quy tắc: "Hết hạn 2 ngày trước" (2–30 ngày), "Hết hạn 3 tháng trước" (> 30 ngày).

Tất cả chuỗi nằm trong ARB và dùng `intl` plural/select. Chuỗi cố định trong code bị chặn bằng lint.

---

## 13. Luồng chính (user flow)

### 13.1. Thêm đồ bằng hóa đơn (J1)

```mermaid
flowchart LR
  A["FAB Thêm đồ"] --> B["Quick Add"]
  B --> C{"Quyền camera?"}
  C -- chưa --> C1["Mồi quyền<br/>Cho phép / Chọn ảnh"] --> D
  C -- có --> D["Camera (MVP)<br/>Document scanner (v1.1)"]
  D --> E["Đang đọc… (≤3s)"]
  E --> F["Xem lại OCR<br/>trường highlight"]
  F --> G["Đặt tên + bảo hành"]
  G --> H["Lưu"]
  H --> I{"Item đầu tiên<br/>có bảo hành?"}
  I -- có --> J["Mồi quyền thông báo"] --> K
  I -- không --> K["Chi tiết item<br/>Snackbar: Đã lưu · sẽ nhắc trước 30 ngày"]
```

Số thao tác tối thiểu: FAB → Quét hóa đơn → chụp → xác nhận ảnh → nhập tên (nếu chưa có) → chip 24 tháng → Lưu = **7 chạm**.

### 13.2. Từ notification tới xử lý (J3)

```mermaid
flowchart LR
  N["Notification: Còn 7 ngày"] -->|Xem| D["Chi tiết item"]
  N -->|Hoãn 7 ngày| S["Cập nhật nền + toast hệ thống"]
  D --> O["Mở hóa đơn"] --> SH["Chia sẻ cho trung tâm bảo hành"]
  D --> C["Gọi bảo hành"]
  D --> R["Ghi lại sửa chữa (v1.1)"]
```

### 13.3. Chạm vào giới hạn Premium

```mermaid
flowchart LR
  X["Hành động PRO<br/>(Xuất PDF / item 26 / Sao lưu kèm tệp)"] --> P["Paywall<br/>lợi ích tương ứng ở dòng đầu"]
  P -->|Mua/Thử| OK["Quay lại đúng bước đang làm<br/>và tự thực hiện tiếp"]
  P -->|Đóng| BACK["Quay lại, dữ liệu đang nhập vẫn giữ"]
```

---

## 14. Asset & bàn giao

| Hạng mục | Quy định |
|---|---|
| Icon | Phosphor (Regular/Fill) qua `AppIcons`. Danh sách icon danh mục: `Television`, `DeviceMobile`, `Laptop`, `Fan` (máy lạnh), `WashingMachine`, `Snowflake` (tủ lạnh), `Drop` (máy lọc nước), `Car`, `Lightning` (điện/inverter), `Armchair`, `Wrench`, `Diamond`, `Package` (khác) |
| Illustration | SVG (`flutter_svg`), 2 màu theo token (`primary`, `secondary`), có bản dark; tối đa 8 hình (onboarding ×3, empty ×4, paywall ×1) |
| Font | `assets/fonts/BeVietnamPro-{Regular,Medium,SemiBold,Bold}.ttf`, kèm license OFL |
| App icon | Khiên bo tròn + dấu check bên trong, nền teal `#0F766E`, adaptive icon + monochrome (Android 13 themed icon) |
| Code theme | `lib/app/theme/`: `color_schemes.dart`, `status_colors.dart`, `viewer_colors.dart`, `typography.dart`, `spacing.dart`, `motion.dart`, `comfort.dart`, `phosphor_icons.dart`, `app_theme.dart` |
| Widget catalog | Màn "Design gallery" (`/design-gallery`, `lib/features/gallery/design_gallery.dart`) chỉ có trong flavor `dev`; dùng cho golden test |
| Golden test | ItemCard × 4 trạng thái × light/dark × text scale 1.0/2.0; StatusBadge; WarrantyRing; Comfort View; form có lỗi; paywall (`test/goldens/`, light/dark) |

---

## 15. Checklist trước khi bàn giao

- [ ] Không dùng emoji làm icon; một bộ icon Phosphor, nét thống nhất.
- [ ] Màu lấy từ token (`Theme.of(context)`), không có hex trong widget.
- [ ] Contrast chữ ≥ 4.5:1 và viền control ≥ 3:1, đã kiểm cả light và dark.
- [ ] Trạng thái bảo hành luôn có icon + chữ.
- [ ] Touch target ≥ 48 dp, khoảng cách ≥ 8 dp; Comfort View 56 dp.
- [ ] Mỗi màn có đúng 1 CTA chính.
- [ ] Mọi swipe/long-press có nút thay thế.
- [ ] Pressed feedback ≤ 100 ms; nút async có trạng thái loading và disable.
- [ ] Reduce motion và text scale 200% không vỡ layout.
- [ ] TalkBack đọc đúng thứ tự, label có nghĩa, trạng thái (selected/expanded) được thông báo.
- [ ] Form: label luôn hiển thị, lỗi dưới field kèm cách sửa, focus vào field lỗi đầu tiên.
- [ ] Xóa có Undo; rời form chưa lưu phải xác nhận; hành động nguy hiểm tách riêng và màu đỏ.
- [ ] SafeArea cho FAB, bottom bar, PrimaryBar; nội dung cuối list không bị che.
- [ ] Test trên phone 360 dp, phone lớn, tablet, cả dọc và ngang.
- [ ] Empty state và error state có nội dung riêng cho từng màn.
- [ ] Paywall có nút đóng, Khôi phục giao dịch, điều khoản dùng thử rõ ràng.
