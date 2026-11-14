# Kiến trúc kỹ thuật

> **Đổi hướng 14/11/2026:** bản nộp chính là Flutter Web trên Firebase Hosting, luôn chạy gói demo Trà Cú; bỏ Firestore, FCM, lịch chạy pipeline hằng ngày và bản web HTML dự phòng (tài liệu ý tưởng mục 14). Các dòng dưới đây nói về chạy thật hằng ngày giờ là phần sau thi.

File này nói hệ thống gồm những phần nào, phần nào nằm ở thư mục nào, và chúng nối với nhau ở đâu. Sản phẩm làm gì thì xem [tài liệu ý tưởng](01-y-tuong/he-thong-hoa-y-tuong.md) (mục 2: kiến trúc 7 lớp; mục 14: phạm vi và công nghệ).

## 1. Sơ đồ

```
knowledge/ (Nông học): kho cây, bảng chuyển đổi, kho bệnh, khái niệm
 │ đọc ngưỡng, luật bệnh │ đóng gói vào app
 ▼ ▼
pipeline/ (Python, chạy mỗi ngày) app/ (Flutter)
 ingest/ lấy dữ liệu NASA (Dev1) WorkManager tải bản mới, SQLite (Dev3)
 ▼ ▼
 indices/ tính chỉ số (Dev2) luật sinh việc, cảnh báo, (Dev3)
 ▼ mốc quyết định, khớp vệ tinh
 export/ xuất JSON (Dev2) ▲ ▼
 │ AI soạn 3 cách làm + code kiểm lại (Dev3, ai/)
 │── file chỉ số hằng ngày ──────────▶ ▼
 demo/ gói 365 ngày (Dev1) giao diện, thông báo, widget (Dev4)
 │── gói demo, cùng định dạng ───────▶ │
 └── app xuất bản chụp từng ngày demo
 ▼
 app/web/: bản Flutter Web trên Firebase Hosting (Dev3, Dev4)
```

## 2. Bảy lớp của tài liệu ý tưởng nằm ở đâu

| Lớp (mục 2) | Thư mục | Người |
|---|---|---|
| ① Dữ liệu | `pipeline/ingest/`, `pipeline/demo/`, `knowledge/` | Dev1, Nông học |
| ② Chỉ số | `pipeline/indices/` (kể cả nguy cơ bệnh và mốc vụ phát hiện từ vệ tinh) | Dev2 |
| ③ AI đề xuất | `ai/` (prompt, ca kiểm thử, kết quả dự phòng) và phần gọi AI trong `app/` | Dev3 |
| ④ Nông hộ chọn | Màn hình 3 cách làm trong `app/` | Dev4 |
| ⑤ Trợ lý trong vụ | Luật sinh việc và cảnh báo trong `app/` | Dev3 |
| ⑥ Hiển thị | Màn hình, thông báo, widget trong `app/`; bản web `app/web/` | Dev4 |
| ⑦ Phản hồi | Chọn phương án trong bản tin sáng và bước khớp với mốc vụ từ vệ tinh trong `app/` | Dev3 (luật), Dev4 (nút) |

## 3. Chỗ nối giữa các phần

Mọi dữ liệu đi qua ranh giới giữa hai người đều có định dạng ghi trong [contracts/](../contracts/). Năm chỗ nối chính:

1. **pipeline → app:** file chỉ số hằng ngày của thửa.
2. **pipeline → app:** gói demo 365 ngày, mỗi ngày giả lập cùng định dạng với file hằng ngày.
 **app → web:** bản chụp từng ngày demo (dữ liệu widget, danh sách thông báo) do app tính sẵn, để web không có bộ máy thứ hai (`contracts/web-snapshot.schema.json`).
3. **knowledge → pipeline, app:** kho cây, bảng chuyển đổi, kho bệnh, khái niệm.
4. **AI → app:** 3 cách làm ở dạng JSON, để code kiểm được và giao diện hiện được.
5. **app → pipeline:** file thửa (ranh thửa, phần nông hộ báo) theo `contracts/field.example.json`, app ghi lên Cloud Firestore khi xong cài đặt hay sửa thửa (mục 6).

Trong app, chỗ nối giữa Dev3 và Dev4 là các lớp trạng thái màn hình (ViewModel). Dev3 định nghĩa, Dev4 dùng. Hai người thống nhất trước tên và trường.

## 4. Hai chế độ chạy, một bộ máy

| | Vận hành thật | Demo 365 ngày |
|---|---|---|
| Dữ liệu vào | File chỉ số mới nhất, tải mỗi ngày | Gói lịch sử của năm demo, phát lại từng ngày |
| Phần còn lại | Giống hệt: cùng luật, cùng AI, cùng giao diện, cùng thông báo và widget | |

Chế độ demo chỉ thay **nguồn** dữ liệu (một lớp nguồn dữ liệu có hai cách cài). Không viết luật hay màn hình riêng cho demo. Luật không nhìn trước (mục 11.1) do `pipeline/demo/` bảo đảm khi dựng gói.

