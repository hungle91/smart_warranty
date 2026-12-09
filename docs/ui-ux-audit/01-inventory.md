# 01 — Inventory phạm vi audit

Nguồn: đọc code trực tiếp (`lib/app/`, `lib/core/widgets/`, `lib/features/*/presentation/`) và 5 đợt review song song theo nhóm màn hình. Mọi `file:line` là đường dẫn từ gốc repo. Phần nào không kiểm được từ code ghi ở cuối file.

## 1. Màn hình

Router: `lib/app/router.dart:60-220` (`GoRouter`, `StatefulShellRoute.indexedStack` 4 tab tại `:87-146`). Route ngoài shell được bọc `ReadingWidth` (max 720 dp) qua `_reading` (`router.dart:52-58`).

| # | Screen | File chính | Cách vào | Review |
| --- | --- | --- | --- | --- |
| 1 | Home (tab 1) | `lib/features/items/presentation/home_page.dart` | `/` (`router.dart:92`), tab Home `app_shell.dart:31-35` | [01-home](screens/01-home.md) |
| 2 | Quick Add (bottom sheet đóng vai màn) | `lib/features/scan/presentation/quick_add_sheet.dart` | FAB Home `home_page.dart:259`; CTA empty state `home_empty_state.dart:50`; empty Reports `reports_page.dart:66` | [02-quick-add-sheet](screens/02-quick-add-sheet.md) |
| 3 | Code scan | `lib/features/scan/presentation/code_scan_page.dart` | `/item/scan-code` (`router.dart:186`) từ Item form `item_form_page.dart:266` | [03-code-scan](screens/03-code-scan.md) |
| 4 | Scan review (OCR) | `lib/features/scan/presentation/scan_review_page.dart` | `/item/scan-review` (`router.dart:190`) từ `quick_add_sheet.dart:117` | [04-scan-review](screens/04-scan-review.md) |
| 5 | Item form (thêm: wizard 3 bước; sửa: một trang) | `lib/features/items/presentation/item_form_page.dart` | `/item/new` (`router.dart:181`), `/item/:id/edit` (`:209`) | [05-item-form](screens/05-item-form.md) |
| 6 | Item detail | `lib/features/items/presentation/item_detail_page.dart` | `/item/:id` (`router.dart:194`) từ ItemCard, sau khi lưu, notification `sw://item/<id>` (`lib/app/notification_links.dart`) | [06-item-detail](screens/06-item-detail.md) |
| 7 | Attachment viewer | `lib/features/attachments/presentation/attachment_viewer_page.dart` | `/attachment/:id` (`router.dart:214`) từ hero/lưới tệp ở detail | [07-attachment-viewer](screens/07-attachment-viewer.md) |
| 8 | Support directory | `lib/features/support_directory/presentation/support_page.dart` | `/item/:id/support` (`router.dart:204`) từ detail | [08-support-directory](screens/08-support-directory.md) |
| 9 | Reminders (tab 2) + biến thể theo đồ | `lib/features/reminders/presentation/reminders_page.dart` | `/reminders` (`router.dart:97`), `/item/:id/reminders` (`:199`), notification `sw://reminders` | [09-reminders](screens/09-reminders.md) |
| 10 | Reminder form (+ Offsets sheet) | `lib/features/reminders/presentation/reminder_form_page.dart`, `offsets_sheet.dart` | `/reminder/new[?item=]` (`router.dart:171`), `/reminder/:id/edit` (`:176`) | [10-reminder-form](screens/10-reminder-form.md) |
| 11 | Reports (tab 3) | `lib/features/reports/presentation/reports_page.dart` | `/reports` (`router.dart:105`) | [11-reports](screens/11-reports.md) |
| 12 | Report export (PDF) | `lib/features/reports/presentation/report_export_page.dart` | `/reports/export` (`router.dart:152`) từ CTA ở Reports | [12-report-export](screens/12-report-export.md) |
| 13 | Settings (tab 4) | `lib/features/settings/presentation/settings_page.dart` | `/settings` (`router.dart:114`) | [13-settings](screens/13-settings.md) |
| 14 | Categories & Rooms | `lib/features/taxonomy/presentation/classifier_management_page.dart` | `/settings/categories-rooms` (`router.dart:117`) | [14-categories-rooms](screens/14-categories-rooms.md) |
| 15 | Household | `lib/features/household/presentation/household_page.dart` | `/settings/household` (`router.dart:121`) | [15-household](screens/15-household.md) |
| 16 | Recently deleted | `lib/features/items/presentation/recently_deleted_page.dart` | `/settings/recently-deleted` (`router.dart:137`) | [16-recently-deleted](screens/16-recently-deleted.md) |
| 17 | CSV import | `lib/features/csv/presentation/csv_import_page.dart` | `/settings/csv-import` (`router.dart:125`) | [17-csv-import](screens/17-csv-import.md) |
| 18 | CSV export | `lib/features/csv/presentation/csv_export_page.dart` | `/settings/csv-export` (`router.dart:129`); Free đi qua paywall trước | [18-csv-export](screens/18-csv-export.md) |
| 19 | Diagnostics | `lib/features/settings/presentation/diagnostics_page.dart` | `/settings/diagnostics` (`router.dart:133`), 7 tap trong 3 s vào dòng Version (`version_tile.dart:25-37`) | [19-diagnostics](screens/19-diagnostics.md) |
| 20 | Legal (Privacy/Terms) | `lib/features/legal/presentation/legal_page.dart` | `/legal/:doc` (`router.dart:156`) từ Settings, onboarding | [20-legal](screens/20-legal.md) |
| 21 | Onboarding + Quick setup | `lib/features/onboarding/presentation/onboarding_page.dart`, `quick_setup.dart` | `/onboarding` (`router.dart:75`), redirect khi chưa xong (`router.dart:65-73`) | [21-onboarding](screens/21-onboarding.md) |
| 22 | Paywall | `lib/features/paywall/presentation/paywall_page.dart` | `/paywall?reason=` (`router.dart:165`) qua `openPaywall` (`lib/core/widgets/paywall_card.dart:10`) | [22-paywall](screens/22-paywall.md) |
| 23 | Lock screen (overlay, không phải route) | `lib/features/lock/presentation/lock_screen.dart` | `LockGate` bọc mọi route (`app.dart:43-46`, `lock_gate.dart:65-75`) | [23-lock-screen](screens/23-lock-screen.md) |
| 24 | Backup wizard | `lib/features/backup/presentation/backup_wizard_page.dart` | `/backup` (`router.dart:79`) từ `settings_page.dart:211`, banner `backup_reminder_banner.dart:44` | [24-backup-wizard](screens/24-backup-wizard.md) |
| 25 | Restore wizard | `lib/features/backup/presentation/restore_wizard_page.dart` | `/restore` (`router.dart:83`) từ onboarding, `home_empty_state.dart:55`, `settings_page.dart:218`, `key_reset_banner.dart:45` | [25-restore-wizard](screens/25-restore-wizard.md) |

