# Danh bạ Hỗ trợ hãng: dữ liệu, ký và xoay khóa

Thiết kế: `SYSTEM_DESIGN.md` §6.10, ADR-07. Code: `lib/features/support_directory/`. Issue gốc: #83.

## Cách hoạt động (tóm tắt)

- Dữ liệu là file JSON tĩnh `web/IntroductionPage/support/v1/<COUNTRY>.json`, deploy cùng landing page. App tải `https://smart-warranty.xocami.com/support/v1/<COUNTRY>.json` và file chữ ký `<COUNTRY>.json.sig`.
- App chỉ tải khi người dùng mở màn "Hỗ trợ hãng" của một món đồ. Không tải ngầm.
- App kiểm chữ ký Ed25519 bằng `SUPPORT_PUBKEY` (trong `env/*.json`) trước khi dùng, và kiểm lại mỗi lần đọc cache. File sai chữ ký, sai quốc gia hoặc có `version` nhỏ hơn bản đang lưu bị bỏ qua.
- Cache 30 ngày (file trong app support dir, không vào backup/CSV). Hết hạn thì tải lại có gửi `If-None-Match`. Tải lỗi thì vẫn hiện bản cũ.
- Tính năng **ẩn** cho tới khi `env/*.json` có cả `SUPPORT_CDN_BASE` lẫn `SUPPORT_PUBKEY`.
- Quốc gia: người dùng tự chọn trong màn Hỗ trợ (setting `support_country`), nếu chưa chọn thì lấy region của locale hệ thống điện thoại (`de_DE` ra `DE`; GPS hay SIM không được dùng). Picker liệt kê mọi nước ISO trong `lib/features/support_directory/domain/countries.dart`. Nước chưa có file thì server trả 404 và app báo "Chưa có danh bạ cho quốc gia này". **Thêm nước chỉ cần thêm file, không cần ra bản app mới.**

## Thị trường

Thị trường chính là Mỹ và châu Âu. Thứ tự đề xuất:

1. Ra mắt: **US, GB, DE** (và VN).
2. Tiếp theo: **FR, IT, ES, NL**.
3. Sau đó: theo số người dùng từng nước trong Play Console.

Mỗi nước nên có khoảng 30–50 hãng gia dụng phổ biến ở nước đó, ví dụ:

- Mỹ: Whirlpool, GE Appliances, Samsung, LG, Apple, Dyson, KitchenAid, Frigidaire, Maytag.
- Châu Âu: Bosch, Siemens, Miele, Philips, Electrolux, AEG, De'Longhi, Samsung, LG, Dyson.

Một số sai còn tệ hơn không có số: chỉ thêm nước khi kiểm chứng được và giữ được việc kiểm tra lại hằng năm.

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
      "warranty_check_url": "https://...",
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
| `phone` | Danh sách số; số đầu tiên là hotline chính (nút "Gọi bảo hành"). Chỉ gồm chữ số, khoảng trắng, `.`, `-`, `()` và `+` ở đầu. Số chữ kiểu Mỹ (`1-800-SAMSUNG`) phải đổi sang chữ số (`1-800-726-7864`). |
| `email` | Tùy chọn, có thể bỏ hẳn. |
| `warranty_check_url` | Tùy chọn, phải `https://`. Trang **của chính hãng** cho gõ serial (hoặc IMEI) để xem tình trạng bảo hành **mà không cần đăng nhập**. Trang chỉ giải thích điều khoản, trang đăng ký sản phẩm, hay trang bắt đăng nhập thì không ghi. App hiện dòng "Tra cứu bảo hành trên web hãng" ở trang "Đồ hỏng?", chép sẵn serial rồi mở trang này. Bản app cũ bỏ qua trường này. |
| `verified_on` | Ngày đã kiểm tra, dạng `YYYY-MM-DD`: gọi thử (VN), hoặc đối chiếu trên **trang hỗ trợ chính hãng của đúng nước đó** (US, châu Âu). App hiện ngày này cho người dùng, nên chỉ ghi số đã kiểm tra thật. |

Hãng chỉ có trang hỗ trợ chung cho cả EU thì vẫn thêm entry vào file của từng nước, dùng chung `support_url`.

