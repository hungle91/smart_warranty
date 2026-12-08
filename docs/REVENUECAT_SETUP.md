# Cấu hình Premium (RevenueCat + Google Play)

Hướng dẫn để màn **Nâng cấp Premium** tải được các gói. Thiết kế liên quan: `docs/SYSTEM_DESIGN.md` §6.9.

## 0. Vì sao paywall đang báo không tải được gói

`env/dev.json` và `env/prod.json` để trống `REVENUECAT_API_KEY`. Luồng khi key rỗng:

1. `Env.revenueCatApiKey` (`lib/core/env.dart`) là `""`.
2. `EntitlementService._enabled` là `false`, SDK RevenueCat không bao giờ được `configure` (`lib/core/entitlements/entitlement_service.dart`).
3. `offerings()` trả `Ok([])`.
4. `offeringsProvider` (`lib/features/paywall/providers.dart`) đổi danh sách rỗng thành `null`, paywall hiện lỗi kèm nút Thử lại.

Cùng triệu chứng đó cũng xuất hiện khi key đúng nhưng offering trên RevenueCat chưa có gói nào khớp với code (xem bước 4).

## 1. Những gì code đang chờ

| Thứ | Giá trị bắt buộc | Nơi đọc trong code |
|---|---|---|
| Entitlement id | `premium` | `RevenueCatGateway._entitlementId` |
| Offering | Offering được đặt **Current** | `Purchases.getOfferings().current` |
| Gói tháng | Package loại **Monthly** (`$rc_monthly`) | `offering.monthly` |
| Gói năm | Package loại **Annual** (`$rc_annual`), có trial 7 ngày | `offering.annual` |
| Gói trọn đời | Package loại **Lifetime** (`$rc_lifetime`) | `offering.lifetime` |
| SDK key | Public SDK key của app Android trên RevenueCat | `REVENUECAT_API_KEY` |

Package dùng identifier tùy chỉnh (không phải `$rc_monthly`, `$rc_annual`, `$rc_lifetime`) sẽ **không** hiện, vì code chỉ đọc ba thuộc tính chuẩn. Chỉ cần ít nhất một gói khớp là paywall hiện được.

Giá hiển thị lấy từ store (`storeProduct.priceString`), không viết cứng trong app. Trial được đọc từ free phase của base plan/offer.

## 2. Google Play Console

Package name: `com.xocami.smart_warranty` (flavor `prod`). Flavor `dev` có id `com.xocami.smart_warranty.dev`, xem bước 6.

### 2.1. Tạo app và upload một bản build

Google Play chỉ trả thông tin sản phẩm cho app **đã có ít nhất một bản build được upload**, kể cả khi chỉ ở track internal testing.

1. Play Console → **Create app**, tên "Smart Warranty".
2. Build bản ký release:

   ```powershell
   flutter build appbundle --flavor prod --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols
   ```

   Lệnh này cần biến keystore (`ANDROID_KEYSTORE_PATH`, …) hoặc `android/key.properties`, xem `CLAUDE.md` phần Commands.
3. **Testing → Internal testing → Create new release**, upload file `.aab`, rồi lưu và rollout cho internal testing.
4. Ở tab **Testers**, tạo danh sách email tester và mở link opt-in trên thiết bị test.

Quyền `com.android.vending.BILLING` đã có trong manifest và trong `android/permissions.allowlist`.

### 2.2. Tạo sản phẩm

Có thể đặt tên id khác, nhưng **id sản phẩm không đổi được sau khi tạo**. Gợi ý:

| Gói | Loại trên Play | Product id | Base plan |
|---|---|---|---|
| Tháng | Subscription | `premium` | `monthly`, gia hạn hằng tháng |
| Năm | Subscription | `premium` (cùng subscription) | `yearly`, gia hạn hằng năm, kèm offer **free trial 7 ngày** |
| Trọn đời | In-app product (one-time) | `premium_lifetime` | — |

1. **Monetize → Products → Subscriptions → Create subscription**, id `premium`.
2. Thêm base plan `monthly`: Auto-renewing, billing period 1 tháng. Đặt giá, bấm **Activate**.
3. Thêm base plan `yearly`: billing period 1 năm. Đặt giá, bấm **Activate**.
4. Trong base plan `yearly` → **Add offer**:
   - Eligibility: *New customer acquisition*.
   - Phase **Free trial** 7 ngày.
   - Bấm **Activate**.
5. **Monetize → Products → In-app products → Create product**: id `premium_lifetime`, đặt giá, bấm **Activate**.

### 2.3. Cho RevenueCat truy cập Play

RevenueCat cần một service account để xác thực giao dịch:

1. Làm theo hướng dẫn "Google Play service account credentials" trong tài liệu RevenueCat:
   - Tạo service account trên Google Cloud.
   - Bật *Google Play Android Developer API* và *Google Play Developer Reporting API*.
   - Tải file JSON key.
2. Play Console → **Users and permissions** → mời email của service account. Cấp quyền ứng dụng *View financial data*, *Manage orders and subscriptions* và *View app information*.
3. Quyền mới có thể mất tới khoảng 36 giờ mới có hiệu lực. Trong thời gian đó RevenueCat báo lỗi credentials là bình thường.

File JSON key là **bí mật**: chỉ upload lên RevenueCat, không commit vào repo.

## 3. RevenueCat: tạo project và app

1. Đăng nhập app.revenuecat.com → **Create new project**, tên "Smart Warranty".
2. **Apps & providers → New → Google Play Store**:
   - Package name: `com.xocami.smart_warranty`.
   - Upload file JSON service account ở bước 2.3.
3. Mở app vừa tạo, mục **API keys**, chép **Public SDK key** (dạng `goog_…`).

## 4. RevenueCat: product, entitlement, offering