Ngoài phạm vi: `/design-gallery` (`router.dart:147-151`, chỉ flavor `dev`, `lib/features/gallery/design_gallery.dart`) — công cụ nội bộ, không audit.

## 2. Dialog, bottom sheet, menu, snackbar

### Dialog (`showDialog`, nền `dialogTheme` ở `app_theme.dart:99-108`)
| Dialog | Trigger |
| --- | --- |
| Key reset | `home_page.dart:297-301` (từ `:183`, `:397`), định nghĩa `settings/presentation/key_reset_dialog.dart` |
| Xác nhận phục hồi khi DB lỗi | `home_page.dart:349` |
| Camera primer (4 biến thể tip/askFirst/denied/blocked) | `scan/presentation/camera_primer.dart:39`, gọi từ `capture_source.dart:16,20,56,70`, `attachment_strip.dart:99` |
| Nhập mã thủ công | `code_scan_page.dart:75` |
| Xem ảnh toàn màn (OCR) | `scan_review_page.dart:613` |
| Discard thay đổi (`confirmDiscard`) | `lib/core/widgets/discard_dialog.dart:11`; gọi ở `scan_review_page.dart:154`, `item_form_page.dart:395`, `reminder_form_page.dart:217-222`, `csv_import_page.dart:44` |
| Offer serial / Draft found / Không có bảo hành | `item_form_page.dart:285`, `:361`, `:411` |
| Tạo danh mục/phòng/thành viên | `classifier_picker.dart:58`, `member_picker.dart:70`, `classifier_management_page.dart:104,136`, `household_page.dart:89` |
| Xoá danh mục/phòng/thành viên | `classifier_management_page.dart:152`, `household_page.dart:118` |
| Date picker / Time picker | `form_widgets.dart:322`; `reminder_form_page.dart:224-232`, `settings_page.dart:111` |
| Notification primer | `reminders/presentation/notification_primer.dart:31-47`, gọi từ `item_saved.dart:32` |
| Font CJK: hỏi tải / tiến trình / lỗi | `report_export_page.dart:119-140`, `:143-147`, `:155-171` |
| Tiến trình tạo PDF | `report_export_page.dart:87-91` |
| Wipe dữ liệu (gõ từ xác nhận) | `settings/presentation/danger_zone.dart:28-32` |
| Gửi phản hồi (xem trước) | `support_section.dart:72-96` |
| Bật khoá app: chọn timeout / chưa có khoá màn hình | `security_section.dart:94-97`; `security_section.dart:112`, `lock_gate.dart:83` → `screen_lock_dialog.dart:15` |
| Dừng backup | `backup_wizard_page.dart:29-45` |
| License | `showLicensePage` `legal_section.dart:33` |

