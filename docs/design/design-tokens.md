# Smart Warranty – Design tokens

Nguồn: `docs/UI_UX_DESIGN.md` §4 và các màn hình mockup trong thư mục này (`01-…` đến `19-…`).
Phong cách: Soft UI trên Material 3 · Font Be Vietnam Pro · lưới 4 dp.
Quy tắc: không viết hex trực tiếp trong widget, luôn dùng token qua `Theme.of(context)`.

Các token đánh dấu **(mockup)** được thêm khi vẽ mockup; `UI_UX_DESIGN.md` §4.1 đã có đủ các token này. Khi hai tài liệu lệch nhau, `design-tokens.md` là bản chuẩn.

---

## 1. Màu sắc

### 1.1. Light

| Token | Hex | Dùng cho |
|---|---|---|
| `primary` | `#0F766E` | Nút chính, link, tab active, thanh tiến trình |
| `onPrimary` | `#FFFFFF` | Chữ/icon trên `primary` (5.47:1) |
| `primaryContainer` | `#E3F4F1` | Chip chọn, thẻ nhấn (giọt tab active dùng `primary` 16%) |
| `onPrimaryContainer` | `#0B4F4A` | Chữ trên `primaryContainer` |
| `secondary` | `#C2410C` | CTA nhấn (Premium, xuất PDF), tối đa 1 chỗ mỗi màn |
| `onSecondary` | `#FFFFFF` | Chữ trên `secondary` (5.18:1) |
| `surface` / `background` | `#F6FAF9` | Nền app |
| `surfaceContainerLowest` | `#FFFFFF` | Card |
| `surfaceContainer` | `#EEF4F3` | Nền ô nhập, nền track |
| `surfaceContainerHigh` | `#FFFFFF` | Dialog, date/time picker, bottom sheet (nâng bằng `e3`) |
| `surfaceContainerHighest` | `#E3ECEA` | Mặt đồng hồ time picker (`primary` 4.55:1) |
| `onSurface` | `#0F172A` | Chữ chính (16.97:1) |
| `onSurfaceVariant` | `#475569` | Chữ phụ, label (7.2:1) |
| `outline` | `#6B7F7C` | Viền input, viền nút outline (4.24:1) |
| `outlineVariant` | `#CBD5D3` | Divider, chỉ để phân cách |
| `error` | `#B91C1C` | Lỗi, xóa, nút hủy dữ liệu |
| `onError` | `#FFFFFF` | Chữ/icon trên `error` |
| `errorContainer` | `#FEE2E2` | Nền banner lỗi |
| `onErrorContainer` | `#7F1D1D` | Chữ/icon trên `errorContainer` |
| `scrim` | `#0F172A` @ 40% | Lớp phủ sau dialog, picker, bottom sheet (đặt qua `barrierColor`, mặc định Flutter là đen 54%) |

### 1.2. Dark

Giảm bão hòa, không đảo màu. Phân lớp bằng màu `surfaceContainer*` sáng dần, không dùng bóng.

| Token | Hex | Ghi chú |
|---|---|---|
| `primary` | `#5EEAD4` | 11.32:1 trên `surface` |
| `onPrimary` | `#042F2E` | 9.78:1 trên `primary` |
| `primaryContainer` | `#14352F` | **(mockup)** |
| `onPrimaryContainer` | `#B5F3EA` | **(mockup)** |
| `secondary` | `#FDBA74` | |
| `onSecondary` | `#2B1404` | **(mockup)** chữ trên nút cam |
| `surface` / `background` | `#0B1514` | Chữ `#E6F2F0`: 16.19:1 |
| `surfaceContainerLowest` | `#13201F` | Card (14.61:1) |
| `surfaceContainer` | `#1A2B29` | **(mockup)** bottom bar, ô nhập |
| `surfaceContainerHigh` | `#223533` | Dialog, date/time picker, bottom sheet. Chữ chính 11.28:1, chữ phụ 5.88:1 |
| `surfaceContainerHighest` | `#2C4340` | Mặt đồng hồ time picker. Chữ chính 9.24:1, chữ phụ 4.81:1 |
| `onSurface` | `#E6F2F0` | |
| `onSurfaceVariant` | `#9FB3B0` | 7.61:1 |
| `outline` | `#6E8C88` | 4.6:1 |
| `outlineVariant` | `#2A3D3B` | Divider |
| `error` | `#FCA5A5` | |
| `onError` | `#3B1A1A` | Chữ/icon trên `error` |
| `errorContainer` | `#3B1A1A` | |
| `onErrorContainer` | `#FECACA` | |
| `scrim` | `#0F172A` @ 40% | Giống light. `outline` trên card đã phủ: 4.75:1 |

