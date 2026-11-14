# Logo và biểu tượng app FieldMate

Tên app **FieldMate**. Tên dự án trong bài nộp vẫn là "Trợ lý mùa vụ".

## Hình

Một bông lúa cong, một vòng quỹ đạo mảnh bay quanh và một chấm vệ tinh: ruộng lúa và dữ liệu vệ tinh NASA. Không dùng logo NASA (NASA không cho sản phẩm bên ngoài dùng logo của họ).

## Màu (bản 1 "Ruộng đêm")

| Phần | Màu |
|---|---|
| Nền | Chuyển chéo `#0B2E33` (trên trái) → `#0F4A4A` (dưới phải) |
| Bông lúa, quỹ đạo | Chuyển dọc `#D2F76C` (lime của app) → `#3FCF8E` |
| Chấm vệ tinh | `#5BE7FF`, có quầng sáng nhẹ |

## File

| File | Dùng cho |
|---|---|
| `fieldmate-icon-1024.png` | Biểu tượng đầy đủ, cho bài nộp, trang mô tả, slide |
| `fieldmate-foreground-1024.png` | Riêng hình trên nền trong suốt (đặt lên nền khác) |
| `app/android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` | Biểu tượng thích ứng của Android: nền, hình, bản một màu |
| `app/android/app/src/main/res/drawable/ic_launcher_background.xml` | Nền màu chuyển, viết bằng XML |
| `app/android/app/src/main/res/mipmap-*/ic_launcher_foreground.png`, `ic_launcher_monochrome.png`, `ic_launcher.png` | Hình theo từng độ phân giải, bản một màu (Android 13+), bản PNG cũ |

Hình nằm trong vùng an toàn (bán kính 29% cạnh khung, vùng an toàn là 30,6%), nên launcher cắt tròn, vuông bo hay giọt nước đều không mất nét.

## Nguồn

Hình gốc tạo bằng công cụ tạo ảnh AI, rồi đổi màu, xóa dấu mờ của công cụ, dời vào giữa bằng script. Biểu tượng nhỏ của thông báo vẫn là hình lá riêng (`ic_stat_tro_ly.xml`), vì bông lúa quá chi tiết ở cỡ 24 dp.

Biểu tượng iOS chưa đổi (bản nộp chỉ Android).