### Bottom sheet (tất cả qua `showAppSheet`, `lib/core/widgets/app_sheet.dart:14-26`)
Quick Add `quick_add_sheet.dart:24`; Ảnh/PDF (chồng lên Quick Add) `quick_add_sheet.dart:76`; hành động ItemCard (long-press) `item_card.dart:55`; filter danh mục/phòng `home_filter_bar.dart:241`; mã trùng `code_flow.dart:39`; classifier/member picker `item_form_page.dart:1045,1073`; Offsets `offsets_sheet.dart:24-39` (từ `item_form_page.dart:815`, `settings_page.dart:126`); thêm tệp `attachment_strip.dart:121`, `item_detail_page.dart:429`; đổi loại tệp `attachment_viewer_page.dart:313`; quốc gia hỗ trợ `support_country_picker.dart:14`; ngưỡng sắp hết `settings_page.dart:151`; theme `appearance_section.dart:72`; ngôn ngữ `language_tile.dart:41`; tiền tệ `currency_picker.dart:12`; timeout khoá `security_section.dart:127`; dòng lỗi CSV `csv_import_page.dart:223`.

### Popup menu / dropdown
Sort Home `home_filter_bar.dart:269`; ⋮ Item detail `item_detail_page.dart:202`; ⋮ tile tệp `attachment_strip.dart:188`; ⋮ ReminderCard `reminder_card.dart:190-205`; ⋮ danh mục `classifier_management_page.dart:65`; ⋮ thành viên `household_page.dart:66`; dropdown tiền tệ `form_widgets.dart:249`; `DropdownMenu` chọn đồ `reminder_form_page.dart:275`; dropdown export `report_export_page.dart:303,346`; dropdown map cột CSV `csv_import_page.dart:296`; `ExpansionTile` bảng số liệu `reports_page.dart:485`.

### Snackbar
- Helper dùng chung: `deleteWithUndo` (`lib/core/widgets/undo_delete.dart:9-50`, 5 s, Undo, announce), `showSavedSnackBar` (`saved_snack_bar.dart:3-17`, 5 s).
- Helper riêng: `_tellUser` Reminders (`reminders_page.dart:38-60`, Undo + announce), `_say` Paywall (`paywall_page.dart:40-41`), `_say` Export (`report_export_page.dart:68-69`).
- SnackBar trơn (lỗi `errGeneric` hoặc thông báo): `attachment_strip.dart:111`, `attachment_viewer_page.dart:303,338`, `backup_wizard_page.dart:54`, `csv_export_page.dart:59`, `household_page.dart:140`, `item_detail_page.dart:279,387,401,404,455`, `item_form_page.dart:245,472`, `item_serial_row.dart:26`, `recently_deleted_page.dart:29`, `reminder_form_page.dart:186,191`, `code_flow.dart:34`, `quick_add_sheet.dart:110`, `scan_review_page.dart:130,200,231`, `premium_section.dart:130`, `support_section.dart:104`, `support_page.dart:152`, `classifier_management_page.dart:130`.

## 3. Component dùng chung và nơi dùng

