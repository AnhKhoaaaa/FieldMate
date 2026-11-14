# Sơ đồ luồng chi tiết

Sơ đồ luồng dữ liệu của app, vẽ bằng Mermaid (GitHub và VS Code hiện thành hình; VS Code cần tiện ích xem Mermaid). Tên file, tên hàm ghi để người làm tìm đúng chỗ trong code. Bản tóm tắt bằng chữ và bảng chức năng: `docs/chuc-nang.md`. Cập nhật giai đoạn khởi động.

## 1. Luồng chính: từ dữ liệu NASA tới thông báo

```mermaid
flowchart TD
 subgraph NGUON["Nguồn dữ liệu"]
 POWER["NASA POWER<br/>nhiệt, ẩm, mưa, gió (API JSON)"]
 HLS["HLS Sentinel-2, Landsat<br/>độ xanh, ẩm, ngập (COG)"]
 RADAR["Radar OPERA RTC-S1<br/>VH, VV (COG)"]
 ECO["ECOSTRESS, SMAP, NASADEM"]
 NGOAI["Open-Meteo dự báo 5 ngày<br/>bản tin BVTV"]
 end

 APP_THUA["App: nông hộ chọn ruộng"] -->|"file thửa: ranh, tâm, cây"| FS[("Cloud Firestore<br/>fields/(mã máy)")]

 subgraph PIPE["Pipeline Python (GitHub Actions: 3:00 mỗi ngày, mỗi giờ cho thửa mới)"]
 DOC["run_daily.py: đọc mọi thửa"]
 TAI["ingest/field_sat.py<br/>cắt ảnh quanh từng thửa"]
 CS["run_day.run(): lớp chỉ số<br/>thời tiết, sổ đất, nhóm cây, bệnh"]
 JSON["File chỉ số theo contracts/<br/>fields/(mã)/(ngày).json, latest.json"]
 end

 FS --> DOC --> TAI
 POWER & NGOAI --> CS
 HLS & RADAR & ECO --> TAI --> CS
 CS --> JSON
 JSON --> HOST[("Firebase Hosting")]
 JSON -->|"sau khi đẩy Hosting"| FCM["FCM: tin data_updated"]

 subgraph APPM["App Flutter"]
 SYNC["HostingSyncer: tải latest.json<br/>lưu SQLite (mất sóng vẫn xem)"]
 ENG["UpdateEngine: hàm cập nhật chung"]
 LUAT["Luật sinh việc: kho việc + bảng luật hành động"]
 BENH["Cảnh báo bệnh"]
 MOC["Mốc quyết định, 3 cách làm"]
 RA["Đăng thông báo, làm mới widget,<br/>vẽ 4 tab"]
 end

 HOST --> SYNC
 FCM -->|"đánh thức app"| SYNC
 NEN["WorkManager chạy nền mỗi sáng"] --> SYNC
 SYNC --> ENG
 DEMO[("Gói demo assets/demo/<br/>cùng định dạng file chỉ số")] -->|"thanh tua đổi ngày"| ENG
 ENG --> LUAT & BENH & MOC --> RA
 RA --> TB["Thông báo: bản tin sáng, khẩn, mốc, nhắc lại"]
 RA --> WG["Widget màn hình chính"]
 TB & WG -->|"nông hộ chọn phương án"| CHON[("ChoiceStore")]
 CHON -->|"vệ tinh tự kiểm ngày sau"| ENG
```

## 2. Bảng bệnh: từ kho bệnh tới cảnh báo