### 1.3. Trạng thái bảo hành (`StatusColors`)

Luôn đi kèm icon và chữ, không dùng màu đơn thuần.

| Trạng thái | Icon (Phosphor) | Light: chữ / nền | Dark: chữ / nền |
|---|---|---|---|
| `ACTIVE` · Còn bảo hành | `ShieldCheck` | `#166534` / `#DCFCE7` | `#86EFAC` / `#14352A` |
| `EXPIRING_SOON` · Sắp hết | `Clock` | `#92400E` / `#FEF3C7` | `#FCD34D` / `#3A2E10` |
| `EXPIRED` · Đã hết | `ShieldSlash` | `#991B1B` / `#FEE2E2` | `#FCA5A5` / `#3B1A1A` |
| `NONE` · Chưa có thông tin | `Question` | `#334155` / `#E2E8F0` | `#CBD5E1` / `#243231` |

Dynamic color (Material You) mặc định tắt. Khi bật, chỉ nhóm `primary` (`primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`) đổi theo hình nền, `StatusColors` giữ nguyên.

### 1.4. Màu biểu đồ vòng **(mockup)**

Dùng cho vòng "Tổng quan bảo hành" ở Trang chủ. Là màu đồ họa (không phải chữ), cần ≥ 3:1 so với nền thẻ. Mỗi đoạn luôn có chú giải chữ bên cạnh.

| Token | Light | Dark | Nghĩa |
|---|---|---|---|
| `ringActive` | `#16A34A` | `#34D399` | Còn bảo hành |
| `ringExpiring` | `#D97706` | `#FBBF24` | Sắp hết |
| `ringExpired` | `#DC2626` | `#F87171` | Đã hết |

### 1.5. Màu riêng của trình xem hóa đơn **(mockup)**

Màn xem hóa đơn luôn nền tối, không đổi theo theme.

| Vai trò | Hex |
|---|---|
| Nền | `#0B0F14` |
| Thanh dưới | `#131A22` |
| Chữ | `#F1F5F9` |
| Chữ phụ | `#CBD5E1` |
| Nút xóa | `#FCA5A5` |
| Giấy hóa đơn | `#F8FAFC` |

---

## 2. Typography

Font: **Be Vietnam Pro** (Regular 400, SemiBold 600, Bold 700 dùng trong bảng dưới; Medium 500 cũng được đóng gói), đóng gói vào asset. Fallback: Roboto (Android), SF Pro (iOS).
Chữ số trong giá, ngày, đếm ngược dùng tabular figures: `FontFeature.tabularFigures()`.
Tối thiểu 14 sp cho chữ phụ, 16 sp cho body. Hỗ trợ text scale hệ thống tới 200%.

| Role (M3) | Size / line height | Weight | Dùng cho |
|---|---|---|---|
| `displaySmall` | 36 / 44 | 700 | Số lớn (tổng giá trị, số đồ) |
| `headlineSmall` | 24 / 32 | 700 | Tiêu đề màn hình |
| `titleLarge` | 22 / 28 | 600 | AppBar, tên item ở chi tiết |
| `titleMedium` | 16 / 24 | 600 | Tên item trong list, tiêu đề card |
| `titleSmall` | 14 / 20 | 600 | Tiêu đề nhóm/mục con, letterSpacing 0.1 |
| `bodyLarge` | 16 / 24 | 400 | Nội dung, input |
| `bodyMedium` | 14 / 20 | 400 | Mô tả phụ, metadata |
| `labelLarge` | 14 / 20 | 600 | Nút, nhãn ô nhập, nhãn ngắn trong thẻ |
| `labelMedium` | 12 / 16 | 600 | Badge, chip (luôn kèm icon) |
| `bodySmall` | 14 / 20 | 400 | Chú thích, điều khoản, lỗi và gợi ý của ô nhập (thay mặc định 12 của Material) |
| `labelSmall` | 12 / 16 | 500 | Badge ngắn, nhãn trục |

