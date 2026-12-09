## Support Directory (Hỗ trợ hãng)
Files: `lib/features/support_directory/presentation/support_page.dart`, `support_country_picker.dart`. Route `/item/:id/support` (`lib/app/router.dart:205`). Vào từ dòng "Hỗ trợ hãng ›" ở Item Detail, dòng này chỉ hiện khi bật tính năng và đồ có hãng (`item_detail_page.dart:153, 338-344`). Quick action "Gọi bảo hành" ở Item Detail dùng contact đã cache, không qua màn này (`item_detail_page.dart:154-160, 269-284`). Spec `docs/UI_UX_DESIGN.md` §8.17 (comment ở `support_page.dart:19`). Không có mockup riêng.

### Current UX Assessment
AppBar "Hỗ trợ hãng" + nút quốc gia (`AppIconButton`, globe) (`support_page.dart:34-44`). Thân là chuỗi trạng thái (`:45-64, 97-112`): lỗi → loading → không tìm thấy đồ → đồ chưa có hãng → chưa chọn quốc gia (EmptyState + "Chọn quốc gia") → chưa có danh bạ cho quốc gia → offline (Thử lại) → sẵn sàng. Sẵn sàng (`:157-205`): tên hãng `titleLarge`, nút chính 56dp "Gọi {số đầu}", card gồm các số khác, Website (host), Email. Cuối trang có "Xác minh ngày …" và nguồn "Danh bạ hỗ trợ Smart Warranty, cập nhật ngày …", kèm "dữ liệu cũ" nếu làm mới thất bại. Không có contact cho hãng: chỉ có câu "Chưa có thông tin hỗ trợ cho {hãng}" + nguồn (`:138-146`). Picker quốc gia là sheet 75% chiều cao, có tìm kiếm, tên bản địa + tên tiếng Anh (`support_country_picker.dart:36-76`).

Màn đơn giản, đủ trạng thái, CTA chính rõ (một nút gọi lớn). Hai chỗ hụt: không thấy đang xem quốc gia nào, và trạng thái "không có contact" là ngõ cụt.

### What Works Well
- Một primary CTA rõ: `FilledButton.icon` + `primaryActionStyle` (56dp) "Gọi 1800…" (`support_page.dart:162-170`). Các kênh phụ là ListTile trong card.
- Minh bạch nguồn dữ liệu: ngày xác minh, ngày cập nhật, cảnh báo dữ liệu cũ (`:131-137, 197-203`). Hợp với hướng "trustworthy".
- Đủ trạng thái, mỗi trạng thái có hướng đi: chọn quốc gia (EmptyState + action), offline (Thử lại), dead end có "Quay lại" (`DeadEndState`).
- Picker quốc gia có tìm kiếm, hiện cả tên bản địa và tiếng Anh, đánh dấu mục đang chọn bằng check + `selected` (`support_country_picker.dart:59-70`).
- Làm mới cache contact cho quick action ở Item Detail khi danh bạ tải xong (`support_page.dart:88-92`).

### Problems Found
| Priority | Area | Problem (with file:line) | Impact |
| --- | --- | --- | --- |
| P2 | Purpose/UX | Trạng thái sẵn sàng không hiện quốc gia đang dùng. Quốc gia chỉ đổi được qua icon globe trên AppBar (`support_page.dart:37-41`), thân trang không có tên quốc gia (`:157-205`). | Người dùng không biết số đang thấy là tổng đài nước nào, nhất là sau khi đổi quốc gia hoặc khi người thân dùng chung máy. Gọi nhầm tổng đài là thất bại tác vụ. |
| P2 | Purpose/UX | Không có contact cho hãng (`support_page.dart:138-146`): chỉ một câu `titleMedium` + nguồn, không có hành động. | Ngõ cụt. Lý do hay gặp là gõ sai hãng hoặc chọn sai quốc gia, nhưng màn không gợi ý sửa. |
| P3 | Visual | AppBar có `SizedBox(width: Space.lg)` sau nút cuối (`support_page.dart:42`). Reminders dùng `Space.sm` (`reminders_page.dart:264`), Item Detail không có (`item_detail_page.dart:196-225`). | Lề phải AppBar khác nhau giữa các màn. |
| P3 | Visual | Dòng Website/Email mở app ngoài nhưng không có dấu hiệu (`support_page.dart:181-194`). Dòng số phụ chỉ có số, không phân biệt với nút chính (`:175-180`). | Rời app bất ngờ. Không rõ dòng nào mở trình duyệt, dòng nào gọi. |
| P3 | Interaction | Mở `tel:`/`mailto:`/web thất bại hiện `errGeneric` "Có lỗi xảy ra. Hãy thử lại." (`support_page.dart:149-154`). | Thiếu app thì thử lại vô ích. Người dùng mất số cần gọi. |

