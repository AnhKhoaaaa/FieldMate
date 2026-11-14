# Kịch bản video demo 30 giây: FieldMate

Bản nháp để nhóm chốt. Sau khi chốt, file này là đầu vào cho Opus 5.5 dựng motion graphic trong thư mục này (`submission/video-demo`, Remotion).

- Đề: NASA Space Apps Challenge 2026, **Field Shift: Adapting Farms with NASA Data**.
- Thông điệp một câu: *FieldMate đọc dữ liệu NASA và dữ liệu địa phương, đi cùng nông hộ suốt vụ, rồi gần cuối vụ đưa ra 3 cách làm cho vụ tới.*
- Người xem: Ban giám khảo. Xem một lần, không dừng lại đọc. Mỗi khung chữ chỉ cần nhận ra, không cần đọc hết.
- **Mọi chữ hiện trên video là tiếng Anh.** Tài liệu này viết tiếng Việt để nhóm đọc; chữ trong ngoặc kép ở mục 4 và bảng mục 6 là chữ tiếng Anh sẽ hiện lên. Mục 6 có cột nghĩa tiếng Việt để đối chiếu.

---

## 0. Các điểm cần chốt trước khi dựng

| # | Điểm | Đề xuất của kịch bản | Cách khác |
|---|---|---|---|
| 1 | **Thứ tự cảnh bệnh.** Dữ liệu thật của vụ: bệnh đốm nâu báo ở **ngày 29**, sớm hơn mọi việc có 3 lựa chọn (việc đầu tiên là ngày 30). | 3 vòng nhanh (vệ tinh, bản tin sáng) → **bệnh** → 3 vòng chọn việc → mốc chọn vụ tới. Giữ đúng ngày thật, khớp với bản web BGK tự bấm thử. | Làm đúng thứ tự cũ (3 vòng chọn việc rồi mới tới bệnh): phải dời bệnh sang ngày khác, khi đó cảnh bệnh là minh họa, không khớp bản web. |
| 2 | **Hai việc ngày 64 và 73.** | **ĐÃ BẬT THẬT TRÊN APP** (commit `8334d55`): luật đọc mặn trạm Rynan (1,2‰ ngày 15/12) và thiếu nước 20 mm (ngày 6/12). Đã chạy lại bằng Flutter trên `main`: cả 2 việc đều hiện. | – |
| 3 | **Cách B là gì.** Sau nút "Auto-tune to my field" (app: "Tự chỉnh theo ruộng"), cách B là **"Rest the field, straw mulch"** (86/100), không gieo cây nào. | Chọn B = cho đất nghỉ. Đúng với năm hạn mặn, đúng tinh thần "Field Shift". Dòng xác nhận ở 22,75 đã đổi cho hợp (không nói "ngày gieo"). | Muốn B là cây trồng: để thanh "Profit" cao lúc chọn, khi đó B = **Mung bean** (68/100), và bỏ bước bấm nút tự chỉnh ngay trước khi chọn. |
| 4 | **Thanh ưu tiên.** App có **4 thanh**: Salt tolerance, Water, Soil benefit, Profit. | Giữ đúng 4 thanh của app. | – |
| 5 | **Điểm số.** | **ĐÃ KIỂM BẰNG APP** (Flutter 3.44.0, `main` ở `8334d55`, ngày 16/12/2019): 12 / 86 / 54; kéo thanh Profit: 68 / 61 / 10; kéo thêm Water: 74 / 60 / 7. Khớp mục 3. | – |
| 6 | **Khung hình.** | 16:9, 1920×1080, 30 fps. Điện thoại đặt giữa khung, các cảnh zoom chiếm cả khung. | 9:16 cho mạng xã hội: làm bản thứ hai sau. |
| 7 | **Chữ tiếng Anh, app tiếng Việt.** App chưa có bản tiếng Anh (việc "Nút chuyển tiếng Anh / tiếng Việt" trên bảng việc chưa làm). | Video dựng lại giao diện trong Remotion theo đúng màu, font, bố cục của app, chữ tiếng Anh theo mục 6. Không chụp màn app để ghép (vì chụp ra chữ Việt). | Làm nút tiếng Anh cho app trước, rồi chụp màn thật. Tốn thêm thời gian, nhưng BGK mở web sẽ thấy giống video. |

---

## 1. Học gì từ video tham khảo (`Reference/ref.mp4`)

File `ref.mp4` có tiếng (AAC, 44,1 kHz, 178 giây). File `rè.mp4` cùng hình nhưng không có tiếng. Phần tiếng dưới đây đo bằng máy (nhịp, độ to, ảnh phổ), không phải nghe bằng tai.

Phần tiếng học được:

1. **Nhạc đúng 120 BPM**, đo được từ chính tiếng (mỗi phách 0,499 giây). Các tiếng gõ bám chặt lưới nửa phách của 120 BPM.
2. **Cắt hình nào cũng có tiếng.** 33/42 điểm cắt có một tiếng gõ trong khoảng 60 ms quanh điểm cắt.
3. **Mở đầu:** cảnh đời thật có tiếng môi trường, to dần tới lúc cắt (−21 → −18 dB), rồi **cắt phụt** ở 2,0 giây. Sau đó gần như im (−35 dB), chỉ có tiếng gõ phím, tiếng bấm của giao diện. Ngay trước khi nhạc vào có một khoảng lặng rất ngắn (5,5–6,0 giây, −38 dB), rồi **nhạc bùng đúng phách ở 6,0 giây**. Kịch bản này giữ ý của nhóm (tiếng đồng ruộng nhỏ dần, rồi bùng ở 3,00), và mượn khoảng lặng ngắn trước khi bùng.
4. **Một tiếng thông báo dùng lại nhiều lần**: cùng một chùm nốt cao (khoảng 1,8 – 2,3 – 3,1 kHz) lặp lại ở 49,6 – 51,6 – 53,9 – 58,2 giây, mỗi lần hiện một nhãn báo lỗi. Đúng như ý "tiếng chữ ký" ở mục 5.1.
5. **Tiến độ đi kèm chuỗi nốt đi lên**: ở 14,7 – 17,5 giây, lúc bo mạch được vẽ dần, có một chuỗi nốt cao lên từng bậc theo mỗi nửa phách. Dùng cho thanh tiến độ vụ và bộ đếm ngày (mục 5.2).
6. **Đoạn nghỉ trước cú bùng**: bỏ hẳn trống và bass 2–3 giây, chỉ giữ tiếng tick, thêm tiếng gió (nhiễu trắng) dâng lên khoảng 2 giây, rồi trống vào lại đúng phách. Dùng cho đoạn dồn trước mốc chọn vụ tới (12,50 – 15,00) và đoạn lớp dữ liệu (25,00 – 27,50).
7. **Trống và bass chỉ vào sau phần mở đầu**: 30 giây đầu của họ gần như không có tiếng trầm (dưới 150 Hz chỉ chiếm 3 %). Trầm vào đầy từ khoảng giây 30 và dày nhất ở đoạn giữa.
8. **Độ to cả bài −14 LUFS**, đúng mức đề ra ở mục 5.4.

Phần hình học được:

1. **Nhịp cắt theo lưới 0,5 giây.** Các điểm cắt rơi đúng 54,0 – 54,5 – 55,0 – 55,5 – 56,0 …, tức nhạc **120 BPM**, mỗi phách 0,5 giây. Đoạn dồn dập cắt mỗi phách; đoạn kể chuyện giữ 1–2 giây.
2. **Mở bằng cảnh đời thật, chuyển vào giao diện, cuối quay lại đời thật.** Giống cách ta mở bằng người nông dân rồi vào app.
3. **Không quay cả màn hình.** Mỗi cảnh phóng to một mảng giao diện (một thẻ, một nút, một bảng), phần còn lại tối và mờ.
4. **Nhãn chú thích ngắn ở góc trên trái của mảng đang phóng to**, 3–6 chữ, nền màu: xanh chanh khi tiến triển tốt, cam đỏ khi có vấn đề. Ví dụ trong video: "Asks LCSC for a 3 V buzzer.", "Compile error, line 49."
5. **Cảnh 3D xen kẽ** giữa các cảnh giao diện để thở (với ta: thửa ruộng 3D và các lớp dữ liệu ở đoạn cuối).
6. **Đường mốc thời gian kẻ trên nền** (vạch "finish" có các vạch nhỏ) làm hình ảnh "tiến độ". Với ta: thanh tiến độ vụ lúa.
7. **Kết bằng danh sách nguồn ngắn và logo**, chữ xanh chanh trên nền tối.

Màu của video tham khảo (nền tối, nhấn xanh chanh) rất gần màu của FieldMate (`AppColors.lime = #D2F76C`), nên dùng thẳng bộ màu của app.

---

## 2. Bộ nhận diện hình (lấy từ app)

| Thứ | Giá trị | Nguồn |
|---|---|---|
| Font | Be Vietnam Pro (Light, Regular, Medium, SemiBold, Bold); có đủ chữ Latin cho tiếng Anh | `app/assets/fonts/` |
| Nền | Ảnh ruộng mờ `nen-ngang.webp` / `nen-tren-cao.webp`, phủ dải màu `#5A6A33 → #2E3A1B → #151B0C` | `app/assets/images/`, `tokens.dart` |
| Thẻ | Kính mờ, bo góc 28 px, viền trắng 15 % | `AppColors.glass`, `AppRadius.card` |
| Ô nhỏ trong thẻ | Nền trắng 16 %, bo góc 18 px | `AppColors.glassTile`, `AppRadius.tile` |
| Nhấn chính | Xanh chanh `#D2F76C`, chữ trên nền chanh `#1F2410` | `AppColors.lime`, `onLime` |
| Mức trạng thái | OK `#84AC64` · Watch `#E8B04A` · Act now `#E0664A` · Info `#8FC1D4` | `tokens.dart` |
| Thanh tiến độ vụ | Dải 4 màu `#6FA35A → #D2F76C → #E9C85E → #D99A45` (lúa non tới lúa chín) | `AppColors.seasonBar` |
| Màu cây | Rice `#D2F76C` · Mung bean `#C9A27A` · Corn `#E8B04A` · Watermelon `#E07A6E` · Rest `#9C8F7A` | `AppColors.crop()` |
| Ảnh bệnh | `benh-dom-nau-1.webp`, `-2`, `-3` | `app/assets/knowledge/` |
| Nhãn chú thích (học từ video tham khảo) | Chữ nhật nhỏ, bo 4 px, chữ SemiBold 22 px; nền chanh khi tốt, nền `#E8B04A` khi cần để ý, nền `#E0664A` khi khẩn | mới, cho video |
| Biểu tượng | Nét mảnh 2 px, bo đầu nét, màu trắng hoặc chanh, cùng kiểu `LineIcon` của app | `app/lib/ui/widgets/line_icons.dart` |

Màn hình điện thoại dựng lại trong Remotion theo đúng màu, font, bố cục của app (xem điểm chốt 7). Chạy bản web (`../.venv/flutter/bin/flutter build web`, mở bằng cấu hình `app-web`) để xem bố cục thật làm mẫu. Không vẽ giao diện khác app, trừ thẻ 3 cách làm ở cảnh 3.2–3.4 (đã thống nhất làm gọn riêng cho video).

---

## 3. Số liệu dùng trong video

**Thửa mẫu Trà Cú, vụ Lúa Thu Đông 2019**, lấy từ gói demo `app/assets/demo/fields/thua-mau/`. Đã chạy lại bằng app (Flutter, `main` ở `8334d55`). Mọi số dưới đây có trong dữ liệu.

| Ngày (ngày trong vụ) | Sự kiện | Loại |
|---|---|---|
| 3/10/2019 (0) | Vệ tinh thấy ruộng ngập nước → gieo. Vụ dài dự kiến 95 ngày, gặt khoảng 6/1/2020 | thật (NASA HLS, OPERA) |
| 15/10 (12) | Bản tin sáng: "Lúa đẻ nhánh, ngày 12/95. Hôm nay chưa có việc gấp." | thật |
| 22/10 (19) | Vệ tinh thấy mặt nước giảm | thật |
| 1/11 (29) | **Dễ bị đốm nâu**, mức "Cần để ý": 2 ngày liền trời thuận cho bệnh, dự báo 2 ngày tới còn thuận, độ ẩm 86 %, 3 ngày tới mưa khoảng 40 mm | thật |
| 2/11 (30) | **Rút nước phơi ruộng** (3 lựa chọn) | thật |
| 12/11 (40) | Vệ tinh thấy ruộng xanh lên; độ xanh 0,9 (9/10) | thật |
| 6/12 (64) | **Cho nước vào ruộng**: 10 ngày qua mưa 1 mm, mọi năm 24 mm | thật (đã bật trên app) |
| 15/12 (73) | **Trữ nước ngọt**: mặn ở cống gần ruộng 1,2 phần ngàn (trạm mặn Rynan) | thật (đã bật trên app) |
| 16/12 (74) | **Đã đến lúc chọn cách làm vụ tới. Còn khoảng 21 ngày là gặt.** | thật |
| 1/1/2020 (90) | Vệ tinh thấy ruộng đã gặt | thật |

**3 cách làm ở ngày 16/12/2019** (đã kiểm bằng app). Số tiền lời trong kho tri thức đang mang nhãn **[chưa xác minh]**, chỉ là số tham khảo. Tiền tính bằng triệu đồng/ha, trên video ghi "M VND/ha".

| | A · Rice as usual (cách đang làm) | B · Rest the field, straw mulch | C · Mung bean, then back to rice |
|---|---|---|---|
| Hợp với ưu tiên (tự chỉnh theo ruộng) | **12**/100 | **86**/100 | **54**/100 |
| Nước cần cả vụ | 5,500 m³/ha | 0 | 3,200 m³/ha |
| Chịu mặn tới | 1.5 ‰ | – (không trồng) | 1.5 ‰ |
| Đạm để lại cho đất | 0 kg/ha | 0 kg/ha | +20 kg/ha |
| Tiền lời tham khảo | ~3 M VND/ha | 0 (không tốn tiền đầu tư) | ~20 M VND/ha |
| Lịch | Chờ vụ Hè Thu: gieo 15/4, gặt 19/7/2020 | Nghỉ 7/1 → làm lại 7/3/2020 (60 ngày) | Gieo 14/1, gặt 24/3/2020 (70 ngày) |

Các cách khác trong bảng xếp hạng: Bắp 50/100; **Dưa hấu Tết bị khóa** (mặn ở kênh đã từ 1,2‰).

**4 thanh ưu tiên** (0–10), và điểm khi kéo (dùng ở cảnh 3.5, đã kiểm bằng app):

| Trạng thái thanh (Salt / Water / Soil / Profit) | Thứ hạng hiện ra |
|---|---|
| Tự chỉnh theo ruộng: **9 / 9 / 9 / 5** | B Rest 86 · C Mung bean 54 · A Rice 12 |
| Kéo Profit lên 10, các thanh khác xuống 2: **2 / 2 / 2 / 10** | B Mung bean 68 · C Corn 61 · A Rice 10 |
| Kéo tiếp Water lên 10: **2 / 10 / 2 / 10** | B Rest 74 · C Mung bean 60 · A Rice 7 |

