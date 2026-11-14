# Lộ trình công việc: làm gì trước, làm gì sau

File này trải toàn bộ phạm vi bản nộp (mục 14 của [tài liệu ý tưởng](../01-y-tuong/he-thong-hoa-y-tuong.md)) thành từng việc. Mỗi việc ghi phải chờ việc nào, rồi nối các việc thành luồng.

**Nguồn và phần suy ra.** Danh sách việc lấy từ mục 14 của tài liệu ý tưởng, [phan-cong.md](../phan-cong.md) và README của từng thư mục. Tài liệu chỉ ghi sẵn hai thứ tự: kế hoạch các giai đoạn (phan-cong mục 4) và "Thứ tự làm trong 48 giờ" (ý tưởng mục 14). Cột **Chờ** và cách chia giai đoạn là suy ra từ luồng dữ liệu. Nhóm sửa lại nếu thấy không đúng.

Mã việc trùng tên file trong [viec/](viec/). Việc chưa có file thì tạo bằng `/tien-do tao`.

---

## 1. Luồng tổng

```mermaid
flowchart LR
 subgraph CHOT[Chốt trước]
 C1[Tỉnh, thửa mẫu]
 C2[Năm demo]
 C3[Model AI]
 C4[Nơi đặt thanh tua]
 end

 subgraph KN[knowledge/ · Nông học]
 K1[Kho cây + bảng chuyển đổi]
 K2[Kho bệnh lúa]
 K3[Khái niệm]
 K4[Nguồn địa phương]
 end

 subgraph PL[pipeline/ · Dev1, Dev2]
 P1[Lấy dữ liệu NASA]
 P2[Tính chỉ số]
 P3[Xuất file hằng ngày]
 P4[Gói demo 365 ngày]
 end

 CT[(contracts/ · file mẫu)]

 subgraph APP[app/ · Dev3, Dev4]
 A1[Đồng hồ dùng chung]
 A2[SQLite + tải dữ liệu]
 A3[Luật sinh việc, cảnh báo]
 A4[AI 3 cách làm + kiểm]
 A5[Màn hình]
 A6[Thông báo + widget]
 A7[Phản hồi + tự kiểm]
 A8[Phát lại demo + thanh tua]
 end

 W[app/web · Flutter Web]
 S[submission/ · video, bài nộp]

 C1 --> P1
 C2 --> P4
 C3 --> A4
 C4 --> A8
 K1 & K2 & K4 --> P2
 K1 --> A3
 K2 & K3 --> A5
 P1 --> P2 --> P3 --> P4
 CT -.định dạng.-> P3
 CT -.định dạng.-> A2
 P3 --> A2
 P4 --> A8
 P4 --> W
 A1 --> A3
 A2 --> A3 --> A6
 A3 --> A4 --> A5
 A3 --> A7
 A5 --> A6
 A7 -.ghi lại.-> A3
 A8 --> A1
 A6 & A8 --> S
```

Đọc sơ đồ:
- **Mũi tên liền:** dữ liệu hoặc kết quả đi qua.
- **Mũi tên chấm:** chỉ cần định dạng, chưa cần dữ liệu vệ tinh.

Nhờ các JSON schema và file mẫu chuẩn hóa trong `contracts/` (phiên bản 0.1.1), nhóm App có thể phát triển giao diện và logic độc lập bằng file mẫu mà không cần chờ pipeline hoàn tất dữ liệu.

---

## 2. Năm luồng chính

### Luồng 1: dữ liệu → chỉ số → app

```
knowledge (ngưỡng, luật bệnh)
 │
pipeline/ingest ──▶ pipeline/indices ──▶ pipeline/export ──▶ [file chỉ số hằng ngày] ──▶ app/lib/data (SQLite)
 Dev1 Dev2 Dev2 theo contracts/ Dev3
```

- Ngưỡng nông học đọc từ `knowledge/`, không viết cứng (luật cứng 2).
- Ranh giới duy nhất giữa pipeline và app là file chỉ số hằng ngày. Đổi định dạng thì cả hai bên phải duyệt.

### Luồng 2: một ngày trong app (đồng hồ dùng chung)