## 5. Công nghệ

| Phần | Công nghệ | Ghi chú |
|---|---|---|
| App | Flutter (Dart), mã app `vn.fieldmate.app`; project có Android và iOS, bản nộp chỉ Android | minSdk 26 (Android 8). Đổi từ Kotlin theo thiết kế |
| Widget | Jetpack Glance (Kotlin), nối với Flutter qua `home_widget` **[đề xuất]** | 2 cỡ, mục 7.3 |
| Thông báo trong máy | `flutter_local_notifications` **[đề xuất]** | Nút trong thông báo, thông báo ghim, bản tin hẹn giờ |
| Bản web | Flutter Web, Firebase Hosting gói Spark (`firebase.json`, `.github/workflows/web-deploy.yml`) | Đổi 14/11/2026. Web luôn chạy gói demo đóng gói trong app |
| Gửi file thửa lên | ~~Cloud Firestore, Đăng nhập ẩn danh~~ | Bỏ 14/11/2026: không còn máy chủ; ranh thửa chỉ lưu trong máy |
| Thông báo đẩy | ~~FCM tối thiểu~~ | Bỏ 14/11/2026. Thông báo chỉ còn tạo trong máy (bản Android) |
| Quản lý trạng thái | Riverpod | Đã thống nhất. Đổi nguồn dữ liệu bằng override, dễ test |
| Chạy nền | WorkManager qua gói `workmanager` **[đề xuất]** | Tải dữ liệu, sinh việc, làm mới widget, đặt giờ bản tin sáng |
| Lưu trong máy | SQLite qua `sqflite` | Mất sóng vẫn xem được bản gần nhất |
| Pipeline | Python | Gọi API NASA, tính NDVI, chỉ số nước, nguy cơ bệnh |
| AI | Chưa chốt model | Gọi từ app, có kết quả lưu sẵn làm dự phòng |

## 6. Việc kỹ thuật chưa chốt

| Việc | Lựa chọn đang có | Ai quyết |
|---|---|---|
| ~~Chỗ đặt file chỉ số hằng ngày để app tải về~~ | **Đã chốt: Firebase Hosting, gói miễn phí Spark.** Dự án `field-mate`, địa chỉ https://field-mate.web.app. Pipeline đẩy file lên sau mỗi lần chạy, app tải qua link công khai, không cần token. Không dùng Cloud Storage for Firebase vì từ 10/2024 phải nâng lên gói Blaze. Hạn mức Spark: lưu 10 GB, tải 360 MB/ngày; vượt hạn mức thì Hosting tắt tới hết tháng. Từ 14/11/2026 Hosting chứa bản web: lần mở đầu tải khoảng 5 MB, tức khoảng 70 lượt mở đầu mỗi ngày trong hạn mức **[ước lượng trên bản build thử]**; trình duyệt giữ bộ nhớ đệm nên lần sau nhẹ hơn | Dev2 + Dev3 |
| ~~Cách app gửi file thửa lên cho pipeline~~ | **Đã chốt: Cloud Firestore, gói Spark.** App đăng nhập ẩn danh (Firebase Authentication), ghi file thửa vào `fields/<mã máy>`; luật `firestore.rules` chỉ cho máy đó ghi tài liệu của mình, không cho app nào đọc. Pipeline đọc cả bộ `fields` bằng khóa tài khoản dịch vụ (bí mật, không vào repo). Mất sóng thì Firestore giữ bản ghi trong máy và tự gửi khi có mạng. Hạn mức gói Spark (Firebase): Firestore lưu 1 GiB, 20.000 lượt ghi và 50.000 lượt đọc mỗi ngày; Đăng nhập ẩn danh 3.000 người dùng mỗi ngày; vượt hạn mức thì dịch vụ đó tắt tới hết tháng. Bản demo vẫn dùng thửa mẫu viết tay | Dev2 + Dev3 |
| Chỗ chạy pipeline hằng ngày | Ví dụ GitHub Actions theo lịch, hoặc máy của một thành viên. **Đã có sẵn cho cả hai :** script `pipeline/run_daily.py` chạy được ở bất cứ đâu; file `.github/workflows/pipeline-hang-ngay.yml` chạy nó lúc 3 giờ sáng giờ Việt Nam, đẩy Hosting rồi gửi FCM, khóa lấy từ bí mật `FIREBASE_SERVICE_ACCOUNT` của repo. Chưa chạy thử | Dev1 |
| Định dạng kho tri thức Nông học điền | Bảng tính (CSV) rồi script chuyển sang JSON, hoặc điền thẳng JSON theo mẫu | Nông học + Dev2 |
| Giữ khóa API của AI | Truyền lúc build (`--dart-define`). Khóa nằm trong APK và trong JavaScript của bản web nên ai cũng lấy ra được: giới hạn khóa trong Google Cloud theo tên miền `field-mate.web.app`, chỉ cho Generative Language API, đặt hạn mức. Bản phát hành thật phải gọi qua máy chủ trung gian | Dev3 |
| Gói Flutter cụ thể (bảng trên ghi [đề xuất]) | Kiểm tra từng gói làm được việc cần trên Android 8 trở lên, rồi ghi vào `app/README.md` | Dev3 + Dev4 |