4 lý do app tự đưa ra khi bấm nút tự chỉnh (số thật ngày 16/12/2019): mặn ở kênh 1,2 ‰ (từ 1 ‰ là cống phải đóng); đất cả vùng khô hơn mọi năm 18 % (NASA SMAP); 7 ngày qua ruộng thiếu 21 mm nước; ruộng đã làm lúa 8 vụ liền.

**Số của vụ vừa xong** (dùng ở cảnh ăn mừng, đều có trong dữ liệu):

- 90 ngày, gieo 3/10/2019 → vệ tinh thấy gặt 1/1/2020.
- Độ xanh cao nhất 9/10 (NASA HLS, tuần 6).
- Mưa cả vụ 292 mm, mọi năm 427 mm (NASA POWER): năm thiếu mưa.
- Mặn ở cống theo dõi mỗi ngày, cao nhất 1,86 ‰ (30/12, trạm mặn Rynan).
- Trong video: 3 việc nhắc đúng lúc, 1 bệnh báo sớm, 1 mốc chọn vụ tới.

**Không đưa vào:** năng suất (tấn/ha), tiền lời thực tế của vụ, số phần trăm "tăng năng suất". App không có các số này.

**Cách viết số trên video (tiếng Anh):** dấu phẩy ngăn hàng nghìn, dấu chấm thập phân (5,500 m³/ha; 1.5 ‰). Ngày viết kiểu "Oct 3", "Jan 1, 2020".

---

## 4. Kịch bản từng cảnh

Quy ước: thời gian tính bằng giây, lưới **0,25 giây** (nửa phách của nhạc 120 BPM). "Nhãn" là nhãn chú thích kiểu video tham khảo. Chữ trong ngoặc kép là chữ tiếng Anh hiện trên màn hình (nghĩa tiếng Việt ở mục 6).

### PHẦN 1 · 0,00 – 3,00 · Vấn đề thực tế

Nguồn hình: `source/shot1.mp4` (10 giây, 1280×720, 24 fps; có 3 đoạn: cận mặt 0,00–0,92; qua vai nhìn lúa đổ 0,92–2,00; toàn cảnh 2,00–10,00).

| Thời gian | Hình | Nhãn / chữ | Tiếng |
|---|---|---|---|
| 0,00 – 0,92 | shot1 từ 0,00 tới 0,92: cận mặt người nông dân lo lắng, trời mây xám. Phóng chậm 100 % → 105 %. | Nhãn cam đỏ ở 0,25: "Rice down before harvest." | Tiếng gió đồng, côn trùng (lấy từ shot1). Một nốt đàn bầu luyến xuống, buồn. Âm lượng 100 %. |
| 0,92 – 2,00 | shot1 từ 0,92 tới 2,00: qua vai, lúa chín đổ rạp. | Nhãn cam đỏ ở 1,00: "Off-season rain. Salt water came early." | Nền nhỏ dần còn 60 %. Sấm xa rất nhỏ. |
| 2,00 – 3,00 | shot1 từ 3,40 tới 4,40: toàn cảnh, hai tay ôm đầu. Từ 2,50 hình rút màu dần và phóng nhanh vào ruộng phía sau. 2,90 lóe trắng. | Nhãn cam đỏ ở 2,00: "Experience alone is no longer enough." | Nền nhỏ còn 15 %. 2,25 bắt đầu tiếng cymbal ngược, dâng lên. 2,90 – 3,00 cắt hết tiếng (lặng 0,1 giây để "hít vào"). |

### PHẦN 2 · 3,00 – 15,00 · Chọn ruộng, Today, Season map

Nhạc **bùng lên đúng 3,00**. Từ đây mọi hành động có tiếng riêng (bảng mục 5).

#### Cảnh 2.1 · 3,00 – 4,50 · Chọn ruộng

| Thời gian | Hình | Nhãn / chữ | Tiếng |
|---|---|---|---|
| 3,00 | Lóe trắng tan, hiện bản đồ vệ tinh nhìn từ trên xuống ở Trà Cú, khung chữ nhật xanh chanh trên một thửa ruộng, 4 nút tròn ở 4 góc. Bản đồ đập vào (phóng 115 % → 100 % trong 0,25 giây). | Tiêu đề màn: "My field is here" · Nhãn chanh: "Tap. Drag. Done." | DROP: trống, bass, câu đàn chính. |
| 3,25 | Con trỏ (ngón tay tròn) kéo nút góc trên phải, khung giãn ra. | | Tiếng chạm + tiếng kéo (hạt tick nhỏ theo đường kéo). |
| 3,50 | Kéo nút góc dưới trái, khung khớp bờ ruộng. | | Như trên, cao độ khác. |
| 3,75 | Bấm nút ↻, khung xoay nhẹ cho thẳng bờ. | | Bánh cóc 3 tiếng. |
| 4,00 | Hiện chip diện tích, số chạy lên. | "About … ha" (lấy số trên app) | Tiếng số chạy. |
| 4,25 | Ngón tay bấm nút xanh chanh. Nút lún xuống, nảy lên. | "Done, this is my field" | **Tiếng bấm chữ ký** + tiếng xác nhận. |

#### Cảnh 2.2 · 4,50 – 5,00 · Vào tab Today

| Thời gian | Hình | Nhãn / chữ | Tiếng |
|---|---|---|---|
| 4,50 | Lướt ngang sang tab "Today", máy quay lao vào thẻ tiến độ vụ: số to "0", thanh 4 màu, mốc gieo và gặt dưới thanh. | "Rice · Germination" · "Day 0/95" · "Sown Oct 3" · "Harvest ≈ Jan 6" | Tiếng gió lướt. |

#### Cảnh 2.3 · 5,00 – 6,50 · Ba vòng nhanh: thông báo ↔ Season map

Bộ đếm ngày chạy liên tục, thanh tiến độ đầy dần, mỗi ngày một tiếng tick. Mỗi vòng 0,5 giây: 0,25 giây thông báo, 0,25 giây cắt sang tab "Season map" thấy nút mốc sáng lên.

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 5,00 | Thông báo vệ tinh trượt xuống từ mép trên. | "Satellite: field flooded · Oct 3" | Tiếng vệ tinh (blip). |
| 5,25 | Season map: mốc "Sown · Germination" sáng xanh chanh. | "done · Oct 3" | Tiếng mốc cập nhật (bụp + chuông nhỏ). |
| 5,50 | Bộ đếm chạy 0 → 12. Thông báo bản tin sáng. | "Morning brief · Oct 15 · OK" / "Rice tillering, day 12/95." | **Tiếng thông báo** (bản thường). |
| 5,75 | Season map: mốc "Tillering" thành "đang ở đây". | "YOU ARE HERE · day 12/95" | Tiếng mốc cập nhật. |
| 6,00 | Bộ đếm 12 → 19. Thông báo vệ tinh. | "Satellite: water level down · Oct 22" | Tiếng vệ tinh. |
| 6,25 | Season map: thêm một dòng sự kiện, chấm nháy. | "Satellite just checked" | Tiếng mốc cập nhật. Bộ đếm chạy tiếp 19 → 29, tick dày dần. |

