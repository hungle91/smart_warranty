# Play Store graphics: prompt cho ChatGPT

Prompt để tạo **ảnh đầu trang** (feature graphic) và **8 ảnh quảng bá** (screenshot) cho trang Cửa hàng Play của Smart Warranty. Prompt viết bằng tiếng Anh. Phần chữ trên ảnh tách riêng ở bảng theo ngôn ngữ (mục 4), nên khi thêm ngôn ngữ chỉ cần thêm cột rồi chạy lại cùng prompt.

> Ảnh theo 20 ngôn ngữ nay được dựng bằng template trong repo: xem [graphics/README.md](graphics/README.md). Tài liệu này còn dùng để tham khảo thông số, quy tắc của Play và tạo đạo cụ 3D.

## 1. Thông số

| Loại | Yêu cầu của Play | File xuất | Số lượng |
|---|---|---|---|
| Ảnh đầu trang | PNG 24-bit (không alpha) hoặc JPEG, đúng 1024 × 500 px | `feature-graphic_<locale>.png` | 1 |
| Ảnh quảng bá điện thoại | PNG/JPEG, 16:9 hoặc 9:16, mỗi cạnh 320–3840 px | `screenshot-0N_<locale>.png`, **1080 × 1920 px** (9:16) | 8 |

Quy tắc của Play cần tuân theo:

- Ảnh phải phản ánh đúng trải nghiệm trong app. Không để ChatGPT vẽ lại UI.
- Không dùng chữ quảng cáo hoặc xếp hạng: "Free", "#1", "Best", "Download now", "New", giá tiền, huy hiệu Google Play, hình nút Play.
- Không dùng khung thiết bị có thương hiệu (Pixel, Samsung, iPhone).
- Feature graphic: nội dung chính nằm ở vùng giữa, không để chữ sát mép.

## 2. Cách dùng với ChatGPT

1. Mở một cuộc trò chuyện mới cho mỗi ảnh. Như vậy phong cách không bị trôi theo các ảnh trước, và chỉ cần dán lại khối **Shared style**.
2. Đính kèm các file ảnh ghi trong mục **Attach** của từng prompt.
3. Dán theo thứ tự: khối **Shared style** (mục 3), rồi prompt của ảnh đó. Thay `{HEADLINE}` và `{SUBHEAD}` bằng chữ ở bảng mục 4.
4. Nếu ChatGPT làm méo hoặc sửa chữ trong UI, dùng **Prompt dự phòng** (mục 7). Nó chỉ tạo nền và tiêu đề, còn ảnh màn hình bạn tự dán vào bằng Canva/Figma/Photopea.
5. Cắt và resize về đúng kích thước (mục 8). ChatGPT thường xuất 1024 × 1536 (dọc) hoặc 1536 × 1024 (ngang), không ra đúng kích thước Play cần.

## 3. Shared style (dán trước mọi prompt)

```text
You are designing Google Play Store marketing images for "Smart Warranty", a private, local-first Android app that keeps receipts, warranty dates and reminders for everything in a household.

Brand and style rules (apply to every image):
- Background: smooth diagonal gradient from deep teal #0F766E (top-left) to darker teal #0B4F4A (bottom-right), with a few large, very soft, blurred rounded shapes in lighter teal #E3F4F1 at 8–12% opacity for depth. Calm, clean, premium, "Soft UI" feel. No noise, no busy patterns.
- Typography: geometric sans-serif similar to "Be Vietnam Pro". Headline in bold white #FFFFFF, subheadline in regular weight in very light teal #E3F4F1. Left-aligned or centered as specified. Text must be spelled exactly as given, with no extra words.
- Accent color: warm orange #C2410C, used at most once per image (a small detail only, never on the text).
- Phone: a modern, generic, brand-less Android phone with thin black bezels, rounded corners and a small centered punch-hole camera. No logos, no buttons with brand marks. Soft realistic shadow under the phone.
- The attached app screenshot goes inside the phone screen EXACTLY as provided: do not redraw, retype, translate, recolor, crop away, or "improve" any part of the UI. Keep every word, number and icon identical. Scale it to fill the screen area only.
- Optional 3D props: small, soft, matte 3D objects in the brand palette (teal, white, a touch of orange), floating near the phone, never covering the screen or the text.
- Forbidden: the words "Free", "#1", "Best", "Top", "Download", "New", prices, star ratings, Google Play badges, play-button shapes, real brand logos other than what is already inside the screenshot, people's faces, watermarks.
- Output: PNG, high resolution, sharp text.
```

