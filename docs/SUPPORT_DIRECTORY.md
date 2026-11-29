# Danh bạ Hỗ trợ hãng: dữ liệu, ký và xoay khóa

Thiết kế: `SYSTEM_DESIGN.md` §6.10, ADR-07. Code: `lib/features/support_directory/`. Issue gốc: #83.

## Cách hoạt động (tóm tắt)

- Dữ liệu là file JSON tĩnh `web/IntroductionPage/support/v1/<COUNTRY>.json`, deploy cùng landing page. App tải `https://smart-warranty.xocami.com/support/v1/<COUNTRY>.json` và file chữ ký `<COUNTRY>.json.sig`.
- App chỉ tải khi người dùng mở màn "Hỗ trợ hãng" của một món đồ. Không tải ngầm.
- App kiểm chữ ký Ed25519 bằng `SUPPORT_PUBKEY` (trong `env/*.json`) trước khi dùng, và kiểm lại mỗi lần đọc cache. File sai chữ ký, sai quốc gia hoặc có `version` nhỏ hơn bản đang lưu bị bỏ qua.
- Cache 30 ngày (file trong app support dir, không vào backup/CSV). Hết hạn thì tải lại có gửi `If-None-Match`. Tải lỗi thì vẫn hiện bản cũ.
- Tính năng **ẩn** cho tới khi `env/*.json` có cả `SUPPORT_CDN_BASE` lẫn `SUPPORT_PUBKEY`.

## Định dạng file

```json
{
  "format": 1,
  "country": "VN",
  "version": 1,
  "entries": [
    {
      "brand_key": "samsung",
      "aliases": ["Samsung Electronics"],
      "support_url": "https://...",
      "phone": ["1800 ...."],
      "email": "...",
      "verified_on": "2026-11-29"
    }
  ]
}
```

| Trường | Quy tắc |
|---|---|
| `format` | Luôn là `1`. |
| `country` | Mã quốc gia 2 chữ in hoa, trùng tên file (`VN.json` thì `"VN"`). |
| `version` | Số nguyên. Lần đầu là `1`, **mỗi lần sửa file thì tăng thêm 1**. App từ chối file có `version` nhỏ hơn bản nó đang lưu (chống phát lại file cũ). |
| `brand_key` | Tên hãng. App so khớp **bằng tuyệt đối** sau khi bỏ dấu, chữ hoa và khoảng trắng thừa: "LG" không khớp "LG Electronics". |
| `aliases` | Tùy chọn. Các biến thể tên hãng người dùng hay gõ. |
| `support_url` | Bắt buộc, phải `https://`. |
| `phone` | Danh sách số; số đầu tiên là hotline chính (nút "Gọi bảo hành"). Chỉ gồm chữ số, khoảng trắng, `.`, `-`, `()` và `+` ở đầu. |
| `email` | Tùy chọn, có thể bỏ hẳn. |
| `verified_on` | Ngày bạn tự gọi thử hoặc kiểm tra trên trang chính hãng, dạng `YYYY-MM-DD`. App hiện ngày này cho người dùng, nên chỉ ghi số đã kiểm tra thật. |

App bỏ qua entry sai mà không báo; lệnh `sign` (bước 4) thì từ chối ký nếu có entry sai, nên lỗi được bắt trước khi lên server.

## Thiết lập lần đầu (làm theo thứ tự)

### Bước 1. Tạo cặp khóa Ed25519 (một lần duy nhất)

Ở thư mục gốc repo:

```powershell
dart run tool/support_signing.dart keygen
```

Lệnh in ra hai dòng:

- `SUPPORT_SIGNING_KEY`: **private key**. Lưu ngay vào password manager (Bitwarden, 1Password, ...). Không commit, không dán vào chat, issue hay GitHub Secrets. CI không cần khóa này.
- `SUPPORT_PUBKEY`: public key, không cần giữ bí mật.

Lưu xong thì xóa màn hình terminal:

```powershell
Clear-Host
```

Mất private key thì phải ra bản app mới với khóa mới (xem "Mất hoặc lộ private key" bên dưới).

### Bước 2. Điền public key

Trong `env/dev.json` và `env/prod.json`, thay `"SUPPORT_PUBKEY": ""` bằng giá trị `SUPPORT_PUBKEY` vừa tạo, giống nhau ở cả hai file. `SUPPORT_CDN_BASE` đã có sẵn (`https://smart-warranty.xocami.com`).

### Bước 3. Soạn dữ liệu

Sửa `web/IntroductionPage/support/v1/VN.json` theo mục "Định dạng file". Với mỗi hãng: tự gọi thử hotline hoặc đối chiếu trang hỗ trợ chính hãng, rồi ghi ngày kiểm tra vào `verified_on`.

### Bước 4. Ký file

Nhập private key bằng `Read-Host`, để khóa không bị lưu vào lịch sử PowerShell:

```powershell
$env:SUPPORT_SIGNING_KEY = Read-Host 'Private key'
```

```powershell
dart run tool/support_signing.dart sign web/IntroductionPage/support/v1/VN.json
```

Ký xong thì xóa khóa khỏi phiên terminal:

```powershell
Remove-Item Env:SUPPORT_SIGNING_KEY
```