#### Cảnh 2.4 · 6,50 – 8,50 · Bệnh cây

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 6,50 | Bộ đếm dừng ở 29. Thông báo viền vàng cam trượt xuống, máy quay phóng vào. | Nhãn vàng cam: "Watch" · "Brown spot risk" · "2 days in a row favor the disease" | **Tiếng thông báo bản cảnh báo** + một tiếng trống trầm. |
| 6,75 | Ngón tay chạm thông báo. | | Tiếng bấm chữ ký. |
| 7,00 | Thẻ bệnh mở: khung ảnh lá có 4 góc trắng (như khung quét lá trong app). Ảnh `benh-dom-nau-1` hiện, một vạch sáng quét từ trên xuống. 7,25 đổi sang ảnh `-2`, 7,50 sang ảnh `-3`. | Tên bệnh to: "Brown spot" | Tiếng quét (sóng sin lên xuống ngắn). |
| 7,25 | Tiêu đề 1 đập vào, nội dung gõ nhanh bên dưới (0,2 giây). | **"Why the alert"** → "Hot and humid 2 days. ~40 mm rain in the next 3 days." | Tiếng đập tiêu đề + tiếng gõ phím nhanh. |
| 7,50 | Tiêu đề 2. | **"What it looks like"** → "Round brown spots, grey center, red-brown edge." | Như trên. |
| 7,75 | Tiêu đề 3. | **"Do now"** → "Balanced fertilizer with enough P and K. Keep water in the field." | Như trên. |
| 8,00 | Tiêu đề 4. | **"If you see it"** → "Call the commune plant-protection officer." | Như trên. |
| 8,25 | Vuốt thẻ đi lên, quay về thanh tiến độ. | | Tiếng gió lướt. |

#### Cảnh 2.5 · 8,50 – 9,75 · Việc 1: chọn một cách làm (cảnh phóng to kỹ nhất)

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 8,50 | Bộ đếm 29 → 30. Thông báo việc trượt xuống, có 3 nút. | "Today: Drain the field" / "Day 30, end of tillering." / [Drain] [Later] [Skip] | Tiếng thông báo. |
| 8,75 | Phóng 2 lần vào hàng 3 nút. Nút đầu viền chanh nhấp nháy nhẹ. | | Tiếng gió ngắn. |
| 9,00 | Ngón tay bấm "Drain". Nút đổ đầy màu chanh, hiện dấu ✓. | "Drain" ✓ | **Tiếng bấm chữ ký** + nốt xác nhận. |
| 9,25 | Cắt sang Season map: một dòng mới trượt vào đúng vị trí ngày 30, viền chanh lan ra một vòng sáng. | "Drain the field" / "Chosen: Drain" | Tiếng mốc cập nhật (bản to hơn). |

#### Cảnh 2.6 · 9,75 – 10,50 · Vòng nhanh: vệ tinh thấy lúa xanh lên

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 9,75 | Bộ đếm 30 → 40. Thông báo vệ tinh, kèm chip độ xanh. | "Satellite: field greening up · Nov 12" · "Greenness 9/10" | Tiếng vệ tinh. |
| 10,25 | Season map: mốc "Panicle initiation" sáng. | "YOU ARE HERE · day 40/95" | Tiếng mốc cập nhật. |

#### Cảnh 2.7 · 10,50 – 11,50 · Việc 2: Cho nước vào ruộng

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 10,50 | Bộ đếm 40 → 64 rất nhanh. Thông báo việc. | "Let water into the field" / "1 mm of rain in 10 days. Normal: 24 mm." / [Pump today] [Wait for tide] [Skip] | Tiếng thông báo. |
| 10,75 | Bấm "Pump today". | ✓ | Tiếng bấm chữ ký. |
| 11,00 | Season map: dòng mới trượt vào. | "Chosen: Pump today" | Tiếng mốc cập nhật. |

#### Cảnh 2.8 · 11,50 – 12,50 · Việc 3: Trữ nước ngọt

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 11,50 | Bộ đếm 64 → 73. Thông báo việc, kèm chip nguồn nhỏ "Local salinity station". | "Store fresh water" / "Salt water at the sluice: 1.2‰." / [Pump & store] [Close sluice] [Skip] | Tiếng thông báo. |
| 11,75 | Bấm "Close sluice". | ✓ | Tiếng bấm chữ ký. |
| 12,00 | Season map: dòng mới trượt vào. | "Chosen: Close sluice" | Tiếng mốc cập nhật. |

#### Cảnh 2.9 · 12,50 – 15,00 · Tới mốc chọn vụ tới

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 12,50 – 13,25 | Quay về thẻ tiến độ, quay chậm: số 73 → 74, vạch "hôm nay" trên thanh tiến sát dấu ◆. | "Day 74/95" | Nhạc lọc dần (nghe như sau bức tường), 2 tiếng tim đập trầm ở 12,50 và 13,00, tiếng dâng lên. |
| 13,25 | Thông báo lớn, viền chanh, có nút. Máy quay phóng sát. | "Time to plan next season" / "About 21 days to harvest." / [See 3 plans] | **Tiếng thông báo bản mốc quyết định** (đủ 3 nốt). |
| 13,75 | Cắt sang Season map: nút ◆ nhấp nháy, các nhánh vụ tới mọc ra từ ◆: Rice (chanh), Mung bean (nâu nhạt), Corn (vàng), Rest (nâu xám, nét đứt), Watermelon (mờ, nhãn "locked"). | "Plan next season · Open now" | Mỗi nhánh mọc một tiếng gảy đàn, đi lên. |
| 14,50 | Bấm "See 3 plans". | | Tiếng bấm chữ ký. |
| 14,75 – 15,00 | Màn hình co vào, chuyển cảnh. | | Tiếng dâng lên đỉnh, cắt. |

### PHẦN 3 · 15,00 – 25,00 · Luân canh: 3 cách làm

#### Cảnh 3.1 · 15,00 – 15,75 · Soạn 3 cách

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 15,00 | Màn chờ. Các chip nguồn bay từ mép vào giữa, mỗi chip một nửa nhịp ngắn (0,125 giây). | "Building 3 plans" · "NASA POWER" · "NASA HLS" · "NASA OPERA" · "NASA SMAP" · "Rynan salinity station" · "Agronomy rotation table" | Nhạc vào đoạn 2 (đầy hơn). Mỗi chip một tiếng blip, cao dần. |
| 15,50 | 3 thẻ A, B, C được chia ra như chia bài. | | 3 tiếng lật thẻ ở 15,50 – 15,625 – 15,75. |

#### Cảnh 3.2 – 3.4 · 15,75 – 18,75 · Đi từng cách (mỗi cách 1 giây)

App chưa có giao diện đẹp cho phần này, nên video dùng **thẻ làm gọn riêng**, cùng màu, font, kiểu kính mờ của app. Bố cục một thẻ (chiếm gần hết khung 1920×1080, căn giữa, rộng khoảng 1400 px):

```
┌──────────────────────────────────────────────────────────────┐
│ (A)  Rice as usual                     [current practice]    │  ← hàng tiêu đề
│                                                              │
│   ╭──────╮                                                   │
│   │  12  │  /100   Fit to your priorities                    │  ← vòng điểm
│   ╰──────╯                                                   │
│                                                              │
│ ┌────────────┐ ┌────────────┐ ┌────────────┐ ┌────────────┐  │
│ │ 💧 icon    │ │ 🧂 icon    │ │ 🌱 icon    │ │ 🪙 icon    │  │  ← 4 ô chỉ số
│ │ WATER      │ │ SALT LIMIT │ │ NITROGEN   │ │ PROFIT     │  │
│ │ 5,500      │ │ 1.5        │ │ 0          │ │ ~3         │  │
│ │ m³/ha      │ │ ‰          │ │ kg/ha left │ │ M VND/ha   │  │
│ │ ▬▬▬▭▭▭▭    │ │ ▬▭▭▭▭▭▭    │ │ ▬▬▭▭▭▭▭    │ │ ▬▭▭▭▭▭▭    │  │  ← thanh điểm 0–100 của mục
│ └────────────┘ └────────────┘ └────────────┘ └────────────┘  │
│                                                              │
│  WHY?  Familiar. But canal salt is 1.2‰, close to rice's     │  ← dòng Vì sao
│        1.5‰ limit.                                           │
│                                                              │
│  ──●──────────●───────────────────●──────────────●──          │  ← thanh lịch
│   harvest   rest            sow Apr 15      harvest Jul 19   │
└──────────────────────────────────────────────────────────────┘
```

