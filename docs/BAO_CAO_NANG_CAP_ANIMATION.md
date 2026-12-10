# Báo cáo nâng cấp Animation, Transition và Hiệu ứng

Ngày: 2026-12-10 · Nhánh `main` @ `424843b` (app `1.1.7+18`, `pubspec.yaml:19`) · Nền tảng: Android (chỉ có `android/`).
Đây là báo cáo **read-only**: không file source, config hay dependency nào bị sửa.

Tài liệu liên quan đã có: spec motion `docs/UI_UX_DESIGN.md` §4.4 (dòng 193–212), token `docs/design/design-tokens.md` §4 (dòng 180–192, ghi chú dòng 218), audit UI/UX trước `docs/ui-ux-audit/00-report.md` §5.8 và các file `docs/ui-ux-audit/screens/*.md`. Báo cáo này dựa trên audit đó: mục nào audit trước chấm KEEP thì chỉ đề xuất lại khi có lý do mới, và ghi rõ lý do.

Quy ước: **P0** = sửa/ảnh hưởng lớn, **P1** = nên làm, **P2** = nice to have. Effort **S** < nửa ngày, **M** 1–2 ngày, **L** > 2 ngày.

---

## 1. Tóm tắt tổng quan

App đã có một motion system nhỏ nhưng đúng hướng: `lib/app/theme/motion.dart` gom token (`Motion.fast` 120 ms, `Motion.base` 220 ms, `Motion.page` 300 ms, `Curves.easeOut`/`easeOutCubic`) và helper reduce motion (`reduceMotion`, `motionDuration` cắt về ≤ 100 ms, `motionHero` bỏ Hero). Mọi animation **tự viết** trong `lib/` đều đi qua helper này; không có magic number về thời lượng animation trong `lib/features`. Phong cách "calm, soft modern utility" của spec được giữ: không stagger, không chart animation, không overshoot.

Lỗ hổng chính nằm ở **animation do framework vẽ**: page transition, bottom sheet, dialog, `ExpansionTile`, FAB extended. Package `material_ui` (bản 1.12.0 đang resolve) không đọc `MediaQuery.disableAnimations` ở đâu cả, nên khi người dùng bật "Xóa hiệu ứng động" trên Android, app vẫn chạy chuyển màn 450 ms. Đây là vấn đề accessibility duy nhất mức P0.

Không cần thêm dependency nào. Mọi đề xuất dùng API có sẵn của Flutter/`material_ui`.

**Top 5 đề xuất đáng làm nhất**

| # | ID | Đề xuất | Priority | Effort |
|---|---|---|---|---|
| 1 | A1 | Page transition tôn trọng Reduce motion (crossfade ≤ 100 ms), giữ predictive back khi không bật | P0 | S |
| 2 | B1 | FAB "Thêm đồ" ở Home co/giãn có animation thay vì nhảy bề rộng mỗi lần cuộn | P1 | S |
| 3 | B2 | Spinner trễ 300 ms cho các màn tải dữ liệu local, tránh nháy spinner | P1 | S |
| 4 | B3 | Haptic đúng spec §4.4: chip lọc Home, ngưỡng swipe Reminders, `heavyImpact` trước Xóa toàn bộ dữ liệu | P1 | S |
| 5 | B4 | Giảm chi phí blur nền ảnh ở Item detail (decode nhỏ + `RepaintBoundary`) | P1 | S |

---

## 2. Hiện trạng codebase

### 2.1. SDK và package liên quan UI/animation

| Package | Khai báo (`pubspec.yaml`) | Ghi chú |
|---|---|---|
| Dart SDK | `^3.14.0` (dòng 21) | |
| Flutter | 3.50.1 | Theo CI (`.github/workflows/ci.yml`, CLAUDE.md) |
| `material_ui` | `^1.1.0` (dòng 32), resolve **1.12.0** | Thư viện Material tách khỏi framework; import qua `package:material_ui/material_ui.dart` |
| `go_router` | `^18.1.4` (dòng 39) | `StatefulShellRoute.indexedStack` |
| `flutter_riverpod` | `^3.5.0` (dòng 37) | Provider viết tay |
| `dynamic_color` | `^2.1.0` (dòng 71) | Màu hệ thống |
| `flutter_svg` | `^2.5.0` (dòng 75) | Illustration onboarding, empty state |
| `phosphor_flutter` | `^2.1.0` (dòng 48) | Chỉ để bundle font icon, glyph qua `AppIcons` |
| `animations`, `flutter_animate`, `lottie`, `rive`, `shimmer`, `simple_animations` | **không có** | |

### 2.2. Cấu trúc

- **Kiến trúc**: feature-first, mỗi feature `lib/features/<name>/{domain,application,data,presentation}` + `providers.dart`. State: Riverpod `Provider`/`Notifier` viết tay.
- **Theme**: `lib/app/theme/` gồm `app_theme.dart` (`buildTheme`), `color_schemes.dart`, `spacing.dart` (`Space`, `Radii`), `typography.dart`, `status_colors.dart`, `shadows.dart`, `comfort.dart`, `motion.dart`, `viewer_colors.dart`, `phosphor_icons.dart`. `buildTheme` **không** đặt `pageTransitionsTheme` (`app_theme.dart:27-145`).
- **Routing** (`lib/app/router.dart`): shell 4 tab (`StatefulShellRoute.indexedStack`, dòng 87) trong `AppShell` (`lib/app/shell/app_shell.dart`) với `NavigationBar`.