## 4. Chữ trên ảnh theo ngôn ngữ

Tiêu đề tối đa khoảng 30 ký tự, phụ đề tối đa khoảng 60 ký tự, để vẫn đọc được trên thumbnail. Khi thêm ngôn ngữ, thêm cột theo mã locale của Play (ví dụ `vi`, `de-DE`, `ja-JP`) và dùng thuật ngữ trong `docs/I18N_GLOSSARY.md`.

| # | Màn hình | `en-US` HEADLINE | `en-US` SUBHEAD |
|---|---|---|---|
| FG | Feature graphic | Smart Warranty | Every warranty, in one calm place. |
| 1 | `03-home` | Every warranty, one calm place | See what's covered, expiring or expired at a glance. |
| 2 | `05-ocr-review` | Scan a receipt, skip the typing | Brand, model, date and price filled in for you. |
| 3 | `09-reminders` | Never miss a warranty deadline | Reminders before the warranty ends, adjustable per item. |
| 4 | `07-item-detail` | Know exactly what's covered | Time left, receipt and service number in one place. |
| 5 | `08-invoice-viewer` | Your proof, always at hand | Receipts and photos stay encrypted on your phone. |
| 6 | `10-reports` | Ready for an insurance claim | See your home's value and export a PDF report. |
| 7 | `17-app-lock` | Private by design | No account needed. Unlock with fingerprint or face. |
| 8 | `15-backup-step3` | Back up, restore anywhere | Encrypted backup files that you control. |

## 5. Ảnh đầu trang (Feature graphic, 1024 × 500)

**Attach:** `assets/logo/logo.png`, `docs/store/screens/03-home.png` (hoặc ảnh chụp Home từ app thật).

```text
Create a wide horizontal banner, aspect ratio about 2:1 (it will be cropped to exactly 1024 × 500 px, so keep ALL important content inside the central horizontal band, leaving the top and bottom 12% as background only, and at least 6% empty margin on the left and right).

Layout:
- Left half: the attached app icon (first image) at the top-left of the text block, as a rounded-square tile, unchanged. Below it, the headline "{HEADLINE}" in large bold white, and under it the subheadline "{SUBHEAD}" in light teal. Left-aligned, vertically centered as a group.
- Right half: the generic phone from the shared style, tilted about 8 degrees to the left, showing the second attached screenshot (the Home screen) exactly as provided. The phone may be cut off by the bottom edge of the band, but the warranty overview ring and the "In warranty / Expiring soon / Expired" rows must stay fully visible.
- Behind the phone: two or three small floating 3D props: a white paper receipt with a folded corner, a teal shield with a white check mark, and one small orange bell (the single orange accent).
- Keep the composition balanced and uncluttered; nothing important near any edge.
```

## 6. Ảnh quảng bá (9:16, 1080 × 1920)

Layout chung cho cả 8 ảnh (đã nằm trong từng prompt): tiêu đề và phụ đề ở khoảng 22% phía trên, điện thoại ở giữa và dưới, cao khoảng 72% khung hình, phần đáy có thể cắt qua mép dưới. Thứ tự upload lên Play giống thứ tự dưới đây. 3 ảnh đầu hiện ngay trên trang Store nên quan trọng nhất.

Mỗi prompt dưới đây dán **sau** khối Shared style. Phần mở đầu giống nhau ở cả 8 ảnh:

```text
Create a tall vertical image, aspect ratio 9:16 (if you can only output 2:3, keep ALL content inside the central 9:16 area and leave the left and right 8% as plain background, because it will be cropped).
Top 22%: headline "{HEADLINE}" in large bold white, and below it the subheadline "{SUBHEAD}" in light teal, centered, with generous top margin.
Below: the generic phone, upright, centered, about 72% of the image height, showing the attached screenshot exactly as provided. The bottom of the phone may run off the bottom edge.
```

Sau đó thêm đoạn **Scene** riêng của từng ảnh.

### 6.1. `screenshot-01`: Tổng quan (Home)

