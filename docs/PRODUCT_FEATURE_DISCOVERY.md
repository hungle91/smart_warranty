# Product Feature Discovery — Smart Warranty

> Phiên bản khảo sát: `1.2.0+21` (`pubspec.yaml`), nhánh `main`, ngày 2026-12-13.
> Quy ước: `[CODE]` = đã xác nhận trong mã nguồn (kèm đường dẫn). `[HYPOTHESIS]` = suy luận hoặc giả định về người dùng/thị trường (kèm cách kiểm chứng rẻ).
> Tài liệu này chỉ đề xuất, không thay đổi mã nguồn.

## Assumptions

Phần `<context>` của đề bài còn để trống dòng Constraints, nên tài liệu dùng các giả định sau. Nếu giả định nào sai, các đề xuất liên quan cần xem lại.

- **A1. Ràng buộc mặc định lấy từ mã nguồn:** local-first, không tài khoản, không backend riêng, không quảng cáo, không analytics. Đề xuất nào phá ràng buộc này đều được ghi rõ là "cần đổi kiến trúc".
- **A2. Ngân sách cloud/AI gần bằng 0.** Tính năng có chi phí chạy theo lượt dùng chỉ được đề xuất ở Pro và phải tự trả được chi phí.
- **A3. Nền tảng:** hiện chỉ có Android (không có thư mục `ios/`). Ước lượng công sức tính cho Android; iOS được bàn riêng ở mục 8 và 9.
- **A4. Người làm:** một lập trình viên dùng Claude Code. "1 tuần" nghĩa là khoảng 5 ngày làm việc, đã gồm test, 20 file ARB và cập nhật tài liệu thiết kế.
- **A5. Không có dữ liệu hành vi người dùng thật.** App không có analytics, issue trên GitHub đều do chính tác giả viết, hai file trong `docs/tester-report/` là mẫu của bên kiểm thử thuê ngoài. Vì vậy mọi nhận định về nhu cầu người dùng đều gắn `[HYPOTHESIS]`.
- **A6. Vị trí file:** `CLAUDE.md` quy định tài liệu nằm trong `docs/`, nhưng đề bài yêu cầu rõ file này ở gốc repo, nên file được đặt ở gốc.

## 1. Executive Summary

**Hiện trạng.** Smart Warranty 1.2.0 là một ứng dụng theo dõi bảo hành đồ gia dụng chạy hoàn toàn trên máy, đã hoàn thiện ở mức kỹ thuật cao: mã hóa từng trường và từng file, sao lưu `.swbackup` có mật khẩu, OCR hóa đơn trên máy cho 20 ngôn ngữ, nhắc hết hạn có nút hành động, báo cáo PDF cho bảo hiểm, 20 bản dịch `[CODE]`. Phần lõi "lưu món đồ và nhắc trước khi hết bảo hành" chạy tốt.

Điểm yếu nằm ở sản phẩm chứ không ở kỹ thuật:

1. **Ít lý do quay lại.** Sau khi nhập xong, app chỉ gọi người dùng khi một bảo hành sắp hết (mặc định 30, 7 và 0 ngày trước) hoặc khi nhắc sao lưu 30 ngày một lần `[CODE]`. Bảo trì định kỳ và lịch sử sửa chữa mới có thư mục rỗng và vài cột chờ sẵn `[CODE]`.
2. **Khoảnh khắc "đồ hỏng" chưa được phục vụ trọn vẹn.** App có trạng thái bảo hành, hóa đơn và hotline hãng, nhưng không có luồng yêu cầu bảo hành, không ghi lại lần sửa `[CODE]`.
3. **Nhập liệu còn thủ công ở đúng chỗ quan trọng nhất.** OCR không bao giờ đọc thời hạn bảo hành, không điền danh mục dù đã suy ra được, không nhận file chia sẻ từ app khác, một hóa đơn chỉ tạo một món `[CODE]`.
4. **An toàn dữ liệu phụ thuộc vào sự chăm chỉ của người dùng.** Chỉ có sao lưu thủ công; Android Auto Backup tắt; mất máy mà chưa sao lưu là mất hết `[CODE]`.
5. **Pro mỏng.** Chỉ có 4 tính năng thuần Pro (PDF, xuất CSV, phân tích giá trị, khóa app) cùng 3 giới hạn số lượng và sao lưu kèm file `[CODE]`. Không có giá trị Pro nào mang tính tự động hóa hay lặp lại hằng tháng, trong khi có bán gói tháng và gói năm.

**Cơ hội lớn nhất.**

- Biến app từ "sổ ghi bảo hành" thành **trợ lý vòng đời món đồ**: mua → kích hoạt/đổi trả → bảo trì → hỏng và yêu cầu bảo hành → sửa → bán lại. Mỗi chặng là một lý do mở app và phần lớn dùng lại hạ tầng đã có (nhắc việc, đính kèm, PDF, danh bạ hỗ trợ).
- **Tự động hóa việc nhập**: đọc thời hạn bảo hành, nhận file chia sẻ, nhập nhiều món một lượt.
- **Sao lưu tự động** là giá trị Pro tự nhiên nhất: tiết kiệm công, lặp lại, không tốn chi phí server.

**Ý tưởng khác biệt nhất.**

- **Claim Assistant** (P09): một chạm khi đồ hỏng, gom đủ hóa đơn, serial, hotline, link tra cứu bảo hành và xuất "bộ hồ sơ bảo hành".
- **Pre-expiry Check-up** (P08): trước khi hết bảo hành, app đưa danh sách kiểm tra theo loại thiết bị để người dùng phát hiện lỗi khi còn được sửa miễn phí.
- **Item Passport & Handover** (P15): chuyển hồ sơ món đồ cho người mua lại bằng một file; người nhận cần cài app để mở, tạo vòng lan truyền tự nhiên.
- **Household Sync** (P16): đồng bộ cả nhà, mã hóa đầu cuối, tận dụng cơ chế gộp theo `id` và `updatedAt` đã có trong phần khôi phục.

**Hướng Free/Pro.** Giữ Free đủ dùng cho nhu cầu lõi: ghi nhận, nhắc, tìm lại, yêu cầu bảo hành. Dời trọng tâm Pro từ "mở khóa giới hạn" sang "làm thay bạn": sao lưu tự động, kế hoạch bảo trì theo mẫu, hồ sơ PDF một chạm, phân tích chi phí sở hữu, đồng bộ gia đình. Nên xem lại hai quyết định cũ: khóa app và sao lưu kèm ảnh đang nằm sau paywall dù đều là an toàn dữ liệu cơ bản.

Tài liệu đề xuất **18 tính năng chi tiết** (mục 4), 10 ý tưởng nhỏ (cuối mục 3) và 7 hướng cần tìm hiểu thêm (mục 8).

## 2. Current Product Analysis

### 2.1 Existing features `[CODE]`

| Nhóm | Thực tế trong mã | Nguồn |
|---|---|---|
| Món đồ | Tên (bắt buộc duy nhất), danh mục, phòng, hãng, model, mã vạch, serial/số hóa đơn/ghi chú (mã hóa), ngày mua, giá + tiền tệ, nơi mua, người phụ trách. Một bảo hành cho mỗi món: `WarrantyMonths` hoặc `WarrantyUntil`. | `lib/core/db/tables.dart`, `lib/features/items/domain/item.dart`, `lib/features/items/domain/warranty_period.dart` |
| Thêm món | Bảng Quick Add 4 lựa chọn (quét hóa đơn, chọn ảnh, chọn PDF, nhập tay) → form 3 bước, lưu được từ bước 1, tự lưu nháp sau 1 giây. | `lib/features/scan/presentation/quick_add_sheet.dart`, `lib/features/items/presentation/item_form_page.dart`, `lib/features/items/application/item_draft_store.dart` |
| OCR hóa đơn | ML Kit trên máy; điền tên gợi ý, hãng, model, serial, số hóa đơn, ngày mua, tổng tiền, nơi mua. PDF chỉ đọc trang 1. | `lib/features/scan/application/ocr_service.dart`, `lib/features/scan/domain/receipt_parser.dart`, `assets/ocr/` |
| Mã vạch | Chỉ lưu mã, phát hiện trùng trong máy, gợi ý dùng làm serial. Không tra cứu sản phẩm. | `lib/features/scan/presentation/code_flow.dart`, `lib/features/scan/domain/serial_from_code.dart` |
| Đính kèm | Ảnh, hóa đơn, phiếu bảo hành, hướng dẫn sử dụng; ảnh nén JPEG cạnh dài 1600, bỏ EXIF, mã hóa AES trên đĩa; tối đa 25 MB mỗi file. | `lib/features/attachments/domain/attachment.dart`, `lib/core/files/attachment_processor.dart`, `lib/core/crypto/file_cipher.dart` |
| Trang chủ | Vòng tổng quan, 3 ô trạng thái lọc danh sách, nhóm "Cần chú ý / Còn hạn / Chưa có ngày / Đã hết hạn"; tìm theo tên + hãng + model + nơi mua hoặc khớp chính xác serial; lọc theo trạng thái, danh mục, phòng; 4 kiểu sắp xếp. | `lib/features/items/presentation/home_page.dart`, `lib/features/items/presentation/home_overview.dart`, `lib/features/items/domain/item_query.dart` |
| Nhắc việc | Nhắc bảo hành tự động theo các mốc 60/30/14/7/1/0 ngày (mặc định 30/7/0), ghi đè được theo từng món; nhắc tùy chỉnh gắn với món đồ, lặp mỗi N ngày; nút Xong / Hoãn 7 ngày / Ngừng nhắc ngay trên thông báo; gộp thông báo cùng ngày. | `lib/features/reminders/domain/reminder_planner.dart`, `lib/features/reminders/domain/custom_reminder.dart`, `lib/features/reminders/domain/notification_plan.dart` |
| Báo cáo | Tổng giá trị theo từng tiền tệ, phân tích theo phòng/danh mục (Pro), biểu đồ số bảo hành hết hạn trong 12 tháng tới, PDF bảo hiểm có phụ lục ảnh và hóa đơn. | `lib/features/reports/presentation/reports_page.dart`, `lib/features/reports/application/insurance_report_builder.dart` |
| Dữ liệu | Sao lưu `.swbackup` (AES-256-GCM, PBKDF2 600k vòng) lưu qua trình chọn file hệ thống; khôi phục luôn gộp theo `id`; nhập/xuất CSV 18 cột. | `lib/core/crypto/backup_cipher.dart`, `lib/features/backup/application/restore_service.dart`, `lib/features/csv/domain/csv_fields.dart` |
| Hỗ trợ hãng | Danh bạ hotline theo quốc gia, JSON ký Ed25519 tải từ CDN, lưu đệm 30 ngày; đã bật ở cả `env/dev.json` và `env/prod.json`. | `lib/features/support_directory/application/support_loader.dart`, `lib/features/support_directory/data/ed25519_check.dart` |
| Khác | Khóa app bằng sinh trắc học/khóa màn hình, Comfort View, 20 ngôn ngữ, thành viên gia đình dạng nhãn, thùng rác 30 ngày, chia sẻ thông tin món đồ dạng văn bản. | `lib/features/lock/application/lock_controller.dart`, `lib/app/theme/comfort.dart`, `lib/features/household/domain/household_member.dart`, `lib/features/items/presentation/item_share_text.dart` |

### 2.2 Main workflows `[CODE]`

1. **Thêm món từ hóa đơn:** Quick Add → máy ảnh/thư viện/PDF → `OcrService` → `receipt_parser` → màn Scan Review (`FormMerger` chỉ điền ô trống, giá trị mâu thuẫn thành đề xuất chấp nhận/bỏ qua) → `SaveItem` → `DriftItemRepository.create` mã hóa trường, ghi DB và đồng bộ nhắc việc trong một transaction. (`lib/features/scan/application/scan_review_controller.dart`, `lib/features/scan/domain/form_merger.dart`, `lib/features/items/application/item_use_cases.dart`, `lib/features/items/data/drift_item_repository.dart`)
2. **Nhắc hết hạn:** `planWarrantyReminders` tạo một nhắc cho mỗi mốc → `NotificationScheduler` xếp lịch 50 nhắc gần nhất → job WorkManager hằng ngày và mỗi lần mở lại app xếp lại lịch → chạm thông báo mở `/item/<id>`. (`lib/features/reminders/application/notification_scheduler.dart`, `lib/features/reminders/background_task.dart`, `lib/app/notification_links.dart`)
3. **Xem món đồ khi cần:** trang chi tiết có thước bảo hành, nút "Mở hóa đơn" và "Gọi" (hotline đã lưu đệm), lưới đính kèm, hàng Nhắc việc và Hỗ trợ. (`lib/features/items/presentation/item_detail_page.dart`, `lib/features/support_directory/presentation/support_page.dart`)
4. **Sao lưu/khôi phục:** trình hướng dẫn nhiều bước, chạy trong isolate, KDF gốc qua platform channel. (`lib/features/backup/application/backup_wizard_controller.dart`, `lib/features/backup/data/backup_isolate.dart`, `lib/core/crypto/native_kdf.dart`)
5. **Mua Pro:** `FeatureGate.check` → `PaywallCard` hoặc `/paywall?reason=` → RevenueCat (tháng, năm, trọn đời). (`lib/core/entitlements/feature_gate.dart`, `lib/features/paywall/presentation/paywall_page.dart`, `lib/core/entitlements/revenuecat_gateway.dart`)

### 2.3 Architecture and modules `[CODE]`

- Feature-first, phân lớp Presentation → Application → Domain ← Data; Riverpod viết tay; Drift + SQLite, schema v7 (`lib/core/db/app_database.dart`).
- Mã hóa theo trường và theo file bằng DEK bọc trong Keystore (`lib/core/crypto/key_manager.dart`, `lib/core/crypto/crypto_service.dart`). Hệ quả: serial, số hóa đơn, ghi chú không tìm, lọc, sắp xếp được bằng SQL; serial chỉ tra chính xác qua `serial_hash`.
- `items` và `attachments` có `rev`, `updated_at`, `deleted_at` (sẵn cho đồng bộ). `categories`, `rooms`, `household_members` không có, và bị xóa cứng (`lib/core/db/tables.dart`).
- Mạng chỉ dùng cho RevenueCat và một CDN tĩnh (văn bản pháp lý, danh bạ hỗ trợ, font CJK). Không có tài khoản, không có backend (`lib/core/env.dart`, `lib/features/legal/data/legal_io.dart`, `lib/features/reports/data/pdf_font_store.dart`).
- Android: quyền `INTERNET`, `ACCESS_NETWORK_STATE`, `RECEIVE_BOOT_COMPLETED`, `CAMERA`; `allowBackup="false"`; không có intent filter nhận chia sẻ; deep link tắt (`android/app/src/main/AndroidManifest.xml`).

### 2.4 Monetization as implemented `[CODE]`

Nguồn: `lib/core/entitlements/feature_gate.dart`, `lib/core/entitlements/entitlement_service.dart`, `lib/features/paywall/domain/benefits.dart`.

| Tính năng | Free | Premium |
|---|---|---|
| Số món đồ | 25 | Không giới hạn |
| File mỗi món | 3, cộng 1 hóa đơn không tính | Không giới hạn |
| OCR hóa đơn | 10 lần mỗi tháng (chỉ tính khi điền được ít nhất một ô) | Không giới hạn |
| Sao lưu | Chỉ dữ liệu, không kèm ảnh/hóa đơn | Đầy đủ (còn dùng được 30 ngày sau khi hết Pro) |
| PDF bảo hiểm, xuất CSV, phân tích giá trị, bật khóa app | Khóa | Có |
| Nhắc việc, mã vạch, thành viên, danh bạ hỗ trợ, giao diện, nhập CSV, khôi phục | Có | Có |

- Hai bậc `free` và `premium`; ba gói tháng/năm/trọn đời; Pro còn hiệu lực 3 ngày sau hạn khi offline (`premiumGrace`).
- Màn paywall mặc định chỉ liệt kê 5 trong 8 lợi ích; 3 lợi ích còn lại (đính kèm, CSV, phân tích) chỉ hiện khi paywall mở từ đúng lý do đó (`lib/features/paywall/domain/benefits.dart`).
- Không có cảnh báo trước khi chạm mốc 25 món; chỉ Cài đặt hiển thị `x/25` (`lib/features/settings/presentation/premium_section.dart`).
- Khôi phục sao lưu không áp giới hạn 25 món (`lib/features/backup/application/restore_service.dart`).