```
Nguồn ngày ──▶ hàm cập nhật chung ──▶ luật sinh việc + cảnh báo + nguy cơ bệnh ──▶ đăng thông báo
(hôm nay hoặc ──▶ làm mới widget
 ngày trên thanh tua) ──▶ trạng thái màn hình
 ▲ ▲
 WorkManager thanh tua demo
```

Đây là xương sống của cả hai chế độ (luật cứng 6). Việc này phải làm sớm nhất, vì mọi phần hiển thị đều được gọi từ hàm cập nhật chung.

### Luồng 3: mốc quyết định → AI → nông hộ chọn

```
chỉ số + sổ đất + ruộng xung quanh + kho cây + bảng chuyển đổi
 │
 ▼
AI soạn 3 cách ──▶ code kiểm 6 luật ──(sai)──▶ soạn lại ≤ 2 lần ──(vẫn sai)──▶ mẫu câu cố định
 │(đúng) hoặc kết quả lưu sẵn
 ▼
màn hình 3 cách làm ──▶ nông hộ chọn ──▶ lịch việc của cách đã chọn (quay về luồng 2)
```

AI chưa sẵn sàng thì kết quả lưu sẵn trong `ai/fallback/` thay vào. Vì vậy demo không phụ thuộc vào việc chốt model AI.

### Luồng 4: phản hồi và tự kiểm

```
chọn phương án mỗi sáng (thông báo, widget, thẻ việc) ─┐
 ├──▶ bảng khớp (mục 8.3) ──▶ trạng thái việc: chắc / chưa khớp / chưa kiểm
mốc vụ vệ tinh phát hiện (trong file chỉ số) ──────────┘
```

Luồng này cần có mốc vụ từ ảnh quang học và radar. Vì vậy nó đi sau chỉ số vệ tinh và radar.

### Luồng 5: demo và bài nộp

```
chốt năm demo ──▶ gói demo 365 ngày ──▶ app phát lại + thanh tua ──▶ quay video ──▶ nộp
 │ ▲
 ├──▶ kết quả AI lưu sẵn ┘
 └──▶ bản web Flutter (Firebase Hosting)
```

---

## 3. Việc theo giai đoạn

Ký hiệu cột **Mức**:
- **Lõi:** thiếu thì không có demo.
- **Đủ:** có trong phạm vi bản nộp.
- **Thêm:** thứ tự 2–5 của bảng 48 giờ. Làm sau khi phần lõi chạy.

### Giai đoạn 0: Khởi động & Chuẩn bị nền tảng

Mục tiêu: bốn người code đều có chỗ bắt đầu mà không phải chờ ai.

| Mã | Việc | Vai trò | Chờ | Mức |
|---|---|---|---|---|
| `docs-chot-4-chi-tiet-demo` | Chốt tỉnh, năm demo, nơi đặt thanh tua, model AI | Cả nhóm | | Lõi |
| `submission-kiem-tra-quy-dinh` | Quy định của Space Apps về việc làm trước hackathon | Bài nộp | | Lõi |
| `contracts-file-mau` | Schema và file mẫu hợp đồng (0.1.1): file chỉ số hằng ngày (`daily-indices`), hợp đồng thửa (`field`), 3 cách làm AI (`plan-options`), gói demo (`demo-manifest`) và bản chụp web (`web-snapshot`) | Dev2 + Dev3 | | Lõi |
| `pipeline-dung-khung` | Khung Python, lệnh cài và test | Dev1 | | Lõi |
| `pipeline-power-thua-mau` | Gọi POWER cho một điểm | Dev1 | `pipeline-dung-khung` | Lõi |
| `app-dung-khung` | Project Flutter build Android, chạy trên thiết bị Android; thử nhanh các gói Flutter đề xuất | Dev3 | | Lõi |
| `app-nguon-du-lieu-gia` | Nguồn dữ liệu đọc file mẫu, trạng thái màn hình cho Dev4 | Dev3 | `app-dung-khung`, `contracts-file-mau` | Lõi |
| `knowledge-kho-cay` | Kho 2–3 cây và bảng chuyển đổi, có nguồn | Nông học | | Lõi |
| `knowledge-kho-viec` | Kho việc: các bước của vụ cho từng cây (cho sơ đồ vụ); việc theo giai đoạn, mỗi việc 1–3 phương án, mỗi phương án một dấu hiệu kiểm (mục 7.5, 8.1, 8.2) | Nông học + Dev3 | `knowledge-kho-cay` | Lõi |
| `knowledge-kho-benh-lua` | 4–6 bệnh lúa có ảnh và luật nguy cơ; mục "Nên làm ngay" dùng làm phương án | Nông học | | Lõi |
| `knowledge-khai-niem` | Thẻ giải thích khái niệm (mục 10.3) | Nông học | | Đủ |
| `knowledge-nguon-dia-phuong` | Dự báo mặn SIWRR, bản tin BVTV, lịch thời vụ của tỉnh đã chọn; nguồn dự báo mưa, ẩm vài ngày tới ở dạng máy đọc được (luật bệnh cần, mục 9.4) | Nông học + Dev1 | `docs-chot-4-chi-tiet-demo` | Lõi |
| `submission-sua-kich-ban` | Sửa kịch bản cho khớp tài liệu ý tưởng | Bài nộp | | Đủ |
| `docs-doi-chieu-resources` | Đối chiếu danh mục tài nguyên của đề | Bài nộp + Dev1 | | Lõi |