| Nhóm | Route → Page (`router.dart`) |
|---|---|
| Ngoài shell | `/onboarding` → `OnboardingPage` (76), `/backup` → `BackupWizardPage` (80), `/restore` → `RestoreWizardPage` (84) |
| Tab | `/` → `HomePage` (92), `/reminders` → `RemindersPage` (98), `/reports` → `ReportsPage` (106), `/settings` → `SettingsPage` (114) |
| Con của Settings | `categories-rooms` → `ClassifierManagementPage` (118), `household` → `HouseholdPage` (122), `csv-import` → `CsvImportPage` (126), `csv-export` → `CsvExportPage` (130), `diagnostics` → `DiagnosticsPage` (134), `recently-deleted` → `RecentlyDeletedPage` (138) |
| Phủ thanh tab | `/design-gallery` (149, dev), `/reports/export` → `ReportExportPage` (153), `/legal/:doc` → `LegalPage` (157), `/paywall` → `PaywallPage` (166), `/reminder/new`, `/reminder/:id/edit` (172, 177), `/item/new` (182), `/item/scan-code` → `CodeScanPage` (187), `/item/scan-review` → `ScanReviewPage` (191), `/item/:id` (195), `/item/:id/reminders` (200), `/item/:id/support` (205), `/item/:id/edit` (210), `/attachment/:id` (215) |

- **Widget dùng chung** (`lib/core/widgets/`): `form_widgets.dart` (`revealField`, `PrimaryBar`, `CollapsibleSection`), `app_sheet.dart` (`showAppSheet`, cửa duy nhất mở bottom sheet), `saved_snack_bar.dart`, `undo_delete.dart`, `empty_state.dart`, `error_state.dart`, `app_segmented_button.dart`, `app_icon_button.dart`, `discard_dialog.dart`, `step_progress.dart`, `notice_card.dart`…
- **Lock**: `LockGate` (`lib/features/lock/presentation/lock_gate.dart`) bọc mọi route.

### 2.3. Animation đang dùng

| Loại | Vị trí | Token / reduce motion |
|---|---|---|
| Token + helper | `lib/app/theme/motion.dart:4-27` | Nguồn duy nhất |
| `Scrollable.ensureVisible` (cuộn tới field lỗi) | `lib/core/widgets/form_widgets.dart:36-41` | `Motion.base`, `Motion.curve`, có |
| `AnimatedSize` (section gập/mở) | `lib/core/widgets/form_widgets.dart:536-554` | `Motion.base`, có |
| `Scrollable.ensureVisible` (Overview → list) | `lib/features/items/presentation/home_page.dart:52-60` | `Motion.page`, có |
| `SliverFloatingHeader` (thanh search) | `home_page.dart:187-193` | `Motion.base`, có |
| `SliverFloatingHeader` (segment, chữ ≥ 130%) | `lib/features/reminders/presentation/reminders_page.dart:361-367` | `Motion.base`, có |
| `ensureVisible` chip ngang + tắt animation avatar chip | `lib/features/items/presentation/home_filter_bar.dart:178-183, 195-197` | `Motion.base`, có (tắt avatar có chủ đích, comment 193-194) |
| `PageController.animateToPage` + `AnimatedContainer` dots | `lib/features/onboarding/presentation/onboarding_page.dart:34-38, 172-181` | `Motion.page`/`Motion.fast`, có |
| `TweenAnimationBuilder` (sweep vòng trạng thái) | `lib/features/warranty/presentation/warranty_ring.dart:44-48` | `Motion.page`, có |
| `Hero` ảnh item list → detail | `lib/features/items/presentation/item_card.dart:134`, `item_detail_widgets.dart:122` | `motionHero`, bỏ khi reduce |
| Page transition | Mặc định `material_ui`: `PredictiveBackPageTransitionsBuilder` → `FadeForwardsPageTransitionsBuilder` **450 ms** | **Không** theo token, **không** theo reduce |
| Bottom sheet | `lib/core/widgets/app_sheet.dart:19-26` (mặc định 250 ms vào / 200 ms ra) | Không theo reduce |
| Dialog | ~25 lời gọi `showDialog` (mặc định 150 ms) | Không theo reduce |
| `ExpansionTile` | `lib/features/reports/presentation/reports_page.dart:492` (mặc định của tile) | Không theo token/reduce |
| `Dismissible` swipe | `lib/features/reminders/presentation/reminder_card.dart:230-261` | Framework |
| `FloatingActionButton.extended(isExtended:)` | `home_page.dart:282-290` | **Không animate** (xem B1) |

Không tìm thấy trong `lib/`: `AnimationController`, `*TickerProviderStateMixin`, `AnimatedBuilder`, `AnimatedSwitcher`, `AnimatedCrossFade`, `AnimatedOpacity`, `AnimatedList`, `PageRouteBuilder`, `CustomTransitionPage`, `RepaintBoundary`, `BackdropFilter`, `RefreshIndicator`. Vì không có controller nào, **không có rủi ro quên `dispose`**.

### 2.4. Haptic, loading, empty/error, ripple

| Nhóm | Hiện trạng |
|---|---|
| Haptic | 5 chỗ: `item_form_page.dart:731` (light, chip tháng BH), `item_saved.dart:31` (medium, lưu thành công), `reminders_page.dart:88` (light, Done), `code_flow.dart:32` (medium, tra được mã), `scan_review_page.dart:422` (light, chip BH). Không có `heavyImpact`, không có `selectionClick`. |
| Loading | ~30 chỗ `Center(child: CircularProgressIndicator())`, ví dụ `home_page.dart:275`, `reminders_page.dart:197`, `item_detail_page.dart:111`, `reports_page.dart:72`. Skeleton tĩnh (không nhấp nháy): `attachment_strip.dart:251-281`, `scan_review_page.dart:683-707`. Progress tuyến tính: backup/restore/export. |
| Empty / Error | `EmptyState`, `ErrorState` (`lib/core/widgets/`), xuất hiện tức thì. |
| Ripple | `InkWell` mặc định (splash của M3 trên Android). Không đặt `splashFactory`. |
| SnackBar | `showAppSnackBar` (`saved_snack_bar.dart:5-22`): 4 s, 5 s khi có action. Đúng guideline 3–5 s. |
| Scroll physics | Mặc định; chỉ đổi khi pinch/zoom ở viewer (`attachment_pages.dart:340, 348`, `attachment_viewer_page.dart:199`) và `NeverScrollableScrollPhysics` ở `item_detail_page.dart:303`. |

