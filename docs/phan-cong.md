# Phân công: 6 người, 4 người code

Đây là **đề xuất**. Nhóm điền tên vào cột "Người", đổi việc qua lại cho hợp sức từng người, rồi sửa file này.

Cách chia: 2 người code phần dữ liệu (pipeline Python), 2 người code app Android. Mỗi người sở hữu thư mục riêng để ít đụng nhau. Hai người không code giữ phần nội dung nông học và bài nộp; đây là hai phần mà đề Field Shift chấm kỹ (bằng chứng, độ bất định, chỗ cần chuyên gia địa phương).

## 1. Vai trò

| Mã | Vai trò | Người | Thư mục phụ trách | Việc chính |
|---|---|---|---|---|
| **Dev1** | Dữ liệu NASA | | `pipeline/ingest/`, `pipeline/demo/` | Đăng ký Earthdata Login, AppEEARS. Lấy dữ liệu cho thửa mẫu: POWER, IMERG, SMAP L4, HLS, `MOD13Q1`. Chạy theo lịch mỗi ngày. Ghi độ trễ của từng nguồn. Dựng gói dữ liệu lịch sử cho năm demo theo luật không nhìn trước (mục 11.1). Thu thập dự báo mặn và thời tiết địa phương cùng Nông học. |
| **Dev2** | Chỉ số | | `pipeline/indices/`, `pipeline/export/`, `contracts/` (cùng Dev3) | Tính 6–8 chỉ số của bản nộp (mục 3 và 14): giai đoạn sinh trưởng, thiếu hụt nước, dị thường NDVI, nước trên ruộng, rủi ro mặn hoặc nhiệt, ký ức thiệt hại, xác suất theo khí hậu nền, nguy cơ từng bệnh lúa. Phát hiện mốc vụ từ vệ tinh (gieo, gặt) để app tự kiểm việc đã làm (mục 8.2). Xuất file chỉ số hằng ngày theo `contracts/`. |
| **Dev3** | App lõi và AI | | `app/` (phần dữ liệu, luật, chạy nền), `ai/`, `contracts/` (cùng Dev2), `firebase.json` | Dựng project Flutter (build web và Android). Cấu hình Flutter Web và deploy Firebase Hosting (đổi 14/11/2026). SQLite, WorkManager tải bản mới mỗi ngày. 3–5 luật sinh việc và cảnh báo. Mốc quyết định, bảng chuyển đổi. Gọi AI soạn 3 cách làm, code kiểm lại, kết quả dự phòng (mục 4). Phương án của từng việc, nông hộ chọn trong bản tin sáng, và bước khớp với vệ tinh (mục 8). Bộ phát lại 365 ngày (mục 11). |
| **Dev4** | Giao diện, thông báo, widget | | `app/` (phần giao diện, thông báo, widget), `app/web/` | Các màn hình Flutter: cài đặt, 4 tab (Hôm nay, Sơ đồ vụ, Tình trạng cây, Sổ đất), 3 cách làm, thẻ việc, thẻ bệnh, thẻ giải thích khái niệm. 4 loại thông báo (mục 7.2). Widget 2 cỡ viết bằng Kotlin Glance, nhận dữ liệu từ Flutter (mục 7.3). N2 biểu tượng và chữ to, N3 thông báo ghim (mục 15.1). Thanh tua demo. Giao diện co giãn cho máy tính của Ban giám khảo (đổi 14/11/2026). |
| **Nông học** | Nông học và nội dung | | `knowledge/` | Hoàn thiện kho 2–3 cây (mục 5), bảng chuyển đổi (5.3), kho bệnh lúa 4–6 bệnh có ảnh (9.2–9.3), danh sách khái niệm (10.3). Tìm nguồn địa phương: dự báo mặn SIWRR, bản tin sâu bệnh của Chi cục Trồng trọt và BVTV, lịch thời vụ tỉnh. Thay số **[chưa xác minh]** bằng số có nguồn. Duyệt câu chữ của thông báo và của AI cho mộc mạc. |
| **Bài nộp** | Thuyết trình, bài nộp, kiểm thử | | `submission/` | Sửa kịch bản cho khớp tài liệu ý tưởng (kịch bản bám sát tài liệu ý tưởng). Quay và dựng video. Viết trang mô tả dự án theo mẫu của Space Apps. Thử demo trên thiết bị Android, ghi lỗi thành issue. Theo dõi tiến độ trên GitHub Issues. Đối chiếu tab Resources của đề, cập nhật các bộ dữ liệu mới nếu có. |

Mỗi thư mục có README ghi rõ việc cần làm và đầu vào, đầu ra.

Bảng việc chia theo nhóm FE, BE, Data, Demo, có ô đánh dấu khi xong: [tien-do/bang-viec.md](tien-do/bang-viec.md).

## 2. Ai đưa gì cho ai

```
Nông học ──(kho cây, kho bệnh, khái niệm)──▶ Dev2, Dev3, Dev4
Dev1 ──(dữ liệu đã cắt theo thửa)──▶ Dev2 ──(file chỉ số hằng ngày)──▶ Dev3 ──(trạng thái màn hình)──▶ Dev4
Dev1 ──(gói dữ liệu 365 ngày)──▶ Dev3 (bộ phát lại, bản web), Dev4 (giao diện)
Dev3 + Nông học ──(prompt, câu chữ AI)──▶ duyệt chung
Cả nhóm ──(ảnh chụp màn hình, số liệu demo)──▶ Bài nộp
```

**Để không ai phải chờ ai:**

- Ngày đầu, Dev2 và Dev3 viết tay file mẫu `contracts/*.example.json`. Dev3 dựng khung app trên file hợp đồng mẫu contracts/ trong lúc Dev1, Dev2 chuẩn bị pipeline dữ liệu vệ tinh.
- Dev3 làm sẵn một nguồn dữ liệu giả cho giao diện, để Dev4 dựng màn hình mà không chờ phần lõi.
- Nông học điền kho tri thức theo mẫu trong `knowledge/README.md`; Dev2 lo chuyển sang định dạng máy đọc.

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