```mermaid
flowchart TD
 KB["knowledge/benh.json<br/>9 bệnh lúa: điều kiện thời tiết, giai đoạn dễ nhiễm, vụ hay gặp, nguồn"]
 W["NASA POWER: nhiệt, ẩm, mưa các ngày qua"]
 F["Dự báo 5 ngày<br/>vận hành trực tiếp: Open-Meteo; demo: quan trắc POWER cộng sai số"]
 B["Bản tin sâu bệnh Cục BVTV cấp tỉnh"]
 P["Độ xanh ruộng mình so với ruộng cùng cây cùng đợt<br/>(peer_ndvi_gap, từ nhận diện nhóm cây)"]

 KB & W & F --> DR["pipeline/indices/disease.py: disease_risk()<br/>đếm số ngày thời tiết thuận cho bệnh, xét giai đoạn và vụ"]
 B -->|"nâng mức một bậc"| DR
 P -->|"kém xanh rõ: tăng độ tin cậy"| DR
 DR --> J["File chỉ số: khối disease_risk[]<br/>mức thấp, theo dõi, chuẩn bị, khẩn; số ngày thuận; lý do"]
 J --> APP["App: kho bệnh trong catalog.json<br/>(ảnh, nguyên nhân, cách phòng, giai đoạn dễ nhiễm)"]
 APP --> T1["Tab Hôm nay: thẻ bệnh, thẻ đang theo dõi"]
 APP --> T2["Sơ đồ vụ: giai đoạn sắp tới dễ nhiễm bệnh nào"]
 APP --> T3["Bản tin sáng: dòng bệnh mức chuẩn bị"]
 APP --> T4["Tin khẩn: bệnh mức khẩn"]
```

## 3. Bảng luân canh: từ bảng Nông học tới 3 cách làm

```mermaid
flowchart TD
 BL["Bảng luân canh của Nông học <br/>knowledge/luan-canh/bang-luan-canh-2026-11-14.json<br/>12 dòng, dùng 7 dòng có cây trong kho"]
 BL --> TR["app/assets/knowledge/catalog.json: transitions<br/>cây trước → cây sau: ngày nghỉ tối thiểu, khóa khi, lưu ý khi,<br/>nên đổi khi, được gì, nguồn"]
 KC["Kho 7 cây: lịch gieo, độ dài vụ"]
 CS["Chỉ số của ngày: tần suất ngập, ruộng xung quanh còn ngập,<br/>số vụ lúa liền, khả năng mưa về"]

 MOC["Mốc quyết định: 3–4 tuần trước gặt dự kiến<br/>(ngày gieo + độ dài vụ)"] --> XET
 TR & CS --> XET["domain/decision.dart: checkBranches()<br/>mỗi nhánh: mở, cần chuẩn bị, khóa; có nên đổi không"]
 XET --> AI["AI Gemini soạn 3 cách làm<br/>(dữ kiện: chỉ số, cây, nhánh, lời gợi ý, được gì)"]
 KC --> AI
 AI --> KT["Code kiểm 6 luật: không bịa số, đúng nhánh,<br/>đủ ngày nghỉ, đúng thời vụ, có căn cứ, không thuật ngữ"]
 KT -->|"đạt"| MH["Màn hình 3 cách làm"]
 KT -->|"sai 3 lần, mất mạng, không có khóa"| DP["Mẫu câu dự phòng<br/>(cùng bảng, cùng 6 luật)"] --> MH
 XET --> SD["Sơ đồ vụ: nhánh vụ tới<br/>'nên đổi', 'nên nghỉ lúa', 'khóa' kèm lý do"]
 MOC --> TBM["Thông báo mốc quyết định: nút 'Xem 3 cách'"] --> MH
 MH -->|"nông hộ chọn"| KL["Lưu lựa chọn → sau ngày gieo vệ tinh kiểm lại cây đã chọn"]
```

## 4. Bảng luật hành động: từ bảng luật tới thông báo việc