---

## 3. Các vấn đề phát hiện

### 3.1. Nhất quán

1. **Token chỉ phủ animation tự viết.** Chuyển màn 450 ms (`FadeForwardsPageTransitionsBuilder.kTransitionMilliseconds`, `material_ui` `page_transitions_theme.dart:623`), sheet 250/200 ms (`bottom_sheet.dart:29-30`), dialog 150 ms (`dialog.dart:1934`). Spec ghi `motion.page` = 300 ms và `motion.hero` = 350 ms; Hero thực tế bay theo thời lượng route, tức 450 ms.
2. **Spec và code lệch nhau ở 3 token**: `motion.hero`, `motion.stagger` và exit 150 ms `easeIn` có trong `design-tokens.md` §4 nhưng không có hằng số trong `motion.dart` (chính `design-tokens.md:218` đã ghi nhận). Audit trước (`00-report.md` §5.8) đề nghị bỏ `motion.stagger`; báo cáo này đồng ý.
3. **Hai widget gập/mở cho cùng một việc**: `CollapsibleSection` (theo token, `form_widgets.dart:502`) và `ExpansionTile` (`reports_page.dart:492`, theo mặc định framework).
4. **Hai kiểu "đang tải lại"**: preview PDF giảm opacity tức thì xuống 0.4 (`report_export_page.dart:403-404`), các chỗ khác thay hẳn bằng spinner.
5. Không có magic number thời lượng animation trong `lib/features`. Các `Duration` khác là timeout/debounce nghiệp vụ (ví dụ `searchDebounce` 300 ms, `home_filter_bar.dart:18`), không phải motion.

### 3.2. Chuyển trạng thái đột ngột (thiếu motion)

| Chỗ | File | Mức |
|---|---|---|
| FAB extended nhảy bề rộng mỗi lần đổi hướng cuộn | `home_page.dart:282-290` (FAB của `material_ui` chỉ thêm/bớt label, `floating_action_button.dart:591-592`) | Thấy rõ, lặp lại thường xuyên |
| Spinner nháy khi DB trả về gần như tức thì | ~30 chỗ, ví dụ `home_page.dart:275` | Nháy ngắn khi mở tab/màn |
| Ảnh thumbnail hiện "bụp" khi giải mã xong | `item_card.dart:152-157` | Nhẹ, nhiều card cùng lúc |
| Ảnh lớn ở detail hiện "bụp" (khung giữ chỗ đã đúng kích thước) | `item_detail_widgets.dart:89-118` | Nhẹ |
| Overview card ẩn/hiện khi gõ tìm kiếm làm list nhảy | `home_page.dart:107-115, 231-241` | Trung bình |
| Skeleton OCR → các field kết quả | `scan_review_page.dart:279-282` | Nhẹ |
| Preview PDF: opacity 1 → 0.4 và đổi ảnh tức thì | `report_export_page.dart:399-414` | Nhẹ |
| Đổi segment Reminders | `reminders_page.dart:55-62, 219-252` | Nhẹ |
| Đổi tab bottom nav | `router.dart:87` (`indexedStack`) | Nhẹ; đúng mặc định Android |

### 3.3. Micro-interaction và haptic

So với spec §4.4 (`UI_UX_DESIGN.md:209-212`):
- `lightImpact` khi chọn chip: có ở form và scan review, **thiếu** ở chip trạng thái Home (`home_filter_bar.dart:198-200`).
- `heavyImpact` trước hành động xóa vĩnh viễn: **thiếu**. Hành động xóa vĩnh viễn duy nhất là "Xóa toàn bộ dữ liệu" (`danger_zone.dart:69-84`, nút ở dòng 144). Xóa item là xóa mềm có Undo, không thuộc nhóm này.
- Swipe Reminders không có phản hồi khi vượt ngưỡng 0.6 (`reminder_card.dart:236-239`); người dùng chỉ biết hành động đã chạy khi SnackBar hiện.
- FAB, nút, toggle: ripple + state layer M3 mặc định, đủ.

### 3.4. Hiệu năng

1. **Blur sigma 24 trên ảnh full-size** ở Item detail (`item_detail_widgets.dart:98-109`). Ảnh lưu có cạnh dài tối đa 1600 px (`lib/core/files/attachment_processor.dart:12`) và `Image.memory` không đặt `cacheWidth`, nên GPU blur một texture lớn hơn nhiều so với vùng 220 dp hiển thị. Widget này nằm trong `motionHero`, nên blur được vẽ lại mỗi frame trong lúc Hero bay và khi cuộn. Rủi ro jank trên máy yếu. Chi phí thật cần đo bằng DevTools; không xác định được chỉ từ code.
2. **Blur sigma 8 trên ảnh hóa đơn** khi đang OCR (`scan_review_page.dart:614-617`): ảnh đã `cacheWidth: 1000`, chỉ hiện trong lúc đọc, chấp nhận được.
3. **Blur sigma 4 trên preview bị khóa** ở Reports (`reports_page.dart:357-359`): nội dung tĩnh, nhỏ. Chấp nhận được; nếu DevTools thấy raster chậm khi cuộn thì bọc `RepaintBoundary`.
4. **Vòng trạng thái Home sweep lại** mỗi khi Overview card được dựng lại: nó là item 0 của `SliverList.builder` (`home_page.dart:228-241`), bị hủy khi cuộn khuất và khi bị ẩn lúc lọc, nên `TweenAnimationBuilder` (`warranty_ring.dart:44-48`) chạy lại từ 0. Đây là animation không mang ý nghĩa nhân quả. Ngược lại, khi số liệu đổi thật (thêm/xóa item) thì vòng **không** animate vì tween luôn là 0 → 1.
5. `Opacity` tĩnh ở `settings_group.dart:97-98` (0.38) và `quick_add_sheet.dart:380` (0.5): không animate, chi phí nhỏ, giữ.
6. `SliverList`/`ListView` tự thêm `RepaintBoundary` cho mỗi child, nên việc không có `RepaintBoundary` thủ công trong list là ổn.
7. **Impeller**: Flutter 3.50 dùng Impeller mặc định trên Android. `ImageFiltered` blur và `CustomPaint` (`_RingPainter`) đều được Impeller hỗ trợ; không thấy API nào bị Impeller bỏ (ví dụ `saveLayer` thủ công, shader tùy biến).