App bỏ qua entry sai mà không báo; lệnh `sign` (bước 4) thì từ chối ký nếu có entry sai, nên lỗi được bắt trước khi lên server. Riêng `warranty_check_url` sai thì app vẫn giữ entry và chỉ bỏ liên kết; `sign` vẫn từ chối.

**Không đưa lên server file chưa có entry nào.** Thư mục `support/v1/` được deploy nguyên vẹn. File rỗng mà đã ký thì người dùng nước đó thấy "Chưa có thông tin hỗ trợ cho <hãng>" với mọi hãng. File rỗng chưa ký thì app báo lỗi tải. Không có file thì app báo đúng "Chưa có danh bạ cho quốc gia này". Vì vậy chỉ tạo file khi đã có dữ liệu; lệnh `sign` từ chối file rỗng.

### Liên kết tra cứu bảo hành đã có (kiểm ngày 2026-12-24)

| Nước | Hãng | Ghi chú |
|---|---|---|
| US, GB, DE, VN | Apple | `checkcoverage.apple.com/?locale=<locale>`. Địa chỉ trần chỉ là trang chọn nước. |
| VN | Samsung | Trên `samsung.com/vn`. |
| VN | LG | `sw.lgvn.com.vn`: tên miền riêng của LG Việt Nam, trang bảo hành trên `lg.com/vn` dẫn tới. |
| VN | Toshiba | Trên `toshiba-lifestyle.com/vn`. |
| VN | Daikin | `18006777.com.vn`: cổng eWarranty, trang Dịch vụ trên `daikin.com.vn` dẫn tới. |
| VN | Sharp | `e-warranty.sharp.vn/tracuubaohanh`, `vn.sharp` dẫn tới cổng này. |

Chưa ghi, cần xem lại khi cập nhật:

- **Panasonic VN** có trang tra cứu (`csx.panasonic.com/customer/s/check-warranty-status?language=vi`), nhưng một máy khách kiểm chứng chỉ nghiêm đã báo thiếu chứng chỉ trung gian. Thử trên điện thoại Android thật trước khi thêm.
- **Electrolux VN, Xiaomi VN**: không thấy công cụ tra cứu công khai.
- **US, GB, DE ngoài Apple** (Samsung, LG, Whirlpool, GE, Dyson, KitchenAid, Maytag, Frigidaire, Bosch, Siemens, Hotpoint, Beko, Miele, AEG): chỉ thấy trang điều khoản, đăng ký sản phẩm hoặc trang cần đăng nhập. Một số trang chính hãng không mở được lúc kiểm (Dyson, Bosch US, Frigidaire), nên đây là "chưa tìm thấy", không phải "chắc chắn không có".

Hãng nằm trên tên miền khác tên miền chính (LG VN, Daikin VN) chỉ được ghi khi trang chính hãng của nước đó dẫn tới nó.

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

Với mỗi nước ra mắt, tạo `web/IntroductionPage/support/v1/<XX>.json` (`US.json`, `GB.json`, `DE.json`, `VN.json`) theo mục "Định dạng file", với `"country": "<XX>"` trùng tên file. Với mỗi hãng: gọi thử hotline (VN) hoặc đối chiếu trang hỗ trợ chính hãng của đúng nước đó, rồi ghi ngày kiểm tra vào `verified_on`.

### Bước 4. Ký file

Nhập private key bằng `Read-Host`, để khóa không bị lưu vào lịch sử PowerShell:

```powershell
$env:SUPPORT_SIGNING_KEY = Read-Host 'Private key'
```

Ký từng file (lặp lại lệnh cho `GB.json`, `DE.json`, `VN.json`):

```powershell
dart run tool/support_signing.dart sign web/IntroductionPage/support/v1/US.json
```

Ký xong thì xóa khóa khỏi phiên terminal:

```powershell
Remove-Item Env:SUPPORT_SIGNING_KEY
```

Nếu có entry sai, file rỗng, hoặc tên file không phải mã quốc gia hợp lệ, lệnh `sign` in lỗi và không ký; sửa file rồi chạy lại. Ký xong mỗi file `<XX>.json` có thêm `<XX>.json.sig` bên cạnh.