Chi tiết:

- **Hàng tiêu đề:** chữ cái của cách trong vòng tròn màu cây (A chanh, B nâu xám, C nâu nhạt), tên cách SemiBold 44 px. Cách A có nhãn nhỏ "current practice".
- **Vòng điểm:** vòng tròn đường kính 160 px, nét 12 px. Phần đầy của vòng chạy từ 0 tới số điểm, màu chanh; số to Bold 72 px ở giữa, "/100" nhỏ bên cạnh. Chữ "Fit to your priorities" màu chữ phụ.
- **4 ô chỉ số tách riêng**, xếp một hàng, mỗi ô nền `glassTile`, bo 18 px, cao khoảng 260 px:
  - Biểu tượng nét mảnh 48 px ở góc trên trái (vẽ SVG theo kiểu `LineIcon` của app, không dùng emoji):
    - **WATER:** giọt nước.
    - **SALT LIMIT:** sóng nước có 3 hạt muối nhỏ phía trên.
    - **NITROGEN:** chồi lá non có chữ "N" nhỏ.
    - **PROFIT:** đồng xu.
  - Tên mục chữ hoa nhỏ, màu chữ phụ.
  - Con số to Bold 64 px, đơn vị nhỏ ngay dưới.
  - Thanh ngắn dưới cùng: điểm 0–100 của mục đó (số trong app). Ô có điểm cao nhất trong 3 cách thì viền chanh (giống "best cell" của app).
- **Dòng WHY?:** chữ **"WHY?"** Bold 56 px màu chanh đập vào, bên phải là một câu giải thích Regular 32 px gõ nhanh.
- **Thanh lịch:** đường mảnh có 4 chấm: gặt vụ này → nghỉ → gieo → gặt (cách B chỉ có "rest → replant").

Nhịp mỗi thẻ (1 giây):

| Mốc | Việc | Tiếng |
|---|---|---|
| +0,00 | Thẻ trượt vào phóng to; vòng điểm chạy từ 0 tới số điểm | Lật thẻ + số chạy (tick nhanh, cao dần, kết bằng "ting") |
| +0,25 | 4 ô chỉ số bật ra lần lượt, mỗi ô cách nhau 0,0625 giây; số trong ô chạy lên | 4 tiếng gảy đi lên |
| +0,50 | Chữ "WHY?" đập vào | Tiếng đập tiêu đề |
| +0,625 | Câu giải thích gõ nhanh | Gõ phím nhanh |
| +0,75 | Thanh lịch trượt qua | Gió lướt |

Nội dung 3 thẻ:

| Thời gian | Thẻ | Vòng điểm | WATER | SALT LIMIT | NITROGEN | PROFIT | WHY? | Thanh lịch |
|---|---|---|---|---|---|---|---|---|
| 15,75 – 16,75 | **A · Rice as usual** · "current practice" | **12** | 5,500 m³/ha | 1.5 ‰ | 0 kg/ha left | ~3 M VND/ha | "Familiar. But canal salt is 1.2‰, close to rice's 1.5‰ limit." | "wait for the next rice window · sow Apr 15 · harvest Jul 19" |
| 16,75 – 17,75 | **B · Rest the field, straw mulch** | **86** | 0 m³/ha | "no crop" | 0 kg/ha left | 0 · no cost | "Drought and salt year. Rice 8 seasons in a row. Save money, let the soil breathe." | "rest Jan 7 → replant Mar 7" |
| 17,75 – 18,75 | **C · Mung bean, then back to rice** | **54** | 3,200 m³/ha | 1.5 ‰ | +20 kg/ha left | ~20 M VND/ha | "Less water, avoids the March salt peak, roots leave nitrogen." | "sow Jan 14 · harvest Mar 24" |

Điểm từng ô (thanh ngắn, số trong app): A: nước 0, mặn 17, đất 20, lời 8 · B: nước 100, mặn 100, đất 85, lời 40 · C: nước 42, mặn 17, đất 88, lời 80. Ô sáng viền chanh: nước và mặn ở B, đất và lời ở C.

#### Cảnh 3.5 · 18,75 – 21,75 · Kéo thanh ưu tiên, app tính lại

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 18,75 | Máy quay lia lên khung ưu tiên phía trên: 4 thanh trượt, mỗi thanh ghi "Rank" và mức. | "What matters to you?" · Salt tolerance 9 · Water 9 · Soil benefit 9 · Profit 5 | Tiếng lia. |
| 19,00 – 19,50 | Ngón tay kéo "Profit" lên 10, rồi gạt nhanh 3 thanh kia xuống 2. | Nhãn chanh: "Want max profit?" | Mỗi nấc thanh một tiếng tick, cao lên khi kéo lên, thấp xuống khi kéo xuống. |
| 19,50 – 20,00 | 3 thẻ thu nhỏ ở dưới đổi chỗ, số điểm chạy lại. | B Mung bean **68** · C Corn **61** · A Rice **10** | Tiếng đổi chỗ (vút + cạch khi thẻ hạ xuống), số chạy. |
| 20,00 – 20,50 | Kéo "Water" lên 10. | Nhãn chanh: "Save water too?" | Tick đi lên. |
| 20,50 – 21,00 | Thẻ đổi chỗ lần 2. | B Rest **74** · C Mung bean **60** · A Rice **7** | Tiếng đổi chỗ, số chạy. |
| 21,00 | Bấm nút có biểu tượng lấp lánh. Cả 4 thanh tự trượt về 9 / 9 / 9 / 5. | "Auto-tune to my field" → "Tuned to your field" | Tiếng bấm chữ ký + tiếng lấp lánh, 4 thanh trượt kèm tiếng vút đi lên. |
| 21,125 – 21,50 | 4 chip lý do bật ra lần lượt, mỗi chip 0,125 giây. | "Canal salt 1.2‰" · "Soil 18% drier than normal" · "Short 21 mm of water" · "8 rice seasons in a row" | 4 tiếng bụp, cao dần. |
| 21,50 – 21,75 | Thẻ về chỗ cuối. | B Rest **86** · C Mung bean **54** · A Rice **12** | Tiếng cạch chắc. |

#### Cảnh 3.6 · 21,75 – 23,00 · Bày 3 cách, chọn B

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 21,75 | Khung rộng: 3 cột A, B, C xếp ngang, mỗi cột là bản thu nhỏ của thẻ ở cảnh 3.2–3.4 (vòng điểm + 4 ô chỉ số). Cột B sáng viền chanh, nhãn "Best fit". | | Nhạc rút còn trống và bass. |
| 22,25 | Con dấu đóng xuống góc trên. | "Code-checked · 6/6 rules passed" | Tiếng đóng dấu. |
| 22,50 | Ngón tay bấm nút dưới cột B. | "Choose plan B" | **Tiếng bấm chữ ký** (bản to nhất). Nhạc ngừng 0,25 giây ngay sau. |
| 22,75 | Hiện dòng xác nhận. Cách B không gieo cây nào nên không nói tới ngày gieo. | "Plan B saved. Your field rests until Mar 7." | Nốt xác nhận vang trong khoảng lặng. |