### 3.5. Accessibility

1. **(P0)** Reduce motion không phủ page transition, sheet, dialog, `ExpansionTile`. Trên Android, "Xóa hiệu ứng động" bật `MediaQuery.disableAnimations`, nhưng `material_ui` không đọc cờ này. Spec §4.4 yêu cầu "chỉ giữ crossfade ≤ 100 ms".
2. Không có animation nhấp nháy, lặp vô hạn hay dài quá 450 ms (ngoài spinner/progress, vốn là chỉ báo tiến trình).
3. Animation không chặn thao tác: Hero, `ensureVisible`, `AnimatedSize` đều ngắt được bằng thao tác mới.
4. Lock screen và privacy cover hiện tức thì (`lock_gate.dart:65-75`). Đúng mục tiêu che nội dung; **giữ nguyên**.

### 3.6. Cảm giác nền tảng

App chỉ có Android và theo Material 3: predictive back (Android 14+) có sẵn qua builder mặc định, `NavigationBar` M3, FAB extended, `SegmentedButton`. Không có widget Cupertino. Khi làm iOS (đã có trong roadmap), `PageTransitionsTheme` ở A1 cần thêm `TargetPlatform.iOS: CupertinoPageTransitionsBuilder()` để giữ vuốt-back của iOS.

---

## 4. Đề xuất nâng cấp chi tiết

### Nhóm A — P0

#### A1. Page transition tôn trọng Reduce motion
- **File**: `lib/app/theme/app_theme.dart` (thêm `pageTransitionsTheme` vào `ThemeData`), builder mới đặt trong `lib/app/theme/motion.dart`. Ảnh hưởng mọi màn.
- **Hiện tại**: luôn FadeForwards 450 ms (trượt ngang + fade), kể cả khi tắt hiệu ứng động.
- **Đề xuất**: khi `reduceMotion(context)` thì chỉ crossfade ~100 ms; khi không thì giữ nguyên `PredictiveBackPageTransitionsBuilder` (giữ predictive back và cảm giác Android 16).
- **Priority** P0 · **Effort** S · **Cách làm**: built-in `PageTransitionsBuilder`. Không cần package.

```dart
// lib/app/theme/motion.dart
class MotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const MotionPageTransitionsBuilder();

  static const _platform = PredictiveBackPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _platform.transitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!reduceMotion(context)) {
      return _platform.buildTransitions(
        route, context, animation, secondaryAnimation, child);
    }
    // 100 ms of the 450 ms route: only a short crossfade (design 4.4).
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.22, curve: Curves.easeOut),
      ),
      child: child,
    );
  }
}

// lib/app/theme/app_theme.dart, trong ThemeData(...)
pageTransitionsTheme: const PageTransitionsTheme(
  builders: {TargetPlatform.android: MotionPageTransitionsBuilder()},
),
```

- **Hiệu năng**: không tăng chi phí; nhánh reduce rẻ hơn (chỉ opacity).
- **A11y**: đáp ứng `reduced-motion`. Route vẫn "hoàn tất" sau 450 ms về mặt logic (thời lượng là thuộc tính của builder, không theo context); phần nhìn thấy chỉ 100 ms. Cần thử trên máy thật xem có thao tác nào bị chặn trong 350 ms còn lại không; nếu có, chuyển sang route có `transitionDuration` theo context (go_router `pageBuilder` + `CustomTransitionPage`), effort M.
- **Không đề xuất** đổi 450 ms về 300 ms để khớp token: 450 ms là chuyển màn chuẩn Android 16 và đi cùng predictive back. Nên sửa spec (`motion.page`, `motion.hero`) cho khớp nền tảng, xem mục 5.

### Nhóm B — P1

#### B1. FAB "Thêm đồ" co/giãn mượt (Home)
- **File**: `lib/features/items/presentation/home_page.dart:282-290`. Audit trước nêu là giả định cần xác minh (`docs/ui-ux-audit/screens/01-home.md:36`); đã xác minh: `FloatingActionButton` của `material_ui` chỉ thêm/bớt label (`floating_action_button.dart:591-592`), không có animation.
- **Hiện tại**: mỗi lần đổi hướng cuộn, FAB nhảy từ pill có chữ sang tròn và ngược lại.
- **Đề xuất**: luôn dùng kiểu extended, animate phần chữ bằng `AnimatedSize`. Khi gập, padding đều 16 dp quanh icon 24 dp cho ra 56 × 56, `StadiumBorder` thành hình tròn.
- **Priority** P1 · **Effort** S · built-in.

```dart
FloatingActionButton.extended(
  tooltip: l.fabAddItem,
  extendedPadding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
  extendedIconLabelSpacing: 0,
  icon: const Icon(AppIcons.plus),
  label: AnimatedSize(
    duration: motionDuration(context, Motion.base),
    curve: Motion.curve,
    child: _fabExtended
        ? Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
            child: Text(l.fabAddItem),
          )
        : const SizedBox.shrink(),
  ),
  onPressed: () => showQuickAdd(context),
)
```

- **Hiệu năng**: chỉ relayout FAB, rẻ. Đổi rộng là animation layout (không phải transform), chấp nhận được vì FAB nhỏ và nằm ngoài list.
- **A11y**: `tooltip` giữ nhãn khi gập; reduce motion qua `motionDuration`. Cập nhật `test/widget_test.dart` nếu test tìm label FAB, và golden Home nếu có.

