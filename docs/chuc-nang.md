# Chức năng của Trợ lý mùa vụ

Bảng tổng hợp chức năng của app và luồng dữ liệu tóm tắt bằng chữ, kèm định hướng triển khai. Sơ đồ vẽ chi tiết: `docs/so-do-luong.md`. Ý tưởng gốc và các điều đã chốt: `docs/01-y-tuong/he-thong-hoa-y-tuong.md`. Kiến trúc: `docs/kien-truc.md`. Tiến độ chi tiết: `docs/tien-do/bang-viec.md`.

**Phân loại phạm vi tính năng:**
- **[MVP]**: Tính năng trọng tâm hoàn thiện trong khuôn khổ hackathon.
- **[Mở rộng]**: Tính năng bổ trợ hoàn thiện trải nghiệm người dùng.
- **[Sau thi]**: Định hướng mở rộng khi triển khai diện rộng.

Hệ thống thiết kế theo nguyên tắc "Hai chế độ, một bộ máy" (luật cứng 6): **chế độ vận hành trực tiếp** (lấy dữ liệu NASA mới mỗi ngày cho từng thửa ruộng) và **chế độ demo mô phỏng** (phát lại chuỗi dữ liệu 365 ngày của thửa mẫu Trà Cú 2019–2020) đều chia sẻ chung logic tính chỉ số, luật cảnh báo và giao diện.

## 1. Chức năng