| Component | Định nghĩa | Dùng ở (ví dụ) |
| --- | --- | --- |
| `showAppSheet` | `core/widgets/app_sheet.dart:14` | mọi bottom sheet (16 chỗ, xem §2) |
| `EmptyState` / `ErrorState` / `DeadEndState` | `core/widgets/empty_state.dart:3`, `error_state.dart:8,29` | Home `home_page.dart:178,187,271`, Reminders, Reports, Recently deleted, Household, item/attachment not found |
| `LabeledField`, `MoneyField`, `DateField` | `core/widgets/form_widgets.dart:78,203,289` | Item form, Scan review, Reminder form |
| `FormCard` | `form_widgets.dart:158` | Item form, Scan review |
| `PrimaryBar` | `form_widgets.dart:360` | Item form, Scan review, Backup wizard, CSV import (Map) |
| `CollapsibleSection` | `form_widgets.dart:496` | Item form (sửa) |
| `StepProgress` | `core/widgets/step_progress.dart:8` | Item form (thêm), Backup, Restore |
| `AppIconButton` | `core/widgets/app_icon_button.dart:6` | AppBar actions (Item detail `item_detail_page.dart:197`), sheet close `app_sheet.dart:63` |
| `PaywallCard`, `ProBadge`, `openPaywall` | `core/widgets/paywall_card.dart:16,10`, `pro_badge.dart:8` | Item form `item_form_page.dart:135`, Reports, Settings, Export |
| `confirmDiscard`, `deleteWithUndo`, `showSavedSnackBar` | `core/widgets/` | xem §2 |
| `ReadingWidth` | `core/widgets/reading_width.dart:5` | `AppShell` body `app_shell.dart:25`, mọi route `_reading` |
| `ThemedSvg` | `core/widgets/themed_svg.dart:7` | Onboarding, Home empty |
| `StatusBadge`, `WarrantyRing`, `WarrantyMeter` | `features/warranty/presentation/` | ItemCard `item_card.dart:96`, Overview `home_overview.dart:123`, Detail |
| `ItemCard` | `items/presentation/item_card.dart:27` | Home, Comfort preview `appearance_section.dart:51-54` |
| `ReminderCard` | `reminders/presentation/reminder_card.dart` | Reminders (tab + theo đồ) |
| `WarningCard` / `NoteCard` / `_Banner` | `backup/presentation/backup_widgets.dart:13-72` | Backup, Restore |
| `SettingsGroup` | `settings/presentation/settings_group.dart` | Settings |

## 4. Trạng thái loading / empty / error / success / disabled

Pattern chung: loading = `CircularProgressIndicator` giữa màn (≈30 chỗ, ví dụ `home_page.dart:190`, `item_detail_page.dart:109`, `reminders_page.dart:170`, `reports_page.dart:71`); error = `ErrorState` có Retry; empty = `EmptyState` icon + title + CTA; success = snackbar 5 s (+ haptic ở `item_saved.dart:31`, `code_flow.dart:31`); disabled = `onPressed: null` của Material, hàng Settings disabled opacity 0.38 (`settings_group.dart:97-104`).