**Attach:** `docs/store/screens/03-home.png`

```text
Scene: the phone is upright and slightly turned toward the viewer (about 5 degrees). Next to the warranty overview ring, a soft glowing halo in light teal emphasizes the "79% in warranty" ring without covering it. Floating at the left edge of the phone: a small white 3D shield with a teal check mark. Floating at the right edge: three small 3D household objects in matte white and teal (an air conditioner unit, headphones, a laptop), as if they are the items being tracked. One tiny orange clock icon near the "14 days left" chip as the single orange accent.
```

### 6.2. `screenshot-02`: Quét hóa đơn (OCR)

**Attach:** `docs/store/screens/05-ocr-review.png`

```text
Scene: a realistic white paper store receipt floats behind the upper-left corner of the phone, tilted about 12 degrees, with a thin teal scanning line of light passing across it. From the receipt, four thin glowing teal dotted lines flow into the phone toward the "Brand", "Model", "Purchase date" and "Price" rows, suggesting the data was read automatically. Small teal sparkle shapes near the "From receipt" chips. The receipt text is blurred and unreadable (no real store names). Single orange accent: a tiny orange corner fold on the receipt.
```

### 6.3. `screenshot-03`: Nhắc hạn bảo hành

**Attach:** `docs/store/screens/09-reminders.png`

```text
Scene: a large soft 3D bell in orange #C2410C (the single orange accent) floats at the upper right of the phone, slightly overlapping the phone frame but not the screen content, with two subtle motion arcs to suggest it is ringing. Behind the left side of the phone, a small 3D desk calendar page in white and teal with one date circled in teal. Above the phone, slightly overlapping the top of the screen frame (not the UI text), a generic Android notification card in white with rounded corners that reads exactly: "Warranty ends in 7 days" in dark text, with a small teal shield icon on the left.
```

### 6.4. `screenshot-04`: Chi tiết sản phẩm

**Attach:** `docs/store/screens/07-item-detail.png`

```text
Scene: behind the phone, a stylized, softly lit modern flat-screen TV in matte dark gray stands on a minimal white TV stand, partly hidden by the phone, to connect the screen to a real household item (no brand logo on the TV). A thin teal ring of light echoes the warranty ring on the screen. Floating near the "Open receipt" and "Call service" buttons, outside the phone frame: a small white receipt icon and a small teal phone-handset icon in 3D. Single orange accent: a small orange tag hanging from the TV stand.
```

### 6.5. `screenshot-05`: Hóa đơn luôn sẵn sàng

**Attach:** `docs/store/screens/08-invoice-viewer.png`

```text
Scene: the screenshot is dark (a receipt viewer), so make the phone pop with a soft teal rim light around its edges. Behind the phone, fanned out like cards, three blurred white paper documents (a receipt, a warranty card, a user manual) with no readable text. A small teal 3D padlock floats at the lower right of the phone, next to the bottom message about encryption, outside the screen. Single orange accent: a small orange paper clip on one of the background documents.
```

### 6.6. `screenshot-06`: Báo cáo cho bảo hiểm

**Attach:** `docs/store/screens/10-reports.png`

```text
Scene: a white 3D PDF document with a folded corner and a small teal shield emblem floats at the upper right of the phone, tilted, as if just exported from the "Export insurance PDF report" button. Behind the left side of the phone, a minimal isometric 3D miniature house in white and teal with four softly lit rooms (living room, home office, kitchen, bedroom). The orange button inside the screenshot already counts as the orange accent, so do not add any other orange.
```

### 6.7. `screenshot-07`: Riêng tư, khóa app

**Attach:** `docs/store/screens/17-app-lock.png`

```text
Scene: very calm and minimal. A large soft teal glow radiates behind the phone, centered on the shield-and-lock icon in the screenshot. Floating to the right of the phone, a small 3D fingerprint shape made of thin glowing teal lines. Floating to the left, a small white 3D shield with a teal padlock. No orange accent in this image. Lots of breathing room; this image should feel safe and quiet.
```

### 6.8. `screenshot-08`: Sao lưu mã hóa

**Attach:** `docs/store/screens/15-backup-step3.png`