#### B2. Spinner trễ cho dữ liệu local
- **File**: widget mới `lib/core/widgets/delayed_progress.dart`; thay dần các `Center(child: CircularProgressIndicator())` ở `home_page.dart:275`, `reminders_page.dart:197`, `item_detail_page.dart:111`, `item_form_page.dart:70, 153`, `reports_page.dart:72`, `household_page.dart:54`, `classifier_management_page.dart:91`, `recently_deleted_page.dart:56`, `diagnostics_page.dart:36`… Giữ spinner tức thì cho tác vụ mạng/nặng (paywall, legal, support directory, OCR, export).
- **Hiện tại**: DB local thường trả trong vài chục ms, spinner hiện một frame rồi mất, đọc như nháy.
- **Đề xuất**: chỉ hiện spinner sau 300 ms (ngưỡng spec dùng cho skeleton, `UI_UX_DESIGN.md:314`), hiện bằng fade `Motion.fast`.
- **Priority** P1 · **Effort** S (widget) + S (thay call site) · built-in. Không dùng skeleton cho các màn này: app local-first, thời gian tải ngắn, skeleton thêm code mà không thêm thông tin.

```dart
class DelayedProgress extends StatefulWidget {
  const DelayedProgress({super.key});
  @override
  State<DelayedProgress> createState() => _DelayedProgressState();
}

class _DelayedProgressState extends State<DelayedProgress> {
  late final _timer = Timer(const Duration(milliseconds: 300),
      () => setState(() => _shown = true));
  var _shown = false;

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: AnimatedOpacity(
          opacity: _shown ? 1 : 0,
          duration: motionDuration(context, Motion.fast),
          child: const CircularProgressIndicator(),
        ),
      );
}
```

- **A11y**: TalkBack vẫn đọc được vì `CircularProgressIndicator` nằm trong cây ngay từ đầu (opacity 0 vẫn giữ semantics; nếu không muốn đọc khi chưa hiện, bọc `ExcludeSemantics(excluding: !_shown)`).
- **Test**: widget test cần `pump(const Duration(milliseconds: 300))` nếu đang assert spinner.

#### B3. Haptic theo spec §4.4
- **File**: `home_filter_bar.dart:198-200` (chip trạng thái), `reminder_card.dart:230-243` (ngưỡng swipe), `danger_zone.dart:144` (nút xóa toàn bộ). Thêm lớp `AppHaptics` (mục 5) để các call site gọi theo ý nghĩa thay vì gọi `HapticFeedback` trực tiếp.
- **Hiện tại**: thiếu 3 chỗ so với spec (mục 3.3).
- **Priority** P1 · **Effort** S · built-in `HapticFeedback` (`flutter/services.dart`).

```dart
// home_filter_bar.dart — _StatusChip
onSelected: (selected) {
  AppHaptics.select();
  ref.read(homeFiltersProvider.notifier)
      .setStatus(selected ? widget.value : StatusFilter.all);
},

// reminder_card.dart — Dismissible: báo một lần khi vượt ngưỡng
onUpdate: (d) {
  if (d.reached && !d.previousReached) HapticFeedback.selectionClick();
},

// danger_zone.dart — trước khi xóa vĩnh viễn
onPressed: _running || !_matches(word)
    ? null
    : () {
        AppHaptics.destructive();
        _wipe();
      },
```

- **Lưu ý**: `ReminderCard` là `StatelessWidget`; `DismissUpdateDetails` có sẵn `reached` và `previousReached` nên không cần state. Haptic không ảnh hưởng hiệu năng; Android tự bỏ qua khi người dùng tắt rung chạm.

#### B4. Giảm chi phí blur nền ảnh ở Item detail
- **File**: `lib/features/items/presentation/item_detail_widgets.dart:89-118`.
- **Hiện tại**: hai `Image.memory` cùng bytes (giải mã full, tối đa 1600 px), lớp nền blur sigma 24, nằm trong Hero.
- **Đề xuất**: lớp nền giải mã cực nhỏ (`cacheWidth: 64`), vì blur mạnh thì độ phân giải không còn ý nghĩa; giảm sigma tương ứng. Ảnh chính giải mã theo bề rộng thật × DPR. Bọc khối trong `RepaintBoundary` để cuộn trang không vẽ lại blur.
- **Priority** P1 · **Effort** S · built-in.

```dart
final dpr = MediaQuery.devicePixelRatioOf(context);
child = RepaintBoundary(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: 220),
    child: AspectRatio(
      aspectRatio: 4 / 3,
      child: bytes == null
          ? null
          : LayoutBuilder(
              builder: (context, box) => Stack(
                fit: StackFit.expand,
                children: [
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: 6, sigmaY: 6, tileMode: TileMode.clamp),
                    child: Image.memory(bytes, fit: BoxFit.cover,
                        cacheWidth: 64, gaplessPlayback: true),
                  ),
                  Image.memory(bytes, fit: BoxFit.contain,
                      cacheWidth: (box.maxWidth * dpr).round(),
                      gaplessPlayback: true),
                ],
              ),
            ),
    ),
  ),
);
```

- **Hiệu năng**: texture nền nhỏ hơn ~600 lần; bộ nhớ giải mã ảnh chính giảm theo màn hình. Cần so trên máy yếu bằng DevTools (raster thread) trước/sau.
- **Rủi ro**: `cacheWidth` khác nhau tạo hai entry `ImageCache`; chấp nhận được. Viewer toàn màn (`/attachment/:id`) không đổi.

#### B5. Ảnh fade-in thay vì hiện "bụp"
- **File**: `item_card.dart:152-163` (thumbnail Home), `item_detail_widgets.dart:93-116` (ảnh detail).
- **Hiện tại**: icon category đổi sang ảnh ngay khi provider trả bytes.
- **Đề xuất**: `AnimatedSwitcher` crossfade `Motion.fast`, key theo việc có ảnh hay không.
- **Priority** P1 (Home, thấy trên mọi card có ảnh) · **Effort** S · built-in.

```dart
child: AnimatedSwitcher(
  duration: motionDuration(context, Motion.fast),
  child: thumbnail != null
      ? Image.memory(thumbnail!, key: const ValueKey('photo'),
          fit: BoxFit.cover, gaplessPlayback: true)
      : Icon(classifierIcon(categoryIconKey ?? customCategoryIconKey),
          key: const ValueKey('icon'), color: scheme.primary),
),
```