Nếu có entry sai, lệnh `sign` in lỗi và không ký; sửa file rồi chạy lại. Ký xong sẽ có thêm `VN.json.sig` cạnh `VN.json`.

Kiểm tra giống như CI:

```powershell
dart run tool/support_signing.dart verify web/IntroductionPage/support/v1 env/prod.json
```

Kết quả đúng: `support directory OK`. Nếu in `SUPPORT_PUBKEY is empty ... skipped` thì bước 2 chưa làm.

### Bước 5. Commit và deploy

1. Commit `env/dev.json`, `env/prod.json`, `VN.json` và `VN.json.sig`, rồi merge vào `main`. CI chạy `verify`; file sửa mà quên ký lại sẽ làm CI đỏ.
2. Deploy landing như bình thường (publish directory là `web/IntroductionPage`), hai file sẽ nằm ở `/support/v1/`.

### Bước 6. Kiểm tra trên server

File phải trả `200`, và nên có header `ETag`:

```powershell
curl.exe -sI https://smart-warranty.xocami.com/support/v1/VN.json
```

File chữ ký phải in ra một chuỗi base64:

```powershell
curl.exe -s https://smart-warranty.xocami.com/support/v1/VN.json.sig
```

Thử ETag: thay `<etag>` bằng giá trị header `ETag` vừa thấy (giữ nguyên dấu ngoặc kép). Kết quả nên là `304`:

```powershell
curl.exe -sI -H 'If-None-Match: <etag>' https://smart-warranty.xocami.com/support/v1/VN.json
```

Host không trả ETag thì app vẫn chạy, chỉ là mỗi lần làm mới (30 ngày một lần) tải lại cả file.

### Bước 7. Thử trên máy thật

```powershell
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

Kiểm tra lần lượt:

1. Mở một món đồ có hãng nằm trong file, bấm "Hỗ trợ hãng": thẻ hãng hiện ra (nút gọi, website, email, ngày xác minh, ngày cập nhật).
2. Quay lại Chi tiết Đồ: nút "Gọi bảo hành" xuất hiện. Bấm thử để mở trình gọi điện.
3. Món đồ có hãng không nằm trong file: màn Hỗ trợ báo "Chưa có thông tin hỗ trợ cho …".
4. Bật chế độ máy bay rồi mở lại màn Hỗ trợ: vẫn hiện dữ liệu đã lưu.
5. Gỡ app, cài lại, vẫn để chế độ máy bay, mở màn Hỗ trợ: báo không tải được và có nút "Thử lại".

### Bước 8. Play Console và bản dịch

**Data safety.** Khi người dùng mở màn Hỗ trợ, app gửi mã quốc gia (trong URL) và địa chỉ IP (như mọi request web) tới `smart-warranty.xocami.com`. App không gửi đồ hay dữ liệu nào khác của người dùng. Khai form Data safety theo hướng dẫn hiện hành của Google, và câu trả lời phải khớp với Privacy policy bản 1.1 (đã mô tả đúng như trên).

**Duyệt bản dịch.** Ngoài `en` và `vi`, các bản dịch sau là dịch máy, cần người bản ngữ đọc lại:

- 15 chuỗi `support*` trong 18 file `lib/app/l10n/app_*.arb`.
- Đoạn "Brand support" và gạch đầu dòng Internet ở mục 7 trong 18 file `docs/legal/privacy-policy.*.md`.

Sửa privacy xong thì build lại landing rồi deploy lại:

```powershell
node web/IntroductionPage/tools/build.mjs
```

## Mỗi lần cập nhật dữ liệu

1. Sửa `VN.json`, **tăng `version` thêm 1**, cập nhật `verified_on` của các entry đã kiểm tra lại.
2. Ký lại (bước 4) và chạy `verify`.
3. Commit cả `.json` và `.json.sig`, deploy landing.

App đang có cache sẽ nhận bản mới khi cache quá 30 ngày và người dùng mở màn Hỗ trợ.

## Thêm quốc gia mới

Cần ra bản app mới:

1. Tạo `web/IntroductionPage/support/v1/<XX>.json` (với `"country": "<XX>"`), ký như bước 4.
2. Thêm `'<XX>'` vào `supportedSupportCountries` trong `lib/features/support_directory/domain/support_directory.dart`.
3. Thêm chuỗi `supportCountry<XX>` (tên nước) vào 20 file ARB và thêm nhánh tương ứng trong `countryName` (`lib/features/support_directory/presentation/support_page.dart`).
4. Ra bản app mới. Bản cũ không thấy quốc gia mới.

## Mất hoặc lộ private key

1. Tạo cặp khóa mới, ký lại các file vào thư mục mới `support/v2/`.
2. Đổi đường dẫn `v1` thành `v2` trong `HttpSupportFetcher` và đặt `SUPPORT_PUBKEY` mới trong `env/*.json`, ra bản app mới.
3. Mất key: giữ `support/v1/` nguyên trạng. App cũ không nhận được bản cập nhật nào nữa và dùng cache đã có; xấu nhất là dữ liệu cũ.
4. Lộ key: xóa `support/v1/`. App cũ vẫn tin key cũ cho tới khi người dùng cập nhật app, nên ai chiếm được server hoặc mạng có thể đưa file giả cho chúng. Hãy khuyến khích người dùng cập nhật app sớm.