### 4.1. Products

**Product catalog → Products → New**, hoặc **Import** từ Play. Cần có đủ:

- `premium:monthly` (subscription `premium`, base plan `monthly`)
- `premium:yearly` (subscription `premium`, base plan `yearly`)
- `premium_lifetime`

### 4.2. Entitlement

**Product catalog → Entitlements → New**:

- Identifier: **`premium`**. Phải đúng chính xác chuỗi này, vì code kiểm tra `entitlements.active['premium']`.
- Attach cả ba product ở trên.

### 4.3. Offering

**Product catalog → Offerings → New**, identifier `default`:

1. Thêm package **Monthly** (`$rc_monthly`), gắn `premium:monthly`.
2. Thêm package **Annual** (`$rc_annual`), gắn `premium:yearly`.
3. Thêm package **Lifetime** (`$rc_lifetime`), gắn `premium_lifetime`.
4. Bấm **Make current** để offering thành **Current**. Không có offering Current thì `getOfferings().current` là `null` và paywall báo lỗi.

## 5. Đưa key vào app

Sửa `env/prod.json` (và `env/dev.json`, xem bước 6):

```json
{
  "REVENUECAT_API_KEY": "goog_xxxxxxxxxxxxxxxxxxxxxxxx",
  ...
}
```

Public SDK key được phép nằm trong app và trong repo: nó không cho phép đọc hay sửa dữ liệu trên server. **Không** dùng secret API key (`sk_…`) ở đây.

Key được nhúng lúc build, nên sau khi sửa phải build lại. Hot reload không đủ.

## 6. Flavor `dev`

Flavor `dev` có package `com.xocami.smart_warranty.dev`. Google Play không trả sản phẩm cho package này nếu nó không có app riêng trên Play Console. Chọn một trong các cách:

| Cách | Làm gì | Khi nào nên dùng |
|---|---|---|
| A. RevenueCat Test Store | Trong project RevenueCat, mở app **Test Store** (có sẵn), tạo product test và gắn vào entitlement/offering như bước 4. Chép key `test_…` vào `env/dev.json`. | Làm UI paywall và luồng mua hằng ngày, không cần Play. Hỗ trợ trong `purchases_flutter` 9+ (repo đang dùng 11.0.4). |
| B. Để key dev trống | Giữ `REVENUECAT_API_KEY: ""`. Paywall báo không tải được gói, mọi người dùng là Free. | Khi không làm gì liên quan Premium. |
| C. Test bằng flavor `prod` | Cài bản `prod` từ track internal testing, đăng nhập bằng tài khoản tester. | Kiểm tra mua thật (sandbox) trước khi phát hành. |

Không dùng key Test Store cho bản phát hành: RevenueCat từ chối giao dịch Test Store ở môi trường production.

## 7. Kiểm tra

1. Chạy app:
   - Bản dev (cách A): `flutter run --flavor dev --dart-define-from-file=env/dev.json`.
   - Bản prod (cách C): cài từ internal testing.
2. Mở màn Premium. Phải thấy các gói kèm giá theo tiền tệ của tài khoản Play. Gói năm phải hiện trial.
3. Mua thử bằng tài khoản tester. Play dùng thẻ test, không trừ tiền, và subscription gia hạn nhanh (gói tháng khoảng 5 phút).
4. Trên RevenueCat dashboard → **Customers**, giao dịch sandbox phải xuất hiện, kèm entitlement `premium` active.
5. Thử **Khôi phục giao dịch** sau khi xóa dữ liệu app.

### 7.1. Grace offline (PAY-02, #186)

**Chưa chạy**: chờ có key RevenueCat. Unit test trong `test/core/entitlements/entitlement_service_test.dart` đã phủ logic, phần này kiểm SDK thật.

1. Mua gói tháng bằng tài khoản tester (sandbox gia hạn khoảng 5 phút). Mở app khi online để cache có `request_date`.
2. Bật chế độ máy bay. Chờ qua `expiresAt` trong cache nhưng chưa quá 3 ngày; để dễ, chỉnh đồng hồ máy tiến lên (không lùi về trước lần ghi cache cuối).
3. Kill app rồi mở lại: phải vẫn là Premium.
4. Chỉnh đồng hồ quá `expiresAt` + 3 ngày, đưa app về foreground: phải về Free.
5. Tắt chế độ máy bay, đưa app về foreground: gói đã gia hạn trên server phải đưa app về Premium, cache có `expiresAt` mới.
6. Refund/huỷ giao dịch trên Play Console khi online: app phải về Free ngay, không chờ grace.

## 8. Lỗi thường gặp

| Triệu chứng | Nguyên nhân hay gặp |
|---|---|
| Paywall báo không tải được gói, log không có gì từ RevenueCat | Key rỗng hoặc app không được build lại sau khi sửa `env/*.json`. |
| Log `ConfigurationError` / "no products registered" | Product chưa Activate trên Play, chưa có bản build trên track nào, hoặc service account chưa đủ quyền (chờ tới 36 giờ). |
| Có key nhưng danh sách gói rỗng | Không có offering **Current**, hoặc package dùng identifier tùy chỉnh thay vì `$rc_monthly`, `$rc_annual`, `$rc_lifetime`. |
| Mua xong vẫn là Free | Entitlement id khác `premium`, hoặc product chưa được attach vào entitlement. |
| Thiết bị không thấy sản phẩm | Tài khoản Google trên máy chưa là tester hoặc chưa opt-in. App cài bằng `flutter run` có chữ ký khác bản trên Play cũng có thể gây lỗi này: cài từ Play để chắc chắn. |
| Gói năm không hiện trial | Offer free trial chưa Activate, hoặc tài khoản test đã dùng trial trước đó. |

Đọc log RevenueCat: `adb logcat | Select-String Purchases`.
