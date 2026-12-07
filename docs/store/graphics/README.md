# Dựng ảnh Cửa hàng Play

Một lệnh dựng ảnh đầu trang (1024 × 500) và 8 ảnh quảng bá (1080 × 1920) cho mỗi locale. Cần Node và Microsoft Edge (đường dẫn khác thì đặt biến `EDGE`).

```powershell
node docs/store/graphics/render.mjs
```

```powershell
node docs/store/graphics/render.mjs vi ar
```

Ảnh xuất ra `docs/store/graphics/out/<locale>/` (không commit).

Chỉnh bố cục thì dùng trang xem trước, không cần render: lệnh dưới ghi ra `out/preview.html`. Mở file đó, sửa `template.html`, rồi tải lại trang. Sửa `strings.json` thì chạy lại lệnh.

```powershell
node docs/store/graphics/render.mjs --preview en-US de ar
```

Vị trí điện thoại, đạo cụ và hiệu ứng của từng ảnh nằm ở `SLIDES` trong `template.html`. Riêng điện thoại của ảnh đầu trang được đặt bằng CSS `.feature .phone`.

- **UI đổi:** chép screenshot mới đè lên `docs/store/screens/<locale>/`, rồi chạy lại.
- **Sửa chữ:** `strings.json`. Mỗi ảnh là `[headline, subhead]`, ảnh 3 thêm chữ của thẻ thông báo. Đặt từ cần nhấn trong headline giữa hai dấu `*`. Kiểu nhấn (`marker`, `swoosh`, `pop`) chọn ở `template.html`.
- **Thêm ngôn ngữ:** thêm một khóa trong `strings.json`, trùng tên thư mục trong `screens/`.
- **Đạo cụ 3D:** PNG nền trong suốt, không chữ, để trong `props/`, rồi khai báo ở `SLIDES` trong `template.html`.
- **Đổi thứ tự ảnh:** cũng ở `SLIDES`.

Bản dịch ngoài `en-US` và `vi` cần người bản ngữ rà soát.
