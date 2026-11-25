# Smart Warranty: trang giới thiệu

Đang chạy tại https://smart-warranty.xocami.com. Chính sách: `/privacy/`, điều khoản: `/terms/` (thêm `?language=<locale>`).

Web tĩnh (HTML + CSS + JS thuần, không framework). Đã chạy thử trên Chrome trong app, 20 ngôn ngữ, 360px đến desktop.

## Chạy thử

```powershell
cd web\IntroductionPage
python -m http.server 8765
```

Mở `http://localhost:8765/`. Phải qua server, mở file trực tiếp (`file://`) sẽ không tải được file ngôn ngữ.

## Ngôn ngữ

- Mặc định tiếng Anh. Đổi bằng tham số URL: `?language=vi`, `?language=zh_TW` (cũng nhận `lang=`, `locale=`, và dạng `zh-TW`, `pt-BR`). Giá trị lạ thì về tiếng Anh.
- Chuỗi trang chủ: `content/<locale>.json` (20 file, cùng bộ key). Sửa trực tiếp file JSON rồi chạy lại bước build.
- Chính sách và điều khoản: lấy từ `docs/legal/*.md`, build thành `legal/*.html`.
- Ả Rập tự chuyển sang RTL.

## Build

Chỉ cần khi sửa `src/*.html`, `content/en.json` hoặc `docs/legal`:

```powershell
node tools\build.mjs
```

Sinh `index.html`, `privacy/`, `terms/`, `legal/`, `sitemap.xml`, `robots.txt`. Không cần cài gói nào.

## Cấu trúc

- `assets/css/tokens.css`: toàn bộ token (màu light/dark, chữ, spacing, radius, shadow). Nơi duy nhất có giá trị thô.
- `assets/css/styles.css`: layout và component, chỉ dùng `var(--...)`.
- `assets/js/config.js`: URL site và link store.
- `assets/js/app.js`: chọn ngôn ngữ, menu mobile, hiệu ứng cuộn.
- `src/`: template. `tools/build.mjs`: script build.

## Việc cần làm trước khi đưa lên

1. **Link store**: điền `androidUrl`, `iosUrl` trong `assets/js/config.js`, rồi `node tools\build.mjs`. Khi trống, badge hiện "Coming soon" và không bấm được.
2. **Domain**: đã triển khai tại `https://smart-warranty.xocami.com` (`siteUrl` trong `config.js`; canonical, Open Graph, sitemap, JSON-LD dùng giá trị này). Đổi domain thì sửa `siteUrl` rồi build lại.
3. **Ảnh màn hình**: `assets/img/{home,quick-add,ocr,reminders,reports}.webp` (390x844) và `@2x` (780x1688) hiện lấy từ mockup trong `docs/design`, chữ tiếng Việt. Thay bằng ảnh chụp thật của app (tỉ lệ 9:19.5), tốt nhất mỗi ngôn ngữ một bộ hoặc bản tiếng Anh.
4. **Ảnh chia sẻ**: `assets/img/og-image.png` (1200x630) là bản tạm.
5. **Badge store**: đang là nút chữ, chưa dùng logo chính thức. Khi có link, thay bằng badge chính thức của Google Play và App Store theo hướng dẫn thương hiệu của họ.
6. **Duyệt bản dịch**: 18 ngôn ngữ ngoài en/vi do AI viết, cần người bản ngữ đọc lại.
7. **Lighthouse**: chưa chạy. Chạy sau khi deploy bằng Chrome DevTools.

## Deploy

Thư mục này là site tĩnh hoàn chỉnh, đưa thẳng lên Cloudflare Pages, Netlify hoặc GitHub Pages (publish directory = `web/IntroductionPage`, không có lệnh build). Chỉ cần `src/` và `tools/` khi muốn build lại.