- **Hiệu năng**: crossfade dùng opacity trên một ô 48 dp, chỉ khi ảnh vừa tới. Không chạy lại khi cuộn vì `attachmentThumbnailProvider` đã cache (`attachments/providers.dart:160`). Nằm trong Hero không gây vấn đề: Hero chụp widget con tại thời điểm bay.

#### B6. Reduce motion cho bottom sheet và `ExpansionTile`
- **File**: `lib/core/widgets/app_sheet.dart:19-26` (một chỗ phủ mọi sheet), `reports_page.dart:492`.
- **Hiện tại**: sheet trượt 250/200 ms, `ExpansionTile` theo mặc định framework, cả hai bỏ qua reduce motion.
- **Đề xuất**: truyền `AnimationStyle` từ helper `motionStyle` (mục 5).
- **Priority** P1 · **Effort** S · built-in.

```dart
showModalBottomSheet<T>(
  context: context,
  sheetAnimationStyle: reduceMotion(context) ? Motion.reducedStyle : null,
  // ...
);

ExpansionTile(
  expansionAnimationStyle: motionStyle(context),
  // ...
);
```

- **Dialog**: mặc định 150 ms fade, gần ngưỡng 100 ms của spec. Không cần sửa ~25 call site; nếu muốn tuyệt đối đúng spec thì thêm helper `showAppDialog` giống `showAppSheet` (effort M).

### Nhóm C — P2

#### C1. Vòng trạng thái Home: chỉ sweep khi có ý nghĩa
- **File**: `lib/features/warranty/presentation/warranty_ring.dart:44-58`, dùng ở `home_overview.dart:128` (vòng 48 dp) và design gallery.
- **Hiện tại**: sweep lại mỗi lần Overview card được dựng lại (cuộn về, bỏ lọc); không animate khi số liệu đổi.
- **Đề xuất**: tween trên **tỷ lệ các phân đoạn**, không trên tiến trình 0 → 1. Lần đầu đi từ 0, các lần sau đi từ giá trị cũ sang giá trị mới; khi được dựng lại với cùng số liệu thì không có gì để animate. Nếu vẫn muốn bỏ sweep lần đầu sau khi cuộn về, giữ một cờ tĩnh "đã sweep trong phiên".
- **Priority** P2 · **Effort** S · built-in `TweenAnimationBuilder` với tween tùy biến.

```dart
TweenAnimationBuilder<List<double>>(
  tween: _FractionsTween(end: fractionsOf(active, expiringSoon, expired)),
  duration: motionDuration(context, ringSweepDuration),
  curve: Motion.curve,
  builder: (context, fractions, child) => CustomPaint(
    painter: _RingPainter(fractions: fractions, /* ... */),
    child: child, // phần chữ giữa vòng không rebuild mỗi frame
  ),
  child: centerLabel,
)
```

- **Lưu ý**: `TweenAnimationBuilder` animate từ giá trị hiện tại khi `end` đổi, nên số liệu mới sẽ trượt mượt. Cách giữ chữ trong `child` còn bỏ được việc dựng lại `Text` mỗi frame ở vòng lớn (design gallery).

#### C2. `WarrantyMeter` ở Item detail sweep đồng bộ với vòng Home
- **File**: `lib/features/warranty/presentation/warranty_meter.dart:71-77`.
- **Hiện tại**: `CircularProgressIndicator(value:)` tĩnh.
- **Đề xuất**: `TweenAnimationBuilder<double>` từ 0 tới `warrantyMeterFraction(...)`, `Motion.page`, theo reduce motion. Đây là hình ảnh chính của màn detail nên một lần sweep có ý nghĩa ("còn bao nhiêu").
- **Priority** P2 · **Effort** S. Audit trước không đánh giá mục này.

#### C3. Overview card ẩn/hiện mượt khi lọc (Home)
- **File**: `home_page.dart:228-245`.
- **Hiện tại**: gõ ký tự đầu vào ô tìm kiếm làm Overview + banner biến mất, list nhảy lên.
- **Đề xuất**: bọc phần `if (showOverview)` trong `AnimatedSize` (`Motion.base`), giữ `HomeFilterChips` bên ngoài.
- **Priority** P2 · **Effort** S. **Lưu ý**: `_showResults` (`home_page.dart:52-60`) cuộn tới chips sau frame đầu; khi có `AnimatedSize`, vị trí chips đổi trong 220 ms, cần kiểm tra `ensureVisible` vẫn dừng đúng.

#### C4. Kết quả OCR crossfade sau skeleton
- **File**: `scan_review_page.dart:279-282`, skeleton `:683-707`.
- **Hiện tại**: skeleton tĩnh thay bằng form tức thì. Audit trước (`04-scan-review.md:51`) chấm KEEP; đề xuất lại vì lý do mới: spec §5 (`UI_UX_DESIGN.md:314`) mô tả skeleton "nhấp nháy nhẹ", code chưa làm, và OCR có thể kéo dài tới 10 s (`ocr_service.dart:28`).
- **Đề xuất**: `AnimatedSwitcher` (`Motion.base`) giữa skeleton và form; skeleton nhấp nháy opacity 0.5 ↔ 1 chu kỳ ~1.2 s, tắt khi reduce motion. Chỉ áp dụng ở đây, không áp dụng cho skeleton đính kèm (`attachment_strip.dart:251`, đã có spinner nhỏ).
- **Priority** P2 · **Effort** S–M (cần một `AnimationController` lặp, nhớ `dispose`).

```dart
class _Pulse extends StatefulWidget { /* ... */ }
class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduceMotion(context) ? _c.stop() : _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: 0.5, end: 1.0).animate(_c),
        child: widget.child,
      );
}
```

