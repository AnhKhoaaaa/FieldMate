# Phân công theo 5 Luồng Độc Lập (Zero-Conflict Workstreams)

> **Cập nhật 14/11/2026:** Chuyển từ mô hình chia cứng 6 người (4 dev cố định) sang **5 Luồng Độc Lập hoàn toàn về thư mục và file (0% Merge Conflict)**. Dù team có 2, 3, 4 người hay làm việc song song với Coding Agent đều có thể ghép luồng linh hoạt mà không giẫm chân lên nhau.

Chi tiết checklist từng giờ và phiếu giao việc cụ thể cho giai đoạn nước rút 10 tiếng nằm trong tài liệu nội bộ `TEAM_10H_SPRINT_ASSIGNMENT.md`.

---

## 1. Bảng Ranh giới Sở hữu File (File Ownership Matrix)

| Luồng | Vai trò chính | Thư mục / File sở hữu độc quyền | Không được phép sửa | Việc cốt lõi (Định hướng mới) |
|---|---|---|---|---|
| **Luồng A** | **Nông học, Dữ liệu Mekong Rynan & Công thức MCDA** | `knowledge/`, `docs/02-nghien-cuu/` | `pipeline/`, `app/`, `contracts/`, `submission/` | Chốt thông số định lượng có nguồn cho **cây Lúa** và **3–4 phương án luân canh Trà Cú** (nước $m^3/\text{ha}$, đạm $\pm\text{kg N/ha}$, ngưỡng chịu mặn $\text{‰}$, lợi nhuận). Chuẩn hóa dữ liệu trạm **Mekong Rynan IoT** (độ mặn cống, thủy triều, pH/EC, bẫy đèn rầy nâu) đồng bộ mùa khô 2019–2020. Chốt **Công thức MCDA** và chuỗi 6–8 nhiệm vụ đồng hành suốt vụ lúa. |
| **Luồng B** | **Python Pipeline, Độ phân giải NASA & Gói Demo 366 ngày** | `pipeline/`, `contracts/daily-indices.schema.json`, `contracts/daily-indices.example.json`, `app/assets/demo/` *(chỉ file export)* | `app/lib/`, `knowledge/`, `submission/` | Kiểm toán và sửa các lỗi độ phân giải NASA: bỏ NASADEM/SRTM sai số mét khỏi phép đo thửa (dùng `flood_frequency`), sửa `peers.py` từ đếm "ruộng" sang độ đồng pha cánh đồng $500\text{ m}$ và bỏ dùng `peer_ndvi_gap` kích hoạt bệnh cho thửa $< 0.5\text{ ha}$, làm rõ giới hạn SMAP ($9\text{ km}$), POWER ($50\text{ km}$), HLS ($30\text{ m}$ cụm ruộng) và OPERA Radar khi giao tán. Nạp dữ liệu Mekong Rynan (`ingest/rynan.py`) và chạy `demo/build_year.py` xuất gói 366 ngày. |
| **Luồng C** | **App Logic: MCDA Engine, Mở khóa 365 ngày & Nhiệm vụ Lúa** | `app/lib/domain/`, `app/lib/ai/`, `app/lib/data/`, `app/lib/knowledge/`, `app/lib/app/providers.dart`, `app/assets/knowledge/catalog.json`, `app/test/` | `app/lib/ui/`, `app/lib/l10n/`, `pipeline/`, `contracts/` | **Loại bỏ hoàn toàn LLM (Gemini)**; chuyển `PlanComposer` sang **Công thức Chấm điểm Đa tiêu chí (MCDA) + Sinh văn bản Kiểm soát (Deterministic NLG)**. Gỡ cơ chế cấm thuật ngữ cực đoan. Mở khóa màn hình Luân canh cho mọi ngày trong năm (bỏ chặn 21 ngày). Bổ sung kho nhiệm vụ đồng hành vụ Lúa (canh mặn, GDD, rút nước AWD, chuẩn bị đất cho cây luân canh đã chọn). |
| **Luồng D** | **Flutter UI/UX: Ma trận Luân canh, Thẻ Khoa học & Đồng hành** | `app/lib/ui/`, `app/lib/l10n/` | `app/lib/domain/`, `app/lib/ai/`, `app/lib/data/`, `pipeline/` | Mở khóa giao diện `PlanScreen` và `FlowTab`, thêm nút chuyển nhanh ưu tiên (*An toàn* $\leftrightarrow$ *Lời nhiều*). Dựng **Bảng So sánh Định lượng (Trade-off Matrix)** 3 phương án A, B, C. Dựng **Thẻ Minh bạch Độ phân giải & Thuật ngữ NASA/Rynan** (không cấm chữ `NDVI`, `ET0`, `SMAP`, `EC` mà giải thích trực tiếp). Hiển thị thông số cống Mekong Rynan trên `TodayTab`. Đảm bảo Responsive cho Flutter Web & Android. |
| **Luồng E** | **Bài nộp, Kịch bản 30s, Slide & Kiểm thử E2E** | `submission/`, `README.md` | `pipeline/`, `app/lib/`, `contracts/` | Đồng bộ `kich-ban-thuyet-trinh.*` và `presentation.html` theo đúng sự thật kỹ thuật: không quảng cáo GenAI/LLM, nhấn mạnh **Data Fusion 3 tầng** (NASA EO + Mekong Rynan + Nông học) và sự trung thực về độ phân giải ($30\text{ m}$ cụm ruộng, $9\text{ km}$ SMAP, giới hạn radar khi giao tán). Kiểm thử toàn diện bản web trên Firebase Hosting (`https://field-mate.web.app`) và quay video demo 30 giây. |