### Giai đoạn 1: xương sống demo (đầu hackathon)

Thứ tự số 1 của bảng 48 giờ: phần quyết định demo có chạy được hay không.

| Mã | Việc | Vai trò | Chờ | Mức |
|---|---|---|---|---|
| `app-dong-ho-dung-chung` | Nguồn ngày duy nhất và hàm cập nhật chung | Dev3 | `app-dung-khung`, `contracts-file-mau` | Lõi |
| `app-room-tai-du-lieu` | SQLite, WorkManager tải file hằng ngày, đọc kho tri thức đóng gói | Dev3 | `app-dung-khung`, `contracts-file-mau` | Lõi |
| `app-che-do-demo` | Bộ phát lại 365 ngày, đọc gói demo đóng gói trong app | Dev3 | `app-dong-ho-dung-chung` (chạy trước bằng file mẫu) | Lõi |
| `app-thanh-tua` | Logic chạy / dừng / tua, tự dừng ở ngày sự kiện; giới hạn nhịp làm mới widget | Dev4 | `app-dong-ho-dung-chung`, `app-che-do-demo` | Lõi |
| `app-ui-thanh-tua` | Giao diện thanh tua theo nơi đặt đã chốt | Dev4 | `app-thanh-tua`, `docs-chot-4-chi-tiet-demo` | Lõi |
| `pipeline-ingest-thoi-tiet` | POWER đủ biến, IMERG, SMAP cho thửa mẫu | Dev1 | `pipeline-power-thua-mau`, `docs-chot-4-chi-tiet-demo` | Lõi |
| `pipeline-ingest-appeears` | HLS, `MOD13Q1` qua AppEEARS (gộp luôn ECOSTRESS, `MOD16A2GF` vào cùng yêu cầu) | Dev1 | `pipeline-dung-khung`, `docs-chot-4-chi-tiet-demo` | Lõi |
| `ai-prompt-eval` | Prompt, ca kiểm thử cho từng luật trong 6 luật | Dev3 + Nông học | `contracts-file-mau`, `knowledge-kho-cay` | Lõi |

### Giai đoạn 2: lõi tính năng