#### C5. Preview PDF: mờ và đổi ảnh mượt
- **File**: `lib/features/reports/presentation/report_export_page.dart:399-414`.
- **Hiện tại**: `Opacity` nhảy 1 → 0.4, ảnh mới thay tức thì.
- **Đề xuất**: `AnimatedOpacity` (`Motion.base`) và `AnimatedSwitcher` với key là preview hiện tại.
- **Priority** P2 · **Effort** S.

#### C6. Đổi segment Reminders và đổi tab bằng fade ngắn
- **File**: `reminders_page.dart:55-62, 244-252`; `router.dart:87`, `app_shell.dart:25`.
- **Hiện tại**: nội dung đổi tức thì. Với tab, đây là mặc định Android hợp lệ.
- **Đề xuất**: fade `Motion.fast` cho danh sách khi đổi segment (`SliverFadeTransition` với một controller chạy lại từ 0 ở `_select`). Với tab, M3 gợi ý "fade through"; làm bằng `navigatorContainerBuilder` của `StatefulShellRoute` thay cho `indexedStack`, giữ `Offstage`/`TickerMode` để giữ state từng nhánh. Không cần package `animations`.
- **Priority** P2 · **Effort** S (segment) / M (tab). Nên làm segment trước; tab chỉ khi có phản hồi người dùng.

#### C7. Animation rời list (Done reminder, xóa item) — **không khuyến nghị làm bây giờ**
- **File**: `reminder_card.dart:240-243` (card bật về rồi biến mất khi stream cập nhật), list Home `home_page.dart:216-247`.
- Audit trước chấm KEEP (`09-reminders.md:64`). Lý do vẫn đúng: SnackBar + Undo đã báo kết quả; list dựng từ stream Riverpod nên muốn animate phải tự diff danh sách cũ/mới để gọi `SliverAnimatedList.removeItem`. Effort **L**, rủi ro lệch index khi stream đổi liên tục, lợi ích nhỏ.
- Nếu sau này làm: viết diff theo `id` trong presentation, không thêm package diff.

---

## 5. Motion System dùng chung

App **đã có** motion system: lớp `Motion` trong `lib/app/theme/motion.dart`. Đề xuất **mở rộng file này**, không tạo `AppMotion` mới, để không có hai nguồn token.

### 5.1. Token

| Token | Hiện có | Đề xuất |
|---|---|---|
| `Motion.fast` 120 ms, `easeOut` | Có | Giữ |
| `Motion.base` 220 ms, `easeOutCubic` | Có | Giữ |
| `Motion.exit` 150 ms, `easeIn` | Chỉ trong spec | Thêm (dùng cho `reverseDuration` của `AnimatedSwitcher`/`AnimatedSize`, đúng quy tắc exit ≈ 65% enter) |
| `Motion.page` 300 ms | Có, nhưng page transition thật là 450 ms | Giữ cho animation trong màn; ghi rõ trong spec là chuyển màn theo nền tảng (450 ms) |
| `motion.hero` 350 ms | Chỉ trong spec | **Không thêm**: Hero bay theo route. Sửa spec thành "theo chuyển màn của nền tảng" |
| `motion.stagger` | Chỉ trong spec | **Bỏ khỏi spec**, đồng ý với audit trước |
| `Motion.reduced` 100 ms | Có (private `_reducedMax`) | Công khai để dùng trong `AnimationStyle` |

### 5.2. Code đề xuất

```dart
// lib/app/theme/motion.dart
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Durations and curves of design 4.4; pass durations through [motionDuration].
abstract final class Motion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const exit = Duration(milliseconds: 150);
  static const page = Duration(milliseconds: 300);
  static const reduced = Duration(milliseconds: 100);
  static const fastCurve = Curves.easeOut;
  static const curve = Curves.easeOutCubic;
  static const exitCurve = Curves.easeIn;

  static const reducedStyle = AnimationStyle(
    duration: reduced,
    reverseDuration: reduced,
  );
}

bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

Duration motionDuration(BuildContext context, Duration normal) =>
    reduceMotion(context) && normal > Motion.reduced ? Motion.reduced : normal;

/// For framework widgets that take an [AnimationStyle] (sheets, ExpansionTile,
/// SliverFloatingHeader): enter at [Motion.base], leave at [Motion.exit].
AnimationStyle motionStyle(BuildContext context) => reduceMotion(context)
    ? Motion.reducedStyle
    : const AnimationStyle(
        duration: Motion.base,
        reverseDuration: Motion.exit,
        curve: Motion.curve,
        reverseCurve: Motion.exitCurve,
      );

Widget motionHero(BuildContext context,
        {required Object? tag, required Widget child}) =>
    tag == null || reduceMotion(context) ? child : Hero(tag: tag, child: child);

// + MotionPageTransitionsBuilder (A1)

/// Haptics of design 4.4, named by what happened.
abstract final class AppHaptics {
  /// A chip or segment picked, a reminder marked done.
  static void select() => HapticFeedback.lightImpact();

  /// A save went through, a scanned code was found.
  static void success() => HapticFeedback.mediumImpact();

  /// Just before something that cannot be undone.
  static void destructive() => HapticFeedback.heavyImpact();
}
```

Ghi chú:
- Hai `SliverFloatingHeader` (`home_page.dart:188-193`, `reminders_page.dart:362-367`) đang tự dựng cùng một `AnimationStyle`; thay bằng `motionStyle(context)`. Hành vi đổi một chút: thu về dùng `Motion.exit` thay vì 220 ms, đúng spec.
- Reduce motion được xử lý **một chỗ** cho từng loại: `motionDuration` (animation tự viết), `motionStyle` (widget framework nhận `AnimationStyle`), `MotionPageTransitionsBuilder` (route), `motionHero` (Hero).
- Test sẵn có `test/features/settings/appearance_test.dart` đã kiểm `motionDuration`/`motionHero`; thêm case cho `motionStyle` và `MotionPageTransitionsBuilder` (pump route với `MediaQuery(data: MediaQueryData(disableAnimations: true))`, kiểm không có `SlideTransition` trên route mới).