## 7. Mở rộng khi quy mô người dùng tăng

**Bản nộp:** pipeline lấy dữ liệu **theo từng thửa** (`pipeline/ingest/field_sat.py`, `run_daily.py --satellite`). Đủ cho thửa mẫu Trà Cú và vài người thử. Không làm phần dưới đây trước hackathon (tài liệu ý tưởng mục 14: một tỉnh, một thửa mẫu; mục 15.3, M4).

**Số đo thực nghiệm trên môi trường thử nghiệm (một thửa):**

| Bước | Thời gian |
|---|---|
| Lần đầu thửa mới (ảnh HLS, radar 5 năm; ECOSTRESS từ 2018; NASADEM) | khoảng 40 phút |
| Mỗi ngày: hỏi kho NASA có ảnh mới (5 nguồn, mỗi nguồn hỏi riêng) | 3–12 phút, phần lớn là chờ máy chủ NASA |
| Mỗi ngày: tính chỉ số (`run_day.py`) | khoảng 5 giây |

Chạy lần lượt thì 100 thửa mất 5–20 giờ mỗi ngày: không chạy nổi. Gần hết thời gian là hỏi trùng một câu cho các thửa gần nhau.

**Vì sao dùng chung được:** một ô ảnh HLS (MGRS) phủ khoảng 110 × 110 km, mọi thửa trong ô nhận cùng lượt ảnh mới (thường 0–2 lượt mỗi ngày); dải quét radar cũng vậy. Một ô SMAP rộng 9 km, một ô NASA POWER khoảng 50 km **[chưa xác minh POWER trả cùng số cho mọi điểm trong ô]**; NASADEM một ô 1°.

**Các bước, theo thứ tự:**
1. **Dữ liệu ô to dùng chung cho cả nước.** POWER: đổi tọa độ thửa về tâm ô lưới trước khi gọi, cache tự dùng chung (khoảng 150 ô cho cả nước). SMAP: gom thửa theo ô 9 km, mỗi ngày một yêu cầu AppEEARS nhiều điểm (khoảng 4.000 ô cho cả nước). NASADEM đã dùng chung. Vài MB mỗi ngày. Khoảng 2–3 giờ code.
2. **Ảnh 30 m theo ô vuông 2 × 2 km có người dùng.** Khung cắt ảnh theo ô vuông cố định (nới 600 m cho chỉ số ruộng xung quanh 500 m) thay cho khung quanh từng thửa; `data/sat/<field_id>/` thành `data/sat/o/<mã ô>/`; `run_daily` cập nhật mỗi ô một lần rồi tính từng thửa trong ô. Người thứ hai trong vùng có lịch sử ngay, không chờ 40 phút. Khoảng nửa ngày code, tải lại ảnh Trà Cú một lần.
3. **Hỏi kho NASA một lần cho mỗi ô ảnh HLS, dải quét radar**, rồi chia lượt mới cho các ô vuông nằm trong. Cần khi có hàng trăm ô vuông. Khoảng nửa buổi.
4. **Ngày không có ảnh mới thì giữ kết quả ảnh hôm qua**, chỉ tính lại chỉ số thời tiết.
5. **Chạy song song** nhiều luồng hay nhiều máy (GitHub Actions cho tới 20 máy cùng lúc).
6. **Khi phủ kín vùng lớn (ví dụ ĐBSCL):** chuyển phần ảnh lên máy chủ đặt cùng vùng AWS với kho NASA (us-west-2, đọc không mất phí truyền), tính theo cả mảng ảnh thay vì từng điểm ảnh. Tốn phí máy chủ hằng tháng.

**Ước lượng sau bước 1–5:** 1.000 thửa trong một tỉnh (khoảng 2 ô ảnh HLS) mất khoảng 15 phút mỗi ngày trên một máy GitHub Actions **[ước lượng, chưa đo]**.

**Không chọn: tải sẵn cả nước.** Khoảng 370 triệu điểm ảnh 30 m, 60–70 ô HLS, 2–4 GB ảnh mỗi ngày, lịch sử 5 năm cỡ vài TB **[ước lượng]**; phần lớn công tính cho chỗ không ai dùng (rừng, đô thị, ruộng không có người cài app), cần hạ tầng trả phí và người vận hành. Cách ở trên tự phủ rộng dần theo số người dùng mà không tốn công cho chỗ trống.

**Không đổi trong mọi bước:** app (mỗi ngày tải một file JSON vài KB của thửa mình), hợp đồng dữ liệu (`contracts/`), lớp chỉ số (vẫn đọc thư mục ảnh kiểu AppEEARS), gói demo.

