# Kiến trúc kỹ thuật

File này nói hệ thống gồm những phần nào, phần nào nằm ở thư mục nào, và chúng nối với nhau ở đâu. Sản phẩm làm gì thì xem [tài liệu ý tưởng](01-y-tuong/he-thong-hoa-y-tuong.md) (mục 2: kiến trúc 7 lớp; mục 14: phạm vi và công nghệ).

## 1. Sơ đồ

```
knowledge/ (Nông học): kho 7 cây, bảng chuyển đổi, kho 9 bệnh lúa, khái niệm
 │ đọc ngưỡng, luật bệnh               │ đóng gói vào assets app
 ▼                                     ▼
pipeline/ (Python, tiền xử lý)        app/ (100% Responsive Flutter)
 ingest/ lấy dữ liệu NASA Trà Cú        Riverpod quản lý trạng thái, nạp assets offline
 ▼                                     ▼
 indices/ tính chỉ số 365 ngày          luật sinh việc, cảnh báo, mốc quyết định
 ▼                                     ▲ ▼
 export/ xuất gói JSON hợp đồng         AI Gemini soạn 3 cách làm + bộ kiểm 6 luật
 │                                     ▼
 └──── gói demo 365 ngày Trà Cú ─────▶ Giao diện 4 tab co giãn (Mobile & Web)
       (assets/demo/tra-cu-2019-2020)   ├── Android APK: Glance widget màn hình khóa
                                        └── Flutter Web: Deploy lên Firebase Hosting
                                            (https://field-mate.web.app) cho BGK xem trực tiếp
```

## 2. Bảy lớp của tài liệu ý tưởng nằm ở đâu

| Lớp (mục 2) | Thư mục | Người |
|---|---|---|
| ① Dữ liệu | `pipeline/ingest/`, `pipeline/demo/`, `knowledge/` | Dev1, Nông học |
| ② Chỉ số | `pipeline/indices/` (kể cả nguy cơ bệnh và mốc vụ phát hiện từ vệ tinh) | Dev2 |
| ③ AI đề xuất | `ai/` (prompt, ca kiểm thử, kết quả dự phòng) và phần gọi AI trong `app/` | Dev3 |
| ④ Nông hộ chọn | Màn hình 3 cách làm trong `app/` | Dev4 |
| ⑤ Trợ lý trong vụ | Luật sinh việc và cảnh báo trong `app/` | Dev3 |
| ⑥ Hiển thị | Màn hình, thông báo, widget trong `app/`; `web-fallback/` | Dev4 |
| ⑦ Phản hồi | Chọn phương án trong bản tin sáng và bước khớp với mốc vụ từ vệ tinh trong `app/` | Dev3 (luật), Dev4 (nút) |

## 3. Chỗ nối giữa các phần

Mọi dữ liệu đi qua ranh giới giữa các module đều tuân thủ các schema chuẩn trong [contracts/](../contracts/):

1. **pipeline → app:** Gói dữ liệu 365 ngày tiền xử lý của thửa Trà Cú (`contracts/demo-manifest.schema.json` và `contracts/daily-indices.schema.json`), đóng gói trực tiếp vào `assets/demo/` của app.
2. **knowledge → pipeline, app:** Kho tri thức 7 cây trồng, ma trận luân canh và kho 9 bệnh lúa (`knowledge/`).
3. **AI → app:** 3 phương án luân canh ở định dạng JSON chuẩn theo `contracts/plan-options.schema.json`, được code Flutter kiểm tra qua 6 luật guardrail trước khi hiển thị.
4. **app → web:** Sử dụng chính mã nguồn Flutter đa nền tảng, biên dịch ra Flutter Web (`flutter build web`) deploy lên Firebase Hosting và Android APK (`flutter build apk`) cài trên thiết bị thật.

## 4. Cơ chế Mô phỏng Chuỗi thời gian (Simulation Engine)

Bộ máy Flutter vận hành đồng nhất dựa trên bộ điều khiển thời gian giả lập (`SimulationClock`):
* Nạp toàn bộ dữ liệu 365 ngày từ file JSON tĩnh trong assets (không phụ thuộc vào kết nối máy chủ backend lúc demo).
* Tuân thủ tuyệt đối **Luật không nhìn trước (No-Lookahead Rule)**: Tại ngày giả lập $D$, app chỉ thấy dữ liệu và bản tin dự báo tính đến đúng ngày $D$.
* Khi chuyển ngày trên thanh tua, hệ thống tính toán lại việc trong ngày, cập nhật thẻ bệnh, làm mới tiến trình vụ và kích hoạt cập nhật widget.

## 5. Công nghệ

| Phần | Công nghệ | Ghi chú |
|---|---|---|
| **App & Web** | **100% Responsive Flutter (Dart)** | Một mã nguồn duy nhất. Co giãn giao diện linh hoạt giữa Desktop Web (cho BGK) và Mobile (cho nông dân). |
| **Cloud Hosting** | **Firebase Hosting** | Host bản Flutter Web tĩnh tại `https://field-mate.web.app`, truy cập tức thì, không cần cài đặt. |
| **Android Widget** | Jetpack Glance (Kotlin) | 3 kích cỡ (2×2, 4×2, 4×3) cho màn hình chính Android, kết nối qua `home_widget`. |
| **Thông báo** | `flutter_local_notifications` | Thông báo nội bộ theo ngày giả lập, không phụ thuộc kết nối FCM máy chủ. |
| **Quản lý trạng thái** | Riverpod | Nạp dữ liệu offline từ assets, cập nhật trạng thái mượt mà. |
| **Pipeline viễn thám** | Python | Tiền xử lý dữ liệu NASA (POWER, HLS, OPERA RTC-S1, SMAP) cho thửa mẫu Trà Cú. |
| **AI Recommender** | Gemini API (`gemini-2.5-flash`) | Soạn 3 cách làm, có sẵn kết quả lưu trữ dự phòng phòng khi mất mạng. |

## 6. Các quyết định kỹ thuật đã thống nhất

| Việc | Quyết định đã chốt | Lý do |
|---|---|---|
| **Kênh triển khai cho BTC** | **Firebase Hosting** (`https://field-mate.web.app`) | Tốc độ tải dưới 1 giây, hoạt động trên mọi trình duyệt của BGK, miễn phí và ổn định 100%. |
| **Kiến trúc dữ liệu demo** | **Tiền xử lý & đóng gói vào `assets/`** | Không dùng Cloud Firestore hay server cronjob để tránh rủi ro nghẽn mạng và độ trễ 25 phút của vệ tinh. |
| **Mã nguồn hiển thị** | **Hợp nhất vào Flutter Web** | Bỏ kế hoạch làm web riêng bằng HTML/JS; Flutter Web đảm bảo tính đồng nhất 100% với bản Android. |
| **Trải nghiệm giao diện** | **Minh bạch, không "AI slop"** | Không dùng các hiệu ứng giả tạo (live data nhảy, live AI ticker). Mọi con số đều trích dẫn rõ nguồn NASA và độ tin cậy. |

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

