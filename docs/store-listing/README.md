# Store listing Google Play

Mỗi file `<mã Play>.md` chứa Mô tả ngắn (tối đa 80 ký tự) và Mô tả đầy đủ (tối đa 4000 ký tự) để dán vào Play Console. Chỉ dán nội dung trong khối `text`. Bản gốc là `en-US.md`, mọi dữ kiện trong đó đã đối chiếu với code (giới hạn Free trong `lib/core/entitlements/feature_gate.dart`, lời nhắc, mã hóa, kết nối mạng).

Khi app đổi tính năng hoặc giới hạn Free/Premium, sửa `en-US.md` trước rồi cập nhật 19 file còn lại.

## Trạng thái duyệt

- `en-US`, `vi`: sẵn sàng đăng.
- 18 ngôn ngữ còn lại: bản dịch máy, cần người bản ngữ duyệt trước khi đăng.
- Từ khoá chọn theo hiểu biết về từng thị trường, chưa đối chiếu với dữ liệu tìm kiếm thật trên Play.

## Điểm cần người duyệt xem

- Nhận dạng chữ (ML Kit) chỉ đọc chữ Latin, Trung, Nhật, Hàn, Devanagari. Bản `ru-RU`, `ar`, `th` chỉ hứa điền hãng, model, giá, ngày khi in bằng chữ Latin và chữ số.
- Tên "Comfort View" dùng đúng tên trong ARB của từng ngôn ngữ.
- Từ "hóa đơn": thuật ngữ trong app (Beleg, Reçu, Recibo, Ricevuta, 收据) khác từ người dùng hay tìm (Kassenbon, ticket de caisse, nota fiscal, scontrino, 小票). Các bản dịch dùng cả hai.
- Gói trọn đời: kiểm tra cách gọi so với chữ trên paywall (vd `nl` "eenmalig", `de` "einmaliger Kauf auf Lebenszeit", `ja` 買い切り).
- `hi`, `id`: mức độ trộn từ tiếng Anh (Hinglish, "scan struk").
- Mô tả ngắn mở đầu bằng từ khoá chính thay cho tagline. Mỗi từ khoá trong bảng dưới có trong văn bản, trừ chỗ ngữ pháp buộc đổi dạng: `de` "Garantie-App", "Garantie-Erinnerung"; `nl` "garantie-app", "Garantieherinneringen", "inventaris van je huis".
- Câu mới cần xem kỹ: `th` câu mở đầu nhắc ประกันเครื่องใช้ไฟฟ้า; `zh-CN`, `zh-TW` mục quét ghi "收据或发票" / "收據或發票"; `fr-FR` viết tắt "CGU"; `tr-TR` Mô tả ngắn kết bằng "Hesapsız, reklamsız."
- Mục tình huống dùng ("WHEN IT PAYS OFF") thêm theo báo cáo tester (`docs/tester-report/smart_feedback.pdf`, mục ASO), là câu mới ở mọi ngôn ngữ: xem tiêu đề mục và câu "sửa khi còn bảo hành". Câu `de` mục dữ liệu, `fr` "Local et confidentiel :", `it` "Locale e riservata:" là chỗ rút gọn, cần đọc lại.
- Không thêm lời chứng thực người dùng (đề xuất của tester): chính sách metadata của Google Play không cho dùng testimonial ẩn danh trong mô tả, và app chưa có đánh giá thật để trích.
- Sát giới hạn 4000 ký tự: `de-DE` 3992, `ms` 3988, `pl-PL` 3985, `id` 3983, `es-419` 3982, `it-IT` 3982, `fr-FR` 3980. Sửa thêm thì phải rút chỗ khác.

## Từ khoá theo ngôn ngữ