| # | Loại | Chức năng | Nông hộ thấy gì | Vị trí trong app | Phạm vi | Yêu cầu kỹ thuật & Dữ liệu |
|---|---|---|---|---|---|---|
| 1 | Chính | **Báo việc cần làm mỗi ngày** | Việc hôm nay kèm lý do và 2–3 phương án để chọn một trước khi làm (cho nước, bón thúc, dặm tỉa, tháo nước trước gặt…) | Tab Hôm nay, thẻ việc, bản tin sáng, widget | [MVP] | Kích hoạt bộ luật hành động cơ bản: nhiệt ngày, mưa tích lũy, giai đoạn sinh trưởng lúa |
| 2 | Chính | **Cảnh báo rủi ro** | Tin khẩn ngoài giờ bản tin khi có rủi ro gấp: nắng nóng lúc lúa trổ, thiếu nước, mưa lớn | Thông báo khẩn, thẻ việc mức khẩn | [MVP] | Tích hợp ngưỡng thời tiết cực đoan từ NASA POWER và dự báo mưa lớn |
| 3 | Chính | **Báo trước bệnh cây** | Bệnh có khả năng xảy ra theo mùa, giai đoạn cây và thời tiết; mức theo dõi, chuẩn bị, khẩn; thẻ bệnh có ảnh, nguyên nhân, cách phòng | Tab Hôm nay, Sơ đồ vụ (giai đoạn dễ nhiễm), thẻ bệnh, bản tin sáng | [MVP] | Kho bệnh lúa cốt lõi (đạo ôn, cháy bìa lá, đốm vằn), quy đổi ngưỡng nguy cơ |
| 4 | Chính | **3 cách làm cho vụ tới** | Khoảng 3–4 tuần trước gặt: 3 cách làm (giữ lúa, đổi cây màu…), mỗi cách có lịch, vì sao, được gì cho đất, rủi ro, cần chuẩn bị | Màn hình 3 cách làm, Sơ đồ vụ (nhánh vụ tới, "nên đổi", "khóa") | [MVP] | Tích hợp prompt AI Gemini kèm bộ kiểm tra 6 luật và kịch bản dự phòng |
| 5 | Chính | **Nhận diện nhóm cây từ vệ tinh** | Lúc cài đặt: "Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng 15/6… Ruộng đang trồng lúa, phải không?"; lịch sử vụ; so với ruộng xung quanh | Bước 2 cài đặt, Sổ đất (dải vụ), tab Tình trạng, kiểm lại cây đã chọn | [MVP] | Tầng 1: luật chu kỳ sinh trưởng dựa trên đường cong NDVI, EVI và cờ ngập LSWI |
| 6 | Chính | **Sổ đất** | Lúa liền mấy vụ, đất nghỉ bao nhiêu ngày mỗi năm, vụ cây màu trong 5 năm, ngập ngoài vụ, trạng thái đất 3 mức, dải 15 vụ | Tab Sổ đất | [MVP] | Tính cường độ canh tác và số ngày đất nghỉ từ chuỗi ảnh vệ tinh lịch sử |
| 7 | Chính | **Thông báo và widget** | Bản tin sáng mỗi ngày, tin khẩn, tin mốc quyết định, tin nhắc lại; chọn phương án ngay trên thông báo hay widget; widget 3 cỡ kiểu ảnh ruộng | Thanh thông báo, màn hình khóa, màn hình chính | [MVP] | Triển khai Android widget qua Jetpack Glance và kênh thông báo đẩy |
| 8 | Chính | **Dữ liệu NASA cho thửa ruộng bất kỳ** | Chọn ruộng ở bất kỳ đâu trong ĐBSCL đều lấy được dữ liệu vệ tinh theo tọa độ ranh thửa | Mọi màn hình ứng dụng | [MVP] | Tích hợp API NASA POWER và trích xuất ảnh HLS, OPERA theo ranh thửa |
| 9 | Chính | **Demo 365 ngày ở Trà Cú** | Mở bằng bước cài đặt ở thửa mẫu, thanh tua chạy cả năm, tự dừng ở ngày có chuyện; thông báo và widget theo ngày demo | Chế độ demo (`--dart-define=DEMO=true`) | [MVP] | Gói dữ liệu mô phỏng 365 ngày và đồng hồ thời gian giả lập |
| 10 | Phụ | Cài đặt tinh giản | 4 bước: chọn ruộng trên bản đồ vệ tinh, xác nhận cây một chạm, chọn ưu tiên, cho phép thông báo và gắn widget | Màn hình cài đặt | [MVP] | Tích hợp bản đồ nền vệ tinh và bộ công cụ kéo khung ranh thửa |
| 11 | Phụ | Vệ tinh tự kiểm việc đã chọn | Sau khi chọn phương án, vệ tinh xem ruộng có đổi đúng như vậy không | Thẻ việc | [MVP] | So sánh tín hiệu viễn thám sau can thiệp (rút nước, ngập, thu hoạch) |
| 12 | Phụ | Tình trạng cây | Tiến độ vụ, biểu đồ theo tuần (nhiệt tích lũy, độ xanh, mưa) so với mọi năm, ẩm đất, so với ruộng xung quanh | Tab Tình trạng | [MVP] | Trực quan hóa tiến độ vụ và đồ thị so sánh chuỗi nhiều năm |
| 13 | Phụ | Sơ đồ vụ | Đã làm gì, đang ở đâu, việc tiếp theo, nhánh vụ tới, giai đoạn dễ nhiễm bệnh | Tab Sơ đồ vụ | [MVP] | Trục tiến độ theo thời gian và sơ đồ phân nhánh luân canh |
| 14 | Phụ | Độ tin cậy cạnh mỗi số | Chấm màu (chắc, vừa, chưa chắc) và lý do; số liệu tính tới ngày nào | Mọi thẻ có số | [MVP] | 3 mức độ tin cậy kèm chú thích minh bạch nguồn gốc số liệu |
| 15 | Phụ | Giải thích chữ khó | Chữ gạch chân, chạm để mở thẻ giải thích | Mọi màn hình | [MVP] | Kho thuật ngữ nông học và giải thích bằng lời mộc mạc |
| 16 | Phụ | Chữ to, biểu tượng việc (N2) | Chữ to 1,25 lần; mỗi việc có biểu tượng hình | Cài đặt nhỏ, thẻ việc, thông báo | [MVP] | Chế độ hỗ trợ người cao tuổi (phóng to chữ và ký hiệu thị giác) |
| 17 | Phụ | Thông báo ghim mùa nguy hiểm (N3) | Dòng ghim luôn hiện độ mặn hôm nay | Thanh thông báo | [Mở rộng] | Tích hợp dữ liệu quan trắc và dự báo xâm nhập mặn |
| 18 | Phụ | Giờ bản tin tùy chọn | Nông hộ chọn giờ nhận bản tin sáng | Cài đặt nhỏ | [MVP] | Bộ hẹn giờ linh hoạt trước thời điểm nông hộ ra đồng |
| 19 | Phụ | Mất sóng vẫn xem | Lưu bản số liệu gần nhất trong máy | Mọi màn hình | [MVP] | Lưu trữ cục bộ bằng SQLite (sqflite) |
| 20 | Phụ | Định danh thửa theo thiết bị | Mỗi thiết bị gắn với một hoặc nhiều thửa ruộng | Thiết lập ban đầu | [MVP] | Cấu hình định danh thiết bị ẩn danh (Firebase Auth) |
| 21 | Chính | Bản web (Flutter Web) | Cùng app chạy trên trình duyệt, luôn ở chế độ demo Trà Cú; giao diện co giãn, 3 cách làm xếp 3 cột | `app/web/`, `firebase.json` | [MVP] | Bản nộp chính cho Ban giám khảo, thay bản web HTML dự phòng (đổi 14/11/2026) |
| 22 | Phụ | Gọi khuyến nông | Nút gọi ở thẻ cảnh báo khẩn | Thẻ khẩn | [Mở rộng] | Danh bạ hỗ trợ kỹ thuật và khuyến nông địa phương |
| 23 | Phụ | Kiểm lại cây đã chọn | Sau mốc quyết định, vệ tinh xem ruộng có gieo đúng cây đã chọn | Tab Hôm nay | [MVP] | Đối chiếu tín hiệu viễn thám đầu vụ mới với kế hoạch luân canh |