| Mã | Việc | Vai trò | Chờ | Mức |
|---|---|---|---|---|
| `pipeline-chi-so-thoi-tiet` | Giai đoạn sinh trưởng (GDD), lệch tiến độ, thiếu hụt nước, rủi ro nhiệt và mặn, mưa và ngày nóng so với mọi năm, xác suất theo khí hậu nền | Dev2 | `pipeline-ingest-thoi-tiet`, `knowledge-kho-cay`, `knowledge-nguon-dia-phuong` | Lõi |
| `pipeline-chi-so-ve-tinh` | Dị thường NDVI (kèm độ xanh mọi năm), nước trên ruộng, mốc vụ, đoán cây đang trồng (lúa hay cây màu, cho bước xác nhận cây), tần suất ngập, ký ức thiệt hại | Dev2 | `pipeline-ingest-appeears` | Lõi |
| `pipeline-nguy-co-benh` | Nguy cơ từng bệnh lúa mỗi ngày, có xét dự báo mưa, ẩm vài ngày tới | Dev2 | `pipeline-chi-so-thoi-tiet`, `knowledge-kho-benh-lua`, `knowledge-nguon-dia-phuong` | Lõi |
| `pipeline-export` | Xuất file chỉ số hằng ngày theo contracts | Dev2 | `contracts-file-mau`, một chỉ số bất kỳ (thêm dần) | Lõi |
| `pipeline-goi-demo` | Gói 365 ngày theo luật không nhìn trước, có test kiểm luật này | Dev1 | `pipeline-export`, `docs-chot-4-chi-tiet-demo` | Lõi |
| `pipeline-nhan-dien-cay` | Nhận diện nhóm cây từ vệ tinh (tầng 1), so ruộng xung quanh cùng cây, dải vụ cho Sổ đất; đưa vào gói demo (thêm) | Dev2 | `pipeline-chi-so-ve-tinh`, `pipeline-goi-demo` | Lõi |
| `pipeline-chay-hang-ngay` | Lịch chạy mỗi ngày; đẩy file chỉ số lên Firebase Hosting (gói Spark, giới hạn số bản lưu lại để không vượt 10 GB) | Dev1 + Dev2 | `pipeline-export` | Đủ |
| `repo-firebase` | Tạo dự án Firebase gói Spark: Hosting, FCM; khóa tài khoản dịch vụ để trong secret của chỗ chạy pipeline | Dev1 | | Đủ |
| `pipeline-gui-fcm` | Sau mỗi lần chạy, gửi tin FCM tới topic của thửa: "có dữ liệu mới" và tin khẩn | Dev1 | `pipeline-chay-hang-ngay`, `repo-firebase` | Đủ |
| `app-luat-sinh-viec` | 3–5 luật sinh việc, mỗi việc có 1–3 phương án, mỗi phương án có dấu hiệu kiểm; cảnh báo 3 mức; cảnh báo bệnh chung trong bản tin sáng vào ngày có nguy cơ | Dev3 | `app-dong-ho-dung-chung`, `app-room-tai-du-lieu`, `knowledge-kho-viec` | Lõi |
| `app-moc-quyet-dinh` | Mốc quyết định, bảng chuyển đổi, khóa nhánh | Dev3 | `app-luat-sinh-viec` | Lõi |
| `app-goi-ai` | Gọi model, kiểm 6 luật, soạn lại, quay về dự phòng | Dev3 | `ai-prompt-eval`, `docs-chot-4-chi-tiet-demo` | Đủ |
| `ai-ket-qua-du-phong` | Kết quả soạn sẵn cho từng mốc của năm demo, Nông học duyệt câu chữ | Dev3 + Nông học | `ai-prompt-eval`, `pipeline-goi-demo` | Lõi |
| `app-ui-cai-dat` | Chọn ruộng trên bản đồ và kéo ô lưới phủ khu ruộng; xác nhận cây, chọn ưu tiên; xin quyền; gắn widget một chạm | Dev4 | `app-nguon-du-lieu-gia`, quyết định bản đồ nền (mục 6) | Đủ |
| `app-ui-so-do-vu` | Tab Hôm nay, tab Sơ đồ vụ (có ba nhánh vụ tới) và thẻ việc | Dev4 | `app-nguon-du-lieu-gia` | Lõi |
| `app-ui-tinh-trang-cay` | Tab Tình trạng cây: biểu đồ và số so với mọi năm | Dev4 | `app-nguon-du-lieu-gia` | Đủ |
| `app-ui-so-dat` | Tab Sổ đất: trạng thái 3 mức, các vụ gần nhất, từng dòng có nguồn | Dev4 | `app-nguon-du-lieu-gia` (chạy trước bằng file mẫu), `pipeline-so-dat` | Đủ |
| `app-ui-3-cach-lam` | Màn hình 3 cách làm | Dev4 | `app-nguon-du-lieu-gia`, `contracts-file-mau` | Lõi |
| `app-ui-the-benh-khai-niem` | Thẻ bệnh, chữ gạch chân, nút "Vì sao?" | Dev4 | `app-nguon-du-lieu-gia`, `knowledge-kho-benh-lua`, `knowledge-khai-niem` | Đủ |
| `app-thong-bao` | 4 loại thông báo có nút; N3 thông báo ghim | Dev4 | `app-dong-ho-dung-chung` | Lõi |
| `app-thong-bao-che-do-demo` | Thông báo theo ngày giả lập: nút chọn lưu đúng ngày demo, bản tin hiện khi tua tới, cùng sự kiện không kêu lại | Dev4 + Dev3 | `app-che-do-demo` | Lõi |
| `app-widget` | Widget 4×2 trước, rồi 2×2; viết bằng Kotlin Glance, nhận dữ liệu từ Flutter qua `home_widget` | Dev4 | `app-dong-ho-dung-chung` | Lõi |
| `app-doc-to-chu-to` | N2 biểu tượng việc và chữ to (N1 đọc to đã bỏ) | Dev4 | `app-ui-so-do-vu` | Đủ |
| `app-nhan-fcm` | Nhận tin FCM khi app tắt: tin "có dữ liệu mới" gọi hàm cập nhật chung, tin khẩn hiện ngay | Dev3 | `app-dong-ho-dung-chung`, `repo-firebase` | Đủ |
| `app-phan-hoi-tu-kiem` | Nút chọn phương án (thông báo, widget, thẻ việc) và bảng khớp với mốc vụ vệ tinh | Dev3 (luật) + Dev4 (nút) | `app-luat-sinh-viec`, `pipeline-chi-so-ve-tinh` | Lõi |
| `app-xuat-ban-chup-web` | App xuất dữ liệu widget và danh sách thông báo của từng ngày demo cho bản web, bằng đúng bộ máy của app | Dev3 + Dev4 | `app-che-do-demo` (chạy trước bằng file mẫu) | Đủ |
| `web-ban-du-phong` | Mô phỏng màn hình khóa và widget theo gói demo; dựng tiếp từ prototype web ngày , thay số minh họa bằng dữ liệu app xuất | Dev4 | `contracts-file-mau` (chạy trước bằng file mẫu), `pipeline-goi-demo`, `app-xuat-ban-chup-web` | Đủ |