| Screen | Loading | Empty | Error | Success | Disabled / khác |
| --- | --- | --- | --- | --- | --- |
| Home | `home_page.dart:190` | `HomeEmptyState` `:279`; no-match `:271` | `ErrorState` `:187`; unreadable `:178`; DB open failure `:177`, `:318-436` | Undo snackbar `undo_delete.dart:29` | FAB ẩn `:253`; tile count 0 `home_overview.dart:91` |
| Quick Add | chỉ cờ `_busy`, không có hình `quick_add_sheet.dart:40-51` | — | snackbar `:110` | điều hướng sang review | badge lượt OCR / hết lượt `:204-225,:257` |
| Code scan | kiểm tra quyền (nền đen) `code_scan_page.dart:86-122` | — | denied/blocked `:122-129,:184-188` | haptic + pop `code_flow.dart:31` | "Dùng" disabled `:257` |
| Scan review | reading + skeleton `scan_review_page.dart:265,573-606,646` | text + nút `:292-299` | validate `:180-198`; snackbar `:130,200,231` | `item_saved.dart` | saving `:277` |
| Item form | `item_form_page.dart:65-68,150` | — | dead end `:69-81`; field error `:581-584`; snackbar `:472` | `item_saved.dart:46-71` | spinner trong `PrimaryBar` `form_widgets.dart:401-407`; offsets disabled `:801`; paywall chặn `:131-149` |
| Item detail | `item_detail_page.dart:107-110`; hero `item_detail_widgets.dart:53-55` | lưới tệp rỗng `:312-313`; meter "none" `warranty_meter.dart:114-121` | `:111-114`; not found `:115-119` | snackbar nhân bản `:401` | — |
| Attachment viewer | `attachment_viewer_page.dart:40,148`; PDF `attachment_pages.dart:325,440-443` | tự đóng khi hết tệp `:115-117` | `:41-45,149-154`; file hỏng `attachment_pages.dart:38-40` | Undo xoá `:345` | Chia sẻ disabled `:275`; PDF cắt 100 trang `attachment_pages.dart:419-427` |
| Support | `support_page.dart:49-50,111` | chưa có hãng `:54`, chưa chọn quốc gia `:56-63`, không có contact `:138-146` | `:45-48`; offline + retry `:106-110` | — | dữ liệu cũ `:134` |
| Reminders | `reminders_page.dart:170` | 3 empty `:175-221` | `:166-169` | `_tellUser` Undo `:38-60` | Done read-only `:226`; banner tắt thông báo `:345-348` |
| Reminder form | `reminder_form_page.dart:267-268` | dead end khi chưa có đồ (xem 10) | validate `:239-256`; snackbar `:186,191` | `:197-199` | Save khoá khi lưu `:374` |
| Reports | `reports_page.dart:71` | `:60-69`; timeline rỗng `:467-468` | `:72-73` | — | khoá Free `:224-225`; chưa có giá `:130-137` |
| Report export | preview `report_export_page.dart:389-390,410-411`; dialog tiến trình `:486-519` | `:375-376` | `:393-409`; font lỗi `:155-171` | share + snackbar `:97-106` | CTA khoá `:251` |
| Settings | — | currency empty `currency_picker.dart:59` | subtitle DB lỗi `settings_page.dart:198` | snackbar restore purchase `premium_section.dart:130` | opacity 0.38 `settings_group.dart:97-104`; wipe running/failed `danger_zone.dart:111-127` |
| Categories & Rooms | `classifier_management_page.dart:88` | — (luôn có mục hệ thống) | `:89-91` | — | — |
| Household | `household_page.dart:46` | `:35-45` | `:47-49`; dialog `member_dialog.dart:88-97` | — | — |
| Recently deleted | `recently_deleted_page.dart:60` | `:55-66` | `:55-66` | snackbar `:27-35` | — |
| CSV import | `csv_import_page.dart:110-114` | — | `:94-101`, `:79-80`, `:234` | `:239` | nút disabled + lý do `:74-79`; vượt giới hạn `:210` |
| CSV export | inline `csv_export_page.dart:88-95` | — | snackbar `:59` | share sheet | — |
| Diagnostics / Legal | `diagnostics_page.dart:36`; `legal_page.dart:48` | — | `:37-38`; `:49-50` | — | — |
| Onboarding | SVG placeholder `themed_svg.dart:50-52` | — | — | `go('/')` | — |
| Paywall | `paywall_page.dart:154-164` | — | `:165-168,:275-291` | `pop(true)` `:53,:71` | busy `:97-101,:113-123,:142` |
| Lock | — | — | thất bại im lặng `lock_screen.dart:53-57` | mở khoá | privacy cover `lock_gate.dart:73` |
| Backup | `backup_wizard_page.dart:181-186`; working `:578-596` | — | `:182-184`; failed `:565-569`; notSaved `:552-564` | done `:601-712` | Continue disabled `:69,:77` |
| Restore | opening `restore_wizard_page.dart:176-184`; working `:286-304` | — | tệp lỗi `:89-95`; sai mật khẩu `:167-171`; kết quả lỗi `:322-359` | `:361-384` | — |

## 5. Flow chính

1. **Thêm đồ bằng quét hoá đơn (J1)**: Home FAB → Quick Add sheet → "Quét hoá đơn" → gate (có thể paywall) → camera primer/tip → camera hệ thống → Scan review (reading → ready) → Lưu (`item_saved.dart`: notification primer → `/item/:id` + snackbar) hoặc "Thêm chi tiết" → `/item/new?source=scan`.
2. **Thêm đồ thủ công**: Quick Add → `/item/new` → gate → bước 1 Cơ bản → bước 2 Bảo hành → bước 3 Chi tiết → Lưu (hỏi "không có bảo hành" nếu thiếu) → detail.
3. **Quét mã máy**: Item form → `/item/scan-code` → mã → `resolveScannedCode` → sheet mã trùng (mở đồ có sẵn / vẫn dùng).
4. **Xem và xử lý đồ**: Home → ItemCard → detail → viewer / Hỗ trợ hãng / nhắc hạn của đồ / ⋮ Nhân bản (gate) hoặc Xoá + Undo.
5. **Xử lý nhắc hạn**: notification hoặc tab Reminders → Done/Snooze (nút hoặc vuốt) → snackbar Undo; nút + → Reminder form → Lưu.
6. **Xuất báo cáo bảo hiểm**: Reports → Export → tuỳ chọn → preview → "Xuất & chia sẻ" → [paywall] → [tải font CJK] → tiến trình → share sheet.
7. **Sao lưu / khôi phục**: Settings hoặc banner → Backup (nội dung → mật khẩu → working → picker → done). Restore: chọn tệp → mật khẩu → xem trước → working → done/lỗi.
8. **Onboarding**: 3 trang → Quick setup → Bắt đầu → Home; Skip; hoặc Quick setup → Restore.
9. **Khoá app**: Settings switch → gate → kiểm tra khoá màn hình → xác thực → chọn timeout. Resume sau timeout → LockScreen tự gọi prompt.
10. **CSV import**: Pick → Map (bắt buộc cột Tên) → dry run → Result → Lưu.