```text
Scene: a white 3D file icon with a small teal padlock badge floats out of the phone toward the upper right, followed by a soft dotted teal arc that ends at two small destinations: a minimal white cloud and a minimal white laptop (no brand logos). At the lower left of the phone, a small teal 3D circular arrow suggesting restore. Single orange accent: a small orange key next to the file icon.
```

## 7. Prompt dự phòng (khi ChatGPT sửa UI)

Tạo nền và tiêu đề có sẵn chỗ trống, rồi tự dán ảnh màn hình vào bằng Canva/Figma/Photopea. Dán sau khối Shared style, không đính kèm screenshot:

```text
Create the same 9:16 marketing image, but leave the phone screen as a flat pure white rectangle (#FFFFFF) with rounded corners and NO content, so I can place the real screenshot myself. Keep the headline "{HEADLINE}", subheadline "{SUBHEAD}", the phone frame, the props and the background exactly as described below.
Scene: <dán đoạn Scene của ảnh tương ứng>
```

## 8. Cắt và resize

ChatGPT không xuất đúng kích thước Play cần. Dùng ImageMagick (`winget install ImageMagick.ImageMagick`) hoặc làm tay trong Photopea với cùng thông số.

Ảnh quảng bá: cắt vùng 9:16 ở giữa từ ảnh 1024 × 1536, rồi phóng lên 1080 × 1920, bỏ kênh alpha:

```powershell
magick in.png -gravity center -crop 864x1536+0+0 +repage -resize 1080x1920! -background "#0F766E" -alpha remove -alpha off screenshot-01_en-US.png
```

Ảnh đầu trang: cắt dải 1536 × 750 ở giữa từ ảnh 1536 × 1024, rồi thu về 1024 × 500:

```powershell
magick in.png -gravity center -crop 1536x750+0+0 +repage -resize 1024x500! -background "#0F766E" -alpha remove -alpha off feature-graphic_en-US.png
```

Nếu ChatGPT xuất kích thước khác, tính lại vùng cắt: ảnh dọc rộng = cao × 9 / 16, ảnh ngang cao = rộng × 500 / 1024.

Kiểm tra trước khi upload:

- Chữ đúng chính tả, đúng như bảng mục 4.
- UI trong điện thoại giống hệt ảnh gốc: so sánh chữ, số và icon.
- Không có chữ hoặc logo lạ, không có từ bị cấm (mục 1).
- Thu nhỏ ảnh còn khoảng 200 px chiều cao mà tiêu đề vẫn đọc được.

## 9. Ảnh nguồn cho store (`docs/store/screens/`)

8 ảnh nguồn đã sửa cho store `en-US` nằm ở `docs/store/screens/`. Bản gốc trong `docs/design/` giữ nguyên, vì đó là tài liệu thiết kế. Mỗi ảnh có file `.html` (copy từ `docs/design/` rồi sửa) và file `.png` 780 × 1688.

| Ảnh | Thay đổi so với `docs/design/` |
|---|---|
| `03-home` | "Lan" → "Alex"; bỏ dòng ₫, chỉ giữ "Total value $5,840"; "12 days left" → "14 days left" cho khớp với reminder ngày 28/11 ở `09-reminders` |
| `05-ocr-review`, `07-item-detail`, `08-invoice-viewer` | ₫14,990,000 → $599.99 |
| `09-reminders` | Bỏ banner "Notifications are off"; "Karofi" → "Brita" |
| `10-reports` | Tổng $5,840; theo phòng: $2,290 / $1,850 / $1,020 / $680 |
| `15-backup-step3` | Tên file theo định dạng thật của app: `SmartWarranty-20261121-093015.swbackup` |
| `17-app-lock` | Không đổi |

Render lại PNG sau khi sửa `.html`. Lệnh dưới chạy trong Git Bash, từ thư mục `docs/store/screens`, và cần mạng để tải font Be Vietnam Pro:

```bash
E="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"; P=$(cygpath -m "$PWD")
for f in *.html; do "$E" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 --window-size=390,844 --virtual-time-budget=8000 --screenshot="$P/${f%.html}.png" "file:///$P/$f"; done
```

Khi làm store cho ngôn ngữ khác, tạo thư mục `docs/store/screens/<locale>/` với chữ và tiền tệ của locale đó. Tốt nhất là chụp màn hình app thật ở đúng locale, rồi dùng lại các prompt trên với cột chữ mới ở mục 4.
