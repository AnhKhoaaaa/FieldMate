# Nguồn ảnh

Mỗi ảnh trong thư mục này ghi một dòng: tên file, ai chụp hoặc lấy từ đâu, giấy phép. Ảnh không rõ quyền dùng thì không đưa vào bản nộp (docs/03-thiet-ke/phong-cach-giao-dien.md, mục 5).

App tìm các file nền sau; thiếu file nào thì dùng nền dải màu tạm:

| File | Dùng cho |
|---|---|
| `nen-tren-cao.webp` | Tab Hôm nay, màn hình cài đặt (ảnh ruộng chụp từ trên cao) |
| `nen-ngang.webp` | Tab Sơ đồ vụ, Tình trạng cây, thẻ việc, thẻ bệnh, 3 cách làm (ảnh ngang tầm mắt) |

Ảnh gốc không để trong thư mục này (thư mục được đóng gói nguyên vào app). Bản đã cắt và nén: dọc, đúng tỉ lệ màn hình, WebP dưới 300 KB, đã bỏ thông tin EXIF.

| File | Nguồn | Giấy phép |
|---|---|---|
| `nen-tren-cao.webp` | Pexels, tìm "ruộng lúa" (https://www.pexels.com/vi-vn/tim-kiem/ru%E1%BB%99ng%20l%C3%BAa/). Ảnh ruộng bậc thang; thông tin ảnh gốc ghi tác giả quangpraha1981@gmail.com. Chưa có đường dẫn trang của riêng ảnh này | Giấy phép Pexels |
| `nen-ngang.webp` | Pexels, cùng trang tìm kiếm trên. Ảnh ruộng lúa có hàng dừa. Chưa có đường dẫn trang của riêng ảnh này | Giấy phép Pexels |

Giấy phép Pexels (https://www.pexels.com/license/): dùng miễn phí, kể cả trong app; không bắt buộc ghi tên tác giả; được sửa ảnh (cắt, nén). Không được: bán lại bản chưa sửa, đưa ảnh lên kho ảnh hay hình nền khác, dùng ảnh làm nhãn hiệu, ngụ ý người hay thương hiệu trong ảnh ủng hộ sản phẩm, đưa người nhận ra được vào hoàn cảnh xấu. Cách app dùng (ảnh nền, không có người) nằm trong phạm vi được phép. Bản tóm tắt này lấy từ trang giấy phép; điều khoản đầy đủ nằm ở trang Terms of Use của Pexels.

`app/android/app/src/main/res/drawable-nodpi/widget_nen.webp` (nền widget) là một khúc ngang ở giữa `nen-tren-cao.webp`, thu còn 640×480; cùng nguồn và giấy phép với ảnh gốc (12/11).