12 sp chỉ dùng cho badge ngắn và nhãn trục. Ngoại lệ: nhãn thanh điều hướng dưới giữ 12 sp để 4 nhãn không bị ngắt dòng.

Ngoại lệ trong mockup: cụm "Còn 1 năm 11 tháng" ở Chi tiết đồ dùng 20 / 28 để không xuống dòng trên màn 360 dp.

---

## 3. Spacing, radius, elevation

### 3.1. Spacing (lưới 4 dp)

| Token | dp |
|---|---|
| `xs` | 4 |
| `sm` | 8 |
| `md` | 12 |
| `lg` | 16 |
| `xl` | 24 |
| `2xl` | 32 |
| `3xl` | 48 |
| `pageTop` | 20 |

`pageTop`: khoảng từ đầu trang tab đến tiêu đề. Lề cuối `AppBar.actions`: `xs` (4 dp). Padding dọc thẻ/hàng: `md` (12 dp), riêng `item_card` giữ 10 dp cho list dày. Badge dạng pill dùng `Radii.full`; viền control tương tác dùng `outline` (đủ tương phản), `outlineVariant` chỉ cho đường phân cách.

Lề màn hình: 16 dp (phone) · 24 dp (≥ 600 dp) · nội dung tối đa 720 dp.
Khoảng giữa section: 24 dp. Giữa item trong list: 8 dp.

### 3.2. Radius

| Token | dp | Dùng cho |
|---|---|---|
| `sm` | 8 | Chip, badge |
| `md` | 12 | Input, nút nhỏ |
| `lg` | 16 | Card, nút chính |
| `xl` | 24 | Bottom sheet, thẻ hero |
| `full` | 999 | FAB, avatar, search bar |
| `bar` | 28 | Bottom bar nổi |

### 3.3. Elevation

| Token | Bóng đổ (light) | Dùng cho |
|---|---|---|
| `e0` | không | Phẳng |
| `e1` | `0 1 2 rgba(15,23,42,.06), 0 2 8 rgba(15,23,42,.06)` | Card |
| `e2` | `0 -4 16 rgba(15,23,42,.10)` | Thanh dính, FAB |
| `e3` | `0 8 32 rgba(15,23,42,.16)` | Bottom sheet, dialog |

Bottom bar nổi tô màu thương hiệu, không viền (nền surface lẫn vào card ở cả hai chế độ). Light: nền `primary`, chữ và icon `onPrimary`, elevation 6 của Material (gần `e3`) với màu bóng của `e1`–`e3`. Dark: nền `primary` 35% trộn trên `surface`, chữ và icon `onSurface`, không bóng. Giọt sau tab đang chọn: màu chữ của bar, 20%.

Dark mode không dùng bóng. Phân lớp bằng màu `surfaceContainer*`. Dialog, picker và bottom sheet ở dark có thêm viền 1 dp `outline` (3.55:1 với nền hộp thoại) để tách khỏi lớp phủ.

### 3.4. Kích thước tương tác và icon

| Mục | Giá trị |
|---|---|
| Touch target | ≥ 48 × 48 dp (Comfort View 56 dp), khoảng cách giữa các target ≥ 8 dp |
| Icon | 16 (trong badge) · 20 (trong nút) · 24 (mặc định) · 32 (empty nhỏ) · 96 (illustration) |
| Bộ icon | Phosphor qua `AppIcons` (`lib/app/theme/phosphor_icons.dart`), Regular nét 1.5; Fill cho trạng thái active |