### Recommended Improvements
| Priority | Recommendation | Reason | Implementation Direction |
| --- | --- | --- | --- |
| P2 | Dưới tên hãng thêm một dòng `bodyMedium` `onSurfaceVariant`: "{Quốc gia} · Đổi" (TextButton "Đổi" mở `showSupportCountryPicker`). Giữ icon globe trên AppBar. | Ngữ cảnh rõ ngay cạnh số điện thoại. Đổi quốc gia ở đúng chỗ đang nhìn. | `support_page.dart:160-161`. Lấy tên từ `searchSupportCountries`/danh sách `countries.dart` theo `country`. Cần truyền `country` vào `_Ready`. 1 key ARB nếu cần nhãn "Đổi". |
| P2 | Trạng thái không có contact: thêm 2 hành động tonal: "Đổi quốc gia" và "Sửa hãng" (push `/item/:id/edit`). Nội dung dùng `EmptyState(icon: AppIcons.headset, title: supportNoBrand, action: …)` cho đồng bộ với các trạng thái khác. | Đường ra từ ngõ cụt, sửa đúng hai nguyên nhân hay gặp. | `support_page.dart:138-146`. `EmptyState` chỉ nhận 1 `action`: dùng `Wrap`/`Column` 2 nút, hoặc một nút chính "Đổi quốc gia" + TextButton phụ. Có thể cần `itemId` trong `_Ready`. |
| P3 | Bỏ `SizedBox(width: Space.lg)` hoặc chuẩn hoá một giá trị lề cuối AppBar cho toàn app (đề xuất `Space.sm`, đã dùng ở Reminders). | Nhất quán. | `support_page.dart:42`. Gộp vào consistency audit. |
| P3 | Website/Email: `trailing: Icon(AppIcons.arrowSquareOut)`. Số phụ: `subtitle` "Gọi" hoặc `trailing: Icon(AppIcons.phone)`. | Báo trước hành động rời app. | `support_page.dart:175-194`. Icon đã có trong `AppIcons`. |
| P3 | Lỗi mở: chuỗi riêng (ví dụ "Không mở được ứng dụng. Số: {phone}") kèm `SnackBarAction` "Sao chép" (dùng clipboard thường). | Người dùng vẫn gọi được bằng cách khác. | `support_page.dart:149-154`. Dùng chung chuỗi với Item Detail (`item_detail_page.dart:276-282`). |

### Proposed Visual Direction
- **Layout**: KEEP (tên hãng → nút gọi chính → card kênh phụ → nguồn). Thêm dòng quốc gia dưới tên hãng.
- **Colors / Typography / Spacing**: KEEP.
- **Components**: trạng thái không có contact dùng `EmptyState` + action như các trạng thái khác.
- **Icons**: `arrowSquareOut` cho kênh mở app ngoài.
- **Interaction**: đổi quốc gia ngay trong thân trang. Lỗi mở có đường lui.
- **Motion**: KEEP.

### Before → After
**Current** → "Samsung / [Gọi 1800 588 889] / Website / Email / nguồn…". Không biết đây là tổng đài nước nào. Hãng không có trong danh bạ thì chỉ có một câu chữ.
**Recommended** → "Samsung / Việt Nam · Đổi / [Gọi 1800 588 889] / Website ↗ / Email ↗ / nguồn…". Hãng không có thì hiện EmptyState kèm [Đổi quốc gia] [Sửa hãng].

### Implementation Scope
Small — `lib/features/support_directory/presentation/support_page.dart`, ARB (1–2 key).