## 2. Luồng dữ liệu (tóm tắt bằng chữ)

Đọc từ trên xuống. Mỗi khối `[ … ]` là một bước; chữ cạnh mũi tên là dữ liệu chuyển sang bước sau; dòng thụt vào là chi tiết của bước. Sơ đồ vẽ chi tiết, có tên file và tên hàm: `docs/so-do-luong.md`.

### 2.1. Luồng chính: từ dữ liệu NASA tới thông báo

```text
[ Nông hộ chọn ruộng trên app ]
      bản đồ vệ tinh, kéo khung chữ nhật, xác nhận cây
        │
        │  file thửa JSON: ranh thửa, tâm, diện tích, cây, ngày gieo nếu có
        ▼
[ Cloud Firestore ]
      fields/(mã máy)
        │
        ▼
[ Pipeline Python, chạy trên GitHub Actions ]
      3:00 sáng mỗi ngày cho mọi thửa; mỗi giờ cho thửa mới
      thửa chỉ có ranh thì dựng ô lưới 30 m trong ranh
        │
        │  lấy dữ liệu quanh từng thửa
        ▼
[ Dữ liệu vệ tinh và thời tiết ]
      NASA POWER   API, JSON          nhiệt, ẩm, mưa, gió; 10 năm, khí hậu 30 năm
      HLS          đọc mẩu ảnh COG    độ xanh, EVI, độ ẩm, nước; 5 năm; ô 30 m
      Radar OPERA  đọc mẩu ảnh COG    VH, VV; 5 năm; thấy ruộng qua mây
      ECOSTRESS    đọc mẩu ảnh COG    stress nước; từ 2018
      SMAP         AppEEARS, CSV      ẩm đất tầng rễ; 10 năm
      NASADEM      tải một lần        độ cao
      Open-Meteo   API, JSON          dự báo 5 ngày (ngoài NASA)
        │
        │  chuỗi số theo ngày
        ▼
[ Lớp chỉ số: run_day.run() ]
      tính số của hôm nay: thời tiết, sổ đất, nhóm cây, nguy cơ bệnh
        │
        ▼
[ File chỉ số JSON theo contracts/ ]
      fields/(mã)/(ngày).json và latest.json, gồm:
        data_as_of      số liệu mỗi nguồn tính tới ngày nào
        season          cây, tên vụ, ngày gieo, ngày thứ mấy trong vụ, giai đoạn
        indices         khoảng 25 chỉ số; mỗi chỉ số: giá trị, đơn vị, độ tin cậy kèm lý do
        disease_risk    nguy cơ từng bệnh lúa
        season_events   mốc vụ: ngập, xanh lên, rút nước, gặt
        season_history  15 vụ gần nhất, nhóm cây mỗi vụ
        weekly_series   mưa, nhiệt, độ xanh theo tuần, kèm số mọi năm
        forecast        dự báo 5 ngày
        │
        ▼
[ Firebase Hosting ]  ──────►  [ FCM: tin "có dữ liệu mới" tới đúng thửa ]
        │                                   │
        └───────────────┬───────────────────┘
                        ▼
[ App tải latest.json, lưu SQLite ]
      mất sóng vẫn xem bản gần nhất
      chế độ demo: đọc gói assets/demo/ cùng định dạng, ngày theo thanh tua
        │
        ▼
[ Hàm cập nhật chung của app: xét 3 bảng tri thức ]
      bảng luật hành động + kho việc  →  việc hôm nay
      kho bệnh                        →  cảnh báo bệnh
      bảng luân canh + kho cây        →  mốc quyết định, 3 cách làm
        │
        ▼
[ Đầu ra ]
      thông báo   bản tin sáng, tin khẩn, tin mốc quyết định, tin nhắc lại
      widget      việc chính, tiến độ vụ, thời tiết, nút phương án
      4 tab       Hôm nay, Sơ đồ vụ, Tình trạng cây, Sổ đất
        │
        │  nông hộ bấm chọn phương án
        ▼
[ Lưu lựa chọn kèm ngày ]
        │
        ▼
[ Những ngày sau: vệ tinh tự kiểm ruộng có đổi đúng như đã chọn ]
```