---

## 4. Motion

| Token | Thời lượng | Easing | Dùng cho |
|---|---|---|---|
| `motion.fast` | 120 ms | `easeOut` | Pressed, toggle, checkbox |
| `motion.base` | 220 ms | `easeOutCubic` (vào) / 150 ms `easeIn` (ra) | Mở rộng section, chip, crossfade |
| `motion.exit` | 150 ms | `easeIn` | Chiều ra của `motion.base` |
| `motion.page` | 300 ms | `easeOutCubic` | Animation trong một màn (kể cả giọt của bottom bar), không dùng cho chuyển màn |
| `motion.loadingDelay` | 300 ms | không | Chờ trước khi hiện spinner của dữ liệu cục bộ |
| `motion.reduced` | 100 ms | `easeOut` | Thời lượng khi Reduce motion bật |
| `motion.celebrate` | 2000 ms | tuyến tính | `ConfettiBurst` |
| `motion.wiggle` | 500 ms | sin tắt dần | Lắc nhẹ gọi chú ý |
| `motion.draw` | 600 ms | `easeInOutCubic` | `DrawnCheck` |
| `motion.shimmer` | 1200 ms | `easeInOut` | Vệt sáng một lần trên nút mua (paywall) |

Ba tầng: Ăn mừng (`ConfettiBurst`: mua Pro, restore thành công, sao lưu thành công, mỗi item mới), Xác nhận (`DrawnCheck` + haptic), Vi mô (≤ 220 ms, trừ `CountUp` dùng `motion.page`). Không hiệu ứng nào lặp vô hạn; không ăn mừng khi app không chắc thành công; không âm thanh.

Chuyển màn và Hero theo nền tảng (450 ms, predictive back) qua `MotionPageTransitionsBuilder`; Hero bay theo thời lượng route, không có token riêng. `motionDuration` và `motionStyle` áp `motion.reduced` khi Reduce motion bật.

Exit nhanh hơn enter (~65%). Animation phải ngắt được. Khi Reduce motion bật: bỏ Hero, chỉ giữ crossfade ≤ 100 ms; `ConfettiBurst` không vẽ, `DrawnCheck` là icon tĩnh, `CountUp` hiện số cuối ngay.

Haptic: `lightImpact` khi chọn chip hoặc đánh dấu xong; `mediumImpact` khi lưu thành công hoặc quét được mã; `heavyImpact` chỉ trước hành động xóa vĩnh viễn.

---

## 5. Comfort View

Chế độ cho người lớn tuổi. Tăng chữ × 1.3 (`TextScaler`), touch target 56 dp, luôn hiện label dưới icon, ItemCard bỏ hãng và chỉ giữ tên phòng trên dòng riêng, không dùng vuốt làm hành động chính, và đổi `onSurfaceVariant` thành `onSurface`.

---

## 6. Ánh xạ sang Flutter

```text
lib/app/theme/
  color_schemes.dart   # §1.1, §1.2 (lightColorScheme, darkColorScheme)
  status_colors.dart   # §1.3, §1.4 (StatusColors ThemeExtension, gồm ringActive/ringExpiring/ringExpired)
  viewer_colors.dart   # §1.5 (ViewerColors, trình xem luôn nền tối)
  typography.dart      # §2
  spacing.dart         # §3.1, §3.2 (Space, Radii)
  shadows.dart         # §3.3 (Shadows.e1, Shadows.e2; e1Of/e2Of trả null ở dark)
  motion.dart          # §4: Motion (fast, base, exit, page, loadingDelay, reduced + curve), motionDuration, motionStyle, motionHero, MotionPageTransitionsBuilder, AppHaptics
  comfort.dart         # §5 (comfortTextScaler ×1.3 tối đa 2.0, comfortTouchTarget 56, ComfortMode)
  phosphor_icons.dart  # §3.4 (AppIcons)
  app_theme.dart       # buildTheme(brightness, {comfort, dynamicScheme})
```

Elevation `e3` (§3.3) chưa có hằng số trong code.
