# Rà TalkBack thủ công (S7.6)

> **Trạng thái: hoãn.** Chưa rà TalkBack trên máy thật. Sẽ làm khi hỗ trợ TalkBack được đầu tư sâu hơn (trước khi phát hành rộng hoặc khi có người dùng cần).
> Đã có sẵn: test Semantics của `ItemCard`, test guideline a11y (tap target, nhãn, contrast) trên 6 màn, test contrast token. Phần còn thiếu là rà thủ công J1, J3 bên dưới và các việc đã biết:
> - Chỉ màn khóa và Cài đặt có `header`/`namesRoute`; các màn khác dựa vào `AppBar`, chưa kiểm focus tiêu đề sau khi đổi màn.
> - Chưa test trạng thái selected/expanded ngoài các chip và hàng lọc ở Home.
> - Chưa rà toàn bộ icon trang trí cạnh chữ bằng `ExcludeSemantics`.
> - Design gallery dùng chuỗi cứng, chưa vào ARB.
> - Tiêu chí TalkBack của issue #52 giữ chưa tick cho tới khi bảng dưới được điền.

Chạy trên máy Android thật, bản `dev`, TalkBack bật. Ngôn ngữ app: Tiếng Việt, rồi lặp lại bằng English nếu có thời gian.
Mỗi bước ghi **Đạt / Lỗi** và ghi chú lỗi nếu có. Lát 8 sẽ nhập file này vào checklist QA chung.

Thiết bị: ________ · Android: ____ · Bản app: ____ · Ngày: ____ · Người rà: ____

## J1 – Thêm đồ bằng hóa đơn (`UI_UX_DESIGN.md` §13.1)

| # | Bước | Kỳ vọng TalkBack | Kết quả | Ghi chú |
|---|---|---|---|---|
| 1 | Mở Trang chủ, vuốt tới nút Thêm (FAB) | Đọc nhãn nút "Thêm", báo là nút | | |
| 2 | Kích hoạt FAB | Bottom sheet Quick Add mở, focus vào tiêu đề hoặc mục đầu tiên | | |
| 3 | Chọn "Quét hóa đơn" | Đọc tên mục và mô tả phụ | | |
| 4 | Màn mồi quyền camera (nếu hiện) | Đọc tiêu đề màn, nút "Cho phép" và "Chọn ảnh" có nhãn | | |
| 5 | Chụp hoặc chọn ảnh hóa đơn | Màn "Kiểm tra thông tin": tiêu đề được đọc; trạng thái "Đang đọc…" được thông báo, không cướp focus | | |
| 6 | Kết quả OCR hiện | Có thông báo kết quả; các field đã điền đọc đúng nhãn + giá trị | | |
| 7 | Sửa một field, cố ý để trống Tên rồi bấm Lưu | Focus chuyển tới field lỗi đầu tiên, lỗi được đọc kèm cách sửa | | |
| 8 | Nhập Tên, bấm Lưu | Về Trang chủ; thẻ Đồ mới được đọc "‹tên›, ‹phòng›, ‹trạng thái›, ‹thời gian còn lại›, nút" | | |
| 9 | Icon trang trí cạnh chữ | Không bị đọc riêng (không có "unlabeled") | | |

## J3 – Từ thông báo tới chia sẻ hóa đơn (`UI_UX_DESIGN.md` §13.2)

| # | Bước | Kỳ vọng TalkBack | Kết quả | Ghi chú |
|---|---|---|---|---|
| 1 | Nhận thông báo "Còn 7 ngày", mở bằng TalkBack | Đọc tiêu đề + nội dung + các nút hành động (Xem, Hoãn 7 ngày) | | |
| 2 | Chọn "Xem" | Mở Chi tiết Đồ; tiêu đề màn được đọc đầu tiên | | |
| 3 | Duyệt Chi tiết | Thứ tự focus theo thứ tự thị giác; WarrantyMeter đọc số ngày + ngày hết hạn | | |
| 4 | Mở hóa đơn trong danh sách đính kèm | Thumbnail đọc loại tệp ("Hóa đơn"); trình xem mở với tiêu đề | | |
| 5 | Chọn Chia sẻ | Nút "Chia sẻ" có nhãn; hộp chia sẻ hệ thống mở | | |
| 6 | Quay lại | Focus trở về nút đã bấm hoặc tiêu đề màn trước | | |
| 7 | Hoãn từ thông báo | Toast hệ thống được đọc | | |

## Lỗi tìm thấy

| # | Màn | Mô tả | Mức độ | Issue |
|---|---|---|---|---|
| | | | | |