---

## 6. Bảng tổng hợp ưu tiên

| ID | Đề xuất | File chính | Priority | Effort | Impact |
|---|---|---|---|---|---|
| A1 | Page transition theo Reduce motion | `app_theme.dart`, `motion.dart` | P0 | S | Cao (a11y, mọi màn) |
| B1 | FAB extended co/giãn mượt | `home_page.dart:282-290` | P1 | S | Cao (thấy mỗi lần cuộn Home) |
| B2 | `DelayedProgress` cho dữ liệu local | `core/widgets/delayed_progress.dart` + ~10 màn | P1 | S | Trung bình |
| B3 | Haptic theo spec + `AppHaptics` | `home_filter_bar.dart:198`, `reminder_card.dart:230`, `danger_zone.dart:144` | P1 | S | Trung bình |
| B4 | Blur nền detail rẻ hơn | `item_detail_widgets.dart:89-118` | P1 | S | Trung bình–Cao trên máy yếu |
| B5 | Ảnh fade-in | `item_card.dart:152-163`, `item_detail_widgets.dart:93-116` | P1 | S | Trung bình |
| B6 | Reduce motion cho sheet, `ExpansionTile` | `app_sheet.dart:19`, `reports_page.dart:492` | P1 | S | Trung bình (a11y) |
| C1 | Vòng trạng thái animate theo số liệu, không replay | `warranty_ring.dart:44-58` | P2 | S | Thấp–Trung bình |
| C2 | `WarrantyMeter` sweep | `warranty_meter.dart:71-77` | P2 | S | Thấp |
| C3 | Overview ẩn/hiện bằng `AnimatedSize` | `home_page.dart:228-245` | P2 | S | Trung bình |
| C4 | Skeleton OCR nhấp nháy + crossfade kết quả | `scan_review_page.dart:279-282, 683-707` | P2 | S–M | Thấp–Trung bình |
| C5 | Preview PDF mờ/đổi mượt | `report_export_page.dart:399-414` | P2 | S | Thấp |
| C6 | Fade khi đổi segment / tab | `reminders_page.dart:55-62`, `router.dart:87` | P2 | S / M | Thấp |
| C7 | Animation rời list | `reminder_card.dart:240`, `home_page.dart:216` | P2 (không khuyến nghị) | L | Thấp |
| M1 | Mở rộng `motion.dart` (`exit`, `reduced`, `motionStyle`, `AppHaptics`) | `motion.dart` | P1 (nền cho A1, B3, B6) | S | Nền tảng |
| S1 | Đồng bộ spec: bỏ `motion.stagger`, `motion.hero` theo nền tảng, ghi chuyển màn 450 ms | `docs/UI_UX_DESIGN.md:193-212`, `docs/design/design-tokens.md:180-218` | P2 | S | Nhất quán tài liệu |

---

## 7. Lộ trình triển khai

**Phase 1 — Quick wins (≈ 1–2 ngày)**
- M1 mở rộng `motion.dart`.
- A1 page transition theo reduce motion.
- B1 FAB, B3 haptic, B4 blur detail, B6 sheet/`ExpansionTile`.
- Kiểm: `flutter analyze`, `flutter test`, test reduce motion mới, chạy tay trên một máy Android có bật "Xóa hiệu ứng động" và một máy cấu hình thấp (DevTools Performance cho B4).

**Phase 2 — Mượt hơn (≈ 2 ngày)**
- B2 `DelayedProgress` và thay call site.
- B5 ảnh fade-in, C1 vòng trạng thái, C3 Overview `AnimatedSize`.
- Regenerate golden bằng workflow Update goldens nếu Home/Detail đổi (không regenerate local).

**Phase 3 — Polish (khi có thời gian)**
- C2, C4, C5, C6 (segment trước, tab sau).
- S1 đồng bộ spec với code.
- C7 chỉ khi có phản hồi người dùng cần.

---

## 8. Rủi ro và lưu ý

- **Dung lượng app**: không thêm dependency. Package `animations` (fade through, shared axis) nhỏ và do Flutter team duy trì, nhưng ở đây chỉ cần cho C6-tab, làm tay được với vài chục dòng. `lottie`/`rive` thêm vài trăm KB runtime cộng asset và không hợp phong cách calm của spec; không đề xuất.
- **Thiết bị yếu**: blur là hiệu ứng đắt nhất trong app (B4). Không thêm blur/shadow mới vào list. Thay đổi bề rộng FAB (B1) và `AnimatedSize` (C3) là animation layout; chấp nhận được vì vùng nhỏ và ngắn, nhưng không dùng mẫu này cho item trong list.
- **Impeller**: mọi API đề xuất (`FadeTransition`, `AnimatedSize`, `ImageFiltered`, `CustomPaint`) được Impeller hỗ trợ. Không dùng shader tùy biến.
- **Predictive back**: A1 chỉ thay nhánh reduce motion; nhánh thường gọi lại đúng builder mặc định, nên giữ predictive back trên Android 14+. Cần kiểm tay một lần vuốt back trên Android 14+.
- **Thời lượng route khi reduce motion**: phần nhìn thấy 100 ms nhưng route vẫn chạy đủ 450 ms (mục A1). Chưa xác định được từ code có thao tác nào bị chặn trong khoảng còn lại; cần thử trên máy.
- **Test**: `test/widget_test.dart` dựng app thật với fakes và assert Home; B1/B2 có thể cần `pump` thêm thời gian. Golden UI (`test/goldens/`) chỉ so trên Linux và phải regenerate bằng workflow `update-goldens.yml`.
- **`AnimationController` mới** (chỉ C4): phải `dispose` và dừng khi reduce motion; nên dùng `TickerMode` tự nhiên của route để không chạy khi màn bị che.
- **Không xác định được từ code**: thời gian tải thật của từng provider (ảnh hưởng mức lợi của B2), chi phí raster thật của blur (B4), cảm nhận trên từng máy. Các số liệu này cần đo bằng DevTools trên thiết bị.