## 6. Gesture và tương tác

| Gesture | Vị trí | Thay thế hiển thị | Xung đột có thể |
| --- | --- | --- | --- |
| Long-press ItemCard → sheet Sửa/Xoá | `item_card.dart:114` | TalkBack custom actions `item_card.dart:105-110`; Sửa/Xoá có ở detail | Không; nhưng discoverability thấp cho người dùng không biết long-press |
| Vuốt ngang ReminderCard (Done/Snooze), `Dismissible` duy nhất app | `reminder_card.dart:246-277`, ngưỡng 0.6 | Nút Done/Snooze luôn hiện | Back gesture mép trái Android với list padding 16 dp (assumption) |
| Chip cuộn ngang trong list dọc | `home_filter_bar.dart:112-115` | — | Đã tách bằng `n.depth != 0` (`home_page.dart:65`) |
| FAB thu/mở theo hướng kéo | `home_page.dart:64-79` | — | — |
| `PageView` onboarding | `onboarding_page.dart:100-108` | Nút Tiếp/Back lùi trang `:74-78` | Không thấy |
| `TabBarView` Categories/Rooms | `classifier_management_page.dart:33` | Tab bấm được | Không thấy |
| `PageView` + pinch (ảnh 5×, PDF 3×) ở viewer | `attachment_pages.dart:118-131,332-336`; khoá PageView khi zoom `attachment_viewer_page.dart:198-200` | — | `InteractiveViewer` ở 1× tranh với PageView; PDF: ngón đầu cuộn trước khi ngón hai chạm (`attachment_pages.dart:340-349`) — chưa kiểm trên máy |
| Pinch ảnh OCR | `scan_review_page.dart:618` | — | — |
| Kéo xuống đóng sheet | mặc định `showModalBottomSheet` (`app_sheet.dart:25`) | Nút close trong `_SheetFrame` `app_sheet.dart:63-67` | Sheet chồng sheet ở Quick Add (`quick_add_sheet.dart:76`) |
| 7 tap mở Diagnostics | `version_tile.dart:25-37` | — (công cụ ẩn, có chủ đích) | — |
| Back/predictive back | `PopScope` ở `app_shell.dart:19-23` (tab ≠ Home → về Home), các form/wizard chặn để lùi bước hoặc hỏi discard | — | Restore ở bước working: `canPop` false nhưng AppBar vẫn có nút back, bấm không phản hồi (`restore_wizard_page.dart:37,47`) |
| Không có | pull-to-refresh, drag-reorder, `GestureDetector` thô | — | — |

## 7. Không kiểm chứng được

- Không chạy app, không build, không xem render thật: mọi chiều cao ở text scale 200% (Home, Reminders), bề ngang hàng chip (~410 dp với nhãn vi), độ tràn `DataTable`, card-in-card ở Comfort preview là **ước tính từ token**.
- Contrast đo bằng tính toán từ hex của theme (xem `00-report.md` §5), không đo trên ảnh chụp; màu trên ảnh/camera không đo được.
- Hit-test nút đèn ở Code scan (`mobile_camera_view.dart:47-49` dưới AppBar trong suốt `code_scan_page.dart:90-103`) suy ra từ thứ tự paint/hit-test của `Scaffold`, test dùng fake camera nên không phát hiện được.
- Hành vi TalkBack thực tế (đọc `PageView` đổi trang, snackbar có bị đọc 2 lần do liveRegion + `sendAnnouncement`, link inline trong Markdown), Android Autofill khi thiếu `AutofillGroup`, Gboard với `enableSuggestions: false`.
- Màn dựng động: không có remote config; nội dung Legal tải từ CDN (`legal_page.dart`) và danh bạ hỗ trợ (`support_page.dart`) phụ thuộc dữ liệu — chỉ đánh giá khung hiển thị.
- iOS: không có `ios/`, mọi ghi chú iOS là định hướng, không phải đánh giá.
