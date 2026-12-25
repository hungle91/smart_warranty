# Bảng thuật ngữ đa ngôn ngữ

Nguồn: `GLOSSARY.md` (gốc repo) và `UI_UX_DESIGN.md` §12.2. Bản dịch trong `lib/app/l10n/app_<locale>.arb` (trừ `en`, `vi`) là **bản dịch máy, chưa có người bản ngữ rà soát**. Cần rà trước khi phát hành cho thị trường tương ứng, ưu tiên các chuỗi paywall (`paywall*`, `benefit*`, `price*`, `trial*`), cảnh báo xóa dữ liệu (`wipe*`), sao lưu/khôi phục (`backup*`, `restore*`) và nội dung Thông báo (`notif*`, `rem*`).

## Quy tắc chung

- **Đồ** là món người dùng sở hữu (không dịch thành "tài sản" hay "sản phẩm"). **Nhắc hạn** là mốc hẹn lưu trong app. **Thông báo** là thứ hệ điều hành hiện ra từ một Nhắc hạn. Hai từ này không dùng lẫn.
- Giữ nguyên: `Smart Warranty`, `Premium`, `PDF`, `CSV`, `.swbackup`, `Google Play`, `OCR`, mã tiền tệ ISO 4217.
- Giữ nguyên placeholder (`{name}`, `{count}`…) và cấu trúc `plural`/`select`. Thêm các nhánh CLDR mà ngôn ngữ cần (`zero`, `two`, `few`, `many`) cùng nhánh `other`.
- Từ xác nhận xóa dữ liệu (`wipeConfirmWord`) là một từ ngắn, in hoa theo quy ước của ngôn ngữ, người dùng gõ được trên bàn phím thường.
- Giọng văn: lịch sự, ngắn, dùng ngôi thứ hai trang trọng nếu ngôn ngữ phân biệt (de Sie, fr vous, es usted hoặc tú nhất quán, ru вы…).
- Nhãn PDF dùng tiếng Anh cho hi (chưa ráp chữ Devanagari) và ar (PDF chưa có bố cục phải sang trái). ja, zh, zh_TW, ko dùng nhãn của mình khi font CJK đã tải về máy, chưa có thì dùng tiếng Anh. Các ngôn ngữ còn lại, kể cả ru và th, dùng nhãn của mình. Font dự phòng: `lib/features/reports/data/report_fonts.dart` (nhúng sẵn) và `lib/features/reports/domain/cjk_fonts.dart` (CJK, tải theo nhu cầu).

## Thuật ngữ

| vi | Đồ | Hóa đơn | Phiếu bảo hành | Bảo hành | Hết hạn bảo hành | Nhắc hạn | Thông báo | Sao lưu | Khôi phục | Phòng | Danh mục |
|---|---|---|---|---|---|---|---|---|---|---|---|
| en | Item | Receipt | Warranty card | Warranty | Warranty expired | Reminder | Notification | Back up | Restore | Room | Category |
| zh | 物品 | 收据 | 保修卡 | 保修 | 保修已过期 | 提醒 | 通知 | 备份 | 恢复 | 房间 | 分类 |
| zh_TW | 物品 | 收據 | 保固卡 | 保固 | 保固已過期 | 提醒 | 通知 | 備份 | 還原 | 房間 | 分類 |
| ja | アイテム | レシート | 保証書 | 保証 | 保証期限切れ | リマインダー | 通知 | バックアップ | 復元 | 部屋 | カテゴリ |
| ko | 물품 | 영수증 | 보증서 | 보증 | 보증 만료 | 알림 일정 | 알림 | 백업 | 복원 | 방 | 카테고리 |
| es | Artículo | Recibo | Tarjeta de garantía | Garantía | Garantía vencida | Recordatorio | Notificación | Copia de seguridad | Restaurar | Habitación | Categoría |
| fr | Article | Reçu | Carte de garantie | Garantie | Garantie expirée | Rappel | Notification | Sauvegarde | Restaurer | Pièce | Catégorie |
| de | Gegenstand | Beleg | Garantiekarte | Garantie | Garantie abgelaufen | Erinnerung | Benachrichtigung | Sicherung | Wiederherstellen | Raum | Kategorie |
| pt | Item | Recibo | Cartão de garantia | Garantia | Garantia vencida | Lembrete | Notificação | Backup | Restaurar | Cômodo | Categoria |
| ru | Вещь | Чек | Гарантийный талон | Гарантия | Гарантия истекла | Напоминание | Уведомление | Резервная копия | Восстановить | Комната | Категория |
| ar | غرض | إيصال | بطاقة الضمان | الضمان | انتهى الضمان | تذكير | إشعار | نسخة احتياطية | استعادة | غرفة | فئة |
| hi | सामान | रसीद | वारंटी कार्ड | वारंटी | वारंटी समाप्त | रिमाइंडर | सूचना | बैकअप | पुनर्स्थापित करें | कमरा | श्रेणी |
| id | Barang | Struk | Kartu garansi | Garansi | Garansi habis | Pengingat | Notifikasi | Cadangkan | Pulihkan | Ruangan | Kategori |
| th | รายการสิ่งของ | ใบเสร็จ | บัตรรับประกัน | การรับประกัน | หมดประกัน | การเตือน | การแจ้งเตือน | สำรองข้อมูล | กู้คืน | ห้อง | หมวดหมู่ |
| ms | Item | Resit | Kad waranti | Waranti | Waranti tamat | Peringatan | Pemberitahuan | Sandaran | Pulihkan | Bilik | Kategori |
| it | Oggetto | Ricevuta | Tessera di garanzia | Garanzia | Garanzia scaduta | Promemoria | Notifica | Backup | Ripristina | Stanza | Categoria |
| tr | Eşya | Fiş | Garanti belgesi | Garanti | Garanti bitti | Hatırlatıcı | Bildirim | Yedekle | Geri yükle | Oda | Kategori |
| pl | Przedmiot | Paragon | Karta gwarancyjna | Gwarancja | Gwarancja wygasła | Przypomnienie | Powiadomienie | Kopia zapasowa | Przywróć | Pokój | Kategoria |
| nl | Item | Bon | Garantiekaart | Garantie | Garantie verlopen | Herinnering | Melding | Back-up | Herstellen | Kamer | Categorie |