### 2.2. Bảng bệnh

```text
[ knowledge/benh.json ]
      9 bệnh lúa: điều kiện thời tiết, giai đoạn dễ nhiễm, vụ hay gặp, nguồn
        │
        │  cộng thêm:
        │    NASA POWER: nhiệt, ẩm, mưa các ngày qua
        │    dự báo 5 ngày (vận hành trực tiếp: Open-Meteo; demo: quan trắc POWER cộng sai số)
        │    bản tin sâu bệnh Cục BVTV cấp tỉnh
        │    ruộng mình kém xanh hơn ruộng cùng cây cùng đợt
        ▼
[ Pipeline: tính nguy cơ bệnh ]
      đếm số ngày thời tiết thuận cho bệnh, xét giai đoạn cây và vụ
      có bản tin BVTV thì nâng một bậc; ruộng kém xanh riêng thì tăng độ tin cậy
        │
        │  JSON disease_risk[]: mỗi bệnh có mức, số ngày thuận, số ngày dự báo còn thuận,
        │  bản tin BVTV nếu có, độ tin cậy, lý do
        ▼
[ App ghép với kho bệnh trong app ]
      ảnh bệnh, nguyên nhân, dấu hiệu, cách phòng
        │
        ▼
[ Đầu ra theo mức ]
      theo dõi    thẻ "đang theo dõi" ở tab Hôm nay, không gửi thông báo
      chuẩn bị    dòng bệnh trong bản tin sáng, thẻ bệnh
      khẩn        tin khẩn gửi ngay
      sắp tới     giai đoạn dễ nhiễm hiện trên Sơ đồ vụ
```

### 2.3. Bảng luân canh