### Giai đoạn 3: phần thêm, đúng thứ tự 2–5 của bảng 48 giờ

| Thứ tự | Mã | Việc | Vai trò | Chờ |
|---|---|---|---|---|
| 2 | `pipeline-radar` | Radar OPERA `RTC-S1`: nước trên ruộng và mốc vụ mùa mưa; chỉnh ngưỡng bằng HLS (khoảng nửa ngày công) | Dev1 + Dev2 | `pipeline-chi-so-ve-tinh` |
| 3 | `pipeline-so-dat` | Sổ đất: cường độ canh tác, đốt rơm (FIRMS), nền đất (SoilGrids) | Dev2 + Nông học | `pipeline-chi-so-ve-tinh` |
| 4 | `pipeline-ruong-xung-quanh` | Ruộng xung quanh còn ngập, luật thửa nhỏ | Dev2 | `pipeline-radar` (dùng lại chỉ số nước) |
| 5 | `pipeline-ecostress` | Stress nước cây màu, xác nhận thiếu hụt nước | Dev2 | `pipeline-ingest-appeears`, `pipeline-chi-so-thoi-tiet` |

Ba việc sau vẫn thuộc phạm vi bản nộp. Chúng chỉ làm sau phần lõi:
- Sổ đất, ruộng xung quanh: đưa vào đầu vào của AI và vào khóa nhánh trong `app-moc-quyet-dinh`.
- Radar: làm tăng độ tin cậy cho `app-phan-hoi-tu-kiem` trong mùa mưa.

### Giai đoạn 4: chốt bản demo và nộp