Ghi chú: ở `ko`, "Nhắc hạn" dùng 알림 일정 để tránh trùng với 알림 (Thông báo); ở `th`, การเตือน (Nhắc hạn) khác การแจ้งเตือน (Thông báo).

## Kiểm tra trước khi hết bảo hành (`checkup*`, `check*`)

Câu ngắn, mô tả trạng thái tốt ("Không rò nước"), để "Ổn" luôn nghĩa là đúng như câu đó. Cần người bản ngữ rà các từ kỹ thuật: điểm chết màn hình (dead pixel, Pixelfehler, ドット抜け, 坏点), gioăng cửa (door seal, Dichtung, パッキン, 密封条), dàn lạnh (indoor unit, Innengerät, 室内機, 室内机), đóng tuyết (frost, Eisbildung, 霜, 结霜), vắt (spin, Schleudern, 脱水). Câu miễn trừ `checkupDisclaimer` phải giữ đủ ba ý: chỉ là gợi ý, không thay thợ hay điều kiện của hãng, không tháo máy.

## Yêu cầu bảo hành (`claim*`, `kindFaultPhoto`)

"Đồ hỏng?" (`claimTitle`) là câu hỏi ngắn, đời thường, không phải thuật ngữ. "Yêu cầu bảo hành" dịch theo cách người dùng ở thị trường đó gọi việc mang đồ đi bảo hành (warranty claim, Garantiefall, 保証申請, 保修申请), không dịch thành "khiếu nại". Bốn trạng thái (`claimStatus*`) phải phân biệt rõ "chưa gửi" với "đã gửi" và "đã xong" với "bị từ chối". `claimFollowUpTitle` là tiêu đề của một Nhắc hạn, tối đa 80 ký tự. `claimCheckFailed` đứng trước một câu của check-up vốn mô tả trạng thái tốt, nên phải mang nghĩa "không đạt".

Hồ sơ yêu cầu bảo hành (`claimPack*`): tiêu đề `claimPackTitle` cũng là tiêu đề in trong PDF, nên phải đọc được như tên một bộ giấy tờ (claim file, Unterlagen, 書類, 资料), không phải "báo cáo". Các nhãn khác trong PDF lấy từ chuỗi sẵn có (`field*`, `kind*`, `coverage*`, `reportPdf*`). `claimPackWarning` phải giữ đủ hai ý: file có serial, hóa đơn và ảnh lỗi; chỉ gửi cho hãng hoặc nơi bán.

`claimLookup` và `claimLookupHint` đi cùng nhau: dòng đầu nói mở trang của hãng, dòng phụ nói serial được chép sẵn (thì tương lai, vì hiện trước khi bấm).

## Lịch sử dịch vụ và Lần sửa (`service*`, `repair*`, `notifRepair*`)

"Lần sửa" là một lần Đồ được sửa (repair, Reparatur, 修理, 维修), khác "Yêu cầu bảo hành". "Bảo hành sửa chữa" (`repairFieldWarrantyEnd`, `repairWarrantyUntil`, `notifRepair*`) phải luôn kèm ý "của lần sửa" để không lẫn với bảo hành chính của Đồ. "Hóa đơn sửa" (`repairAddBill`, `kindServiceBill`) là chứng từ của lần sửa, không dùng từ của Hóa đơn mua hàng nếu ngôn ngữ phân biệt (bill, Rechnung, 請求書, 单据). `repairRemindPro` giữ nguyên chữ `Premium`. `notifRepairTitle` và `notifRepairTitleToday` là tiêu đề Thông báo, ngắn, không đếm ngày; `notifRepairBody` giữ đủ tên Đồ và ngày. Chip số tháng dùng lại `coverageMonthsChip`.

## Bảo dưỡng (`maint*`, `task*`, `benefitMaintenance`)

"Bảo dưỡng" là chăm sóc định kỳ khi Đồ còn tốt (maintenance, Wartung, お手入れ, 保养), khác "sửa chữa" và khác "bảo hành". Tên việc (`task*`) vừa là chữ trên trang vừa được lưu làm tiêu đề Nhắc hạn, nên phải ngắn (tối đa 80 ký tự), là một câu mệnh lệnh đứng một mình được trên Thông báo, và không nhắc tên Đồ. `maintSuggestHint` phải giữ ý "gợi ý, đổi được": số ngày không phải khuyến cáo của hãng. Cần người bản ngữ rà các từ kỹ thuật: lưới lọc, lồng giặt, gioăng cửa, dàn ngưng, khe tản nhiệt.
