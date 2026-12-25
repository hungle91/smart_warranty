# Smart Warranty

Ứng dụng local-first để một hộ gia đình lưu đồ vật, giấy tờ mua hàng và bảo hành của chúng, đồng thời được nhắc trước khi bảo hành hết hạn.

## Đồ vật & giấy tờ

**Đồ** (code: `Item`):
Một vật cụ thể mà người dùng sở hữu và muốn theo dõi.
_Tránh_: tài sản (chỉ dùng trong báo cáo bảo hiểm), sản phẩm, item

**Hóa đơn** (code: `RECEIPT`):
Chứng từ mua hàng của một Đồ.
_Tránh_: biên lai, receipt

**Phiếu bảo hành** (code: `WARRANTY_CARD`):
Giấy bảo hành do hãng hoặc người bán cấp cho một Đồ.
_Tránh_: thẻ BH, warranty card

**Tệp đính kèm** (code: `Attachment`):
Một ảnh hoặc PDF gắn vào một Đồ. Hóa đơn và Phiếu bảo hành là hai loại Tệp đính kèm.
_Tránh_: file, tài liệu

**Lượt chia sẻ** (code: `SharedBatch`):
Các ảnh hoặc PDF người dùng gửi sang từ một app khác trong một lần. Một Lượt chia sẻ thuộc về một Đồ: Đồ mới hoặc Đồ có sẵn.
_Tránh_: share, import

**Thành viên gia đình** (code: `HouseholdMember`):
Một người trong nhà, chỉ lưu trên máy, không phải tài khoản.
_Tránh_: người dùng, user

**Người phụ trách** (code: `responsibleMemberId`):
Thành viên gia đình được gán cho một Đồ. Mỗi Đồ có tối đa một Người phụ trách.
_Tránh_: chủ sở hữu, owner

## Bảo hành

**Hạn bảo hành** (code: `warrantyEnd`):
Ngày cuối cùng Đồ còn được bảo hành theo bảo hành đi kèm lúc mua (bảo hành chính); Đồ vẫn được bảo hành trong chính ngày đó. Mỗi Đồ có tối đa một Hạn bảo hành. Bảo hành mua thêm không đổi Hạn bảo hành: đó là một Bảo hành mở rộng.
_Tránh_: ngày hết hạn (khi nói về dữ liệu), expiry

**Lớp bảo vệ** (code: `Coverage`):
Một khoảng thời gian Đồ được bảo vệ ngoài bảo hành chính, có ngày bắt đầu và ngày kết thúc (tính cả hai ngày). Mỗi Đồ có tối đa 10 Lớp bảo vệ. Có hai loại: Bảo hành mở rộng và Hạn đổi trả.
_Tránh_: gói bảo hành, coverage

**Bảo hành mở rộng** (code: `EXTENDED_WARRANTY`):
Lớp bảo vệ mua thêm, kéo dài thời gian Đồ được bảo hành. Một Đồ có thể có nhiều Bảo hành mở rộng, chồng nhau hoặc cách quãng, và không cần có bảo hành chính.

**Hạn đổi trả** (code: `RETURN_WINDOW`):
Lớp bảo vệ cho biết Đồ còn được đổi trả tới ngày nào. Mỗi Đồ có tối đa một Hạn đổi trả. Không tính vào Hạn bảo vệ.

**Hạn bảo vệ** (code: `coverageEnd`):
Ngày xa nhất trong Hạn bảo hành và ngày kết thúc của các Bảo hành mở rộng. Trạng thái bảo hành, lọc, sắp xếp và Nhắc hạn bảo hành đều tính theo Hạn bảo vệ.

**Trạng thái bảo hành** (code: `WarrantyStatus`):
Tình trạng bảo hành của một Đồ tại một ngày, tính theo Hạn bảo vệ: Còn bảo hành, Sắp hết, Đã hết, hoặc Chưa có thông tin.

## Gói dịch vụ

**Giới hạn Free**:
Số Đồ tối đa người dùng Free được thêm mới. Đồ đã xóa không tính. Vượt giới hạn (do hạ cấp hoặc khôi phục) chỉ chặn thêm Đồ mới, không khóa Đồ nào.