### 2.5 Strengths

- `[CODE]` Quyền riêng tư là thật chứ không phải khẩu hiệu: không analytics, không tài khoản, mã hóa tại chỗ, ẩn tên món trên thông báo khi bật khóa app (`lib/features/reminders/notification_wiring.dart`).
- `[CODE]` Độ phủ ngôn ngữ rộng: 20 ARB, 20 bộ luật OCR, font PDF cho nhiều hệ chữ (`lib/app/l10n/`, `assets/ocr/`, `lib/features/reports/data/report_fonts.dart`).
- `[CODE]` Nhắc việc chín chắn: tự bỏ mốc đã qua, hoãn không vượt quá ngày hết hạn, xử lý nút bấm ở isolate nền (`lib/features/reminders/domain/reminder_actions.dart`, `lib/features/reminders/notification_background.dart`).
- `[CODE]` Nền dữ liệu sẵn sàng mở rộng: khóa chính UUID, `rev`, xóa mềm, khôi phục kiểu gộp.
- `[HYPOTHESIS]` Thông điệp "không tài khoản, dữ liệu ở trên máy" là lý do cài đặt đáng kể với nhóm người dùng lo ngại quyền riêng tư. *Kiểm chứng:* chạy thử nghiệm trang cửa hàng trên Play Console với hai phiên bản mô tả ngắn, một bản nhấn riêng tư, một bản nhấn tiện ích.

### 2.6 Limitations and friction

- `[CODE]` **Thời hạn bảo hành luôn nhập tay.** `ParsedReceipt` không có trường bảo hành (`lib/features/scan/domain/parsed_receipt.dart`). Lưu mà thiếu bảo hành chỉ nhận hộp thoại "sẽ không nhắc".
- `[CODE]` **Danh mục không tự điền.** Bộ phân tích suy ra danh mục nhưng chỉ dùng để ghép tên gợi ý (`lib/features/scan/domain/receipt_names.dart`).
- `[CODE]` **Một hóa đơn tạo một món**, tổng tiền là tổng cả hóa đơn; đính kèm thuộc về đúng một món (`item_id` trong `lib/core/db/tables.dart`).
- `[CODE]` **Không OCR cho món đã có.** Quét chỉ tạo món mới; đính thêm hóa đơn vào món có sẵn không chạy OCR.
- `[CODE]` **Không nhận file từ app khác.** Giá trị `shareIntent` và `docScan` đã khai báo trong `lib/features/attachments/domain/attachment.dart` nhưng không nơi nào dùng.
- `[CODE]` **Một bảo hành cho mỗi món.** Không mô hình hóa bảo hành mở rộng, bảo hành riêng linh kiện, hạn đổi trả.
- `[CODE]` **Bảo trì, lịch sử sửa chữa, nhà cung cấp dịch vụ chưa có.** `lib/features/maintenance/`, `lib/features/service_history/`, `lib/features/providers/` chỉ có `.gitkeep`. Phần chờ sẵn: `ReminderType.maintenance` và `repairWarranty` (`lib/features/reminders/domain/reminder.dart`), cột `maintenance_default_days` và `service_event_id` (`lib/core/db/tables.dart`), loại đính kèm `serviceBill`. Bảng nhắc việc còn chủ động bỏ qua hai loại này (`lib/features/reminders/domain/reminder_board.dart`).
- `[CODE]` **Không có sao lưu tự động hay sao lưu đám mây.** Job hằng ngày không tạo bản sao lưu (`lib/features/reminders/background_task.dart`).
- `[CODE]` **Không có điểm chạm ngoài app:** không widget, không lối tắt ứng dụng, không xuất lịch.
- `[CODE]` **Thành viên gia đình chỉ là nhãn:** không chia sẻ, không lọc Trang chủ theo người phụ trách (`lib/features/household/presentation/household_page.dart`).
- `[CODE]` **Tìm kiếm bỏ sót:** ghi chú, số hóa đơn, mã vạch, tên danh mục/phòng/thành viên không tìm được; `search_key` chỉ ghép từ tên, hãng, model, nơi mua (`buildSearchKey` trong `lib/features/items/data/drift_item_repository.dart`).
- `[CODE]` **Không có vòng đời món đồ:** chỉ có "đang có" và "đã xóa"; thùng rác tự dọn sau 30 ngày (`lib/features/items/domain/deleted_retention.dart`).
- `[CODE]` **Nhắc tùy chỉnh bắt buộc gắn với một món đồ** dù cột `item_id` cho phép rỗng (`lib/features/reminders/domain/custom_reminder.dart`).
- `[HYPOTHESIS]` **App trống không có giá trị**, và việc nhập 10 đến 30 món đầu tiên là rào cản bỏ cuộc lớn nhất. *Kiểm chứng:* nhờ 5 người quen cài app, quan sát họ nhập món đồ trong 15 phút, đếm số món nhập được và điểm họ dừng lại.
- `[HYPOTHESIS]` **Tần suất dùng tự nhiên rất thấp** (khi mua đồ mới, khi có nhắc, khi đồ hỏng), nên gói tháng khó giữ chân. *Kiểm chứng:* xem tỷ lệ hủy theo gói trên bảng điều khiển RevenueCat sau 60 ngày bán.

### 2.7 Old decisions worth revisiting

| Quyết định | Trong mã | Vì sao nên xem lại |
|---|---|---|
| Khóa app là Pro | `EnableAppLock` trong `lib/core/entitlements/feature_gate.dart` | App tự định vị là riêng tư. Khóa app là kỳ vọng cơ bản của một kho giấy tờ, chi phí bằng 0, và người đã hết Pro vẫn giữ được khóa. Giá trị bán hàng thấp, cảm giác "bị cắt xén" cao `[HYPOTHESIS]`. |
| Sao lưu kèm ảnh là Pro | `FullBackup` trong `lib/core/entitlements/feature_gate.dart` | Chính app cảnh báo rằng hóa đơn là bằng chứng bảo hành. Bản sao lưu Free thiếu hóa đơn tức là thiếu thứ quý nhất. Nên chuyển giá trị Pro sang *tự động hóa* sao lưu (P13). |
| Không analytics, không báo lỗi (ADR-09) | Không có phụ thuộc nào trong `pubspec.yaml` | Không đo được gì nên không thử được mốc 25 món (chính ADR-08 nói mốc này chờ A/B test). Xem phương án đếm cục bộ ở mục 8. |
| Không backend, không tài khoản (ADR-11) | `lib/core/env.dart` | Chặn đồng bộ gia đình và AI trên máy chủ. Có đường vòng không cần backend (P13, P16 giai đoạn đầu). |
| Giới hạn 25 món | `FreeLimits.items` | Chưa có số liệu để nói đúng hay sai. Cần cơ chế đo trước khi đổi. |
| Tra cứu sản phẩm qua mã vạch nằm ngoài phạm vi | `lib/features/scan/presentation/code_flow.dart` | Quét mã mà không nhận lại gì là trải nghiệm hụt `[HYPOTHESIS]`. Xem mục 8. |
| Nhắc tùy chỉnh phải gắn món đồ | `lib/features/reminders/domain/custom_reminder.dart` | Chặn hướng mở rộng sang giấy tờ có hạn (P18). |

## 3. Feature Opportunity Map

| Lens | Cơ hội | Mã đề xuất |
|---|---|---|
| **Core Enhancement** | Tự điền thời hạn bảo hành và danh mục | P01 |
| | Nhiều lớp bảo hành, hạn đổi trả, hạn kích hoạt | P02 |
| | Một hóa đơn cho nhiều món | P05 |
| | Lịch sử sửa chữa và bảo hành sau sửa | P10 |
| **Essential** | Nhận file chia sẻ từ app khác, hộp chờ xử lý | P03 |
| | Sao lưu tự động | P13 |
| | Widget, lối tắt, xuất lịch | P12 |
| **Smart & Automation** | Quét nhãn máy cho món đã có | P06 |
| | Điểm sức khỏe dữ liệu và bản tin tháng | P07 |
| | Kế hoạch bảo trì theo mẫu | P11 |
| | Trích xuất bằng AI | P17 |
| **UX & Workflow Innovation** | Nhập nhanh theo phòng | P04 |
| | Trợ lý yêu cầu bảo hành | P09 |
| **Creative & Differentiating** | Kiểm tra trước khi hết bảo hành | P08 |
| | Hộ chiếu món đồ và chuyển giao | P15 |
| **Advanced & Pro** | Phân tích chi phí sở hữu | P14 |
| | Sao lưu tự động có phiên bản | P13 |
| | Đồng bộ gia đình | P16 |
| **Radical Ideas** | Đồng bộ gia đình mã hóa đầu cuối | P16 |
| | AI đọc mọi loại chứng từ | P17 |
| | Mở rộng sang "mọi thứ có hạn" | P18 |

**Ý tưởng nhỏ, không viết chi tiết** (giá trị có thật nhưng chưa đủ tầm một tính năng):

| Ý tưởng | Căn cứ trong mã | Ghi chú |
|---|---|---|
| Lọc Trang chủ theo người phụ trách | `lib/features/items/application/home_query.dart`; issue mở #137 | Nửa ngày. Làm cùng P07. |
| Tìm kiếm cả danh mục, phòng, thành viên, mã vạch | `search_key` chỉ gồm tên + hãng + model + nơi mua | Thêm vào `search_key` rồi chạy `reindexSearchKeys()`. |
| Nút "Xóa vĩnh viễn" trong thùng rác | `lib/features/items/presentation/recently_deleted_page.dart` chỉ có khôi phục | Cần cho người muốn xóa dữ liệu nhạy cảm ngay. |
| Giờ yên lặng cho thông báo | Cài đặt chỉ có một giờ nhắc chung | Giá trị thấp vì đã chọn được giờ nhắc. |
| Theo dõi cho mượn | Không có trong mã | Có thể là một loại sự kiện trong P10. |
| Cảnh báo sớm khi gần 25 món | Chỉ Cài đặt hiện `x/25` | Việc bán hàng, không phải tính năng. Xem mục 6. |
| Paywall mặc định hiện đủ 8 lợi ích | `lib/features/paywall/domain/benefits.dart` | Việc bán hàng. Xem mục 6. |
| Gói xuất khẩn cấp (ZIP mọi hóa đơn) | Đã có PDF kèm phụ lục | Trùng phần lớn với PDF hiện tại. |
| Mẹo ngữ cảnh lần đầu dùng | `lib/features/onboarding/presentation/onboarding_page.dart` chỉ có 3 trang giới thiệu | Nguồn yêu cầu là báo cáo mẫu của bên kiểm thử, độ tin cậy thấp. |
| Gợi ý đánh giá trong app | Nút Đánh giá hiện là liên kết | Cần thêm thư viện; cân nhắc sau khi có P08/P09 tạo khoảnh khắc hài lòng. |

## 4. Detailed Feature Proposals

Cách đọc điểm: thang 1–5. Với **Complexity**, 5 là rất phức tạp (điểm cao là xấu). Các tiêu chí còn lại, điểm cao là tốt. Ước lượng công sức theo giả định A4.

Các cách kiểm chứng rẻ dùng lặp lại trong mục này:

- **V-interview:** nhờ 5 người (người quen, người thân lớn tuổi) dùng thử 15 phút, quan sát và hỏi.
- **V-fakedoor:** thêm một dòng "Sắp có" trong app, chạm vào thì mở thư góp ý soạn sẵn (`lib/features/settings/application/feedback_mail.dart`); đếm số thư nhận được.
- **V-listing:** thử nghiệm trang cửa hàng trên Play Console với ảnh chụp màn hình hoặc mô tả nêu tính năng đó.
- **V-landing:** thêm một khối giới thiệu kèm nút "Báo tôi khi có" trên trang `web/IntroductionPage/`, đếm lượt bấm.

---

### P01. Smart Warranty Fill

- **Feature Name:** Smart Warranty Fill (tự điền thời hạn bảo hành và danh mục)
- **Description:** Khi quét hóa đơn hoặc phiếu bảo hành, app đọc luôn thời hạn bảo hành ("Bảo hành 24 tháng", "2-year warranty") và điền danh mục đã suy ra. Khi không đọc được, app gợi ý thời hạn theo chính lịch sử của người dùng (món cùng hãng hoặc cùng danh mục gần nhất).
- **User Problem / User Value:** `[CODE]` Thời hạn bảo hành là dữ liệu quyết định toàn bộ giá trị của app (không có nó thì không có nhắc), nhưng lại là trường duy nhất OCR không bao giờ điền: `ParsedReceipt` không có trường bảo hành (`lib/features/scan/domain/parsed_receipt.dart`). Danh mục được suy ra nhưng chỉ dùng để ghép tên (`lib/features/scan/domain/receipt_names.dart`). `[HYPOTHESIS]` Nhiều món được lưu mà không có bảo hành vì người dùng lười nhập thêm. *Kiểm chứng:* V-interview, đếm số món thiếu bảo hành sau buổi thử.
- **User Workflow:** Quét hóa đơn → màn Scan Review hiện thêm dòng "Bảo hành: 24 tháng (từ hóa đơn)" và "Danh mục: Máy giặt" → người dùng chấp nhận hoặc sửa → lưu. Nếu không đọc được: hiện gợi ý "Lần trước bạn nhập 24 tháng cho Samsung" dưới dạng chip.
- **Why It Matters:** Rút ngắn bước nhập quan trọng nhất và tăng tỷ lệ món có nhắc việc, tức tăng số lần app chủ động gọi người dùng quay lại.
- **Innovation Level:** Meaningful
- **Monetization:** **Free.** Đây là chất lượng của luồng lõi. OCR vẫn chịu hạn mức 10 lần mỗi tháng như hiện tại nên không cần ranh giới mới.
- **Technical Impact and Required Changes:**
  - Business logic: thêm trường `warranty` vào `ParsedReceipt` (freezed, cần chạy lại build_runner), thêm luật trong `lib/features/scan/domain/receipt_parser.dart` và `lib/features/scan/domain/receipt_rules.dart`; `FormMerger` (`lib/features/scan/domain/form_merger.dart`) nhận thêm hai trường.
  - Dữ liệu tĩnh: thêm nhãn bảo hành vào 20 file `assets/ocr/rules_<locale>.json` và mẫu kiểm thử trong `test/fixtures/ocr/`.
  - Ánh xạ danh mục suy ra sang danh mục hệ thống (`lib/features/taxonomy/domain/default_classifiers.dart`).
  - Gợi ý theo lịch sử: một truy vấn mới trong `lib/features/items/data/drift_item_repository.dart`.
  - Không đổi schema, không thêm phụ thuộc.
- **Feasibility, Complexity, Risks:** Khả thi cao. **Complexity: Low–Medium** (4–6 ngày; phần nặng là luật cho 20 ngôn ngữ). Rủi ro: đọc sai thời hạn dẫn tới nhắc sai ngày. Giảm rủi ro bằng cách luôn hiện dưới dạng đề xuất cần chấp nhận, đúng cơ chế "from receipt" hiện có.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 5 | Bỏ bước nhập tay quan trọng nhất |
  | User Need | 5 | Mọi lần thêm món đều gặp |
  | Differentiation | 3 | Kỳ vọng hợp lý của một app quét hóa đơn |
  | Retention | 3 | Gián tiếp: nhiều món có nhắc hơn |
  | Monetization | 2 | Không bán trực tiếp |
  | Feasibility | 4 | Dùng lại toàn bộ khung OCR |
  | Complexity | 2 | Chủ yếu là luật và dữ liệu thử |
  | Strategic Impact | 4 | Củng cố lời hứa "thêm món dưới 30 giây" |

- **Recommendation:** **Làm ngay.** Chi phí thấp, tác động vào đúng điểm nghẽn của luồng lõi.

---

### P02. Coverage Timeline