#### Cảnh 3.7 · 23,00 – 25,00 · Gặt và ăn mừng

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 23,00 | Cắt về thẻ tiến độ, thanh vọt từ 74 tới 90, số chạy rất nhanh. | "Day 90" | Tick dồn dập như cuộn trống, dâng lên. |
| 23,50 | Thông báo vệ tinh, mốc "Harvest" trên thanh nổ sáng. | "Satellite: field harvested · Jan 1, 2020" | Tiếng vệ tinh + **cú đập lớn** (trống, chũm chọe). |
| 23,50 – 25,00 | Hạt lúa vàng và đốm sáng chanh tung lên, rơi chậm. Chữ to hiện giữa khung. | **"Congratulations on a successful season!"** | Nhạc bùng lên đỉnh. Tiếng lắc (shaker) như hạt lúa rơi. |
| 24,00 – 24,50 | 4 ô số bật ra lần lượt (mỗi ô 0,125 giây), số chạy lên. | "90 days · Oct 3 → Jan 1" · "Peak greenness 9/10" · "Season rain 292 mm (normal 427)" · "Salt tracked daily, peak 1.86‰" | 4 tiếng ting cao dần. |
| 24,50 – 25,00 | Dòng nhỏ dưới các ô. | "3 timely tasks · 1 early disease alert · 1 next-season decision" | Nhạc giữ, chuẩn bị chuyển. |

### PHẦN 4 · 25,00 – 30,00 · Dữ liệu được dùng thế nào

#### Cảnh 4.1 · 25,00 – 27,50 · Các lớp dữ liệu phủ lên thửa ruộng

Thửa ruộng Trà Cú dựng 3D nghiêng (nhìn chéo từ trên). Mỗi lớp dữ liệu là một tấm mỏng rơi từ trên xuống, xếp chồng lên ruộng, nhãn tên ở cạnh tấm. Mỗi tấm rơi đúng một nửa phách (0,25 giây).

| Thời gian | Lớp | Nhãn | Tiếng |
|---|---|---|---|
| 25,00 | Ảnh độ xanh (dải xanh lá) | "NASA HLS · crop greenness · 30 m" | Nhạc đổi sang đoạn không khí: bass trầm, nhịp tick đều. Mỗi tấm rơi: tiếng "thụp" trầm, tấm sau thấp hơn tấm trước nửa cung. |
| 25,25 | Radar (xám xanh, thấy mặt nước) | "NASA OPERA radar · water on the field · 30 m" | |
| 25,50 | Ẩm đất (ô vuông to, xanh dương) | "NASA SMAP · soil moisture · 9 km" | |
| 25,75 | Mưa, nắng, nhiệt (ô rất to) | "NASA POWER · rain, sun, heat · ~50 km" | |
| 26,00 | Nhiệt mặt ruộng và độ cao (hai tấm mỏng cùng lúc) | "NASA ECOSTRESS · 70 m" · "NASADEM · 30 m" | |
| 26,25 | Một cột trạm mọc lên từ cống cạnh ruộng, tỏa vòng sóng. | "IoT salinity station · sluice by the field" | Tiếng sóng âm (sonar) 2 lần. |
| 26,50 | Hai tấm thẻ giấy bay vào từ hai bên. | "Plant Protection bulletins" · "Agronomy rotation table (FAO-56, Tra Vinh DARD)" | Tiếng lật giấy. |
| 26,75 – 27,50 | Mọi lớp ép lại thành một tia sáng chanh, bắn vào một chiếc điện thoại ở giữa khung. | | Tiếng hút ngược dâng lên, kết bằng tiếng nổ trầm ở 27,50. |

#### Cảnh 4.2 · 27,50 – 29,25 · Vụ mới, trợ lý vẫn ở đó

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 27,50 | Màn hình khóa Android, ô trợ lý (widget) trên màn hình chính đổi sang trạng thái nghỉ. | Widget: "Field resting between seasons" | Nhạc vào lại nhẹ. |
| 28,00 | Một thông báo mới trượt xuống, máy quay phóng nhẹ. | "Morning brief · Jan 7 · OK" / "Your field is resting between seasons." / "Chosen: Rest the field, straw mulch. Satellites keep watching." | **Tiếng thông báo bản thường**, giống hệt các lần trước, để người xem nhận ra. |
| 28,75 | Giữ hình. | | Nhạc giữ hợp âm. |

#### Cảnh 4.3 · 29,25 – 30,00 · Logo

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 29,25 | Điện thoại mờ đi, logo hiện giữa khung, chữ chanh trên nền tối. | **FieldMate** · "Your season companion, powered by NASA data" · "NASA Space Apps Challenge 2026 · Field Shift" · "field-mate.web.app" | **Tiếng logo**: đủ 3 nốt chữ ký, hợp âm ngân dài tới hết video. |

---

## 5. Thiết kế âm thanh

Âm thanh là điểm mạnh chính của video. Nguyên tắc:

1. **Một bảng tiếng riêng, dùng xuyên suốt.** Mỗi loại hành động luôn có cùng một tiếng, để người xem "nghe là biết" (giống tiếng thông báo của một app quen).
2. **Mọi hành động đều có tiếng.** Không có cú bấm, kéo, hiện chữ nào im lặng.
3. **Tiếng rơi đúng lưới nhạc 120 BPM.** Hành động nào cũng đặt ở mốc 0,25 giây (nửa phách) hoặc 0,125 giây (một phần tư phách) để tiếng hành động hòa vào nhạc như một nhạc cụ.
4. **Khoảng lặng có chủ ý** ở 2,90 (trước khi bùng), 22,50 (sau khi chọn B) để cú tiếp theo mạnh hơn.

### 5.1 Tiếng chữ ký của FieldMate