```mermaid
flowchart TD
 BH["pipeline/config/action_hash_table.json (bản 1.0.3)<br/>43 luật: điều kiện bật, nâng mức, chặn, bỏ qua, phương án, lời cho nông hộ, nguồn"]
 BH -->|"chép nguyên, test báo khi lệch"| AR["app/assets/knowledge/action_rules.json"]
 AR --> LOC{"knowledge/action_rules.dart<br/>lọc luật"}
 LOC -->|"trùng việc trong kho (5), bệnh (6), luân canh (6), lớp phủ (1)"| CHO["Phần khác lo"]
 LOC -->|"25 luật"| VIEC["Việc từ bảng"]
 KHO["Kho việc của app: catalog.json tasks (6 việc)"] --> TAT["Danh sách việc"]
 VIEC --> TAT

 CS["File chỉ số của ngày<br/>+ giai đoạn, ngày trong vụ, mức nguy cơ từng bệnh"] --> XET
 TAT --> XET["domain/rules.dart: evaluateTasks()<br/>AND, OR, nhiều nhánh; thiếu số thì không bật;<br/>chưa có mặn: 'mặn dưới ngưỡng' coi là đạt, tin cậy thấp"]
 XET --> CHAN{"Chặn hay bỏ qua?"}
 CHAN -->|"có"| BO["Không hiện"]
 CHAN -->|"không"| NANG["Nâng mức nếu điều kiện nâng mức đúng;<br/>lọc phương án theo điều kiện hiện"]
 NANG --> GOI["Việc của ngày: tên, lý do, cần làm, ra đồng xem,<br/>phương án, mức, độ tin cậy"]
 GOI --> KE["platform/notification_plan.dart: planNotifications()"]
 KE -->|"mức chuẩn bị"| BT["Bản tin sáng (giờ nông hộ chọn)<br/>demo: hiện ngay theo ngày thanh tua"]
 KE -->|"mức khẩn"| KH["Tin khẩn, gửi ngay"]
 KE -->|"chưa chọn sau vài ngày"| NL["Tin nhắc lại"]
 GOI -->|"mức theo dõi"| APPV["Chỉ hiện trong app và widget"]
 GOI --> WG["Widget: việc chính, nút phương án"]
 BT & KH & WG -->|"bấm nút phương án"| LUU[("Lưu lựa chọn kèm ngày")]
 LUU --> TK["Vệ tinh tự kiểm: có thấy ruộng đổi đúng như đã chọn"]
```

## 5. Nhận diện nhóm cây: từ ảnh vệ tinh tới app

```mermaid
flowchart TD
 H["HLS: NDVI, EVI, độ ẩm (LSWI), NDWI<br/>5 năm, ảnh 30 m quanh thửa"]
 R["Radar OPERA: VH, VV<br/>thấy ngập khi trời mây"]
 D["NASADEM: độ cao thửa so với ruộng trong 500 m"]

 H & R --> TV["indices/soil_log.py: find_seasons()<br/>tách từng vụ: ngập, xanh lên, đỉnh, gặt"]
 TV --> PL["indices/crop_type.py: classify_season()<br/>lúa: ngập đầu vụ rồi xanh lên trong 40 ngày (Xiao 2005),<br/>vụ 80–125 ngày; mây che thì không loại;<br/>cây màu, mía, chưa rõ"]
 H & R --> CN["classify_land(): cả năm<br/>mặt nước, cây lâu năm, đất trống"]
 PL & CN --> LS["crop_history(): nhóm cây từng vụ"]
 D -->|"chỉ chỉnh độ tin cậy, không đổi nhóm"| LS
 LS --> CG["crop_group: nhóm cây vụ đang làm<br/>kèm độ tin cậy và lý do"]
 LS --> SH["season_history: 15 vụ gần nhất"]
 H --> PX["indices/peers.py: xếp nhóm cây cho từng điểm ảnh trong 500 m"]
 PX & CG --> PE["peer_same_crop_pct: % ruộng quanh đây cùng cây<br/>peer_ndvi_gap: độ xanh so với ruộng cùng cây cùng đợt"]
 CG & SH & PE --> J["File chỉ số của ngày"]
 J --> U1["Cài đặt bước 2: đoán cây kèm ngày xanh lên và căn cứ;<br/>cây màu thì chọn thẳng đậu hay bắp; ao, vườn thì chọn lại ruộng"]
 J --> U2["Sổ đất: dải 15 vụ tô màu theo cây"]
 J --> U3["Tab Tình trạng: thẻ so với ruộng xung quanh"]
 J --> U4["Sau mốc quyết định: kiểm lại cây đã chọn"]
 PE -->|"ruộng kém xanh riêng"| U5["Cảnh báo bệnh tăng độ tin cậy"]
```