- **Feature Name:** Coverage Timeline (nhiều lớp bảo hành, hạn đổi trả, hạn kích hoạt)
- **Description:** Mỗi món đồ có một dòng thời gian gồm nhiều "lớp bảo vệ": bảo hành hãng, bảo hành mở rộng, bảo hành riêng linh kiện (ví dụ máy nén 10 năm), hạn đổi trả, hạn đăng ký kích hoạt bảo hành, bảo hiểm thiết bị. Mỗi lớp có ngày bắt đầu, ngày kết thúc và nhắc việc riêng.
- **User Problem / User Value:** `[CODE]` Mô hình chỉ có một bảo hành cho mỗi món (`lib/features/items/domain/warranty_period.dart`). `[HYPOTHESIS]` Người dùng thật có các tình huống mô hình này không ghi được: mua thêm gói bảo hành mở rộng, linh kiện chính có thời hạn dài hơn thân máy, phải đăng ký trong vài ngày để được bảo hành, có hạn đổi trả ngắn sau khi mua. *Kiểm chứng:* V-interview với câu hỏi "món nào của bạn có hơn một thời hạn?"; V-fakedoor bằng nút "Thêm bảo hành khác" trên form.
- **User Workflow:** Trong form món đồ, sau bảo hành chính có nút "Thêm lớp bảo vệ" → chọn loại → nhập thời hạn → lưu. Trang chi tiết hiển thị dòng thời gian các lớp. Ngay sau khi mua, thông báo đầu tiên là "Còn 3 ngày để đổi trả" hoặc "Còn 5 ngày để đăng ký bảo hành".
- **Why It Matters:** Hạn đổi trả và hạn kích hoạt tạo điểm chạm **trong tuần đầu sau khi mua**, lúc người dùng còn hứng thú, thay vì im lặng nhiều tháng tới khi sắp hết bảo hành. Nhiều lớp bảo hành cũng làm dữ liệu chính xác hơn với món đắt tiền, là những món người dùng quan tâm nhất.
- **Innovation Level:** Differentiating
- **Monetization:** **Free.** Đây là tính đúng đắn của dữ liệu lõi; khóa lại sẽ thành "tính năng cơ bản bị cắt xén". Doanh thu đến gián tiếp qua giới hạn 25 món và qua P09, P14.
- **Technical Impact and Required Changes:**
  - Data model: bảng mới `coverages` (id, item_id, kind, nhãn, ngày bắt đầu, số tháng hoặc ngày kết thúc, nhà cung cấp, chi phí, `rev`, `deleted_at`). Giữ nguyên `warranty_months`/`warranty_end` trên `items` làm bảo hành chính để không phá chỉ mục sắp xếp, CSV và bản sao lưu cũ. Schema v8: tăng phiên bản, thêm bước migration, dump mới trong `drift_schemas/`, sinh lại `test/generated_migrations/`.
  - Business logic: `planWarrantyReminders` (`lib/features/reminders/domain/reminder_planner.dart`) và `lib/features/reminders/data/drift_reminder_sync.dart` lập nhắc cho từng lớp; mốc riêng cho hạn ngắn (3/1/0 ngày). Trạng thái món đồ (`lib/features/warranty/domain/warranty_status.dart`) lấy theo lớp còn hiệu lực có hạn xa nhất.
  - Sao lưu: thêm bảng vào `lib/features/backup/data/drift_backup_source.dart`, `lib/features/backup/application/backup_row_validator.dart`, `lib/features/backup/data/backup_migrator.dart`.
  - UI: form, trang chi tiết, PDF (`lib/features/reports/application/insurance_report_builder.dart`).
- **Feasibility, Complexity, Risks:** Khả thi. **Complexity: Medium–High** (khoảng 2 tuần). Rủi ro: (1) cửa sổ 50 thông báo (`notificationWindow` trong `lib/features/reminders/domain/notification_plan.dart`) đầy nhanh hơn; (2) form phình ra, cần giữ lớp phụ ở dạng mở rộng tùy chọn; (3) tương thích ngược của `.swbackup`.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Ghi đúng thực tế của món đắt tiền |
  | User Need | 4 | Chưa có số liệu, nhưng tình huống phổ biến `[HYPOTHESIS]` |
  | Differentiation | 4 | Hạn đổi trả và hạn kích hoạt là góc ít ai phục vụ `[HYPOTHESIS]` |
  | Retention | 4 | Tạo điểm chạm ngay tuần đầu |
  | Monetization | 2 | Gián tiếp |
  | Feasibility | 3 | Đụng schema, nhắc việc, sao lưu |
  | Complexity | 4 | Nhiều module cùng đổi |
  | Strategic Impact | 4 | Nền cho P08, P09, P10 |

- **Recommendation:** **Làm, ở Phase 2.** Bắt đầu bằng hai loại có giá trị rõ nhất (bảo hành mở rộng, hạn đổi trả), các loại khác thêm sau trên cùng bảng.

---

### P03. Share-to-App và Capture Inbox