```text
[ Bảng luân canh của Nông học, PDF 13/11 ]
        │
        │  chép nguyên 12 dòng
        ▼
[ knowledge/luan-canh/bang-luan-canh-2026-11-13.json ]
        │
        │  chọn 7 dòng có cây trong kho 7 cây
        ▼
[ catalog.json, mục transitions ]
      mỗi nhánh cây trước → cây sau:
        ngày nghỉ tối thiểu
        khóa khi       tần suất ngập
        lưu ý khi      ruộng quanh còn ngập, khả năng mưa sớm
        nên đổi khi    số vụ lúa liền
        lời gợi ý, được gì, nguồn
        │
        ▼
[ Mốc quyết định ]
      3–4 tuần trước ngày gặt dự kiến (ngày gieo + độ dài vụ)
        │
        ▼
[ Xét từng nhánh bằng chỉ số của ngày ]
      mở / cần chuẩn bị / khóa kèm lý do / nên đổi
        │
        ▼
[ AI Gemini soạn 3 cách làm ]
      dữ kiện: chỉ số, kho cây, các nhánh, lời gợi ý, được gì
        │
        ▼
[ Code kiểm 6 luật ]
      không bịa số, đúng nhánh, đủ ngày nghỉ, đúng thời vụ, có căn cứ, không thuật ngữ
        │
        ├── đạt ───────────────────────► 3 cách làm của AI
        └── sai 3 lần hay mất mạng ────► mẫu câu dự phòng (cùng bảng, cùng 6 luật)
        │
        ▼
[ Đầu ra ]
      thông báo mốc quyết định, nút "Xem 3 cách" → màn hình 3 cách làm
      Sơ đồ vụ: nhánh vụ tới, nhãn "nên đổi", "nên nghỉ lúa", "khóa"
        │
        │  nông hộ chọn một cách
        ▼
[ Sau ngày gieo: vệ tinh kiểm lại cây đã chọn ]
```

### 2.4. Bảng luật hành động (việc và thông báo)

```text
[ pipeline/config/action_hash_table.json: bảng luật hành động, 43 luật ]
      mỗi luật: cây, giai đoạn, điều kiện bật (AND, OR, nhiều nhánh),
                nâng mức, chặn, bỏ qua, mức, phương án,
                tên việc, lý do, cần làm, ra đồng xem, nguồn
        │
        │  chép nguyên (test báo khi hai bản lệch)
        ▼
[ app/assets/knowledge/action_rules.json ]
        │
        │  bỏ luật đã có chỗ khác lo: trùng 5 việc trong kho, 6 bệnh, 6 luân canh, 1 lớp phủ
        ▼
[ 25 việc từ bảng + 6 việc trong kho của app ]
        │
        │  mỗi ngày, xét với file chỉ số của ngày
        ▼
[ Xét điều kiện ]
      sai giai đoạn hay thiếu số         →  không bật
      chưa có số mặn                     →  "mặn dưới ngưỡng" coi là đạt, độ tin cậy thấp
      điều kiện chặn hay bỏ qua đúng     →  không bật
      điều kiện nâng mức đúng            →  lên mức khẩn
        │
        ▼
[ Việc của ngày ]
      tên, lý do, cần làm, ra đồng xem, 2–3 phương án, mức, độ tin cậy
        │
        ▼
[ Đầu ra theo mức ]
      theo dõi              chỉ trong app và widget
      chuẩn bị              bản tin sáng (demo: hiện ngay theo ngày thanh tua)
      khẩn                  tin khẩn gửi ngay
      chưa chọn vài ngày    tin nhắc lại
        │
        │  nông hộ bấm nút phương án trên thông báo, widget hay trong app
        ▼
[ Lưu lựa chọn kèm ngày ]
        │
        ▼
[ Vệ tinh tự kiểm việc đã chọn, ví dụ có thấy nước vào ruộng ]
```

### 2.5. Nhận diện nhóm cây

