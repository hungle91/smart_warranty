# Danh bạ Hỗ trợ hãng: dữ liệu, ký và xoay khóa

Thiết kế: `SYSTEM_DESIGN.md` §6.10, ADR-07. Code: `lib/features/support_directory/`.

## File

- Nguồn: `web/IntroductionPage/support/v1/<COUNTRY>.json`, deploy cùng landing page, app tải `https://smart-warranty.xocami.com/support/v1/<COUNTRY>.json` và `<COUNTRY>.json.sig`.
- Định dạng:

```json
{
  "format": 1,
  "country": "VN",
  "version": 2,
  "entries": [
    {
      "brand_key": "lg",
      "aliases": ["LG Electronics"],
      "support_url": "https://www.lg.com/vn/support",
      "phone": ["1800 1503"],
      "email": "contact@example.com",
      "verified_on": "2026-11-01"
    }
  ]
}
```

- `version` phải tăng mỗi lần sửa: app từ chối file có `version` nhỏ hơn bản đang lưu.
- `support_url` phải `https`. `phone`: chữ số, khoảng trắng, `.`, `-`, có thể `+` đầu. `email` tùy chọn. `verified_on` là ngày đã gọi/kiểm tra thật.
- App khớp brand **bằng tuyệt đối** sau khi bỏ dấu và chữ hoa. Biến thể tên hãng thì thêm vào `aliases`.
- Thêm quốc gia: thêm file, thêm mã vào `supportedSupportCountries` và tên nước vào ARB (`supportCountry<XX>`), ra bản app mới.

## Cặp khóa (một lần)

```powershell
dart run tool/support_signing.dart keygen
```

- `SUPPORT_SIGNING_KEY`: private seed. Giữ trong password manager, **không** commit, không đưa lên CI.
- `SUPPORT_PUBKEY`: điền vào `env/dev.json` và `env/prod.json`. Khi `SUPPORT_PUBKEY` rỗng, tính năng ẩn trong app và CI bỏ qua bước kiểm chữ ký.

## Mỗi lần sửa dữ liệu

```powershell
$env:SUPPORT_SIGNING_KEY = '<seed>'
dart run tool/support_signing.dart sign web/IntroductionPage/support/v1/VN.json
```

Lệnh từ chối ký nếu có entry không hợp lệ. Commit cả `.json` và `.json.sig`; CI chạy `verify` để bắt file sửa mà quên ký lại.

## Mất hoặc lộ private key

1. Tạo cặp khóa mới, ký lại các file vào thư mục mới `support/v2/`.
2. Đổi đường dẫn `v1` thành `v2` trong `HttpSupportFetcher` và `SUPPORT_PUBKEY` mới trong `env/*.json`, ra bản app mới.
3. Giữ `support/v1/` nguyên trạng (lộ key: xóa đi). App cũ chỉ dùng cache đã có; xấu nhất là dữ liệu cũ, không phải dữ liệu giả từ key mới.
