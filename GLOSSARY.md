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

**Thành viên gia đình** (code: `HouseholdMember`):
Một người trong nhà, chỉ lưu trên máy, không phải tài khoản.
_Tránh_: người dùng, user

**Người phụ trách** (code: `responsibleMemberId`):
Thành viên gia đình được gán cho một Đồ. Mỗi Đồ có tối đa một Người phụ trách.
_Tránh_: chủ sở hữu, owner

## Bảo hành

**Hạn bảo hành** (code: `warrantyEnd`):
Ngày cuối cùng Đồ còn được bảo hành; Đồ vẫn được bảo hành trong chính ngày đó. Mỗi Đồ có tối đa một Hạn bảo hành; gia hạn nghĩa là đổi Hạn bảo hành.
_Tránh_: ngày hết hạn (khi nói về dữ liệu), expiry

**Trạng thái bảo hành** (code: `WarrantyStatus`):
Tình trạng bảo hành của một Đồ tại một ngày: Còn bảo hành, Sắp hết, Đã hết, hoặc Chưa có thông tin.

## Gói dịch vụ

**Giới hạn Free**:
Số Đồ tối đa người dùng Free được thêm mới. Đồ đã xóa không tính. Vượt giới hạn (do hạ cấp hoặc khôi phục) chỉ chặn thêm Đồ mới, không khóa Đồ nào.

**Lượt quét hóa đơn** (code: `ocr_free_uses`):
Một lần quét hóa đơn điền được ít nhất một trường. Free có số lượt cố định mỗi tháng lịch.

## Nhắc nhở

**Nhắc hạn** (code: `Reminder`):
Một mốc hẹn được lưu trong ứng dụng, gắn với một ngày, có thể xong, hoãn hoặc bỏ qua.
_Tránh_: reminder, thông báo nhắc nhở

**Nhắc hạn bảo hành** (code: `WARRANTY_AUTO`):
Nhắc hạn ứng dụng tự sinh theo các mốc trước Hạn bảo hành. Mỗi Đồ có tối đa một Nhắc hạn bảo hành đang mở.

**Đã xong** (code: `DONE`):
Người dùng xác nhận đã xử lý một Nhắc hạn. Chỉ đóng Nhắc hạn đó, không ảnh hưởng mốc khác.

**Tự đóng** (code: `DISMISSED`):
Nhắc hạn bị ứng dụng đóng vì mốc sau đã đến hoặc Hạn bảo hành đã qua. Không phải Đã xong.

**Hoãn** (code: `snoozed_until`):
Dời một Nhắc hạn sang ngày sau, không bao giờ quá Hạn bảo hành.

**Thông báo** (code: notification):
Thứ hệ điều hành hiện ra cho người dùng khi một Nhắc hạn đến lúc. Một Nhắc hạn có thể không sinh Thông báo nào.
_Tránh_: dùng "thông báo" để chỉ Nhắc hạn