Một câu 3 nốt đi lên (ví dụ Mi – Sol# – Si, giọng Mi trưởng), tiếng gỗ (marimba hoặc kalimba) trộn một lớp chuông thủy tinh mỏng. Tất cả tiếng thông báo dùng câu này:

| Loại | Cách dùng câu chữ ký | Dài |
|---|---|---|
| Thông báo thường (bản tin, việc) | 2 nốt đầu: Mi → Si | 0,25 giây |
| Cảnh báo bệnh | 2 nốt, đổi thành quãng thứ: Mi → Sol, thêm một tiếng trống trầm, hơi rè | 0,3 giây |
| Mốc quyết định | Đủ 3 nốt, thêm chuông lấp lánh | 0,5 giây |
| Logo cuối | Đủ 3 nốt rồi ngân hợp âm Mi trưởng | 0,75 giây, ngân tới 30,00 |

### 5.2 Bảng tiếng hành động

| Hành động | Tiếng | Ghi chú |
|---|---|---|
| Bấm nút (tiếng bấm chữ ký) | "Cốc" gỗ ngắn 30 ms + "tách" cao rất nhỏ | Nút quan trọng (Done, chọn cách làm, Choose plan B) thêm một nốt Mi gảy nhẹ |
| Kéo nút tròn trên bản đồ | Chuỗi tick hạt nhỏ theo đường kéo | |
| Xoay khung | Bánh cóc 3 tiếng | |
| Kéo thanh ưu tiên | Mỗi nấc 1 tick, cao độ theo mức 0–10 | Kéo lên thì tiếng cao dần |
| Bộ đếm ngày chạy | Hi-hat đóng, mỗi ngày một tiếng, kèm chuỗi nốt gỗ cao lên từng bậc theo nửa phách khi thanh tiến độ dài ra (học từ video tham khảo) | Đếm nhanh thì tiếng dày như cuộn trống |
| Thông báo vệ tinh | "Blip" điện tử ngắn kèm vệt quét sonar | Khác hẳn tiếng thông báo để phân biệt "vệ tinh thấy" với "app báo việc" |
| Mốc trên Season map cập nhật | "Bụp" mềm + chuông nhỏ | Lần đầu chọn việc (9,25) to hơn |
| Lướt, chuyển cảnh | Tiếng gió ngắn 150 ms | |
| Quét ảnh bệnh | Sóng sin lên xuống ngắn | |
| Tiêu đề đập vào ("Why the alert", "WHY?") | Trống tom trầm + tiếng giấy đập | |
| Chữ gõ nhanh | Bàn phím mềm, rất nhanh, theo đúng số chữ | |
| Số điểm chạy, vòng điểm đầy dần | Tick nhanh, cao dần, kết bằng "ting" | |
| Ô chỉ số bật ra (cảnh 3.2–3.4) | 4 tiếng gảy đi lên, mỗi ô một nốt | |
| Thẻ đổi chỗ | "Vút" + "cạch" khi thẻ hạ xuống | |
| Chip bật ra | "Bụp" nhỏ, cao dần theo thứ tự | |
| Đóng dấu "6/6 rules" | Tiếng con dấu cao su | |
| Gặt và ăn mừng | Cuộn trống dâng → chũm chọe + trống lớn → tiếng lắc như hạt lúa rơi | |
| Lớp dữ liệu rơi | "Thụp" trầm, mỗi tấm thấp hơn nửa cung | |
| Trạm IoT | Sonar 2 lần | |
| Gom về điện thoại | Tiếng hút ngược dâng lên → tiếng nổ trầm | |

### 5.3 Nhạc nền

- **120 BPM, nhịp 4/4**, 30 giây = 60 phách = 15 ô nhịp.
- Thể loại: điện tử tươi, nhịp nảy (kiểu tropical house nhẹ hoặc future garage), có một câu **đàn bầu hoặc đàn tranh** gảy làm chất miền Tây.
- Cấu trúc:

| Thời gian | Đoạn nhạc |
|---|---|
| 0,00 – 3,00 | Mở: tiếng đồng ruộng thật (từ shot1) + nền đàn dây buồn + một nốt đàn bầu luyến. Nhỏ dần 100 % → 15 %. 2,25 cymbal ngược dâng lên. 2,90 – 3,00 lặng. |
| 3,00 | **Bùng**: trống, bass, câu đàn chính vào cùng lúc. |
| 3,00 – 12,50 | Đoạn 1: nhịp đều, để chỗ cho tiếng hành động. |
| 12,50 – 15,00 | Dồn: bỏ trống và bass, lọc nhạc như sau bức tường, chỉ còn tick và tim đập. Từ 13,00 tiếng gió (nhiễu trắng) dâng lên 2 giây, trống vào lại đúng 15,00. |
| 15,00 – 22,50 | Đoạn 2: đầy hơn, thêm lớp đàn dây và hợp âm. |
| 22,50 – 22,75 | Lặng nửa phách sau khi bấm "Choose plan B". |
| 23,00 – 25,00 | Cao trào ăn mừng. |
| 25,00 – 27,50 | Không khí: bỏ trống, giữ bass trầm, tick đều, các tiếng lớp dữ liệu. Từ 26,75 tiếng gió dâng lên, trống vào lại ở 27,50. |
| 27,50 – 30,00 | Vào lại nhẹ, kết bằng tiếng logo và hợp âm ngân. |

### 5.4 Trộn tiếng

- Tiếng hành động luôn nổi trên nhạc. Mỗi khi có tiếng hành động, nhạc tự hạ 3–4 dB trong 100 ms (sidechain).
- Độ to cả bài khoảng −14 LUFS (chuẩn web), đỉnh không quá −1 dBTP.
- Xuất hai bản: bản có nhạc, và bản chỉ có tiếng hành động (để dễ sửa sau).
- Chỉ dùng nhạc và tiếng có giấy phép dùng tự do (CC0 hoặc tự làm). Ghi nguồn vào `submission/`.

---

## 6. Bộ chữ tiếng Anh (để kiểm soát nội dung)

Mọi chữ hiện trên video lấy từ bảng này. Cột "Nghĩa / gốc trong app" để đối chiếu với chữ tiếng Việt của app. Sửa chữ thì sửa ở bảng này trước.

| Cảnh | Chữ trên video (tiếng Anh) | Nghĩa / gốc trong app |
|---|---|---|
| 1 | "Rice down before harvest." | Lúa đổ trước ngày gặt. |
| 1 | "Off-season rain. Salt water came early." | Mưa trái mùa. Mặn về sớm. |
| 1 | "Experience alone is no longer enough." | Kinh nghiệm cũ không còn đủ. |
| 2.1 | "My field is here" · "Tap. Drag. Done." | `setupPickTitle` "Ruộng tôi ở đây" · nhãn video |
| 2.1 | "About … ha" | `areaLine` (bỏ đơn vị "công") |
| 2.1 | "Done, this is my field" | `setupPickDone` |
| 2.2 | "Today" · "Season map" | `tabToday`, `tabFlow` |
| 2.2 | "Rice · Germination" · "Day 0/95" · "Sown Oct 3" · "Harvest ≈ Jan 6" | thẻ tiến độ vụ: Lúa · Nảy mầm, ngày 0/95, gieo 3/10, gặt khoảng 6/1 |
| 2.3 | "Satellite: field flooded · Oct 3" | `eventFlooded` |
| 2.3 | "done · Oct 3" | `doneOn` |
| 2.3 | "Morning brief · Oct 15 · OK" / "Rice tillering, day 12/95." | `notifBriefTitle`, `statusOk`, dòng ruộng của bản tin 15/10 |
| 2.3 | "YOU ARE HERE · day 12/95" | `hereNow` |
| 2.3 | "Satellite: water level down · Oct 22" | `eventWaterDown` |
| 2.3 | "Satellite just checked" | `satelliteChecked` |
| 2.4 | "Watch" · "Brown spot risk" · "2 days in a row favor the disease" | `statusWatch` Cần để ý, `diseaseLikely` Dễ bị đốm nâu, `diseaseDays` |
| 2.4 | "Brown spot" | Đốm nâu |
| 2.4 | "Why the alert" → "Hot and humid 2 days. ~40 mm rain in the next 3 days." | `whyAppWarns` Vì sao app báo; số ngày 1/11/2019 |
| 2.4 | "What it looks like" → "Round brown spots, grey center, red-brown edge." | `diseaseLook` Nhìn thế nào; rút từ `look` |
| 2.4 | "Do now" → "Balanced fertilizer with enough P and K. Keep water in the field." | `diseaseNow` Nên làm ngay; rút từ `now` |
| 2.4 | "If you see it" → "Call the commune plant-protection officer." | `diseaseIfSeen` Nếu đã thấy bệnh; rút từ `if_seen` (báo cán bộ BVTV xã) |
| 2.5 | "Today: Drain the field" / "Day 30, end of tillering." / [Drain] [Later] [Skip] | việc `rut_nuoc_phoi_ruong` Rút nước phơi ruộng; nút: Rút nước / Để sau / Không làm |
| 2.5 | "Chosen: Drain" | `chosenLine` Đã chọn: Rút nước |
| 2.6 | "Satellite: field greening up · Nov 12" · "Greenness 9/10" | `eventGreenUp`; độ xanh trên thang 10 |
| 2.6 | "YOU ARE HERE · day 40/95" · "Panicle initiation" | `hereNow`; giai đoạn làm đòng |
| 2.7 | "Let water into the field" / "1 mm of rain in 10 days. Normal: 24 mm." / [Pump today] [Wait for tide] [Skip] | việc `cho_nuoc` Cho nước vào ruộng; nút: Bơm hôm nay / Chờ triều / Không làm |
| 2.7 | "Chosen: Pump today" | Đã chọn: Bơm hôm nay |
| 2.8 | "Store fresh water" / "Salt water at the sluice: 1.2‰." / [Pump & store] [Close sluice] [Skip] | việc `tru_nuoc_ngot` Trữ nước ngọt; nút: Bơm trữ nước / Đóng cống / Không làm |
| 2.8 | "Local salinity station" | chip nguồn: trạm mặn địa phương |
| 2.8 | "Chosen: Close sluice" | Đã chọn: Đóng cống |
| 2.9 | "Day 74/95" | ngày 74/95 |
| 2.9 | "Time to plan next season" / "About 21 days to harvest." / [See 3 plans] | `notifDecisionTitle`, `notifDecisionBody`, `notifDecisionAction` |
| 2.9 | "Plan next season · Open now" · "Rice" · "Mung bean" · "Corn" · "Rest" · "Watermelon · locked" | `decisionNode`, `decisionOpenNow`, tên cây, `branchLocked` |
| 3.1 | "Building 3 plans" | `composing` Đang soạn 3 cách làm |
| 3.1 | "NASA POWER" · "NASA HLS" · "NASA OPERA" · "NASA SMAP" · "Rynan salinity station" · "Agronomy rotation table" | nguồn dữ liệu |
| 3.2–3.4 | "Fit to your priorities" · "/100" | `scoreTotal` Hợp với ưu tiên |
| 3.2–3.4 | "WATER" · "SALT LIMIT" · "NITROGEN" · "PROFIT" | `scoreWater` Nước cần cả vụ, `scoreSalt` Chịu mặn tới, `scoreNitrogen` Đạm để lại cho đất, `scoreProfit` Tiền lời |
| 3.2–3.4 | "m³/ha" · "‰" · "kg/ha left" · "M VND/ha" | đơn vị: m³/ha, phần ngàn, kg đạm/ha để lại, triệu đồng/ha |
| 3.2–3.4 | "WHY?" | `why` Vì sao? |
| 3.2 | "Rice as usual" · "current practice" | Lúa như cũ · `currentPractice` cách đang làm |
| 3.2 | "Familiar. But canal salt is 1.2‰, close to rice's 1.5‰ limit." | Quen làm. Nhưng mặn kênh đã 1,2‰, sát ngưỡng lúa 1,5‰. |
| 3.2 | "wait for the next rice window · sow Apr 15 · harvest Jul 19" | chờ vụ Hè Thu · gieo 15/4 · gặt 19/7 |
| 3.3 | "Rest the field, straw mulch" | Cho đất nghỉ, phủ rơm |
| 3.3 | "no crop" · "0 · no cost" | không trồng · lời 0, không tốn tiền đầu tư |
| 3.3 | "Drought and salt year. Rice 8 seasons in a row. Save money, let the soil breathe." | Năm hạn mặn. Lúa đã 8 vụ liền. Giữ vốn, cho đất thở. |
| 3.3 | "rest Jan 7 → replant Mar 7" | `restFromShort`, `restToShort`: nghỉ 7/1 → làm lại 7/3 |
| 3.4 | "Mung bean, then back to rice" | Trồng đậu xanh rồi quay lại lúa |
| 3.4 | "Less water, avoids the March salt peak, roots leave nitrogen." | Đỡ nước, né đỉnh mặn tháng 3, rễ đậu để lại đạm. |
| 3.4 | "sow Jan 14 · harvest Mar 24" | gieo 14/1 · gặt 24/3 |
| 3.5 | "What matters to you?" · "Salt tolerance" · "Water" · "Soil benefit" · "Profit" · "Rank" | `weightsTitle`, tên 4 thanh, `weightsRank` |
| 3.5 | "Want max profit?" · "Save water too?" | nhãn chú thích, chỉ có trong video |
| 3.5 | "Auto-tune to my field" → "Tuned to your field" | `weightsAutoButton` Tự chỉnh theo ruộng, `weightsAutoOn` |
| 3.5 | "Canal salt 1.2‰" · "Soil 18% drier than normal" · "Short 21 mm of water" · "8 rice seasons in a row" | rút từ 4 lý do tự chỉnh |
| 3.6 | "Best fit" | `scoreBest` Hợp nhất |
| 3.6 | "Code-checked · 6/6 rules passed" | `rulesChecked`, `rulesPassed` |
| 3.6 | "Choose plan B" | `chooseOption` Chọn cách B |
| 3.6 | "Plan B saved. Your field rests until Mar 7." | Đã lưu cách B. Ruộng nghỉ tới 7/3. (thay cho `optionSaved` vì cách B không gieo) |
| 3.7 | "Day 90" | ngày 90 |
| 3.7 | "Satellite: field harvested · Jan 1, 2020" | `eventHarvested` |
| 3.7 | "Congratulations on a successful season!" | Chúc mừng một vụ mùa thành công! |
| 3.7 | "90 days · Oct 3 → Jan 1" · "Peak greenness 9/10" · "Season rain 292 mm (normal 427)" · "Salt tracked daily, peak 1.86‰" | 4 ô số ở mục 3 |
| 3.7 | "3 timely tasks · 1 early disease alert · 1 next-season decision" | 3 việc nhắc đúng lúc · 1 bệnh báo sớm · 1 mốc chọn vụ tới |
| 4.1 | "NASA HLS · crop greenness · 30 m" · "NASA OPERA radar · water on the field · 30 m" · "NASA SMAP · soil moisture · 9 km" · "NASA POWER · rain, sun, heat · ~50 km" · "NASA ECOSTRESS · 70 m" · "NASADEM · 30 m" | `srcHls`, `srcOpera`, `srcSmap`, `srcPower`, `srcEcostress`, `srcDem` |
| 4.1 | "IoT salinity station · sluice by the field" | trạm mặn IoT ở cống gần ruộng |
| 4.1 | "Plant Protection bulletins" · "Agronomy rotation table (FAO-56, Tra Vinh DARD)" | Bản tin Cục BVTV · Bảng luân canh Nông học (FAO-56, Sở NN Trà Vinh) |
| 4.2 | "Field resting between seasons" | `widgetFallow` Ruộng nghỉ giữa vụ |
| 4.2 | "Morning brief · Jan 7 · OK" / "Your field is resting between seasons." / "Chosen: Rest the field, straw mulch. Satellites keep watching." | `notifBriefTitle`, `notifFallowLine`, `notifChosenLine` |
| 4.3 | "FieldMate" · "Your season companion, powered by NASA data" · "NASA Space Apps Challenge 2026 · Field Shift" · "field-mate.web.app" | tên app, câu giới thiệu, tên cuộc thi, địa chỉ web |

---

## 7. Ghi chú cho người dựng (Opus 5.5)

1. **Bảng thời gian ở mục 4 là nguồn sự thật.** Dựng một file mốc thời gian (JSON hoặc tương tự) liệt kê mọi hành động hình và tiếng theo giây, rồi dựng hình và tiếng cùng đọc từ file đó, để tiếng luôn khớp hình.
2. **Giao diện dựng lại trong Remotion** theo màu, font, bo góc, bố cục ở mục 2, chữ tiếng Anh. Bản web của app (chế độ demo, tua tới từng ngày ở mục 3) chỉ dùng làm mẫu để nhìn bố cục.
3. **Không thêm số nào ngoài mục 3.** Nếu cần thêm số, lấy trong gói demo và ghi vào mục 3 trước.
4. **Chữ chỉ lấy từ bảng mục 6.** Không viết thêm câu mới.
5. **Ảnh bệnh** dùng 3 ảnh đốm nâu trong `app/assets/knowledge/`; kiểm tra giấy phép ảnh ở `NGUON-ANH-BENH.md` trước khi đưa vào video. Chép ảnh, font, ảnh nền cần dùng vào `source/`.
6. **Cảnh 1** cắt từ `source/shot1.mp4` đúng các mốc ở bảng Phần 1 (đổi 24 fps sang 30 fps).
7. Xuất: MP4 H.264, 1920×1080, 30 fps, tiếng AAC 48 kHz, khoảng −14 LUFS, ra `out/`.