---

## 2. Sơ đồ Phối hợp & Điểm Đồng bộ (Sync Points)

```
Luồng A (Tri thức Lúa, MCDA, Rynan specs) ──┬──▶ Luồng B (Nạp pipeline & build 366 ngày)
                                             └──▶ Luồng C (Cài đặt MCDA & Kho nhiệm vụ)

Luồng B (contracts/daily-indices.schema.json) ──▶ Luồng C (Đọc chỉ số mặn/rầy từ Rynan)

Luồng C (PlanOption + ScoreBreakdown + Mở 365d) ─▶ Luồng D (Vẽ Ma trận 3 phương án & UI)

Luồng B + C + D (Bản Web live trên Firebase) ────▶ Luồng E (Test E2E, Quay video 30s, Slide)
```

### Quy tắc để Không Ai Phải Chờ Ai
1. **Giờ 0 – Giờ 2 (Điểm đồng bộ 1):** Luồng B chốt danh sách key JSON mới trong `contracts/daily-indices.schema.json` ngay từ đầu để Luồng C đọc sẵn bằng parser trước khi gói 366 ngày build xong.
2. **Giờ 0 – Giờ 2 (Điểm đồng bộ 2):** Luồng C giữ nguyên hoặc bổ sung trường tùy chọn trên `PlanOption` để Luồng D dựng trước Widget Ma trận So sánh song song trên dữ liệu mẫu.
3. **Mỗi Luồng tạo 1 nhánh Git riêng** từ `main` và mở Pull Request tách biệt. Không chỉnh sửa chéo file ngoài phạm vi Luồng của mình.

---

## 3. Gợi ý Ghép người Linh hoạt (Không ép cứng 4–6 người)

* **Team 2 người (1 Dev + 1 Nông học/Pitch) + Coding Agents:**
  - *Nông học/Pitch:* Chạy **Luồng A** (nửa đầu) $\rightarrow$ **Luồng E** (nửa sau).
  - *Dev + Agent 1:* Chạy **Luồng B**.
  - *Dev + Agent 2:* Chạy **Luồng C** $\rightarrow$ **Luồng D**.
* **Team 3 người (2 Dev + 1 Nông học/Pitch) + Coding Agents:**
  - *Nông học/Pitch:* **Luồng A** $\rightarrow$ **Luồng E**.
  - *Dev 1 (Python/Data):* **Luồng B**.
  - *Dev 2 (Flutter/App):* **Luồng C** $\rightarrow$ **Luồng D**.
* **Team 4–5 người trở lên:** Chia đều mỗi người phụ trách 1 Luồng độc lập (A, B, C, D, E), kiểm thử và merge tuần tự từ Luồng A $\rightarrow$ B $\rightarrow$ C $\rightarrow$ D $\rightarrow$ E trước khi deploy `flutter build web --release` lên Firebase Hosting.