```text
[ HLS 5 năm ]      [ Radar OPERA ]      [ NASADEM ]
 NDVI, EVI,         VH, VV               độ cao
 độ ẩm, NDWI        thấy ngập qua mây
      │                  │                   │
      └────────┬─────────┘                   │
               ▼                             │
[ Tách từng vụ ]                             │
      ngày ngập, ngày xanh lên, đỉnh, gặt    │
               │                             │
               ▼                             │
[ Xếp nhóm cây mỗi vụ ]                      │
      lúa      ngập đầu vụ rồi xanh lên trong 40 ngày, vụ 80–125 ngày
               (Xiao 2005, Nguyen 2016); mây che quãng giữa thì không loại
      cây màu  radar thấy không ngập đầu vụ, cây xanh lên
      mía      vụ không ngập, dài từ 270 ngày
      cả năm   mặt nước, cây lâu năm, đất trống
      chưa rõ  thiếu ảnh hay vụ ngắn bất thường
               │                             │
               │◄────────────────────────────┘
               │  độ cao so với ruộng trong 500 m: chỉ chỉnh độ tin cậy
               ▼
[ Xếp nhóm cây cho từng điểm ảnh trong 500 m quanh thửa ]
               │
               ▼
[ JSON ]
      crop_group          nhóm cây vụ đang làm, độ tin cậy, lý do
      season_history      15 vụ gần nhất, nhóm cây mỗi vụ
      peer_same_crop_pct  % ruộng quanh đây cùng cây
      peer_ndvi_gap       độ xanh ruộng mình trừ ruộng cùng cây cùng đợt
               │
               ▼
[ App ]
      cài đặt bước 2   "Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng 15/6: …
                        Ruộng đang trồng lúa, phải không?"
                       cây màu thì chọn thẳng đậu hay bắp; ao, vườn thì mời chọn lại ruộng
      Sổ đất           dải 15 vụ tô màu theo cây
      tab Tình trạng   thẻ so với ruộng xung quanh
      sau mốc          kiểm lại cây đã chọn
      bệnh             ruộng kém xanh riêng thì cảnh báo tăng độ tin cậy
```

## 3. Dữ liệu dùng trong các chức năng

Số chức năng theo cột # của mục 1.

| Bộ dữ liệu | Chế độ vận hành trực tiếp | Chế độ demo 365 ngày | Chức năng sử dụng |
|---|---|---|---|
| NASA POWER (nhiệt, ẩm, mưa, gió) | Có | Có | 1, 2, 3, 12 |
| HLS (Sentinel-2, Landsat: độ xanh, ẩm, ngập, EVI) | Có | Có | 1, 5, 6, 11, 12, 23 |
| Radar OPERA RTC-S1 (VH, VV) | Có | Có | 5, 6, 11 |
| ECOSTRESS ESI | Có | Có | Stress nước cây màu (1) |
| NASADEM | Có | Có | 5 |
| SMAP L4 | Tích hợp AppEEARS | Có | 12 |
| GPM IMERG | không dùng (mưa lấy từ POWER) | | |
| NASA FIRMS | Chưa tích hợp | Chưa tích hợp | Đốt rơm trong 6 |
| Dự báo Open-Meteo (ngoài NASA) | Có | Thay bằng quan trắc POWER cộng sai số | 2, 3 |
| Bản tin BVTV (địa phương) | Chưa có nguồn máy đọc | Có (kịch bản mẫu) | 3 |
| Dự báo mặn SIWRR (địa phương) | Chưa tích hợp | Chưa tích hợp | 2, 17, khóa luân canh theo mặn |

## 4. Để sau thi

| Chức năng | Ở đâu trong tài liệu ý tưởng |
|---|---|
| Nhận diện nhóm cây tầng 2 (máy học), tách đậu, bắp, vườn, ao | Mục 15.2, D6 |
| Dữ liệu dùng chung theo vùng khi nhiều người dùng | Mục 15.3, M4; `docs/kien-truc.md` mục 7 |
| Theo dõi trọn vụ cho dưa leo, khổ qua, đậu phộng, mè; kho bệnh cây màu | Mục 5.4, 15.3 (M2) |
| Bản iOS, Zalo và SMS, người thân đồng hành, hỏi bằng giọng nói | Mục 14, 15.1 |
| Tôm, cá, sen, khoai, cà trong bảng luân canh | Chờ dự báo mặn, mục 5.4 |