| Mã | Việc | Vai trò | Chờ |
|---|---|---|---|
| `submission-thu-may-that` | Thử demo trên điện thoại thật, cả máy Xiaomi hoặc Oppo; ghi lỗi thành issue | Bài nộp | `app-che-do-demo`, `app-thong-bao`, `app-widget` |
| `submission-quay-video` | Quay và dựng video theo kịch bản | Bài nộp | `submission-sua-kich-ban`, `submission-thu-may-that`, `ai-ket-qua-du-phong` |
| `submission-trang-mo-ta` | Trang mô tả dự án; ghi rõ chỗ dùng quan trắc cộng sai số thay cho dự báo lịch sử | Bài nộp | `submission-kiem-tra-quy-dinh`, `pipeline-goi-demo` |

---

## 4. Đường găng

Chuỗi dài nhất, chậm một chỗ là chậm cả demo:

```
chốt tỉnh ──▶ ingest AppEEARS ──▶ chỉ số vệ tinh ──▶ export ──▶ gói demo ──▶ kết quả AI lưu sẵn ──▶ quay video
 │
 đồng hồ dùng chung ──▶ phát lại demo ─────┘
```

Cách giữ đường găng ngắn:
- **Chốt tỉnh ngay.** Mọi việc lấy dữ liệu đều chờ tọa độ thửa mẫu.
- **Gửi yêu cầu AppEEARS sớm.** AppEEARS xử lý yêu cầu trong vài giờ, không trả ngay **[chưa xác minh thời gian chờ]**. Gửi một lần đủ HLS, `MOD13Q1`, ECOSTRESS, `MOD16A2GF`.
- **`pipeline-export` xuất dần.** Có chỉ số nào xuất chỉ số đó, đừng chờ đủ cả bộ. Gói demo bản đầu có thể chỉ gồm chỉ số thời tiết và NDVI MODIS.
- **App chạy bằng file mẫu** cho tới khi có gói demo 365 ngày. Đổi sang gói dữ liệu hoàn chỉnh chỉ là đổi file đầu vào.

---

## 5. Làm song song mà không chờ nhau

| Ai | Bắt đầu ngay bằng | Chờ cái gì thật | Thay khi có |
|---|---|---|---|
| Dev3 | File mẫu trong `contracts/` | File chỉ số thật từ Dev2 | `pipeline-export` |
| Dev4 | `app-nguon-du-lieu-gia` | Luật và trạng thái thật từ Dev3 | `app-luat-sinh-viec` |
| Dev4 (web) | File mẫu trong `contracts/` | Gói demo thật | `pipeline-goi-demo` |
| Dev3 (AI) | Kết quả lưu sẵn viết tay | Model đã chốt | `app-goi-ai` |
| Dev2 | Dữ liệu POWER của một điểm tạm | Tọa độ thửa mẫu | `docs-chot-4-chi-tiet-demo` |
| Nông học | Số liệu chung của ĐBSCL | Tỉnh đã chốt, để lấy lịch thời vụ và bản tin tỉnh | `docs-chot-4-chi-tiet-demo` |

---

## 6. Quyết định chặn việc

| Quyết định | Chặn | Ai quyết |
|---|---|---|
| Tỉnh, thửa mẫu | Mọi việc `pipeline-ingest-*`, `knowledge-nguon-dia-phuong` | Cả nhóm |
| Năm demo | `pipeline-goi-demo`, `ai-ket-qua-du-phong`, kịch bản video | Cả nhóm |
| Nơi đặt thanh tua | `app-ui-thanh-tua` | Cả nhóm |
| ~~Model AI~~ (đã chốt : Gemini) | | |
| Chỗ chạy pipeline (file chỉ số đã chốt: Firebase Hosting) | `pipeline-chay-hang-ngay` (không chặn demo) | Dev1 |
| Cách điền kho tri thức (CSV hay JSON) | Dev2 đọc được `knowledge/` | Nông học + Dev2 |
| Bản đồ nền cho màn hình chọn ruộng (ảnh vệ tinh nào, có cần khóa API không) và cách kéo khung ranh thửa khớp ô 30 m HLS và lưu Firestore | `app-ui-cai-dat`, hợp đồng `field.example.json` | Dev4 + Dev1 |