Kiểm tra giống như CI:

```powershell
dart run tool/support_signing.dart verify web/IntroductionPage/support/v1 env/prod.json
```

Kết quả đúng: `support directory OK`. Nếu in `SUPPORT_PUBKEY is empty ... skipped` thì bước 2 chưa làm.

### Bước 5. Commit và deploy

1. Commit `env/dev.json`, `env/prod.json` và mọi cặp `<XX>.json` + `<XX>.json.sig`, rồi merge vào `main`. CI chạy `verify`; file sửa mà quên ký lại sẽ làm CI đỏ.
2. Deploy landing như bình thường (publish directory là `web/IntroductionPage`), các file sẽ nằm ở `/support/v1/`.

### Bước 6. Kiểm tra trên server

Làm cho từng nước; ví dụ dưới đây là `US`.

File phải trả `200`, và nên có header `ETag`:

```powershell
curl.exe -sI https://smart-warranty.xocami.com/support/v1/US.json
```

File chữ ký phải in ra một chuỗi base64:

```powershell
curl.exe -s https://smart-warranty.xocami.com/support/v1/US.json.sig
```

Thử ETag: thay `<etag>` bằng giá trị header `ETag` vừa thấy (giữ nguyên dấu ngoặc kép). Kết quả nên là `304`:

```powershell
curl.exe -sI -H 'If-None-Match: <etag>' https://smart-warranty.xocami.com/support/v1/US.json
```

Một nước chưa có file (ví dụ `FR`) phải trả `404`:

```powershell
curl.exe -sI https://smart-warranty.xocami.com/support/v1/FR.json
```

Nếu lệnh này trả `200` kèm HTML thì host đang trả trang chủ cho mọi đường dẫn lạ, và app sẽ báo lỗi tải thay vì "Chưa có danh bạ cho quốc gia này". File `web/IntroductionPage/404.html` có mặt để host trả `404`; đừng xóa nó.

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
6. Bấm biểu tượng 🌐 trên màn Hỗ trợ, tìm "germany" hoặc "deutsch", chọn Deutschland: app tải `DE.json`.
7. Chọn một nước chưa có file (ví dụ France): app báo "Chưa có danh bạ cho quốc gia này".
8. Đổi ngôn ngữ/vùng của điện thoại sang English (United States), xóa dữ liệu app rồi mở lại: màn Hỗ trợ tự chọn US.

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

1. Sửa file của nước đó, **tăng `version` thêm 1**, cập nhật `verified_on` của các entry đã kiểm tra lại.
2. Ký lại file đó (bước 4) và chạy `verify`.
3. Commit cả `.json` và `.json.sig`, deploy landing.

App đang có cache sẽ nhận bản mới khi cache quá 30 ngày và người dùng mở màn Hỗ trợ. Nên kiểm tra lại toàn bộ mỗi nước ít nhất mỗi năm một lần.

## Thêm quốc gia mới

**Không cần ra bản app mới.** Picker đã liệt kê mọi nước ISO.

1. Tạo `web/IntroductionPage/support/v1/<XX>.json` với `"country": "<XX>"`, `"version": 1` và đủ dữ liệu (không đưa file rỗng lên).
2. Ký (bước 4), chạy `verify`, commit, deploy (bước 5), kiểm tra bằng `curl` (bước 6).

Người dùng ở nước đó sẽ thấy dữ liệu ngay lần mở màn Hỗ trợ tiếp theo.

## Mất hoặc lộ private key

1. Tạo cặp khóa mới, ký lại các file vào thư mục mới `support/v2/`.
2. Đổi đường dẫn `v1` thành `v2` trong `HttpSupportFetcher` và đặt `SUPPORT_PUBKEY` mới trong `env/*.json`, ra bản app mới.
3. Mất key: giữ `support/v1/` nguyên trạng. App cũ không nhận được bản cập nhật nào nữa và dùng cache đã có; xấu nhất là dữ liệu cũ.
4. Lộ key: xóa `support/v1/`. App cũ vẫn tin key cũ cho tới khi người dùng cập nhật app, nên ai chiếm được server hoặc mạng có thể đưa file giả cho chúng. Hãy khuyến khích người dùng cập nhật app sớm.
