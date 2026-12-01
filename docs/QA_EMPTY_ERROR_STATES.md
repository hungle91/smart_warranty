# Rà soát empty / error state

Theo `UI_UX_DESIGN.md` §8.13. Đầu vào cho checklist QA ở lát 8. Cột "Kiểm tra" là thao tác thủ công để tái hiện.

Trạng thái: **Có** = đã có nội dung và hành động riêng; **Đã bổ sung** = thêm trong lát S7.5; **Chưa** = còn thiếu, ghi chú lý do.

| Màn | Empty | Error | Kiểm tra |
|---|---|---|---|
| Trang chủ | Có: "Bắt đầu với món đồ đắt nhất" + [Quét hóa đơn]/Nhập tay; lọc không ra: "Không tìm thấy" + [Xóa bộ lọc] | Đã bổ sung: `ErrorState` + [Thử lại]; mất DEK khi DB còn: "Mất khóa mã hóa" + [Đặt lại khóa], sau đó banner gợi ý khôi phục; DB mở lỗi: "Không mở được dữ liệu" + [Khởi động lại ứng dụng], sao lưu/khôi phục/nhập CSV bị khóa | Không tái hiện được trên máy (xóa dữ liệu app thì Keystore cũng mất); kiểm tra bằng widget test với `dataUnreadableProvider` và `openFailureProvider` (`test/widget_test.dart`, `test/features/settings/settings_page_test.dart`) |
| Chi tiết đồ | n/a | Đã bổ sung: `ErrorState` + [Thử lại]; không tìm thấy đồ: `DeadEndState` + [Quay lại] (về Trang chủ khi không còn trang trước, như lúc mở từ thông báo) | Mở `/item/<id lạ>`; widget test `test/features/error_recovery_test.dart` |
| Form đồ | n/a | Đã bổ sung (#108): lỗi chung `ErrorState` + [Thử lại]; không tìm thấy hoặc không giải mã được: `DeadEndState` + [Quay lại] | Mở `/item/<id lạ>/edit`; `test/features/error_recovery_test.dart` |
| Nhắc hạn | Có: "Không có gì cần nhắc" | Đã bổ sung (#108): `ErrorState` + [Thử lại] | Xóa hết đồ |
| Báo cáo | Có: dùng EmptyState chung + [Thêm đồ] | Đã bổ sung: `ErrorState` + [Thử lại] (trước đó trang trắng) | Không có đồ; mô phỏng lỗi stream |
| Danh mục & phòng | n/a (luôn có mục hệ thống) | Đã bổ sung: `ErrorState` + [Thử lại] | — |
| Đồ đã xóa | Có | Đã bổ sung (#108): `ErrorState` + [Thử lại] | Xóa hết rồi mở Đồ đã xóa |
| Tệp đính kèm / viewer | Có: "Chưa có ảnh hay hóa đơn" + [Thêm hóa đơn] | Có: `UnreadableFile` khi không giải mã được tệp. Đã bổ sung (#108): lỗi tải `ErrorState` + [Thử lại], tệp không còn: "Không tìm thấy tệp" + [Quay lại], trên nền tối | Sửa tệp `.enc` thủ công; `test/features/error_recovery_test.dart` |
| Chẩn đoán | Có: `diagnosticsNone` | Đã bổ sung (#108): không đọc được thì `ErrorState` + [Thử lại], không còn hiện như "Không có" | Mở bằng 7 lần chạm Phiên bản |
| Paywall | n/a | Có: không tải được gói + [Thử lại] | Tắt mạng rồi mở Premium |
| Cài đặt: Xóa toàn bộ dữ liệu | n/a | Đã bổ sung: báo lỗi + [Thử lại], không khởi động lại khi DB hoặc khóa chưa xóa được | Widget test `settings_page_test.dart` |
| Xuất báo cáo PDF: xem trước | Có: `reportPreviewEmpty` | Đã bổ sung (#108): `reportPreviewFailed` + [Thử lại] | `test/features/reports/report_export_page_test.dart` |
| Cài đặt: Gửi phản hồi | n/a | Đã bổ sung: không có ứng dụng email thì sao chép địa chỉ và hiện snackbar | Máy không cài email |