**Lượt quét hóa đơn** (code: `ocr_free_uses`):
Một lần quét hóa đơn, quét nhãn máy hoặc đọc lại chứng từ điền được ít nhất một trường. Free có số lượt cố định mỗi tháng lịch.

**Hồ sơ đầy đủ** (code: `ItemHealth`):
Một Đồ có đủ bảo hành, Hóa đơn và ảnh. Serial không tính.

## Sao lưu

**Bản sao lưu** (code: tệp `.swbackup`):
Một tệp mã hóa bằng mật khẩu, chứa dữ liệu của app tại một thời điểm. Khôi phục được trên máy khác.
_Tránh_: backup (trừ tên tệp), "phiên bản" khi nói về một tệp

**Sao lưu tự động** (code: `AutoBackup`):
Việc app tự ghi Bản sao lưu vào Thư mục sao lưu theo tần suất người dùng chọn, chỉ khi dữ liệu có thay đổi. Dành cho gói Pro.
_Tránh_: "sao lưu đám mây", "đồng bộ" (app không tải gì lên)

**Thư mục sao lưu** (code: `BackupFolder`):
Thư mục người dùng chọn một lần để Sao lưu tự động ghi vào. Có thể nằm trên máy, trên thẻ nhớ hoặc do app khác quản lý. Bản sao lưu nằm trên chính máy không được tính là đã sao lưu khi nhắc.

**Mã bản cài** (code: `installTag`):
Bốn ký tự ngẫu nhiên trong tên các Bản sao lưu tự động của một lần cài app. App chỉ xóa bản mang mã của chính nó.

## Nhắc nhở

**Nhắc hạn** (code: `Reminder`):
Một mốc hẹn được lưu trong ứng dụng, gắn với một ngày, có thể xong, hoãn hoặc bỏ qua.
_Tránh_: reminder, thông báo nhắc nhở

**Nhắc hạn bảo hành** (code: `WARRANTY_AUTO`):
Nhắc hạn ứng dụng tự sinh theo các mốc trước Hạn bảo vệ. Mỗi Đồ có tối đa một Nhắc hạn bảo hành đang mở.

**Nhắc hạn đổi trả** (code: `RETURN_AUTO`):
Nhắc hạn ứng dụng tự sinh 3 ngày, 1 ngày trước và đúng ngày cuối của Hạn đổi trả. Không hoãn được.

**Đã xong** (code: `DONE`):
Người dùng xác nhận đã xử lý một Nhắc hạn. Chỉ đóng Nhắc hạn đó, không ảnh hưởng mốc khác.

**Kiểm tra trước khi hết bảo hành** (code: `checkup`):
Danh sách ngắn để người dùng tự xem Đồ còn tốt không khi vẫn còn trong Hạn bảo vệ. Không phải bảo dưỡng, không lưu kết quả.
_Tránh_: "kiểm tra máy" (không hợp với nội thất, trang sức)

**Sự kiện dịch vụ** (code: `service_event`):
Một việc xảy ra với Đồ sau khi mua và được ghi lại: Yêu cầu bảo hành, Lần sửa hoặc Lần bảo dưỡng.
_Tránh_: "lịch sử" (đó là danh sách các Sự kiện dịch vụ, không phải một sự kiện)

**Yêu cầu bảo hành** (code: `claim`, loại `CLAIM`):
Một Sự kiện dịch vụ ghi lại việc người dùng yêu cầu hãng hoặc nơi bán xử lý một lỗi: mô tả, ảnh lỗi, ngày gửi, mã phiếu, trạng thái (Chưa gửi, Đã gửi, Đã xong, Bị từ chối). Mỗi Đồ có tối đa một Yêu cầu bảo hành đang mở (Chưa gửi hoặc Đã gửi). Trên giao diện, lối vào là "Đồ hỏng?".
_Tránh_: "khiếu nại", "ticket" (mã của hãng gọi là mã phiếu)

**Hồ sơ yêu cầu bảo hành** (code: `ClaimPack`):
File PDF của một Yêu cầu bảo hành, gồm thông tin Đồ với serial đầy đủ, bảo hành, mô tả lỗi, Ảnh lỗi, Hóa đơn và Phiếu bảo hành. Dành cho gói Pro. Khác Báo cáo bảo hiểm, vốn liệt kê nhiều Đồ và có giá.
_Tránh_: "báo cáo" (đó là PDF bảo hiểm)

