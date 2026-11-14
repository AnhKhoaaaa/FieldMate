# Phân công: 6 người, 4 người code

Đây là **đề xuất**. Nhóm điền tên vào cột "Người", đổi việc qua lại cho hợp sức từng người, rồi sửa file này.

Cách chia: 2 người code phần dữ liệu (pipeline Python), 2 người code app Android. Mỗi người sở hữu thư mục riêng để ít đụng nhau. Hai người không code giữ phần nội dung nông học và bài nộp; đây là hai phần mà đề Field Shift chấm kỹ (bằng chứng, độ bất định, chỗ cần chuyên gia địa phương).

## 1. Vai trò

| Mã | Vai trò | Người | Thư mục phụ trách | Việc chính |
|---|---|---|---|---|
| **Dev1** | Dữ liệu NASA & Pre-processing | | `pipeline/ingest/`, `pipeline/demo/` | Đăng ký Earthdata Login. Tiền xử lý dữ liệu viễn thám NASA cho thửa mẫu Trà Cú (2019–2020): POWER, SMAP L4, HLS, OPERA RTC-S1. Đóng gói chuỗi 365 ngày theo luật không nhìn trước vào file JSON assets. Không cần dựng server chạy ngầm. |
| **Dev2** | Chỉ số & Contracts | | `pipeline/indices/`, `pipeline/export/`, `contracts/` | Tính các chỉ số nông học: GDD, thiếu hụt nước, dị thường NDVI, nước trên ruộng, rủi ro nhiệt/mặn, nguy cơ 9 bệnh lúa. Đảm bảo toàn vẹn dữ liệu xuất ra theo chuẩn `contracts/`. |
| **Dev3** | App Core, State & Web Build | | `app/lib/` (core/state), `ai/`, `contracts/` | Dựng project Flutter. Quản lý trạng thái bằng Riverpod, bộ điều khiển thời gian mô phỏng `SimulationClock` nạp dữ liệu offline từ assets. Tích hợp Gemini API gọi 3 phương án luân canh (kèm bộ kiểm 6 luật). Biên dịch Flutter Web và deploy lên Firebase Hosting. |
| **Dev4** | UI Responsive & Widgets | | `app/lib/ui/`, `app/android/` | Thiết kế giao diện 4 tab co giãn Responsive (Desktop Web cho BGK, Mobile cho nông dân). Màn hình chọn ranh thửa vệ tinh. Android Glance Widget cho bản APK quay video. Đảm bảo giao diện mộc mạc, minh bạch, loại bỏ mọi chiêu trò AI slop / live badge giả tạo. |
| **Nông học** | Nông học và nội dung | | `knowledge/` | Hoàn thiện kho 7 cây, bảng chuyển đổi 12 quy tắc, kho 9 bệnh lúa có ảnh và trích dẫn khoa học. Soát câu từ hiển thị đảm bảo dễ hiểu cho nông dân. |
| **Bài nộp** | Thuyết trình, bài nộp, kiểm thử | | `submission/` | Soạn kịch bản video 30 giây (3 khoảnh khắc vàng). Quay và dựng video. Viết trang mô tả dự án theo chuẩn NASA Space Apps Challenge. Kiểm thử link Web trên Firebase Hosting và APK trên máy thật. |

Mỗi thư mục có README ghi rõ việc cần làm và đầu vào, đầu ra.

Bảng việc chia theo nhóm FE, BE, Data, Demo, có ô đánh dấu khi xong: [tien-do/bang-viec.md](tien-do/bang-viec.md).

## 2. Ai đưa gì cho ai

```
Nông học ──(kho 7 cây, 9 bệnh, ma trận luân canh)──▶ Dev2, Dev3, Dev4
Dev1 ──(dữ liệu NASA 365 ngày Trà Cú)──▶ Dev2 ──(gói JSON hợp đồng)──▶ Dev3 (State/SimulationClock)
Dev3 + Dev4 ──(100% Responsive Flutter)──▶ Flutter Web (Firebase Hosting) & Android APK (Video 30s)
Dev3 + Nông học ──(prompt Gemini + 6 luật guardrail)──▶ duyệt chung
Cả nhóm ──(ảnh chụp màn hình, số liệu demo)──▶ Bài nộp (Submission)
```

**Nguyên tắc phối hợp tinh gọn:**
- Dev1 & Dev2 chuẩn bị gói dữ liệu Trà Cú đúng chuẩn schema trong `contracts/`.
- Dev3 & Dev4 dùng chung một codebase Flutter: Dev3 quản lý logic nạp dữ liệu và đồng hồ mô phỏng, Dev4 thiết kế giao diện co giãn hiển thị đẹp trên cả Desktop Web (cho BGK) lẫn điện thoại Android (quay video).
- Không duy trì hai bộ code riêng cho Web và App. Bản web deploy lên Firebase Hosting chính là bản Flutter Web.

## 3. Bốn chi tiết tài liệu ý tưởng còn để mở

Ý tưởng đã chốt trong [tài liệu hệ thống hóa ý tưởng](01-y-tuong/he-thong-hoa-y-tuong.md). Tài liệu chỉ còn để mở 4 chi tiết của bản demo (mục 1 và 14):

| Chi tiết | Ảnh hưởng tới | Các lựa chọn ở |
|---|---|---|
| Tỉnh đặt thửa mẫu | Dev1 (lấy dữ liệu chỗ nào), Nông học (lịch thời vụ, bản tin tỉnh nào) | Mục 12 của tài liệu ý tưởng |
| Năm demo | Dev1 (gói lịch sử), Bài nộp (câu chuyện video) | Mục 11.2 |
| Nơi đặt thanh tua 365 ngày | Dev3, Dev4 | Mục 11.1, cách (a), (b), (c) |
| ~~Model AI~~ | Đã chốt: Gemini, tạm dùng `gemini-2.5-flash` | Mục 1, 4 |

Chốt xong chi tiết nào thì ghi vào bảng ở mục 1 của tài liệu ý tưởng, kèm ngày. Các việc kỹ thuật chưa quyết (chỗ chạy pipeline) nằm ở mục 6 của [kien-truc.md](kien-truc.md).

## 4. Kế hoạch phối hợp theo giai đoạn

| Giai đoạn | Nhiệm vụ chính |
|---|---|
| **Khởi động & Thiết lập** | Phân vai trò trong nhóm (Dev1..Dev4, Nông học, Bài nộp). Thiết lập môi trường và tài khoản: Earthdata Login, Firebase gói Spark, Gemini API key. Chốt các thông số demo (thửa mẫu Trà Cú, năm demo 2019–2020). Thống nhất định dạng hợp đồng dữ liệu trong `contracts/`. |
| **Phát triển cốt lõi** | Dev1 & Dev2: Kéo dữ liệu NASA (POWER, HLS, OPERA RTC-S1, SMAP L4), tính toán các chỉ số và xuất file JSON. Dev3 & Dev4: Triển khai app Flutter Android, tích hợp AI đề xuất 3 cách làm, giao diện 4 tab, thông báo đẩy và Android widget (Glance). Nông học: Hoàn thiện tri thức cây trồng, bảng chuyển đổi và kho bệnh lúa. |
| **Tích hợp & Bài nộp** | Ghép nối dữ liệu chuỗi 365 ngày vào app. Kiểm thử toàn diện kịch bản demo trên thiết bị thật. Quay video thuyết trình, dựng clip demo, chụp ảnh màn hình và hoàn thiện trang mô tả dự án theo chuẩn NASA Space Apps Challenge. |
