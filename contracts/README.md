# contracts/: định dạng dữ liệu dùng chung

Phụ trách: **Dev2 + Dev3**. Mọi dữ liệu đi từ phần của người này sang phần của người khác đều có định dạng ghi ở đây. Nhờ vậy bốn người code làm song song được, mỗi bên chỉ cần tin vào định dạng.

## Cần viết

| Hợp đồng | Bên tạo | Bên dùng | Trường bắt buộc | Xem mục (tài liệu ý tưởng) |
|---|---|---|---|---|
| **File chỉ số hằng ngày** của một thửa | Dev2 (`pipeline/export/`) | Dev3 | Ngày tính; ngày số liệu mới nhất của từng nguồn; mỗi chỉ số có giá trị, đơn vị, độ tin cậy (mức cao / trung bình / thấp + lý do); nguy cơ từng bệnh ; mốc vụ vệ tinh phát hiện (ngập, xanh lên, gặt); tên vụ `season.season_name`; nhận diện nhóm cây : `crop_group` (giá trị chữ: `lua`, `cay_mau`, `cay_lau_nam`, `mia`, `mat_nuoc`, `dat_trong`, `chua_ro`), `peer_same_crop_pct` (% ruộng quanh đây cùng nhóm cây), `peer_ndvi_gap` (độ xanh ruộng mình trừ ruộng cùng cây cùng đợt, âm là kém hơn); dải vụ `season_history` ; dự báo mặn hoặc thời tiết (khối `forecast` là bản phát hành đúng ngày của file, thêm `source` và mỗi ngày có `t_mean`, `rh_mean`) | 2.1, 3, 8.2, 9.4, 14 |
| **Thửa** (`field.example.json`) | Dev3 (app, lúc cài đặt) | Dev1, Dev2 | Mã thửa, tâm thửa; ranh thửa (`boundary.corners`); phần nông hộ báo (`farmer_reported`: cây xác nhận, cây khác, ngày gieo, ưu tiên). App ghi file này lên Cloud Firestore, tài liệu `fields/<mã máy>`, thêm `owner_uid` và `updated_at` ; bản demo dùng thửa mẫu theo schema | 2.2, 8.10 (thiết kế) |
| **Gói demo 365 ngày** | Dev1 (`pipeline/demo/`) | Dev3 (app chế độ demo) | Mỗi ngày giả lập một bản, cùng định dạng file hằng ngày; dự báo đúng như bản phát hành ngày đó; ghi rõ chỗ nào dùng quan trắc cộng sai số thay cho dự báo lịch sử. Gốc gói có `manifest.json` theo `demo-manifest.schema.json` (mẫu: `demo-manifest.example.json`); file ngày ở `fields/<field_id>/<YYYY-MM-DD>.json`, không có `latest.json` | 11.1 |
| **Kho tri thức** | Nông học (nội dung), Dev2 (định dạng) | Dev2, Dev3, Dev4 | Cây: các trường cuối mục 5.2. Chuyển đổi: các cột ở 5.3. Bệnh: các trường ở 9.2. Khái niệm: các trường ở 10.2. Trường nào cũng có nguồn. | 5, 9, 10 |
| **Bản chụp từng ngày demo (khóa kết quả)** | Dev3 (`app/lib/demo/web_export.dart`, chạy bằng `flutter test`) | Test của app (`test/khoa_ket_qua_test.dart`) và pipeline (`tests/test_contracts.py`) | Mỗi ngày của gói demo: dữ liệu widget đúng các khóa của `WidgetKeys` và danh sách thông báo, do app tính bằng đúng bộ máy của mình; ngày sự kiện; giờ dùng làm `now`. Một file `app/test/fixtures/demo_snapshots.json` theo `web-snapshot.schema.json` (mẫu: `web-snapshot.example.json`, sinh bằng app, không sửa tay) | 7.2, 7.3, 11.1 |
| **3 cách làm** do AI soạn | Dev3 (`ai/`) | Dev3 (bước kiểm), Dev4 (màn hình) | Đúng 3 cách; cách A là cách đang làm; mỗi cách có các trường ở bảng mục 4.2 | 4.2, 4.4 |

