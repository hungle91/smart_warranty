# Spec: Màn Thêm đồ chia bước

Trạng thái: đã triển khai (2026-12-03).

## 1. Vấn đề và mục tiêu

Form Thêm đồ hiện xếp mọi nhóm thông tin trên một trang cuộn, gây rối. Mục tiêu: mỗi lúc chỉ hiện một nhóm, mà đường tối thiểu (tên, bảo hành, Lưu) vẫn dưới 30 giây (G1). Khi "gọn" và "nhanh" xung đột trong giới hạn đó, ưu tiên gọn.

## 2. Quick Add

- Giữ bố cục 3 khối. Khối trên: "Quét hóa đơn". Hàng dưới: "Chọn ảnh/PDF có sẵn" (thế chỗ "Quét mã") và "Nhập tay".
- Bỏ link chữ "Chọn ảnh/PDF có sẵn" ở dưới.
- Nhãn trong ô nửa chiều rộng được xuống dòng, không cắt giữa từ. Chữ lớn thì hai ô xếp dọc.
- Đã chọn "Nhập tay" thì muốn quét hóa đơn phải đóng form và mở lại Quick Add (đánh đổi đã chấp nhận).

## 3. Màn Thêm: wizard 3 bước

| Bước | Nội dung, theo thứ tự |
|---|---|
| 1. Cơ bản | ảnh/tệp, tên (bắt buộc), danh mục, phòng, giá, nơi bán, số hóa đơn |
| 2. Bảo hành | ngày mua, thời hạn bảo hành, nhắc nhở |
| 3. Chi tiết sản phẩm | nút Quét mã, hãng, model, serial, mã vạch, ghi chú |

Không có bước "Xem lại". Trong mỗi bước, các trường hiện hết, không còn section thu gọn.

### 3.1. Điều hướng

- Đầu trang: thanh bước kiểu màn Sao lưu ("‹n› / 3 · ‹tên bước›"). Chạm vào đoạn nào thì nhảy tới bước đó. Mỗi đoạn có vùng chạm tối thiểu 48 dp và nhãn TalkBack.
- Bước 1: nút ✕. Back hoặc ✕ đóng form, có thay đổi thì hỏi "Bỏ thay đổi?".
- Bước 2 và 3: mũi tên back; back hệ thống và mũi tên lùi một bước, giữ nguyên dữ liệu.
- Đáy trang: bước 1 và 2 có "Tiếp" (chính) và "Lưu" (phụ). Bước 3 chỉ có "Lưu".
- "Tiếp" không chặn khi có lỗi. Chỉ "Lưu" bắt buộc dữ liệu hợp lệ.

### 3.2. Lưu khi chưa có bảo hành

Bấm "Lưu" ở màn Thêm, dữ liệu hợp lệ mà chưa có thời hạn bảo hành: hỏi một lần "Chưa có thời hạn bảo hành", với [Thêm bảo hành] (sang bước 2) và [Vẫn lưu]. Đóng hộp thoại thì không lưu. Màn Sửa và màn "Xem lại kết quả" không hỏi. Chỉ tên là bắt buộc.

### 3.3. Lỗi

- Vẫn validate khi rời trường.
- Bấm "Lưu" mà có lỗi: chuyển tới bước chứa trường lỗi đầu tiên, cuộn tới trường đó, đọc lỗi cho TalkBack.
- Bảo hành "Số tháng" thiếu ngày mua: cả hai cùng ở bước 2.

## 4. Quét hóa đơn và ảnh có sẵn

- Màn "Xem lại kết quả" giữ nguyên, gồm cả nút "Lưu".
- "Thêm chi tiết" (và "Nhập tay" khi không đọc được) mở wizard ở bước 1 với dữ liệu đã điền.

## 5. Quét mã trong form

- Nút "Quét mã" ở đầu nhóm sản phẩm. Mở màn quét hiện có (gồm "Nhập mã thủ công"), quét xong quay lại form.
- Mã được ghi đè vào `barcode`.
- Mã giống serial thì hỏi "Dùng làm số serial?". `serial` chỉ đổi khi người dùng đồng ý.
- Mã trùng đồ khác: sheet "Bạn đã lưu ‹tên›" với [Mở đồ đã có] (lưu bản nháp trước khi rời) và [Vẫn dùng mã này].
- Không còn lối quét mã từ ngoài form để tìm đồ đã lưu (đánh đổi đã chấp nhận).

## 6. Màn Sửa

- Giữ một trang cuộn, không chia bước.
- Dùng chung ba nhóm trường với wizard, cùng thứ tự. Giá, nơi bán, số hóa đơn thuộc nhóm đầu, ghi chú sang cuối nhóm sản phẩm.
- Có nút "Quét mã". Mã trùng với chính đồ đang sửa không tính là trùng.

## 7. Không đổi

- Data model, quy tắc validate, bản nháp, giới hạn Free (chặn ngay khi mở form), mồi quyền thông báo sau khi lưu.

## 8. Giả định cần xác nhận khi triển khai

Các điểm này chưa được hỏi trong lúc chốt thiết kế:

- Khôi phục bản nháp thì mở ở bước 1.
- Màn Sửa giữ section "Chi tiết sản phẩm" thu gọn được như hiện nay.

## 9. Phạm vi mã

- `lib/features/items/presentation/item_form_page.dart`: tách ba nhóm trường, thêm chế độ wizard.
- `lib/features/backup/presentation/backup_widgets.dart`: `StepProgress` chuyển sang `lib/core/widgets/` và nhận thêm callback chạm.
- `lib/features/scan/presentation/quick_add_sheet.dart`: bố cục mới.
- `lib/features/scan/presentation/code_flow.dart`, `code_scan_page.dart`: trả mã về form thay vì mở form mới.
- ARB của 20 ngôn ngữ cho chuỗi mới; widget test và golden liên quan.
