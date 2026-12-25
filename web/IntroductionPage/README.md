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

Sinh `index.html`, `privacy/`, `terms/`, `legal/` (cả `.html` và `.md`; app tải `.md` để đồng bộ nội dung), `sitemap.xml`, `robots.txt`. Không cần cài gói nào.

## Cấu trúc

- `assets/css/tokens.css`: toàn bộ token (màu light/dark, chữ, spacing, radius, shadow). Nơi duy nhất có giá trị thô.
- `assets/css/styles.css`: layout và component, chỉ dùng `var(--...)`.
- `assets/js/config.js`: URL site và link store.
- `assets/js/app.js`: chọn ngôn ngữ, đổi ảnh theo ngôn ngữ, menu mobile, showcase cuộn (deck ảnh dính bên trái trên desktop, rail vuốt ngang trên mobile), hiệu ứng cuộn.
- `src/`: template. `tools/build.mjs`: script build.
- `fonts/v1/`: font CJK (Noto Sans JP/KR/SC/TC Regular, bản tĩnh tạo từ variable font của Google Fonts) mà app tải khi xuất PDF có chữ CJK. App ghim kích thước và SHA-256 của từng file trong `lib/features/reports/domain/cjk_fonts.dart`, nên không được sửa file tại chỗ: font mới đặt ở `fonts/v2/` cùng hash mới trong bản app mới. Phải giữ `v1` cho các bản app cũ.

## Trạng thái và việc còn lại

1. **Link store**: `androidUrl` (Google Play) đã điền trong `assets/js/config.js`; `build.mjs` chèn nó vào badge Android. `iosUrl` còn trống nên badge App Store hiện "Coming soon"; khi có app iOS thì điền `iosUrl`. Đổi link thì chạy lại `node tools\build.mjs`.
2. **Domain**: đã triển khai tại `https://smart-warranty.xocami.com` (`siteUrl` trong `config.js`; canonical, Open Graph, sitemap, JSON-LD dùng giá trị này). Đổi domain thì sửa `siteUrl` rồi build lại.
3. **Ảnh màn hình**: `node tools\screens.mjs` (cần ImageMagick) chuyển `store-screen/<locale>/screenshot-01..08` thành `assets/img/screens/<locale>/01..08.webp` (450w, `@2x` 900w) và ghi `manifest.json`; chạy lại `node tools\build.mjs` sau đó. Tiếng Trung (`zh`, `zh_TW`) dùng ảnh app thô trong `docs/store/screens/zh/` (hiện trong khung điện thoại), không dùng `store-screen/zh`. Ngôn ngữ không có thư mục ảnh thì lấy ảnh tiếng Anh. Thứ tự 8 ảnh khớp 8 chương ở phần "Xem qua giao diện" (`c1, c3, c4, c6, c7, c5, c8, c9` và `d1..d8` trong `content/*.json`).
4. **Ảnh chia sẻ**: `assets/img/og-image.png` (1200x630) cắt từ `store-screen/en-US/feature-graphic.png`.
5. **Badge store**: đang là nút chữ, chưa dùng logo chính thức. Google Play đã có link nên cần thay bằng badge chính thức của Google Play và App Store theo hướng dẫn thương hiệu của họ.
6. **Duyệt bản dịch**: 18 ngôn ngữ ngoài en/vi do AI viết, cần người bản ngữ đọc lại.
7. **Lighthouse**: chưa chạy. Chạy sau khi deploy bằng Chrome DevTools.

## Deploy

Thư mục này là site tĩnh hoàn chỉnh, đưa thẳng lên Cloudflare Pages, Netlify hoặc GitHub Pages (publish directory = `web/IntroductionPage`, không có lệnh build). Chỉ cần `src/` và `tools/` khi muốn build lại.

`404.html` viết tay (không qua `build.mjs`, chỉ có tiếng Anh, đường dẫn tuyệt đối `/assets/...`). Phải giữ nó: thiếu file này site trả trang chủ với mã `200` cho mọi đường dẫn lạ (đã thấy ngày 2026-12-25; Cloudflare Pages coi site không có `404.html` là SPA), trong khi app cần `404` ở `/support/v1/<CC>.json` để biết một nước chưa có danh bạ (`docs/SUPPORT_DIRECTORY.md` bước 6).