## Đường dẫn trên Firebase Hosting

Pipeline đẩy file chỉ số lên Firebase Hosting (gói Spark). App tải theo đường dẫn:

| Đường dẫn | Nội dung |
|---|---|
| `/fields/<field_id>/latest.json` | Bản mới nhất của thửa, theo `daily-indices.schema.json` |
| `/fields/<field_id>/<YYYY-MM-DD>.json` | Bản của từng ngày, giữ lại để xem lại và dựng gói demo |

- File trả về phải có `field_id` trùng thửa và `schema_version` app đọc được (mục "Số phiên bản" bên dưới). Sai thì app bỏ qua, giữ bản cũ.
- Đặt `Cache-Control: no-cache` cho `latest.json` để app luôn nhận bản mới **[chưa xác minh cấu hình header trên Hosting]**.
- App đọc địa chỉ gốc khi build: `flutter run --dart-define=HOSTING_BASE_URL=https://<tên-dự-án>.web.app`. Không có địa chỉ thì app dùng file mẫu đóng gói sẵn.

## Tin đẩy FCM

Sau mỗi lần đẩy file chỉ số lên Hosting, pipeline gửi một tin tín hiệu qua FCM:

| Trường | Giá trị |
|---|---|
| Topic | `field-<field_id>`, ví dụ `field-thua-mau` |
| Loại tin | Chỉ có `data`, không có `notification` (app tự quyết hiện gì) |
| `data.type` | `data_updated` |
| `data.field_id` | Mã thửa; bỏ trống thì coi là cho mọi thửa |
| `data.date` | Ngày tính của file vừa đẩy, `YYYY-MM-DD` |

Tin chỉ là tín hiệu. Nhận tin thì app tải `latest.json` rồi gọi hàm cập nhật chung, đúng như lịch chạy nền. Cảnh báo khẩn do hàm cập nhật chung đăng, không gửi nội dung cảnh báo trong tin đẩy. Tin lạ thì app bỏ qua.

## Cách viết (đề xuất)

- Mỗi hợp đồng một file JSON Schema, ví dụ `daily-indices.schema.json`, kèm một file mẫu viết tay `daily-indices.example.json`.
- File mẫu có ngay từ ngày đầu, để bên dùng làm việc trước khi có dữ liệu thật.
- Có trường `schema_version`. Đổi định dạng thì tăng số này.

## Số phiên bản

`schema_version` có dạng `đầu.giữa.cuối`, ví dụ `0.1.0`.

| Đổi gì | Tăng số nào | App bản cũ |
|---|---|---|
| Thêm chỉ số mới vào `indices`, thêm trường không bắt buộc | Số cuối: `0.1.0` → `0.1.1` | Vẫn đọc |
| Đổi nghĩa, đổi đơn vị, đổi tên hay bỏ một trường (giai đoạn đang làm, số đầu là 0) | Số giữa: `0.1.x` → `0.2.0` | Bỏ qua file, giữ bản cũ |
| Như trên, sau khi đã ổn định (số đầu từ 1) | Số đầu: `1.x.x` → `2.0.0` | Bỏ qua file, giữ bản cũ |

App ghi bản đọc được ở `app/lib/data/hosting_syncer.dart` (`supportedSchemaMajor`, `supportedSchemaMinor`). Tăng số giữa hay số đầu thì phải sửa app cùng lúc (mục "Đổi một hợp đồng").

## Đổi một hợp đồng

1. Mở PR riêng, chỉ đổi hợp đồng và file mẫu.
2. Ghi trong PR: đổi gì, vì sao, phần nào phải sửa theo.
3. Cả bên tạo và bên dùng duyệt rồi mới merge.