| File | Từ khoá |
|---|---|
| `ar.md` | إدارة الضمان، تذكير الضمان، تاريخ انتهاء الضمان، حفظ الفواتير، ماسح الإيصالات، بطاقة الضمان، جرد المنزل، الرقم التسلسلي، دليل الاستخدام، مطالبة التأمين |
| `de-DE.md` | Garantie App, Garantieverwaltung, Garantie Erinnerung, Kassenbon scannen, Belege verwalten, Rechnungen speichern, Haushaltsinventar, Seriennummer, Bedienungsanleitung, Hausratversicherung |
| `en-US.md` | warranty tracker, warranty reminder, receipt organizer, receipt scanner, home inventory, product manual, serial number, insurance claim, expiry date, purchase records |
| `es-419.md` | control de garantías, recordatorio de garantía, organizador de recibos, escanear recibos, guardar facturas, inventario del hogar, número de serie, manual de usuario, seguro de hogar, comprobante de compra |
| `fr-FR.md` | gestion des garanties, rappel de garantie, ticket de caisse, scanner de tickets, classer ses factures, inventaire de la maison, numéro de série, notice d'utilisation, assurance habitation, preuve d'achat |
| `hi-IN.md` | वारंटी ट्रैकर, वारंटी रिमाइंडर, वारंटी कार्ड, बिल और रसीद संभालें, रसीद स्कैनर, घर के सामान की सूची, सीरियल नंबर, यूज़र मैनुअल, बीमा क्लेम, एक्सपायरी डेट |
| `id.md` | catat garansi, pengingat garansi, kartu garansi, simpan struk, scan struk, nota belanja, inventaris rumah, nomor seri, buku manual, klaim asuransi |
| `it-IT.md` | gestione garanzie, promemoria garanzia, scontrini, scansione scontrini, archivio ricevute, fatture, inventario casa, numero di serie, manuale d'uso, assicurazione casa |
| `ja-JP.md` | 保証書 管理, 保証期限 通知, レシート 管理, レシート スキャン, 家電 管理, 持ち物 管理, 取扱説明書, シリアル番号, 保険 請求, 家財 リスト |
| `ko-KR.md` | 보증서 관리, 보증기간 알림, 무상 AS 기간, 영수증 관리, 영수증 스캔, 가전제품 관리, 물품 관리, 시리얼 번호, 사용 설명서, 보험 청구 |
| `ms.md` | penjejak waranti, peringatan waranti, simpan resit, imbas resit, pengurus resit, inventori rumah, nombor siri, manual pengguna, tuntutan insurans, tarikh tamat waranti |
| `nl-NL.md` | garantie app, garantiebewijs bewaren, garantie herinnering, kassabon, bonnetjes scannen, aankoopbewijs, inventaris huis, serienummer, handleiding, inboedelverzekering |
| `pl-PL.md` | gwarancja, przypomnienie o gwarancji, przechowywanie paragonów, skaner paragonów, karta gwarancyjna, inwentaryzacja domu, numer seryjny, instrukcja obsługi, ubezpieczenie mieszkania, data zakupu |
| `pt-BR.md` | controle de garantia, lembrete de garantia, nota fiscal, organizar notas fiscais, escanear recibos, inventário da casa, número de série, manual do produto, seguro residencial, comprovante de compra |
| `ru-RU.md` | учёт гарантий, срок гарантии, напоминание о гарантии, хранение чеков, сканер чеков, гарантийный талон, домашний инвентарь, серийный номер, инструкция по эксплуатации, страховой случай |
| `th.md` | จัดการการรับประกัน, แจ้งเตือนประกันหมด, เก็บใบเสร็จ, สแกนใบเสร็จ, บัตรรับประกัน, รายการของใช้ในบ้าน, หมายเลขซีเรียล, คู่มือการใช้งาน, เคลมประกัน, ประกันเครื่องใช้ไฟฟ้า |
| `tr-TR.md` | garanti takip, garanti hatırlatıcı, garanti belgesi, fiş saklama, fatura saklama, fiş tarayıcı, ev eşyası envanteri, seri numarası, kullanım kılavuzu, sigorta hasar |
| `vi.md` | quản lý bảo hành, nhắc hạn bảo hành, sổ bảo hành điện tử, lưu hóa đơn, quét hóa đơn, quản lý đồ gia dụng, kiểm kê tài sản gia đình, số serial, sách hướng dẫn sử dụng, bồi thường bảo hiểm |
| `zh-CN.md` | 保修管理, 保修到期提醒, 电子保修卡, 收据管理, 发票扫描, 家电管理, 家庭物品管理, 序列号, 产品说明书, 保险理赔 |
| `zh-TW.md` | 保固管理, 保固到期提醒, 電子保固卡, 收據管理, 發票掃描, 家電管理, 物品管理, 產品序號, 使用說明書, 保險理賠 |