> Cập nhật 2026-12-23: phần nhận chia sẻ đã làm cho Android (#273, `SYSTEM_DESIGN.md` §6.11). Hộp chờ chưa làm.

- **Feature Name:** Share-to-App và Capture Inbox (nhận file chia sẻ, hộp chờ xử lý)
- **Description:** Smart Warranty xuất hiện trong bảng chia sẻ của Android cho ảnh và PDF. Người dùng chia sẻ hóa đơn điện tử từ email, ảnh chụp màn hình đơn hàng online, ảnh từ thư viện vào app, rồi chọn: tạo món mới (có OCR), đính vào món có sẵn, hoặc để vào hộp chờ xử lý sau.
- **User Problem / User Value:** `[CODE]` App không có intent filter nhận chia sẻ (`android/app/src/main/AndroidManifest.xml`); nguồn `shareIntent` đã khai báo nhưng không dùng (`lib/features/attachments/domain/attachment.dart`). Muốn đưa hóa đơn PDF từ email vào app, người dùng phải lưu file ra máy rồi mở app và chọn lại. `[HYPOTHESIS]` Phần lớn hóa đơn của hàng mua online tồn tại dưới dạng email hoặc ảnh chụp màn hình, không phải giấy. *Kiểm chứng:* V-interview, hỏi "hóa đơn món gần nhất bạn mua đang nằm ở đâu?".
- **User Workflow:** Trong Gmail mở hóa đơn PDF → Chia sẻ → Smart Warranty → bảng chọn 3 lựa chọn → nếu "Tạo món mới" thì vào Scan Review như luồng hiện tại. Hộp chờ hiện một thẻ trên Trang chủ: "3 hóa đơn chờ xử lý".
- **Why It Matters:** Đưa app vào đúng thời điểm mua hàng (lúc nhận email xác nhận), giảm số món "định nhập mà quên".
- **Innovation Level:** Meaningful
- **Monetization:** **Free.** Là kênh nạp dữ liệu, càng nhiều dữ liệu càng nhanh chạm 25 món. OCR vẫn tính vào hạn mức.
- **Technical Impact and Required Changes:**
  - Android: thêm intent filter `ACTION_SEND`/`ACTION_SEND_MULTIPLE` cho `image/*` và `application/pdf`; thêm một platform channel trong `android/app/src/main/kotlin/com/xocami/smart_warranty/MainActivity.kt` (đã có 3 channel, không cần thư viện mới). Không thêm quyền nào.
  - Kiến trúc: file chia sẻ phải chờ sau `LockGate`, giống cách liên kết thông báo được giữ lại tới khi mở khóa (`lib/features/lock/application/lock_controller.dart`, `lib/app/notification_links.dart`).
  - Luồng: dùng lại `PickReceipt` và `scan_handoff` (`lib/features/scan/application/pick_receipt.dart`, `lib/features/scan/application/scan_handoff.dart`); file tạm qua `lib/core/files/temp_dirs.dart`.
  - Hộp chờ (giai đoạn 2 của tính năng): bảng nhỏ `inbox_captures` hoặc mở rộng `lib/features/attachments/application/pending_capture_store.dart`; file vẫn mã hóa qua `lib/core/files/attachment_store.dart`.
- **Feasibility, Complexity, Risks:** Khả thi cao. **Complexity: Medium** (1 tuần cho phần chia sẻ, thêm 3 ngày cho hộp chờ). Rủi ro: (1) file lạ, kích thước lớn: giữ nguyên các giới hạn 25 MB và 50 MP hiện có; (2) cập nhật `docs/ANDROID_PERMISSIONS.md` dù không thêm quyền; (3) trạng thái khi app chưa qua onboarding.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Bỏ thao tác lưu file rồi chọn lại |
  | User Need | 4 | Hóa đơn điện tử ngày càng phổ biến `[HYPOTHESIS]` |
  | Differentiation | 2 | Là kỳ vọng chuẩn trên Android |
  | Retention | 3 | Có mặt đúng lúc mua hàng |
  | Monetization | 2 | Gián tiếp qua hạn mức |
  | Feasibility | 4 | Đã có sẵn channel và luồng quét |
  | Complexity | 3 | Native + trạng thái khóa app |
  | Strategic Impact | 3 | Mở đường cho nguồn dữ liệu số |

- **Recommendation:** **Làm, ở Phase 1** (phần chia sẻ). Hộp chờ làm sau khi có phản hồi.

---

### P04. Room Sweep

- **Feature Name:** Room Sweep (nhập nhanh theo phòng)
- **Description:** Chế độ dẫn dắt để nhập nhiều món liên tiếp: chọn phòng → chụp ảnh món đồ → gõ tên hoặc chọn danh mục → "Món tiếp theo". Mỗi món lưu ngay với ảnh, phòng, danh mục; chi tiết bổ sung sau qua danh sách "cần hoàn thiện" (P07).
- **User Problem / User Value:** `[CODE]` Thêm món nào cũng đi qua form 3 bước (`lib/features/items/presentation/item_form_page.dart`); không có nhập hàng loạt ngoài CSV. `[HYPOTHESIS]` App trống không có giá trị và người dùng mới bỏ cuộc trước khi nhập đủ số món để thấy lợi ích. *Kiểm chứng:* V-interview, so sánh số món nhập được trong 10 phút giữa form hiện tại và một bản dựng thử của chế độ này.
- **User Workflow:** Sau onboarding: "Đi một vòng quanh nhà trong 5 phút?" → chọn "Phòng khách" → chụp TV → tên tự gợi ý "TV" theo danh mục → Tiếp → chụp điều hòa... → Xong: "Đã thêm 8 món. 8 món chưa có bảo hành, bổ sung ngay?".
- **Why It Matters:** Giải bài toán khởi động lạnh, đồng thời đưa người dùng tới mốc 25 món nhanh hơn, tức tới thời điểm cân nhắc Pro sớm hơn, khi họ vừa bỏ công nhập và thấy giá trị.
- **Innovation Level:** Meaningful
- **Monetization:** **Free.** Giới hạn 25 món là ranh giới tự nhiên. Thanh tiến độ "18/25" trong chế độ này thay cho cảnh báo sớm đang thiếu.
- **Technical Impact and Required Changes:**
  - UI/UX: một trang mới ngoài shell, dùng `SaveItem` (`lib/features/items/application/item_use_cases.dart`) và `lib/features/attachments/application/item_attachment_adder.dart`; bỏ hộp thoại "sẽ không nhắc" trong chế độ này.
  - Onboarding: thêm lối vào ở `lib/features/onboarding/presentation/quick_setup.dart` và trạng thái trống `lib/features/items/presentation/home_empty_state.dart`.
  - Không đổi schema, không thêm phụ thuộc.
- **Feasibility, Complexity, Risks:** Khả thi cao. **Complexity: Low–Medium** (khoảng 1 tuần). Rủi ro: tạo ra nhiều món "rỗng" không có bảo hành; phải đi kèm P07 để kéo người dùng quay lại hoàn thiện.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Có kho đồ trong vài phút |
  | User Need | 4 | Rào cản khởi động `[HYPOTHESIS]` |
  | Differentiation | 3 | Cách nhập theo phòng tạo cảm giác "kiểm kê nhà" |
  | Retention | 3 | Tăng kích hoạt ban đầu |
  | Monetization | 4 | Đưa người dùng tới mốc 25 món nhanh |
  | Feasibility | 5 | Ghép từ thành phần có sẵn |
  | Complexity | 2 | Một trang mới, không đổi dữ liệu |
  | Strategic Impact | 4 | Tác động trực tiếp tới kích hoạt và chuyển đổi |

- **Recommendation:** **Làm ngay**, cùng đợt với P07.

---

### P05. Multi-Item Receipt

- **Feature Name:** Multi-Item Receipt (một hóa đơn cho nhiều món)
- **Description:** Sau khi quét một hóa đơn, người dùng thêm tiếp các món khác trên cùng hóa đơn. Các món dùng chung hóa đơn, ngày mua, nơi mua, số hóa đơn; chỉ cần nhập tên và giá riêng.
- **User Problem / User Value:** `[CODE]` Một lần quét tạo đúng một món, tổng tiền là tổng cả hóa đơn, và file đính kèm thuộc về một món duy nhất (`lib/features/scan/application/scan_review_controller.dart`, cột `item_id` trong `lib/core/db/tables.dart`). `[HYPOTHESIS]` Mua nhiều thiết bị trong một lần (dọn nhà mới, mua combo) là tình huống thường gặp. *Kiểm chứng:* V-interview, xin xem 3 hóa đơn điện máy gần nhất và đếm số dòng hàng.
- **User Workflow:** Lưu món đầu từ Scan Review → "Hóa đơn này còn món khác?" → form rút gọn đã điền sẵn ngày, nơi mua, số hóa đơn → nhập tên, giá → lặp lại.
- **Why It Matters:** Tránh việc quét lại cùng một hóa đơn nhiều lần (tốn hạn mức OCR) hoặc nhập sai giá.
- **Innovation Level:** Incremental
- **Monetization:** **Free.** Chỉ lần quét đầu tính vào hạn mức OCR.
- **Technical Impact and Required Changes:**
  - Cách đơn giản nhất: **sao chép file hóa đơn** cho mỗi món (ảnh đã nén cạnh dài 1600 nên nhỏ). Không đổi schema. Dùng lại `cloneItem` (`lib/features/items/domain/item_clone.dart`) cho phần trường chung.
  - Cách triệt để (chỉ làm nếu dung lượng thành vấn đề): bảng nối món–đính kèm; đụng tới sao lưu, khôi phục, quét file mồ côi và `lib/features/attachments/application/attachment_gate.dart`.
  - Tách dòng hàng tự động bằng luật không đáng tin; để cho P17.
- **Feasibility, Complexity, Risks:** Khả thi cao với cách sao chép. **Complexity: Low** (3–4 ngày). Rủi ro: trùng file làm tăng dung lượng sao lưu; chấp nhận được ở quy mô hộ gia đình.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 3 | Tiện khi mua nhiều món |
  | User Need | 3 | Không phải lần mua nào cũng gặp |
  | Differentiation | 2 | Cải tiến luồng có sẵn |
  | Retention | 1 | Không tạo lý do quay lại |
  | Monetization | 1 | Không |
  | Feasibility | 4 | Dùng lại nhân bản món |
  | Complexity | 2 | Không đổi schema |
  | Strategic Impact | 2 | Hoàn thiện luồng quét |

- **Recommendation:** **Làm, ưu tiên thấp** (Phase 2), bằng cách sao chép file.

---

### P06. Label Scan cho món đã có

- **Feature Name:** Label Scan (quét nhãn máy, đọc lại chứng từ cho món đã có)
- **Description:** Từ trang chi tiết hoặc form sửa, người dùng quét nhãn thông số trên thiết bị để điền serial và model, hoặc bấm "Đọc lại" trên một hóa đơn/phiếu bảo hành đã đính kèm để điền các ô còn trống.
- **User Problem / User Value:** `[CODE]` OCR chỉ chạy khi tạo món mới; đính hóa đơn vào món có sẵn không chạy OCR (`lib/features/scan/presentation/quick_add_sheet.dart`, `lib/features/attachments/application/item_attachment_adder.dart`). Serial phải gõ tay hoặc quét mã vạch, mà mã 8–14 chữ số bị loại vì là EAN/UPC (`lib/features/scan/domain/serial_from_code.dart`). `[HYPOTHESIS]` Serial là thứ người dùng hay bỏ trống nhất và hối tiếc nhất khi cần bảo hành. *Kiểm chứng:* V-interview, đếm số món có serial sau buổi thử.
- **User Workflow:** Trang chi tiết → ô Serial trống hiện nút "Quét nhãn máy" → chụp nhãn → đề xuất "Serial: R58M… / Model: WW90T…" → chấp nhận.
- **Why It Matters:** Hoàn thiện hồ sơ cho các món nhập nhanh từ P04, và làm P09 hữu dụng (yêu cầu bảo hành luôn cần serial).
- **Innovation Level:** Meaningful
- **Monetization:** **Free + Pro Upgrade.** Ranh giới là hạn mức OCR sẵn có: Free 10 lần đọc mỗi tháng tính chung, Pro không giới hạn. Không tạo ranh giới mới.
- **Technical Impact and Required Changes:**
  - Dùng lại `OcrService`, các luật serial/model trong `lib/features/scan/domain/receipt_parser.dart`, cơ chế đề xuất của `FormMerger`, bộ đếm `lib/core/entitlements/ocr_quota_counter.dart`.
  - UI: nút trong `lib/features/items/presentation/item_serial_row.dart` và trong trình xem đính kèm `lib/features/attachments/presentation/attachment_viewer_page.dart`.
  - Không đổi schema.
- **Feasibility, Complexity, Risks:** Khả thi cao. **Complexity: Low** (3–5 ngày). Rủi ro: nhãn máy in nhỏ, phản quang, OCR dễ nhầm ký tự (0/O, 1/I); luôn để người dùng xác nhận.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 3 | Đỡ gõ chuỗi serial dài |
  | User Need | 3 | Cần khi hoàn thiện hồ sơ |
  | Differentiation | 3 | Ít app quét nhãn máy `[HYPOTHESIS]` |
  | Retention | 2 | Hỗ trợ vòng hoàn thiện dữ liệu |
  | Monetization | 3 | Tăng lý do dùng hết hạn mức OCR |
  | Feasibility | 5 | Toàn bộ thành phần đã có |
  | Complexity | 2 | Chỉ nối lại luồng |
  | Strategic Impact | 2 | Bổ trợ cho P04, P07, P09 |

- **Recommendation:** **Làm**, ghép vào đợt P07.

---

### P07. Data Health và Monthly Digest

- **Feature Name:** Data Health và Monthly Digest (điểm sức khỏe hồ sơ, bản tin tháng)
- **Description:** App chấm mức đầy đủ của từng món (có bảo hành, có hóa đơn, có serial, có ảnh) và của cả kho đồ, kèm các danh sách lọc sẵn "Thiếu bảo hành", "Thiếu hóa đơn", "Thiếu serial". Mỗi tháng một thông báo tổng hợp: số bảo hành hết hạn trong 60 ngày tới, số món cần hoàn thiện, tuổi bản sao lưu gần nhất.
- **User Problem / User Value:** `[CODE]` Món không có ngày bảo hành chỉ nằm trong nhóm "Chưa có ngày" (`lib/features/items/domain/item_query.dart`); không có gì nhắc người dùng bổ sung hóa đơn hay serial. Thông báo chỉ xuất hiện theo từng món sắp hết hạn; không có bản tổng hợp định kỳ (`lib/features/reminders/domain/notification_plan.dart`). `[HYPOTHESIS]` Người dùng chỉ phát hiện hồ sơ thiếu đúng lúc cần dùng. *Kiểm chứng:* V-interview, hỏi người đã dùng 2 tuần xem họ có biết món nào thiếu hóa đơn không.
- **User Workflow:** Trang chủ hiện thẻ "Hồ sơ đầy đủ 62%. 5 món thiếu hóa đơn" → chạm → danh sách lọc sẵn → chạm món → form mở đúng ô thiếu (tham số `focus` đã có trong `lib/app/router.dart`). Ngày 1 hằng tháng: một thông báo tổng hợp, chạm để mở Trang chủ.
- **Why It Matters:** Tạo một nhịp quay lại **hằng tháng** độc lập với ngày hết hạn, đồng thời nâng chất lượng dữ liệu để P08, P09 phát huy.
- **Innovation Level:** Meaningful
- **Monetization:** **Free.** Giữ chân là mục tiêu; hồ sơ đầy đủ hơn cũng dùng nhiều đính kèm hơn (chạm giới hạn 3 file) và nhiều OCR hơn.
- **Technical Impact and Required Changes:**
  - Business logic: hàm thuần trong domain tính mức đầy đủ. Không cần giải mã: có serial hay không xem qua `serial_hash`, có hóa đơn hay không xem qua bảng `attachments` (`lib/core/db/tables.dart`).
  - Truy vấn: mở rộng `lib/features/items/application/home_query.dart` với bộ lọc "thiếu X"; nhân tiện thêm lọc theo người phụ trách (issue #137).
  - Thông báo: thêm một loại tổng hợp vào `lib/features/reminders/application/notification_scheduler.dart`, lập lịch trong job hằng ngày (`lib/features/reminders/background_task.dart`); thêm công tắc trong Cài đặt. Chuỗi cho 20 ARB.
  - Không đổi schema.
- **Feasibility, Complexity, Risks:** Khả thi cao. **Complexity: Low–Medium** (khoảng 1 tuần). Rủi ro: bị coi là làm phiền; mặc định bật nhưng tắt được bằng một chạm, và bỏ qua tháng không có gì đáng báo.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Hồ sơ đủ khi cần dùng |
  | User Need | 3 | Nhu cầu ẩn, người dùng không tự đòi |
  | Differentiation | 3 | Góc "sức khỏe hồ sơ" khá riêng `[HYPOTHESIS]` |
  | Retention | 4 | Nhịp quay lại hằng tháng |
  | Monetization | 2 | Gián tiếp |
  | Feasibility | 5 | Không cần giải mã, không đổi schema |
  | Complexity | 2 | Truy vấn + một loại thông báo |
  | Strategic Impact | 4 | Nền chất lượng dữ liệu cho P08, P09 |

- **Recommendation:** **Làm ngay**, cùng đợt P04 và P06.

---

### P08. Pre-expiry Check-up

- **Feature Name:** Pre-expiry Check-up (kiểm tra trước khi hết bảo hành)
- **Description:** Khi bảo hành còn khoảng 30 ngày, thông báo không chỉ báo ngày mà mở một danh sách kiểm tra theo loại thiết bị (màn hình có điểm chết không, pin chai chưa, cổng kết nối, tiếng ồn lạ…). Người dùng đánh dấu từng mục; nếu có mục "có vấn đề", app dẫn thẳng sang Claim Assistant (P09).
- **User Problem / User Value:** `[CODE]` Nội dung thông báo 1–7 ngày hiện đã nhắc "kiểm tra và yêu cầu bảo hành nếu cần" (`lib/features/reminders/application/arb_notification_texts.dart`, `lib/app/l10n/app_en.arb`), nhưng chạm vào chỉ mở trang chi tiết, không có hướng dẫn nào (`lib/app/notification_links.dart`). `[HYPOTHESIS]` Người dùng nhận nhắc "sắp hết bảo hành" nhưng không biết phải làm gì với thông tin đó, nên thông báo không tạo ra giá trị thật. *Kiểm chứng:* V-interview với câu "bạn làm gì khi nhận thông báo này?"; V-listing với ảnh chụp màn hình danh sách kiểm tra.
- **User Workflow:** Thông báo "TV Samsung còn 30 ngày bảo hành. Kiểm tra 5 phút?" → danh sách 5–7 mục theo danh mục TV → đánh dấu → kết quả "Ổn cả" (đóng nhắc) hoặc "Có 1 vấn đề" → nút "Yêu cầu bảo hành".
- **Why It Matters:** Đây là khoảnh khắc app **tiết kiệm tiền thật** cho người dùng: phát hiện lỗi khi còn sửa miễn phí. Một lần như vậy đủ tạo lòng tin, đánh giá tốt và lý do trả tiền. Nó biến thông báo thụ động thành hành động.
- **Innovation Level:** Differentiating
- **Monetization:** **Free.** Đây là lời hứa cốt lõi của sản phẩm; nên dùng làm điểm nhấn tiếp thị. Doanh thu đến từ bước kế tiếp (Claim Pack của P09).
- **Technical Impact and Required Changes:**
  - Nội dung: danh sách kiểm tra cho 13 danh mục hệ thống (`lib/features/taxonomy/domain/default_classifiers.dart`), dịch 20 ngôn ngữ. Đây là phần tốn công nhất; bản đầu có thể chỉ gồm 5–6 danh mục phổ biến, danh mục khác dùng danh sách chung.
  - UI: một sheet mới mở từ liên kết thông báo (`lib/features/reminders/domain/notification_link.dart`) và từ trang chi tiết.
  - Thông báo: đổi tiêu đề và hành động cho mốc xa trong `lib/features/reminders/domain/notification_plan.dart`.
  - Dữ liệu: bản đầu không cần lưu kết quả (hoàn tất thì đánh dấu nhắc là Xong qua `lib/features/reminders/domain/reminder_actions.dart`). Khi có P10, kết quả ghi thành một sự kiện loại "kiểm tra".
- **Feasibility, Complexity, Risks:** Khả thi. **Complexity: Low–Medium** (1 tuần mã, cộng công soạn và dịch nội dung). Rủi ro: (1) nội dung kiểm tra hời hợt làm mất uy tín; (2) người dùng hiểu danh sách là cam kết chuyên môn, cần câu miễn trừ ngắn; (3) bản dịch máy cho nội dung kỹ thuật dễ sai, nên giữ câu ngắn và đơn giản.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 5 | Có thể tiết kiệm chi phí sửa chữa thật |
  | User Need | 3 | Nhu cầu ẩn; người dùng chưa biết để đòi |
  | Differentiation | 5 | Đổi vai từ "nhắc ngày" sang "giúp tận dụng bảo hành" `[HYPOTHESIS]` |
  | Retention | 4 | Mỗi bảo hành sắp hết là một phiên dùng có ý nghĩa |
  | Monetization | 2 | Gián tiếp, dẫn sang P09 |
  | Feasibility | 4 | Mã đơn giản; nội dung là phần khó |
  | Complexity | 2 | Một sheet + dữ liệu tĩnh |
  | Strategic Impact | 5 | Định nghĩa lại giá trị cốt lõi và câu chuyện tiếp thị |

- **Recommendation:** **Làm, ưu tiên cao.** Đây là ứng viên cho "điểm khác biệt cốt lõi" cùng với P09.

---

### P09. Claim Assistant và Claim Pack

- **Feature Name:** Claim Assistant và Claim Pack (trợ lý yêu cầu bảo hành, bộ hồ sơ một chạm)
- **Description:** Nút "Đồ hỏng?" trên trang chi tiết mở một luồng dẫn dắt: (1) món này còn bảo hành không, theo lớp nào; (2) mô tả lỗi, chụp ảnh lỗi; (3) kiểm tra đủ giấy tờ: hóa đơn, phiếu bảo hành, serial; (4) kênh liên hệ của hãng: hotline, email, trang tra cứu bảo hành; (5) xuất **Claim Pack**, một file PDF gồm thông tin sản phẩm, serial, hóa đơn, phiếu bảo hành và mô tả lỗi, sẵn sàng gửi email hoặc đưa cho trung tâm bảo hành; (6) ghi lại yêu cầu (ngày, mã phiếu, trạng thái) và đặt nhắc theo dõi.
- **User Problem / User Value:** `[CODE]` Các mảnh ghép đã có nhưng rời rạc: nút "Mở hóa đơn" và "Gọi" (`lib/features/items/presentation/item_detail_page.dart`), trang hỗ trợ hãng (`lib/features/support_directory/presentation/support_page.dart`), chia sẻ văn bản đã loại serial (`lib/features/items/presentation/item_share_text.dart`), PDF bảo hiểm cho cả kho đồ chứ không cho một món (`lib/features/reports/application/insurance_report_builder.dart`). Không có nơi ghi lại yêu cầu bảo hành. `[HYPOTHESIS]` Lúc đồ hỏng là lúc người dùng căng thẳng nhất và là lý do thật sự họ cài app. *Kiểm chứng:* V-interview, nhờ người thử đóng vai "TV vừa hỏng" và quan sát họ tìm gì trong app; V-landing với khối "Đồ hỏng? Một chạm là đủ hồ sơ".
- **User Workflow:** Trang chi tiết → "Đồ hỏng?" → "Còn 4 tháng bảo hành hãng" → nhập mô tả, chụp ảnh lỗi → danh sách giấy tờ: hóa đơn ✓, serial ✓, phiếu bảo hành ✗ (nút thêm) → "Gọi 1800…" / "Tra cứu bảo hành trên web hãng" (serial được chép sẵn) → "Xuất hồ sơ" → chia sẻ → "Ghi lại yêu cầu" với mã phiếu → nhắc theo dõi sau 7 ngày.
- **Why It Matters:** Phục vụ trọn vẹn khoảnh khắc giá trị cao nhất của sản phẩm bằng cách **ghép các tính năng đã có** thành một luồng. Câu chuyện "hỏng là có đủ hồ sơ trong một phút" dễ kể và dễ nhớ hơn "theo dõi bảo hành".
- **Innovation Level:** Differentiating
- **Monetization:** **Free + Pro Upgrade.**
  - Free: toàn bộ luồng dẫn dắt, kiểm tra giấy tờ, kênh liên hệ, ghi lại yêu cầu, nhắc theo dõi.
  - Pro: xuất Claim Pack PDF một chạm (cùng ranh giới với PDF bảo hiểm hiện tại, `PdfReport`).
  - Lý do: người dùng Free vẫn giải quyết được việc (gọi điện, mở hóa đơn, chia sẻ ảnh). Pro bán sự tiện lợi và hình thức chuyên nghiệp. Paywall xuất hiện đúng lúc giá trị rõ nhất, kèm dùng thử.
- **Technical Impact and Required Changes:**
  - Data model: bảng `service_events` dùng chung với P10 (loại: yêu cầu bảo hành, sửa chữa, bảo trì, kiểm tra). Cột `service_event_id` trên `attachments` đã có sẵn và chưa dùng (`lib/core/db/tables.dart`). Schema tăng phiên bản.
  - Danh bạ hỗ trợ: thêm trường tùy chọn "URL tra cứu bảo hành" và "URL đăng ký bảo hành" vào JSON (`lib/features/support_directory/domain/support_directory.dart`, dữ liệu trong `web/IntroductionPage/support/`). Cần kiểm tra bộ đọc hiện tại bỏ qua trường lạ để bản app cũ không lỗi.
  - PDF: một mẫu mới cho một món, dùng lại `lib/features/reports/data/report_assembler.dart`, `lib/features/reports/data/report_fonts.dart` và isolate `lib/features/reports/data/report_isolate.dart`.
  - Chép serial an toàn: `lib/core/clipboard/sensitive_clipboard.dart`.
  - Nhắc theo dõi: dùng nhắc tùy chỉnh hiện có.
- **Feasibility, Complexity, Risks:** Khả thi. **Complexity: Medium–High** (1,5–2 tuần, tính cả bảng dùng chung với P10). Rủi ro: (1) danh bạ hỗ trợ mỏng thì bước liên hệ trống: luôn có phương án "tự nhập số của cửa hàng"; (2) Claim Pack chứa serial và hóa đơn, cần màn xác nhận trước khi chia sẻ; (3) người dùng mua dùng thử để xuất một lần rồi hủy: chấp nhận, vì họ đã có trải nghiệm tốt.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 5 | Giải quyết đúng lúc căng thẳng nhất |
  | User Need | 4 | Lý do gốc để dùng app `[HYPOTHESIS]` |
  | Differentiation | 5 | Từ "kho lưu trữ" thành "trợ lý hành động" |
  | Retention | 3 | Sự kiện hiếm nhưng để lại ấn tượng mạnh |
  | Monetization | 4 | Paywall đúng thời điểm giá trị cao nhất |
  | Feasibility | 4 | Ghép từ thành phần đã có |
  | Complexity | 3 | Bảng mới + mẫu PDF mới |
  | Strategic Impact | 5 | Trở thành câu chuyện định vị của sản phẩm |

- **Recommendation:** **Làm, ưu tiên cao nhất trong nhóm khác biệt.** Thiết kế bảng `service_events` một lần cho cả P09 và P10.

---

### P10. Service History và Repair Warranty

- **Feature Name:** Service History và Repair Warranty (lịch sử sửa chữa, bảo hành sau sửa)
- **Description:** Mỗi món có nhật ký dịch vụ: ngày, loại việc, nơi sửa, chi phí, ghi chú, hóa đơn sửa chữa. Nếu lần sửa có bảo hành riêng (ví dụ 3 tháng cho linh kiện thay), app theo dõi và nhắc như một bảo hành.
- **User Problem / User Value:** `[CODE]` Tính năng đã được dự tính nhưng chưa làm: thư mục `lib/features/service_history/` rỗng, ghi chú "Repair history joins here in v1.1" trong `lib/features/items/presentation/item_detail_page.dart`, loại đính kèm `serviceBill` có nhãn nhưng không nằm trong danh sách loại chọn được (`lib/features/attachments/presentation/attachment_strip.dart`, `lib/features/attachments/presentation/attachment_viewer_page.dart`), `ReminderType.repairWarranty` chưa nơi nào tạo (`lib/features/reminders/domain/reminder.dart`). `[HYPOTHESIS]` Người dùng quên bảo hành sau sửa chữa nhiều hơn cả bảo hành gốc vì nó ngắn và chỉ ghi trên phiếu giấy. *Kiểm chứng:* V-interview, hỏi về lần sửa đồ gần nhất và phiếu sửa đang ở đâu.
- **User Workflow:** Trang chi tiết → "Lịch sử dịch vụ" → "Thêm lần sửa" → ngày, nơi sửa, chi phí, chụp phiếu → bật "Có bảo hành sửa chữa: 3 tháng" → lưu. Dòng thời gian của món hiện mua → sửa → bảo trì.
- **Why It Matters:** Hoàn tất hình ảnh "hộ chiếu tài sản" mà tài liệu thiết kế nêu (`docs/SYSTEM_DESIGN.md`), tạo dữ liệu cho P14 và P15, và làm dữ liệu trong app ngày càng khó bỏ.
- **Innovation Level:** Meaningful
- **Monetization:** **Free + Pro Upgrade.**
  - Free: ghi sự kiện không giới hạn, mỗi sự kiện kèm một hóa đơn sửa không tính vào giới hạn 3 file (giống cách hóa đơn mua đang được miễn).
  - Pro: tự nhắc bảo hành sau sửa, lịch sử dịch vụ trong PDF/Claim Pack/hộ chiếu món đồ, tổng chi phí (P14).
  - Lý do: tài liệu thiết kế dự tính toàn bộ là Premium, nhưng nhật ký cơ bản là dữ liệu của người dùng và là mồi cho P14; khóa cả phần ghi sẽ làm không ai bắt đầu dùng.
- **Technical Impact and Required Changes:**
  - Data model: bảng `service_events` (dùng chung P09), có `rev` và `deleted_at` để sẵn cho đồng bộ; ghi chú mã hóa như `notes_enc`. Tăng schema, dump mới, migration test.
  - Nhắc việc: `lib/features/reminders/data/drift_reminder_sync.dart` hiện chỉ xử lý `WARRANTY_AUTO`, cần thêm loại sửa chữa; bỏ đoạn bỏ qua trong `lib/features/reminders/domain/reminder_board.dart`.
  - Đính kèm: cho chọn loại `serviceBill`; cập nhật `lib/features/attachments/application/attachment_gate.dart` cho quy tắc miễn tính.
  - Sao lưu/khôi phục: thêm bảng vào nguồn sao lưu và bộ kiểm tra dòng (`lib/features/backup/data/drift_backup_source.dart`, `lib/features/backup/application/backup_row_validator.dart`).
- **Feasibility, Complexity, Risks:** Khả thi. **Complexity: Medium–High** (khoảng 2 tuần; giảm còn 1 tuần nếu bảng đã làm ở P09). Rủi ro: form nhập dài làm ít người ghi; cần mặc định tối giản (ngày + một dòng mô tả).
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Giữ được bảo hành sau sửa và lịch sử món đồ |
  | User Need | 3 | Sự kiện không thường xuyên |
  | Differentiation | 3 | Đã nằm trong định vị "hộ chiếu tài sản" |
  | Retention | 3 | Tăng độ gắn dữ liệu |
  | Monetization | 3 | Mồi cho P14 và phần tự nhắc |
  | Feasibility | 4 | Nhiều phần chờ sẵn trong mã |
  | Complexity | 3 | Schema + nhắc việc + sao lưu |
  | Strategic Impact | 4 | Nền cho P11, P14, P15 |

- **Recommendation:** **Làm**, ngay sau P09 trên cùng bảng dữ liệu.

---

### P11. Maintenance Plans

- **Feature Name:** Maintenance Plans (kế hoạch bảo trì theo mẫu)
- **Description:** Kế hoạch bảo trì định kỳ gắn với món đồ, tạo bằng một chạm từ mẫu theo danh mục (vệ sinh lưới lọc điều hòa, thay lõi lọc nước, bảo dưỡng xe…), khoảng cách do người dùng chỉnh. Bấm "Xong" sẽ ghi một sự kiện vào lịch sử dịch vụ (kèm chi phí nếu có) và tự lên lịch lần kế.
- **User Problem / User Value:** `[CODE]` Đã có nhắc tùy chỉnh lặp mỗi N ngày, miễn phí (`lib/features/reminders/domain/custom_reminder.dart`, `lib/features/reminders/domain/reminder_actions.dart`), nhưng người dùng phải tự nghĩ ra việc và chu kỳ. Phần chờ sẵn chưa dùng: cột `maintenance_default_days` trên `categories`, `ReminderType.maintenance`, kênh thông báo `maintenance` (`lib/features/reminders/data/local_notification_gateway.dart`). `[HYPOTHESIS]` Người dùng không biết món nào cần bảo trì định kỳ, nên không tự tạo nhắc. *Kiểm chứng:* V-fakedoor bằng dòng "Gợi ý bảo trì cho điều hòa" trên trang chi tiết món thuộc danh mục điều hòa.
- **User Workflow:** Lưu một món thuộc danh mục "Máy lọc nước" → gợi ý "Thêm lịch thay lõi lọc?" → chọn mẫu, chỉnh chu kỳ → đến hạn nhận thông báo → "Xong" (nhập chi phí tùy chọn) → lần kế tự tính từ ngày làm thực tế.
- **Why It Matters:** Đây là **nguồn giữ chân mạnh nhất**: mỗi món tạo vài điểm chạm mỗi năm thay vì một lần khi hết bảo hành. Nó cũng là lý do hợp lý nhất để trả tiền theo tháng/năm, vì giá trị lặp lại.
- **Innovation Level:** Meaningful
- **Monetization:** **Free + Pro Upgrade.**
  - Free: nhắc lặp tùy chỉnh như hiện tại (không giới hạn) và kế hoạch bảo trì theo mẫu cho tối đa 3 món.
  - Pro: không giới hạn số món, lịch sử và chi phí bảo trì, theo dõi vật tư tiêu hao.
  - Lý do: Free không mất gì so với hôm nay và được nếm thử. Pro bán phần "app nghĩ thay bạn" ở quy mô cả nhà.
- **Technical Impact and Required Changes:**
  - Cách gọn nhất: một kế hoạch bảo trì là một dòng `reminders` có `type = maintenance` và `repeat_days`; bảng `reminders` đã có đủ cột (`lib/core/db/tables.dart`). Không cần bảng mới ở bản đầu.
  - Nội dung mẫu: file JSON theo danh mục, dịch 20 ngôn ngữ; chu kỳ mặc định ghi vào `maintenance_default_days`.
  - Nhắc việc: bỏ đoạn bỏ qua trong `lib/features/reminders/domain/reminder_board.dart`; văn bản thông báo trong `lib/features/reminders/application/arb_notification_texts.dart`.
  - Cổng tính phí: thêm một giới hạn vào `FreeLimits` (`lib/core/entitlements/feature_gate.dart`).
  - Phụ thuộc P10 cho phần ghi lịch sử.
- **Feasibility, Complexity, Risks:** Khả thi. **Complexity: Medium** (khoảng 1,5 tuần sau P10). Rủi ro: (1) chu kỳ mẫu sai gây mất lòng tin: mọi mẫu đều là gợi ý chỉnh được; (2) cửa sổ 50 thông báo; (3) quá nhiều nhắc khiến người dùng tắt thông báo: gộp các việc cùng tuần vào bản tin (P07).
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Đồ bền hơn, không phải tự nhớ |
  | User Need | 4 | Việc lặp lại quanh năm |
  | Differentiation | 3 | Kết hợp bảo hành + bảo trì trong một hồ sơ |
  | Retention | 5 | Điểm chạm lặp lại nhiều nhất trong các đề xuất |
  | Monetization | 4 | Giá trị lặp lại, hợp gói thuê bao |
  | Feasibility | 4 | Bảng và kênh thông báo đã sẵn |
  | Complexity | 3 | Nội dung mẫu + cổng tính phí |
  | Strategic Impact | 5 | Đổi tần suất dùng từ "vài lần mỗi năm" lên hằng tháng |

- **Recommendation:** **Làm.** Là trụ cột của Phase 3.

---

### P12. Widget, App Shortcuts và Calendar Export

- **Feature Name:** Widget, App Shortcuts và Calendar Export (hiện diện ngoài app)
- **Description:** (a) Widget màn hình chính hiện các món sắp hết bảo hành và nút thêm nhanh; (b) lối tắt khi nhấn giữ biểu tượng app: Quét hóa đơn, Thêm món, Tìm; (c) nút "Thêm vào lịch" để đưa ngày hết bảo hành hoặc lịch bảo trì vào ứng dụng lịch của người dùng.
- **User Problem / User Value:** `[CODE]` App không có widget, lối tắt hay xuất lịch; `pubspec.yaml` không có thư viện nào cho các việc này; intent filter duy nhất của Activity là MAIN/LAUNCHER (`android/app/src/main/AndroidManifest.xml`). `[HYPOTHESIS]` Với app dùng thưa, sự hiện diện trên màn hình chính quyết định việc người dùng còn nhớ tới nó. *Kiểm chứng:* V-fakedoor bằng dòng "Thêm widget" trong Cài đặt.
- **User Workflow:** Nhấn giữ màn hình chính → thêm widget Smart Warranty → thấy "2 bảo hành sắp hết: Máy giặt (12 ngày), Laptop (25 ngày)". Nhấn giữ biểu tượng app → "Quét hóa đơn". Trên trang chi tiết → "Thêm vào lịch".
- **Why It Matters:** Tăng độ hiện diện với chi phí vận hành bằng 0; lối tắt quét rút ngắn đường tới hành động chính.
- **Innovation Level:** Incremental
- **Monetization:** **Free.** Là bề mặt giữ chân và nhận diện; khóa lại sẽ làm giảm đúng nhóm người cần được nhắc nhớ tới app.
- **Technical Impact and Required Changes:**
  - Widget: mã Kotlin (AppWidgetProvider) hoặc thư viện `home_widget`. App ghi một bản chụp nhỏ sau mỗi lần `ReminderSync.syncAll` (`lib/features/reminders/domain/reminder_sync.dart`); job hằng ngày cập nhật lại. Khi bật khóa app, widget chỉ hiện số lượng, không hiện tên, theo đúng cách thông báo đang làm (`lib/features/reminders/notification_wiring.dart`).
  - Lối tắt: khai báo tĩnh trong Android + truyền đích qua channel trong `MainActivity.kt` (dùng chung cơ chế với P03).
  - Lịch: mở intent chèn sự kiện hoặc chia sẻ file `.ics`; không cần quyền đọc/ghi lịch.
  - Rà quyền mới theo `docs/ANDROID_PERMISSIONS.md` và `android/permissions.allowlist` nếu thêm thư viện.
- **Feasibility, Complexity, Risks:** Khả thi. **Complexity: Medium** (widget 1–1,5 tuần, lối tắt 2 ngày, lịch 1 ngày). Rủi ro: (1) bản chụp cho widget nằm ngoài vùng mã hóa, chỉ nên chứa tên và ngày; (2) khác biệt giữa các hãng máy; (3) widget không nằm trong phạm vi golden test hiện có.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 3 | Tiện, không đổi cuộc chơi |
  | User Need | 3 | Kỳ vọng phổ biến trên Android `[HYPOTHESIS]` |
  | Differentiation | 2 | Tính năng chuẩn nền tảng |
  | Retention | 4 | Hiện diện hằng ngày trên màn hình chính |
  | Monetization | 1 | Không |
  | Feasibility | 3 | Cần mã native và rà bảo mật |
  | Complexity | 3 | Widget là phần nặng |
  | Strategic Impact | 3 | Hỗ trợ giữ chân |

- **Recommendation:** **Làm từng phần:** lối tắt và lịch ở Phase 1 (rẻ), widget ở Phase 2.

---

### P13. Automatic Backup

- **Feature Name:** Automatic Backup (sao lưu tự động có phiên bản)
- **Description:** Người dùng chọn một thư mục một lần (bộ nhớ máy, thẻ nhớ, hoặc thư mục của một ứng dụng đám mây nếu ứng dụng đó cho phép). App tự ghi bản `.swbackup` mã hóa theo lịch (hằng ngày hoặc hằng tuần, khi có thay đổi), giữ N bản gần nhất, báo trạng thái "Sao lưu gần nhất: hôm qua" và báo lỗi nếu thất bại.
- **User Problem / User Value:** `[CODE]` Sao lưu hoàn toàn thủ công: mỗi lần phải qua trình hướng dẫn, nhập mật khẩu, chọn nơi lưu (`lib/features/backup/application/backup_wizard_controller.dart`, `lib/features/backup/data/platform_backup_saver.dart`). App chỉ nhắc 30 ngày một lần khi có từ 5 món (`lib/features/backup/domain/backup_reminder.dart`). `allowBackup="false"` nên Android cũng không tự sao lưu. Mất hoặc hỏng máy giữa hai lần sao lưu là mất toàn bộ hồ sơ; reset Keystore cũng có thể làm dữ liệu không đọc được (`lib/features/settings/application/key_reset.dart`). `[HYPOTHESIS]` Đa số người dùng không bao giờ sao lưu thủ công. *Kiểm chứng:* thêm vào thư góp ý (`lib/features/settings/application/feedback_mail.dart`) trường "số ngày từ lần sao lưu cuối" và xem trên các thư nhận được; V-interview.
- **User Workflow:** Cài đặt → Sao lưu tự động → đặt mật khẩu một lần → chọn thư mục → chọn tần suất → xong. Từ đó không phải làm gì. Trang chủ thôi hiện biểu ngữ nhắc sao lưu.
- **Why It Matters:** Với một app lưu bằng chứng mua hàng, mất dữ liệu là thất bại nặng nhất. Đây cũng là giá trị Pro tự nhiên nhất: tiết kiệm công lặp lại, cho cảm giác an tâm, không tốn chi phí máy chủ.
- **Innovation Level:** Meaningful
- **Monetization:** **Free + Pro Upgrade.**
  - Free: sao lưu thủ công. **Đề xuất kèm theo:** cho bản thủ công của Free gồm cả ảnh và hóa đơn (xem mục 2.7).
  - Pro: lịch tự động, giữ nhiều phiên bản, thông báo khi lỗi.
  - Lý do: chuyển ranh giới từ "dữ liệu của bạn có được an toàn không" sang "bạn có phải tự làm không". Ranh giới sau dễ biện minh hơn và vẫn đáng trả tiền.
- **Technical Impact and Required Changes:**
  - Android: xin quyền thư mục lâu dài qua trình chọn thư mục hệ thống và ghi file từ tác vụ nền. Hàm `saveToDocument` hiện gắn với Activity (`android/app/src/main/kotlin/com/xocami/smart_warranty/MainActivity.kt`), cần thêm mã Kotlin chạy được trong WorkManager.
  - Khóa: người dùng không có mặt để nhập mật khẩu, nên phải dẫn xuất khóa một lần lúc bật và cất trong `flutter_secure_storage` (đã có trong `pubspec.yaml`), cùng mức tin cậy với DEK (`lib/core/crypto/key_manager.dart`). Cần xem định dạng trong `lib/core/crypto/backup_cipher.dart` có cho dùng lại khóa đã dẫn xuất giữa nhiều file hay không.
  - Lập lịch: thêm vào job hằng ngày `lib/features/reminders/background_task.dart`; ghi file bằng `lib/features/backup/application/backup_writer.dart` và `lib/features/backup/data/backup_isolate.dart`.
  - Cổng tính phí: một `Feature` mới trong `lib/core/entitlements/feature_gate.dart`, giữ quy tắc ân hạn 30 ngày.
- **Feasibility, Complexity, Risks:** Khả thi nhưng có phần native khó. **Complexity: Medium–High** (khoảng 2 tuần). Rủi ro: (1) `[HYPOTHESIS]` không phải ứng dụng đám mây nào cũng cho chọn thư mục qua trình chọn hệ thống; *kiểm chứng:* thử trên máy thật với 3–4 ứng dụng lưu trữ phổ biến trước khi hứa "sao lưu lên đám mây"; (2) bản sao lưu kèm ảnh có thể rất lớn, cần điều kiện chạy (đang sạc, Wi‑Fi không áp dụng vì ghi cục bộ) và giới hạn số bản; (3) người dùng quên mật khẩu: bản sao lưu vô dụng, cần màn nhắc ghi lại mật khẩu; (4) Android giới hạn tác vụ nền theo hãng máy.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 5 | Loại rủi ro mất toàn bộ hồ sơ |
  | User Need | 4 | Ít người tự sao lưu `[HYPOTHESIS]` |
  | Differentiation | 3 | Kỳ vọng với app lưu dữ liệu quan trọng |
  | Retention | 3 | Giảm rời bỏ do mất dữ liệu khi đổi máy |
  | Monetization | 5 | Giá trị Pro lặp lại, dễ hiểu, chi phí vận hành bằng 0 |
  | Feasibility | 3 | Native nền + quản lý khóa |
  | Complexity | 4 | Nhiều trường hợp lỗi cần xử lý |
  | Strategic Impact | 5 | Sửa điểm yếu lớn nhất của mô hình local-first |

- **Recommendation:** **Làm.** Là tính năng Pro quan trọng nhất của Phase 3; làm bản thử kỹ thuật cho phần thư mục và tác vụ nền trước.

---

### P14. Ownership Insights

- **Feature Name:** Ownership Insights (phân tích chi phí sở hữu)
- **Description:** Mở rộng tab Báo cáo cho Pro: tổng chi phí sở hữu từng món (giá mua + sửa chữa + bảo trì), chi phí trung bình mỗi năm dùng, gợi ý "sửa hay thay" khi ghi một lần sửa đắt, chi tiêu theo năm và theo danh mục, tỷ lệ giá trị tài sản còn trong bảo hành, giá trị hiện tại ước tính theo khấu hao đường thẳng với tuổi thọ do người dùng đặt.
- **User Problem / User Value:** `[CODE]` Báo cáo hiện có tổng giá trị, phân tích theo phòng/danh mục (Pro) và biểu đồ hết hạn 12 tháng (`lib/features/reports/presentation/reports_page.dart`, `lib/features/reports/data/drift_report_repository.dart`). Không có chi phí theo thời gian, không có khấu hao. `[HYPOTHESIS]` Một nhóm người dùng (quản lý chi tiêu gia đình, người cho thuê nhà) muốn biết đồ đạc "ngốn" bao nhiêu. *Kiểm chứng:* V-fakedoor bằng một thẻ khóa "Chi phí sở hữu" trong tab Báo cáo; đếm lượt chạm qua thư góp ý.
- **User Workflow:** Báo cáo → thẻ "Chi phí sở hữu" → danh sách món xếp theo chi phí mỗi năm → chạm một món để xem dòng tiền: mua, sửa, bảo trì. Khi thêm lần sửa có chi phí cao so với giá mua: gợi ý "Đã chi 60% giá mua cho sửa chữa".
- **Why It Matters:** Làm dày giá trị Pro bằng chiều sâu phân tích trên dữ liệu người dùng đã nhập, không tốn chi phí vận hành.
- **Innovation Level:** Meaningful
- **Monetization:** **Pro.** Phân tích chuyên sâu là giá trị gia tăng rõ ràng, không phải nhu cầu cơ bản; Free vẫn giữ tổng giá trị và biểu đồ hết hạn như hiện tại. Cùng ranh giới với `ValueBreakdown`.
- **Technical Impact and Required Changes:**
  - Phụ thuộc P10 (dữ liệu chi phí sửa chữa, bảo trì).
  - Truy vấn tổng hợp trong `lib/features/reports/data/drift_report_repository.dart`; hàm thuần trong `lib/features/reports/domain/report.dart`.
  - Giữ quy tắc không quy đổi tiền tệ (`lib/features/items/domain/money.dart`): mọi con số theo từng tiền tệ.
  - Khấu hao: thêm tuổi thọ mặc định theo danh mục (cột mới trên `categories`, cần tăng schema) hoặc lưu trong `settings`.
  - UI: dùng lại kiểu thanh biểu đồ và thẻ khóa có sẵn trong `reports_page.dart`.
- **Feasibility, Complexity, Risks:** Khả thi cao sau P10. **Complexity: Low–Medium** (1–1,5 tuần). Rủi ro: (1) dữ liệu thưa làm biểu đồ trống; chỉ hiện thẻ khi đủ dữ liệu; (2) con số khấu hao bị hiểu là định giá thật; ghi rõ "ước tính".
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 3 | Hữu ích cho nhóm quan tâm chi tiêu |
  | User Need | 2 | Nhu cầu hẹp `[HYPOTHESIS]` |
  | Differentiation | 3 | Kết hợp bảo hành + chi phí vòng đời |
  | Retention | 2 | Xem thỉnh thoảng |
  | Monetization | 4 | Làm dày Pro với chi phí thấp |
  | Feasibility | 4 | Chỉ là truy vấn và giao diện |
  | Complexity | 2 | Không có phần native |
  | Strategic Impact | 3 | Hỗ trợ định vị "hộ chiếu tài sản" |

- **Recommendation:** **Làm sau P10**, khi đã có dữ liệu chi phí. Không làm trước.

---

### P15. Item Passport và Handover

- **Feature Name:** Item Passport và Handover (hộ chiếu món đồ, chuyển giao khi bán hoặc tặng)
- **Description:** (a) Vòng đời món đồ: đang dùng → đã bán / đã tặng / đã bỏ, kèm ngày và giá bán; món đã rời khỏi nhà được lưu trữ, không nhắc nữa nhưng không mất. (b) Chuyển giao: xuất một file hồ sơ món đồ (thông tin, bảo hành còn lại, hóa đơn tùy chọn, lịch sử dịch vụ) để gửi người mua; người nhận mở bằng Smart Warranty và có ngay món đồ với thời hạn bảo hành đúng. (c) Bản PDF "hộ chiếu" cho người không dùng app.
- **User Problem / User Value:** `[CODE]` Món đồ chỉ có hai trạng thái: đang có hoặc đã xóa; thùng rác tự dọn sau 30 ngày (`lib/features/items/domain/deleted_retention.dart`, `lib/features/reminders/background_task.dart`). Bán một món nghĩa là xóa mất lịch sử. Chia sẻ hiện chỉ là văn bản thuần (`lib/features/items/presentation/item_share_text.dart`). `[HYPOTHESIS]` Đồ cũ có giấy tờ và bảo hành còn lại rõ ràng thì dễ bán và được giá hơn. *Kiểm chứng:* V-interview với 5 người từng bán đồ cũ; xem các tin rao đồ cũ có nêu "còn bảo hành" và "đủ hóa đơn" hay không.
- **User Workflow:** Trang chi tiết → "Tôi đã bán món này" → nhập giá bán (tùy chọn) → "Gửi hồ sơ cho người mua?" → chọn có kèm hóa đơn hay không → chia sẻ file. Người mua: mở file → nếu chưa có app thì tới trang cửa hàng → cài → món đồ xuất hiện với "còn 14 tháng bảo hành".
- **Why It Matters:** Tạo **vòng lan truyền tự nhiên** duy nhất trong sản phẩm: mỗi lần chuyển giao là một lời giới thiệu có lý do cài đặt cụ thể. Đồng thời giữ được lịch sử tài sản thay vì xóa.
- **Innovation Level:** Differentiating
- **Monetization:** **Free + Pro Upgrade.**
  - Free: vòng đời món đồ, gửi và nhận file chuyển giao. Món đã lưu trữ không tính vào giới hạn 25; đưa trở lại "đang dùng" thì qua cổng `AddItem`.
  - Pro: bản PDF hộ chiếu (cùng ranh giới `PdfReport`).
  - Lý do: phần lan truyền phải miễn phí mới có tác dụng thu hút người dùng mới.
- **Technical Impact and Required Changes:**
  - Data model: cột trạng thái vòng đời, ngày rời đi, giá bán trên `items` (tăng schema); mọi truy vấn Trang chủ, nhắc việc, báo cáo phải lọc theo trạng thái (`lib/features/items/application/home_query.dart`, `lib/features/reminders/domain/reminder_planner.dart`, `lib/features/reports/data/drift_report_repository.dart`).
  - File chuyển giao: dùng lại định dạng và mã của sao lưu cho một món (`lib/features/backup/application/backup_writer.dart`, `lib/features/backup/application/backup_reader.dart`) và đường gộp của khôi phục (`lib/features/backup/application/restore_service.dart`).
  - Nhận file: dùng cơ chế nhận chia sẻ của P03.
  - Quyền riêng tư: hóa đơn có thể chứa tên, địa chỉ người bán; mặc định **không** kèm hóa đơn, serial hiển thị che như `lib/features/items/domain/serial_mask.dart`.
- **Feasibility, Complexity, Risks:** Khả thi. **Complexity: Medium–High** (1,5–2 tuần, sau P03). Rủi ro: (1) lọt thông tin cá nhân qua file chuyển giao; (2) lỗ hổng giới hạn: lưu trữ món để vượt mốc 25, đã chặn bằng cổng khi kích hoạt lại; (3) vòng lan truyền chỉ có nếu người dùng thật sự bán đồ có giấy tờ.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Giữ lịch sử, tăng sức thuyết phục khi bán |
  | User Need | 3 | Sự kiện không thường xuyên |
  | Differentiation | 5 | Kênh lan truyền gắn với giá trị thật `[HYPOTHESIS]` |
  | Retention | 2 | Tác động chính là thu hút, không phải giữ chân |
  | Monetization | 3 | PDF hộ chiếu + người dùng mới |
  | Feasibility | 3 | Dùng lại sao lưu, nhưng đụng nhiều truy vấn |
  | Complexity | 3 | Schema + lọc trạng thái khắp nơi |
  | Strategic Impact | 4 | Kênh tăng trưởng không tốn tiền quảng cáo |

- **Recommendation:** **Làm phần vòng đời trước** (giá trị độc lập, 1 tuần), phần chuyển giao sau khi P03 xong và đã kiểm chứng giả định bán đồ cũ.

---

### P16. Household Sync

- **Feature Name:** Household Sync (đồng bộ gia đình, mã hóa đầu cuối)
- **Description:** Nhiều điện thoại trong một nhà cùng thấy một kho đồ. Triển khai theo ba nấc, mỗi nấc dùng được độc lập:
  - **Nấc A, Gộp thủ công:** "Gửi cho người nhà" tạo gói mã hóa, chia sẻ qua bất kỳ kênh nào; máy nhận gộp vào kho của mình bằng hai chạm.
  - **Nấc B, Thư mục chung:** các máy cùng trỏ tới một thư mục dùng chung; app tự ghi và đọc thay đổi theo lịch.
  - **Nấc C, Máy chủ chuyển tiếp:** đồng bộ gần thời gian thực qua một máy chủ chỉ giữ dữ liệu đã mã hóa.
- **User Problem / User Value:** `[CODE]` Thành viên gia đình chỉ là nhãn; giao diện ghi rõ dữ liệu chỉ nằm trên máy này (`lib/features/household/presentation/household_page.dart`). Trang giới thiệu lại mô tả app "dễ dùng cho cả nhà" (`web/IntroductionPage/content/en.json`), nên có khoảng cách giữa lời hứa và thực tế. `[HYPOTHESIS]` Trong một hộ, người mua, người giữ hóa đơn và người gọi bảo hành thường là những người khác nhau. *Kiểm chứng:* V-interview với 5 hộ có từ 2 người lớn; V-landing với khối "Cả nhà dùng chung".
- **User Workflow (nấc A):** Cài đặt → Gia đình → "Gửi kho đồ cho người nhà" → đặt mã → chia sẻ file → máy kia mở file, nhập mã → "Gộp 42 món, cập nhật 3 món".
- **Why It Matters:** Biến sản phẩm cá nhân thành sản phẩm của hộ gia đình: nhiều người dùng trên mỗi lượt cài, khó rời bỏ hơn, và là cơ sở cho một gói giá cao hơn.
- **Innovation Level:** Radical
- **Monetization:** **Pro.** Nấc A có thể để Free (thực chất là sao lưu + khôi phục được đóng gói lại). Nấc B và C là Pro: đồng bộ hoạt động khi ít nhất một máy trong nhà có Premium. Không có tài khoản nên việc kiểm tra chỉ ở phía máy khách, nhất quán với cách kiểm tra quyền hiện tại (`lib/core/entitlements/entitlement_service.dart`). `[HYPOTHESIS]` Thuê bao trên Play không tự chia sẻ được cho người nhà. *Kiểm chứng:* đọc tài liệu Play Console về chia sẻ trong gia đình trước khi thiết kế gói.
- **Technical Impact and Required Changes:**
  - Đã có: khóa chính UUID; `rev`, `updated_at`, `deleted_at` trên `items` và `attachments` (`lib/core/db/tables.dart`); khôi phục gộp theo `id`, tùy chọn "thay nếu mới hơn" (`lib/features/backup/application/restore_service.dart`); nhắc bảo hành tự lập lại trên từng máy qua `syncAll`.
  - Còn thiếu: `categories`, `rooms`, `household_members` không có `rev`/`deleted_at`, bị xóa cứng, và tên duy nhất không phân biệt hoa thường sẽ xung đột khi gộp; món đã xóa bị dọn sau 30 ngày nên mất dấu xóa, máy lâu không đồng bộ sẽ làm món "sống lại"; nhắc tùy chỉnh và sự kiện dịch vụ cần đồng bộ; file đính kèm lớn cần truyền riêng theo `sha256`.
  - **Cần đổi kiến trúc** cho nấc B và C: nhật ký thay đổi, quy tắc giải quyết xung đột (theo bản ghi ở nấc B, theo trường ở nấc C như tài liệu thiết kế dự tính), quản lý khóa gia đình. Nấc C cần backend, phá ADR-11.
- **Feasibility, Complexity, Risks:** Nấc A khả thi cao (khoảng 1 tuần). Nấc B khó (4–6 tuần). Nấc C rất khó (2–3 tháng, cộng chi phí vận hành lâu dài). **Complexity: Very High** (toàn bộ). Rủi ro: (1) gộp sai làm hỏng dữ liệu, cần sao lưu tự động trước mỗi lần gộp; (2) gánh nặng hỗ trợ cho một người làm; (3) nấc B phụ thuộc ứng dụng đám mây bên thứ ba (cùng giả định cần kiểm chứng như P13).
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 5 | Khớp với thực tế đồ đạc là của cả nhà |
  | User Need | 4 | Trang giới thiệu đã hứa "cho cả nhà" |
  | Differentiation | 4 | Đồng bộ không tài khoản, mã hóa đầu cuối là hiếm `[HYPOTHESIS]` |
  | Retention | 4 | Nhiều người cùng dùng thì khó bỏ |
  | Monetization | 5 | Cơ sở cho gói gia đình giá cao hơn |
  | Feasibility | 2 | Nấc B và C đòi đổi kiến trúc |
  | Complexity | 5 | Đồng bộ là bài toán khó nhất trong danh sách |
  | Strategic Impact | 5 | Đổi đơn vị người dùng từ cá nhân sang hộ |

- **Recommendation:** **Làm nấc A sớm** (rẻ, kiểm chứng được nhu cầu thật). **Chỉ đầu tư nấc B khi nấc A có người dùng lặp lại.** Nấc C là quyết định chiến lược riêng, chưa nên cam kết.

---

### P17. AI Capture

- **Feature Name:** AI Capture (trích xuất chứng từ bằng mô hình AI)
- **Description:** Dùng mô hình đa phương thức đọc hóa đơn, phiếu bảo hành, ảnh chụp đơn hàng online ở bất kỳ ngôn ngữ và bố cục nào, trả về dữ liệu có cấu trúc: từng dòng hàng (để tách nhiều món, P05), điều khoản và thời hạn bảo hành, nơi mua, tên sản phẩm đầy đủ.
- **User Problem / User Value:** `[CODE]` Bộ phân tích hiện dựa trên luật và danh sách cố định: 46 hãng trong `assets/brands.json`, vài chuỗi bán lẻ mỗi ngôn ngữ (`lib/features/scan/domain/receipt_names.dart`), không tách dòng hàng, không đọc bảo hành; chữ Kirin, Ả Rập, Thái không có bộ nhận dạng riêng và bị đọc như chữ Latin (`lib/features/scan/domain/ocr_script.dart`). `[HYPOTHESIS]` Chất lượng trích xuất là nguyên nhân đáng kể khiến người dùng bỏ dùng tính năng quét. *Kiểm chứng:* chạy bộ luật hiện tại trên 50 hóa đơn thật thu từ người quen, đo tỷ lệ trường điền đúng; nếu đã cao thì không cần AI.
- **User Workflow:** Quét như hiện tại → nếu kết quả luật nghèo nàn, hiện "Đọc kỹ hơn bằng AI" → (với phương án đám mây) màn đồng ý gửi ảnh ra ngoài → kết quả đầy đủ gồm danh sách món trên hóa đơn.
- **Why It Matters:** Về lâu dài là cách duy nhất để chất lượng trích xuất không phụ thuộc vào việc viết luật cho từng ngôn ngữ và từng nhà bán lẻ.
- **Innovation Level:** Radical (vì đụng tới lời hứa "dữ liệu không rời máy")
- **Monetization:** **Pro.** Phương án đám mây có chi phí theo lượt nên chỉ bán được trong Pro và phải có trần sử dụng hằng tháng. Phương án trên máy không có chi phí vận hành, có thể tính chung hạn mức OCR.
- **Technical Impact and Required Changes:**
  - **Phương án 1, trên máy:** dùng năng lực AI tạo sinh có sẵn trên thiết bị Android. `[HYPOTHESIS]` Chỉ một phần máy hỗ trợ và chưa chắc nhận đầu vào ảnh. *Kiểm chứng:* làm bản thử 2–3 ngày trên một máy hỗ trợ, đọc tài liệu chính thức về danh sách thiết bị. Giữ được lời hứa offline.
  - **Phương án 2, đám mây:** **cần đổi kiến trúc.** Khóa API không thể nằm trong app nên phải có một dịch vụ trung gian; dịch vụ này phải biết ai là Pro (hiện quyền chỉ kiểm ở máy khách) và giới hạn tần suất. Phá ADR-11 và yêu cầu chạy offline; phải cập nhật chính sách riêng tư (`docs/legal/`) và khai báo an toàn dữ liệu trên Play.
  - Điểm cắm: sau `OcrGateway` trong `lib/features/scan/application/ocr_service.dart`; kết quả vẫn đi qua `FormMerger` để người dùng duyệt.
- **Feasibility, Complexity, Risks:** Phương án 1: phụ thuộc thiết bị, 1–2 tuần nếu API phù hợp. Phương án 2: 3–4 tuần cộng vận hành. **Complexity: High.** Rủi ro: (1) mâu thuẫn trực tiếp với định vị riêng tư; (2) chi phí không đoán trước, cần đo trên bộ mẫu trước khi định giá; (3) mô hình bịa dữ liệu, bắt buộc giữ bước người dùng duyệt.
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Đọc được mọi loại chứng từ |
  | User Need | 3 | Chưa đo được chất lượng luật hiện tại |
  | Differentiation | 3 | Nhiều app sẽ đi hướng này `[HYPOTHESIS]` |
  | Retention | 2 | Chỉ tác động lúc nhập |
  | Monetization | 4 | Lý do nâng cấp dễ hiểu |
  | Feasibility | 2 | Phụ thuộc thiết bị hoặc cần backend |
  | Complexity | 4 | Dịch vụ trung gian, quyền riêng tư, chi phí |
  | Strategic Impact | 3 | Quan trọng dài hạn, chưa cấp bách |

- **Recommendation:** **Chưa làm.** Làm P01 trước (rẻ, giải phần lớn vấn đề). Chạy phép đo trên 50 hóa đơn và bản thử phương án 1. Chỉ cân nhắc phương án 2 khi có bằng chứng chất lượng trích xuất là lý do rời bỏ chính.

---

### P18. Home Vault

- **Feature Name:** Home Vault (mở rộng sang "mọi thứ có hạn" của gia đình)
- **Description:** Ngoài món đồ, app theo dõi giấy tờ và hợp đồng có ngày hết hạn: đăng kiểm và bảo hiểm xe, hợp đồng bảo hiểm, hộ chiếu, hợp đồng thuê nhà, gói thuê bao. Mỗi mục có ngày hết hạn, file đính kèm mã hóa và nhắc việc như một bảo hành.
- **User Problem / User Value:** `[CODE]` Hạ tầng đã đủ: ngày kết thúc (`WarrantyUntil` trong `lib/features/items/domain/warranty_period.dart`), nhắc theo mốc, đính kèm mã hóa, khóa app. Điều chặn lại là mô hình: mọi thứ phải là "món đồ" có bảo hành, và nhắc tùy chỉnh bắt buộc gắn với một món (`lib/features/reminders/domain/custom_reminder.dart`) dù cột `item_id` của `reminders` cho phép rỗng. `[HYPOTHESIS]` Người đã tin giao hóa đơn cho app sẽ muốn đặt cả giấy tờ có hạn vào cùng chỗ, và nhu cầu này xảy ra thường xuyên hơn bảo hành. *Kiểm chứng:* V-fakedoor bằng ô "Giấy tờ có hạn" trong bảng Quick Add; V-listing với mô tả mở rộng.
- **User Workflow:** Quick Add → "Giấy tờ có hạn" → chọn loại (đăng kiểm xe) → chụp giấy → nhập ngày hết hạn → nhận nhắc 30/7/0 ngày như bảo hành.
- **Why It Matters:** Mở rộng tệp người dùng (ai cũng có giấy tờ có hạn, không phải ai cũng quan tâm bảo hành) và tăng tần suất dùng. Đổi lại là rủi ro loãng định vị.
- **Innovation Level:** Radical
- **Monetization:** **Free + Pro Upgrade.** Giấy tờ tính chung vào giới hạn 25 mục của Free; Pro không giới hạn. Nếu làm, khóa app phải miễn phí vì dữ liệu nhạy cảm hơn nhiều.
- **Technical Impact and Required Changes:**
  - Cách gọn: thêm cột "loại mục" trên `items`, dùng lại `warranty_end` làm ngày hết hạn; form và nhãn đổi theo loại; báo cáo giá trị và PDF bảo hiểm loại trừ giấy tờ (`lib/features/reports/data/drift_report_repository.dart`).
  - Chuỗi mới cho 20 ngôn ngữ, bộ danh mục giấy tờ mặc định (`lib/features/taxonomy/data/seed_defaults.dart`).
  - Định vị: tên app, từ khóa cửa hàng (`docs/store-listing/`), trang giới thiệu đều đang xoay quanh "warranty".
- **Feasibility, Complexity, Risks:** Khả thi về kỹ thuật với cách gọn. **Complexity: Medium–High** (2–3 tuần). Rủi ro: (1) loãng định vị và từ khóa tìm kiếm; (2) trách nhiệm cao hơn khi lưu giấy tờ tùy thân; (3) phân tán công sức khỏi lõi bảo hành chưa hoàn thiện (P08–P11).
- **Evaluation Score:**

  | Tiêu chí | Điểm | Lý do |
  |---|---|---|
  | User Value | 4 | Một nơi cho mọi hạn chót của gia đình |
  | User Need | 3 | Chưa có bằng chứng người dùng app này muốn vậy |
  | Differentiation | 3 | Đi vào vùng của app nhắc hạn nói chung `[HYPOTHESIS]` |
  | Retention | 4 | Nhiều hạn chót hơn, dùng thường xuyên hơn |
  | Monetization | 3 | Nhanh chạm giới hạn mục |
  | Feasibility | 3 | Dùng lại hạ tầng, nhưng đụng form và báo cáo |
  | Complexity | 3 | Chủ yếu là giao diện và nội dung |
  | Strategic Impact | 4 | Có thể đổi hướng sản phẩm, theo cả hai chiều |

- **Recommendation:** **Chưa làm; kiểm chứng trước** bằng cửa giả trong Quick Add. Chỉ cân nhắc sau khi trục vòng đời món đồ (P08–P11) đã xong.

## 5. Free vs Pro Feature Matrix

### 5.1 Đề xuất mới

Cột User Value và Monetization Potential lấy đúng điểm ở mục 4.

| Feature | Free | Pro | User Value | Monetization Potential | Complexity |
|---|---|---|---|---|---|
| P01 Smart Warranty Fill | Đầy đủ | Như Free | 5 | 2 | Low–Medium |
| P02 Coverage Timeline | Đầy đủ | Như Free | 4 | 2 | Medium–High |
| P03 Share-to-App, Capture Inbox | Đầy đủ (OCR tính vào 10 lần/tháng) | OCR không giới hạn | 4 | 2 | Medium |
| P04 Room Sweep | Đầy đủ, dừng ở 25 món | Không giới hạn món | 4 | 4 | Low–Medium |
| P05 Multi-Item Receipt | Đầy đủ | Như Free | 3 | 1 | Low |
| P06 Label Scan | Trong hạn mức 10 lần OCR/tháng | Không giới hạn | 3 | 3 | Low |
| P07 Data Health, Monthly Digest | Đầy đủ | Như Free | 4 | 2 | Low–Medium |
| P08 Pre-expiry Check-up | Đầy đủ | Như Free | 5 | 2 | Low–Medium |
| P09 Claim Assistant, Claim Pack | Luồng dẫn dắt, kênh liên hệ, ghi yêu cầu, nhắc theo dõi | Xuất Claim Pack PDF | 5 | 4 | Medium–High |
| P10 Service History, Repair Warranty | Ghi sự kiện không giới hạn, 1 hóa đơn sửa mỗi sự kiện | Tự nhắc bảo hành sau sửa; lịch sử trong PDF; tổng chi phí | 4 | 3 | Medium–High |
| P11 Maintenance Plans | Nhắc lặp tùy chỉnh (như hiện tại); kế hoạch theo mẫu cho 3 món | Không giới hạn; lịch sử, chi phí, vật tư | 4 | 4 | Medium |
| P12 Widget, Shortcuts, Calendar | Đầy đủ | Như Free | 3 | 1 | Medium |
| P13 Automatic Backup | Sao lưu thủ công (đề xuất: gồm cả ảnh) | Lịch tự động, nhiều phiên bản, báo lỗi | 5 | 5 | Medium–High |
| P14 Ownership Insights | Không (giữ tổng giá trị và biểu đồ hết hạn như hiện tại) | Đầy đủ | 3 | 4 | Low–Medium |
| P15 Item Passport, Handover | Vòng đời món đồ; gửi và nhận file chuyển giao | PDF hộ chiếu | 4 | 3 | Medium–High |
| P16 Household Sync | Nấc A (gộp thủ công) | Nấc B và C (tự động) | 5 | 5 | Very High |
| P17 AI Capture | Không (phương án trên máy, nếu có, tính vào hạn mức OCR) | Phương án đám mây, có trần sử dụng | 4 | 4 | High |
| P18 Home Vault | Tính chung giới hạn 25 mục | Không giới hạn | 4 | 3 | Medium–High |

### 5.2 Thay đổi đề xuất với các cổng hiện có

| Cổng hiện tại `[CODE]` | Hiện nay | Đề xuất | Lý do |
|---|---|---|---|
| 25 món (`FreeLimits.items`) | Free 25 | Giữ nguyên, cho tới khi đo được | Chưa có dữ liệu để đổi; món đã lưu trữ (P15) không tính |
| 3 file mỗi món + 1 hóa đơn | Free 3+1 | Giữ; thêm miễn tính cho 1 hóa đơn sửa mỗi sự kiện (P10) | Không phạt người ghi lịch sử |
| 10 lần OCR mỗi tháng | Free 10 | Giữ | Là ranh giới sẵn cho P03, P06 |
| Sao lưu kèm ảnh (`FullBackup`) | Pro | **Chuyển sang Free** cho bản thủ công, khi P13 ra mắt | An toàn dữ liệu là cơ bản; Pro bán sự tự động |
| Khóa app (`EnableAppLock`) | Pro | **Chuyển sang Free** | Kỳ vọng cơ bản của app riêng tư; giá trị bán thấp |
| PDF bảo hiểm, xuất CSV, phân tích giá trị | Pro | Giữ | Giá trị gia tăng rõ, không phải nhu cầu hằng ngày |

`[HYPOTHESIS]` Bỏ khóa app và sao lưu đầy đủ khỏi Pro không làm giảm doanh thu đáng kể, vì người mua Pro chủ yếu do chạm giới hạn 25 món. *Kiểm chứng:* trước khi đổi, ghi lại lý do mở paywall (`BlockReason`) bằng bộ đếm cục bộ (mục 8.4) trong 4–6 tuần; chỉ đổi nếu `app_lock` và `backup_full` chiếm phần nhỏ trong các lượt mua.

### 5.3 Chiến lược phân chia

1. **Free phải trọn vẹn vòng "ghi nhận → nhắc → hành động".** Thêm món, đọc hóa đơn, nhắc hết hạn, kiểm tra trước hạn, yêu cầu bảo hành, ghi lịch sử, sao lưu thủ công đầy đủ đều miễn phí. Người dùng Free không bao giờ rơi vào cảnh "cần mà app không cho".
2. **Pro bán ba thứ:** *tự động hóa* (sao lưu tự động, tự nhắc bảo hành sau sửa, kế hoạch bảo trì cho cả nhà), *đầu ra chuyên nghiệp* (Claim Pack, PDF bảo hiểm, hộ chiếu món đồ, CSV), *chiều sâu và quy mô* (không giới hạn món, phân tích chi phí sở hữu, đồng bộ gia đình).
3. **Giá trị Pro phải lặp lại** để biện minh cho gói tháng/năm: P11 và P13 chạy hằng tuần, hằng tháng; đây là điều Pro hôm nay thiếu.
4. **Paywall xuất hiện ở khoảnh khắc giá trị, không ở khoảnh khắc sợ hãi.** Xuất Claim Pack khi đang làm hồ sơ, bật sao lưu tự động sau lần sao lưu tay đầu tiên, mẫu bảo trì thứ tư sau khi ba món đầu đã dùng tốt.
5. **Không tính phí theo độ phức tạp kỹ thuật.** P02 (nhiều lớp bảo hành) khó làm nhưng là tính đúng đắn của dữ liệu lõi nên miễn phí; P14 dễ làm nhưng là chiều sâu nên thuộc Pro.
6. **Chi phí vận hành quyết định trần Free.** Mọi đề xuất trừ P16 nấc C và P17 phương án đám mây đều có chi phí vận hành bằng 0, nên không có lý do kinh tế để bóp Free.

## 6. Top Feature Recommendations

### Quick Wins

| Đề xuất | Công sức | Lý do chọn |
|---|---|---|
| P01 Smart Warranty Fill | 4–6 ngày | Gỡ điểm nghẽn lớn nhất của luồng lõi, không đổi schema |
| P04 Room Sweep | 1 tuần | Giải khởi động lạnh, đưa người dùng tới mốc 25 món |
| P07 Data Health, Monthly Digest | 1 tuần | Nhịp quay lại hằng tháng, không cần giải mã hay đổi schema |
| P06 Label Scan | 3–5 ngày | Toàn bộ thành phần có sẵn |
| P12 (phần lối tắt và lịch) | 3 ngày | Rẻ, tăng hiện diện |

Hai việc bán hàng nên làm cùng đợt (không tính là tính năng): paywall mặc định hiện đủ 8 lợi ích (`lib/features/paywall/domain/benefits.dart`) và cảnh báo sớm từ món thứ 20 trên Trang chủ.

### High-Value Features

- **P09 Claim Assistant:** phục vụ khoảnh khắc giá trị cao nhất, ghép từ thành phần đã có.
- **P13 Automatic Backup:** sửa điểm yếu lớn nhất của mô hình local-first và là giá trị Pro rõ nhất.
- **P11 Maintenance Plans:** nguồn giữ chân mạnh nhất.
- **P03 Share-to-App:** đưa app vào đúng lúc nhận hóa đơn điện tử.

### Differentiating Features

- **P08 Pre-expiry Check-up:** đổi vai trò từ "nhắc ngày" sang "giúp tận dụng bảo hành".
- **P09 Claim Pack:** "một chạm là đủ hồ sơ".
- **P15 Item Passport, Handover:** vòng lan truyền gắn với giá trị thật.
- **P02 Coverage Timeline:** hạn đổi trả và hạn kích hoạt tạo điểm chạm ngay tuần đầu.

### Strategic Investments

- **Bảng `service_events`** (nền chung của P09, P10, P11, P14, P15): thiết kế một lần, có `rev` và `deleted_at` ngay từ đầu để không cản P16.
- **P16 Household Sync,** đi từng nấc; nấc A là phép thử rẻ.
- **Bộ đếm cục bộ** (mục 8.4): điều kiện để ra mọi quyết định về giá và giới hạn.
- **iOS** (mục 8.3): mở rộng tệp người dùng, nhưng chỉ nên bắt đầu sau khi trục vòng đời đã ổn trên Android.

### Pro Revenue Opportunities

| Cơ hội | Vì sao trả tiền | Tính lặp lại |
|---|---|---|
| P13 sao lưu tự động | An tâm, không phải tự làm | Hằng tuần |
| P11 bảo trì không giới hạn | App nghĩ thay cho cả nhà | Hằng tháng |
| P09 Claim Pack | Hồ sơ chuyên nghiệp đúng lúc cần | Theo sự kiện |
| P14 Ownership Insights | Hiểu chi phí đồ đạc | Thỉnh thoảng |
| P16 nấc B/C | Cả nhà dùng chung | Liên tục |

## 7. Suggested Product Roadmap

Thời lượng tính cho một người (giả định A4), chưa gồm thời gian chờ kiểm chứng.

### Phase 1: Nhập nhanh hơn, quay lại đều hơn (khoảng 5–6 tuần)

Mục tiêu: nhiều món có đủ dữ liệu hơn, có nhịp quay lại hằng tháng, có công cụ đo.

1. P01 Smart Warranty Fill
2. P04 Room Sweep
3. P07 Data Health, Monthly Digest (kèm lọc theo người phụ trách)
4. P06 Label Scan
5. P03 Share-to-App (chưa gồm hộp chờ)
6. P12 lối tắt và xuất lịch
7. Bộ đếm cục bộ (mục 8.4) và hai việc bán hàng ở mục 6

### Phase 2: Trợ lý vòng đời (khoảng 8–9 tuần)

Mục tiêu: app hữu ích ở mọi chặng sau khi mua, có câu chuyện khác biệt để tiếp thị.

1. Bảng `service_events` + P09 Claim Assistant
2. P08 Pre-expiry Check-up
3. P10 Service History, Repair Warranty
4. P02 Coverage Timeline (bắt đầu với bảo hành mở rộng và hạn đổi trả)
5. P05 Multi-Item Receipt
6. P12 widget

### Phase 3: Pro đáng tiền (khoảng 6 tuần)

Mục tiêu: Pro có giá trị lặp lại; xếp lại các cổng theo mục 5.2.

1. P13 Automatic Backup, đồng thời chuyển sao lưu thủ công đầy đủ và khóa app sang Free (sau khi có số liệu từ bộ đếm)
2. P11 Maintenance Plans
3. P14 Ownership Insights
4. P15 phần vòng đời món đồ
5. Cập nhật paywall, trang cửa hàng (`docs/store-listing/`) và trang giới thiệu theo bộ lợi ích mới

### Phase 4: Cược lớn (chỉ làm khi có căn cứ)

| Hạng mục | Điều kiện để bắt đầu |
|---|---|
| P16 nấc A | Làm được ngay sau Phase 3; rẻ |
| P16 nấc B | Nấc A có người dùng lặp lại; bản thử thư mục chung của P13 chạy ổn |
| P15 phần chuyển giao | P03 đã xong; phỏng vấn xác nhận người dùng bán đồ có giấy tờ |
| P17 phương án trên máy | Bản thử cho thấy thiết bị phổ biến hỗ trợ |

P16 nấc C, P17 phương án đám mây và P18 **không nằm trong lộ trình** vì chưa có căn cứ; xem điều kiện ở mục 4 và mục 8.

## 8. Ideas Worth Exploring Further

### 8.1 Tra cứu sản phẩm từ mã vạch

- **Ý tưởng:** quét mã vạch trên hộp thì nhận tên, hãng, model.
- **Giá trị tiềm năng:** thêm món không cần gõ; `[CODE]` hiện quét mã chỉ lưu chuỗi số (`lib/features/scan/presentation/code_flow.dart`).
- **Vì sao đáng chú ý:** là kỳ vọng tự nhiên khi thấy nút quét mã; bước đầu không cần máy chủ: app có thể nhớ mã đã gặp trong chính kho đồ của người dùng.
- **Giả định cần kiểm chứng:** có nguồn dữ liệu sản phẩm điện máy đủ phủ, giấy phép cho phép dùng thương mại, chi phí chấp nhận được. *Cách thử:* lấy 30 mã vạch từ đồ trong nhà, tra thủ công trên 2–3 nguồn dữ liệu mở và trả phí, đo tỷ lệ tìm thấy.
- **Rủi ro chính:** độ phủ thấp ở thị trường ngoài Mỹ và châu Âu; phụ thuộc bên thứ ba; mã vạch gửi ra ngoài là rò rỉ thông tin mua sắm.

### 8.2 Cảnh báo thu hồi sản phẩm

- **Ý tưởng:** mở rộng danh bạ hỗ trợ đã ký để mang thông báo thu hồi theo hãng và model; app đối chiếu cục bộ với kho đồ.
- **Giá trị tiềm năng:** giá trị an toàn rất cao cho một số ít trường hợp; thông điệp tiếp thị mạnh.
- **Vì sao đáng chú ý:** kiến trúc đã sẵn (JSON ký Ed25519, tải theo quốc gia, đối chiếu trên máy trong `lib/features/support_directory/application/support_loader.dart`), không lộ dữ liệu người dùng.
- **Giả định cần kiểm chứng:** có nguồn thu hồi chính thức theo từng nước ở dạng máy đọc được; công biên tập vừa sức một người. *Cách thử:* tự theo dõi nguồn của 1 nước trong 1 tháng, đếm số thông báo liên quan đồ gia dụng và thời gian xử lý.
- **Rủi ro chính:** trách nhiệm khi sót thông báo; `[CODE]` khớp hãng đang là khớp chính xác sau chuẩn hóa nên model dễ lệch (`lib/features/support_directory/domain/support_directory.dart`).

### 8.3 Phiên bản iOS

> Cập nhật 2026-12-23: đã có máy build (Mac mini), bản iOS sẽ sớm triển khai. Quy tắc cho các thay đổi từ nay: `SYSTEM_DESIGN.md` §3.5.

- **Ý tưởng:** phát hành trên iOS.
- **Giá trị tiềm năng:** mở tệp người dùng mới; `[HYPOTHESIS]` người dùng iOS sẵn lòng trả tiền cho app tiện ích hơn. *Cách thử:* V-landing với nút "Báo tôi khi có bản iOS", đếm đăng ký.
- **Vì sao đáng chú ý:** Flutter cho dùng lại phần lớn mã; cổng RevenueCat đã xử lý giá giới thiệu của iOS (`lib/core/entitlements/revenuecat_gateway.dart`).
- **Giả định cần kiểm chứng:** ba platform channel viết bằng Kotlin (`MainActivity.kt`) có tương đương trên iOS; tác vụ nền hằng ngày chạy đủ tin cậy; văn bản điều khoản hiện chỉ nhắc Google Play.
- **Rủi ro chính:** nhân đôi công kiểm thử và phát hành cho một người; làm chậm trục vòng đời món đồ.

### 8.4 Bộ đếm cục bộ, tự nguyện chia sẻ

- **Ý tưởng:** app đếm trên máy một số sự kiện không định danh (số món, số lần mở paywall theo lý do, số lần quét, số ngày từ lần sao lưu cuối), hiện trong màn Chẩn đoán (`lib/features/settings/presentation/diagnostics_page.dart`) và chỉ rời máy khi người dùng tự bấm gửi kèm thư góp ý.
- **Giá trị tiềm năng:** có dữ liệu để quyết định giới hạn và giá mà không phá lời hứa "không analytics".
- **Vì sao đáng chú ý:** `[CODE]` mốc 25 món đang chờ một phép thử A/B mà app không có cách nào chạy.
- **Giả định cần kiểm chứng:** đủ người dùng chịu gửi để số liệu có ý nghĩa. *Cách thử:* thêm nút "Gửi số liệu ẩn danh giúp cải thiện app" và đếm thư nhận được trong 1 tháng.
- **Rủi ro chính:** mẫu lệch (chỉ người nhiệt tình gửi); cần cập nhật chính sách riêng tư dù dữ liệu do người dùng tự gửi.

### 8.5 Nhập hóa đơn từ email

- **Ý tưởng:** tự lấy hóa đơn điện tử từ hộp thư.
- **Giá trị tiềm năng:** không phải nhập gì cho hàng mua online.
- **Vì sao đáng chú ý:** là mức tự động hóa cao nhất của khâu nhập.
- **Giả định cần kiểm chứng:** P03 (chia sẻ từ app email) chưa đủ tốt. *Cách thử:* sau khi có P03, hỏi người dùng họ còn thấy vướng gì.
- **Rủi ro chính:** cần quyền đọc hộp thư hoặc một địa chỉ nhận thư trên máy chủ; cả hai mâu thuẫn mạnh với định vị riêng tư và ADR-11. Nhiều khả năng **không nên làm**.

### 8.6 Dịch vụ sau bảo hành qua đối tác

- **Ý tưởng:** khi bảo hành sắp hết hoặc món đồ hỏng ngoài bảo hành, giới thiệu gói bảo hành mở rộng hoặc dịch vụ sửa chữa của đối tác, nhận hoa hồng.
- **Giá trị tiềm năng:** nguồn doanh thu thứ hai, không phụ thuộc thuê bao.
- **Vì sao đáng chú ý:** app biết chính xác thời điểm người dùng có nhu cầu, và việc đối chiếu có thể làm hoàn toàn trên máy.
- **Giả định cần kiểm chứng:** có đối tác chịu hợp tác với một app nhỏ; người dùng không coi đây là quảng cáo. *Cách thử:* V-interview với câu hỏi trực tiếp; liên hệ thử 2 đối tác tiềm năng.
- **Rủi ro chính:** xói mòn lòng tin vào một app tự nhận "không quảng cáo"; xung đột lợi ích với lời khuyên trung lập ở P08 và P09.

### 8.7 Danh bạ hỗ trợ do cộng đồng đóng góp

- **Ý tưởng:** người dùng đề xuất hotline và link tra cứu bảo hành của hãng còn thiếu; tác giả duyệt rồi ký phát hành.
- **Giá trị tiềm năng:** tăng độ phủ danh bạ, thứ mà P09 phụ thuộc.
- **Vì sao đáng chú ý:** `[CODE]` danh bạ hiện biên tập tay theo từng nước (`docs/SUPPORT_DIRECTORY.md`), khó mở rộng với một người.
- **Giả định cần kiểm chứng:** người dùng chịu đóng góp. *Cách thử:* thêm nút "Báo thiếu hãng này" mở thư soạn sẵn; đếm trong 1 tháng.
- **Rủi ro chính:** số điện thoại giả mạo (lừa đảo); mọi mục vẫn phải xác minh tay trước khi ký.

## 9. Final Strategic Recommendations

### Priority direction

Đi theo trục **vòng đời món đồ**: mua → kích hoạt/đổi trả → kiểm tra trước hạn → hỏng và yêu cầu bảo hành → sửa → bảo trì → bán lại. Trục này dùng lại gần như toàn bộ hạ tầng đã xây, mỗi chặng thêm một lý do mở app, và không đòi backend. Thứ tự đầu tư: gỡ ma sát nhập liệu (Phase 1) → chặng "hỏng" và "trước hạn" (Phase 2) → giá trị Pro lặp lại (Phase 3).

### The core differentiator

**"App giúp bạn dùng được bảo hành, không chỉ nhớ ngày hết hạn."** Cụ thể là cặp P08 + P09: kiểm tra trước khi hết hạn, và khi hỏng thì một chạm là đủ hồ sơ. Đây là điều người dùng kể lại được cho người khác. Nền tảng riêng tư (không tài khoản, mã hóa trên máy) là lý do để tin giao giấy tờ, nên giữ làm điều kiện cần chứ không phải thông điệp chính `[HYPOTHESIS]`. *Kiểm chứng:* V-listing so hai thông điệp.

### What should be Free

- Toàn bộ khâu ghi nhận: thêm món, OCR trong hạn mức, nhận chia sẻ, nhập theo phòng, nhiều lớp bảo hành.
- Toàn bộ khâu nhắc và hành động: nhắc hết hạn, bản tin tháng, kiểm tra trước hạn, luồng yêu cầu bảo hành, ghi lịch sử dịch vụ.
- An toàn dữ liệu cơ bản: khóa app, sao lưu thủ công đầy đủ, khôi phục.
- Bề mặt hiện diện và lan truyền: widget, lối tắt, file chuyển giao món đồ.

### What should be Pro

- Tự động hóa: sao lưu tự động có phiên bản, tự nhắc bảo hành sau sửa, kế hoạch bảo trì theo mẫu cho cả nhà.
- Đầu ra chuyên nghiệp: Claim Pack, PDF bảo hiểm, hộ chiếu món đồ, xuất CSV.
- Quy mô và chiều sâu: không giới hạn món, file, OCR; phân tích chi phí sở hữu; đồng bộ gia đình tự động.

### Old decisions to revisit

1. **Khóa app và sao lưu đầy đủ nằm trong Pro** → chuyển sang Free khi P13 sẵn sàng thay thế giá trị Pro, sau khi có số liệu lý do mua.
2. **Không có bất kỳ phép đo nào** → thêm bộ đếm cục bộ tự nguyện (mục 8.4). Không có nó thì mọi quyết định về giá, kể cả mốc 25 món, là đoán.
3. **Một bảo hành cho mỗi món** → mô hình nhiều lớp (P02).
4. **Chỉ có "đang có" và "đã xóa"** → vòng đời món đồ (P15).
5. **Nhắc tùy chỉnh bắt buộc gắn món đồ** → nới ra nếu P18 được kiểm chứng.
6. **Không backend (ADR-11)** → giữ, cho tới khi P16 nấc A và B chứng minh nhu cầu đồng bộ. Đừng xây máy chủ trước khi có bằng chứng.
7. **Bảng phân loại không có `rev`/`deleted_at`** → khi đụng schema lần tới (P09/P10), thêm luôn cho `categories`, `rooms`, `household_members` để không phải migrate lần nữa khi làm P16.

### Opportunities not to miss

- **Cửa sổ ngay sau khi mua** (hạn đổi trả, hạn kích hoạt bảo hành): lúc người dùng quan tâm nhất mà app hiện im lặng.
- **Khoảnh khắc đồ hỏng:** lý do gốc của sản phẩm, hiện chỉ có hai nút rời rạc.
- **Các phần chờ sẵn trong mã:** `service_event_id`, `ReminderType.maintenance`, `repairWarranty`, `maintenance_default_days`, nguồn `shareIntent`, kênh thông báo `maintenance`. Chi phí để hoàn tất thấp hơn nhiều so với làm từ đầu.
- **Cơ chế gộp của khôi phục:** đã là một nửa của đồng bộ thủ công; đóng gói lại thành P16 nấc A gần như không tốn công.
- **Mốc 25 món không có cảnh báo sớm:** người dùng gặp tường đột ngột thay vì được dẫn tới quyết định nâng cấp.

### Điều chưa kiểm tra

- Chưa chạy app trên thiết bị; mọi nhận định về hành vi đến từ đọc mã.
- Chưa xác minh cấu hình sản phẩm trên Play Console và RevenueCat (giá, thời gian dùng thử).
- Các số ADR và FR trích từ `docs/SYSTEM_DESIGN.md` là ý định thiết kế, không phải hành vi đã xác nhận.
- Không có nhận định nào về đối thủ; các dòng `[HYPOTHESIS]` về mức độ khác biệt cần được so sánh với thị trường thật trước khi dùng làm thông điệp tiếp thị.