**Ảnh lỗi** (code: `FAULT_PHOTO`):
Ảnh chụp chỗ hỏng, thuộc về một Yêu cầu bảo hành. Không nằm trong file của Đồ, không làm ảnh đại diện, không tính vào giới hạn file của gói Free.

**Lần sửa** (code: `Repair`, loại `REPAIR`):
Một Sự kiện dịch vụ ghi lại một lần Đồ được sửa: ngày sửa, việc đã làm, và tùy chọn nơi sửa, chi phí, Bảo hành sửa chữa, Hóa đơn sửa. Một Đồ có bao nhiêu Lần sửa cũng được. Không liên kết với Yêu cầu bảo hành.
_Tránh_: "sửa chữa" như một danh từ đếm được, "phiếu sửa"

**Bảo hành sửa chữa** (code: `repair_warranty_end`):
Ngày cuối cùng một Lần sửa còn được nơi sửa bảo hành. Thuộc về Lần sửa đó, không phải Lớp bảo vệ: không tính vào Hạn bảo vệ và không đổi trạng thái của Đồ.
_Tránh_: "bảo hành" không kèm chữ "sửa" (đó là bảo hành chính của Đồ)

**Hóa đơn sửa** (code: `SERVICE_BILL`):
File chứng từ của một Lần sửa. Không nằm trong file của Đồ, không tính vào giới hạn file của gói Free; gói Free giữ một file mỗi Lần sửa, gói Pro năm.
_Tránh_: "Hóa đơn" không kèm chữ "sửa" (đó là hóa đơn mua Đồ, `RECEIPT`)

**Kế hoạch bảo dưỡng** (code: reminder `MAINTENANCE` đang `OPEN`):
Một việc chăm sóc Đồ lặp lại sau một số ngày, ví dụ vệ sinh lưới lọc. Là một Nhắc hạn do người dùng tạo, từ gợi ý hoặc tự đặt. Một Đồ có nhiều Kế hoạch bảo dưỡng.
_Tránh_: "bảo trì"; "lịch bảo dưỡng" (dễ lẫn với các lần đã làm)

**Lần bảo dưỡng** (code: `MaintenanceRecord`, loại `MAINTENANCE`):
Một Sự kiện dịch vụ ghi lại một lần đã làm xong một Kế hoạch bảo dưỡng, tạo ra khi bấm Xong. Có thể thêm chi phí, nơi làm, ghi chú.
_Tránh_: "Lần sửa" (đó là khi Đồ hỏng)

**Lịch sử dịch vụ**:
Trang liệt kê các Lần sửa, các Lần bảo dưỡng và các Yêu cầu bảo hành đã đóng của một Đồ, mới nhất trước. Yêu cầu đang mở không nằm ở đây mà ở "Đồ hỏng?".

**Nhắc bảo hành sửa** (code: `REPAIR_WARRANTY`):
Nhắc hạn ứng dụng tự sinh 7 ngày trước và đúng ngày cuối của Bảo hành sửa chữa. Không hoãn được. Dành cho gói Pro.

**Tự đóng** (code: `DISMISSED`):
Nhắc hạn bị ứng dụng đóng vì mốc sau đã đến hoặc Hạn bảo vệ (với Nhắc hạn đổi trả: Hạn đổi trả; với Nhắc bảo hành sửa: Bảo hành sửa chữa) đã qua. Không phải Đã xong.

**Hoãn** (code: `snoozed_until`):
Dời một Nhắc hạn sang ngày sau, không bao giờ quá Hạn bảo vệ.

**Thông báo** (code: notification):
Thứ hệ điều hành hiện ra cho người dùng khi một Nhắc hạn đến lúc. Một Nhắc hạn có thể không sinh Thông báo nào.
_Tránh_: dùng "thông báo" để chỉ Nhắc hạn

**Bản tin tháng** (code: `digest`):
Thông báo tổng hợp gửi ngày 1 hằng tháng, chỉ có số. Không gắn với một Nhắc hạn nào.
