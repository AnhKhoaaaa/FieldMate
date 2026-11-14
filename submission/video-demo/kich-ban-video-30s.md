# Kịch bản video demo 30 giây: FieldMate

Bản nháp để nhóm chốt. Sau khi chốt, file này là đầu vào cho Opus 5.5 dựng motion graphic.

- Đề: NASA Space Apps Challenge 2026, **Field Shift: Adapting Farms with NASA Data**.
- Thông điệp một câu: *FieldMate đọc dữ liệu NASA và dữ liệu địa phương, đi cùng nông hộ suốt vụ, rồi gần cuối vụ đưa ra 3 cách làm cho vụ tới.*
- Người xem: Ban giám khảo. Xem một lần, không dừng lại đọc. Mỗi khung chữ chỉ cần nhận ra, không cần đọc hết.

---

## 0. Các điểm cần chốt trước khi dựng

| # | Điểm | Đề xuất của kịch bản | Cách khác |
|---|---|---|---|
| 1 | **Thứ tự cảnh bệnh.** Dữ liệu thật của vụ: bệnh đốm nâu báo ở **ngày 29**, sớm hơn mọi việc có 3 lựa chọn (việc đầu tiên là ngày 30). | 3 vòng nhanh (vệ tinh, bản tin sáng) → **bệnh** → 3 vòng chọn việc → mốc chọn vụ tới. Giữ đúng ngày thật, khớp với bản web BGK tự bấm thử. | Làm đúng thứ tự cũ (3 vòng chọn việc rồi mới tới bệnh): phải dời bệnh sang ngày khác, khi đó cảnh bệnh là minh họa, không khớp bản web. |
| 2 | **Hai việc ngày 64 & 73.** Ngày 64 "Cho nước vào ruộng" và ngày 73 "Trữ nước ngọt". | **ĐÃ BẬT THẬT TRÊN APP**: Đã cập nhật luật đọc mặn trạm Rynan (1,2‰ ngày 15/12) và thiếu nước 20 mm (ngày 6/12), cả 2 việc đều bật thật 100% trên app và bản web. | – |
| 3 | **Cách B là gì.** Sau nút "Tự chỉnh theo ruộng", cách B do app tính là **"Cho đất nghỉ, phủ rơm"** (86/100), không phải một cây trồng. | Chọn B = Cho đất nghỉ. Đúng với năm hạn mặn, đúng tinh thần "Field Shift" (đổi cách làm để thích nghi). | Muốn B là cây trồng: để thanh "Tiền lời" cao trước khi chọn, khi đó B = **Đậu xanh** (68/100). Nhưng phải bỏ bước bấm "Tự chỉnh theo ruộng" ngay trước khi chọn. |
| 4 | **Thanh ưu tiên.** App có **4 thanh**: Chịu mặn, Nước, Lợi cho đất, Tiền lời (không có thanh "kinh phí" riêng; tiền đầu tư đã gộp trong "Tiền lời"). Nút tên là **"Tự chỉnh theo ruộng"**. | Giữ đúng 4 thanh và tên nút của app, để BGK mở web thấy giống video. | Đổi tên nút thành "Tối ưu với tôi" thì phải sửa cả app (file ARB) cho khớp. |
| 5 | **Điểm số.** Điểm 3 cách làm trong kịch bản tính theo đúng công thức `app/lib/domain/rotation_engine.dart` với số của ngày 16/12/2019, tính ngoài app (máy dựng kịch bản chưa có Flutter). | Trước khi dựng, mở bản web ở ngày 16/12/2019, chụp màn 3 cách làm để đối chiếu từng số. Lệch thì lấy số trên app. | – |
| 6 | **Khung hình.** | 16:9, 1920×1080, 30 fps (giống video tham khảo). Điện thoại đặt giữa khung, các cảnh zoom chiếm cả khung. | 9:16 cho mạng xã hội: làm bản thứ hai sau. |

---

## 1. Học gì từ video tham khảo (`NASA_VID/Reference/ref.mp4`)

File `ref.mp4` có tiếng (AAC, 44,1 kHz, 178 giây). File cũ `rè.mp4` cùng hình nhưng không có tiếng. Phần tiếng dưới đây đo bằng máy (nhịp, độ to, ảnh phổ), không phải nghe bằng tai.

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
| Font | Be Vietnam Pro (Light, Regular, Medium, SemiBold, Bold) | `app/assets/fonts/` |
| Nền | Ảnh ruộng mờ `nen-ngang.webp` / `nen-tren-cao.webp`, phủ dải màu `#5A6A33 → #2E3A1B → #151B0C` | `app/assets/images/`, `tokens.dart` |
| Thẻ | Kính mờ, bo góc 28 px, viền trắng 15 % | `AppColors.glass`, `AppRadius.card` |
| Nhấn chính | Xanh chanh `#D2F76C`, chữ trên nền chanh `#1F2410` | `AppColors.lime`, `onLime` |
| Mức trạng thái | Ổn `#84AC64` · Cần để ý `#E8B04A` · Làm ngay `#E0664A` · Thông tin `#8FC1D4` | `tokens.dart` |
| Thanh tiến độ vụ | Dải 4 màu `#6FA35A → #D2F76C → #E9C85E → #D99A45` (lúa non tới lúa chín) | `AppColors.seasonBar` |
| Màu cây | Lúa `#D2F76C` · Đậu xanh `#C9A27A` · Bắp `#E8B04A` · Dưa hấu `#E07A6E` · Nghỉ đất `#9C8F7A` | `AppColors.crop()` |
| Ảnh bệnh | `benh-dom-nau-1.webp`, `-2`, `-3` | `app/assets/knowledge/` |
| Nhãn chú thích (học từ video tham khảo) | Chữ nhật nhỏ, bo 4 px, chữ SemiBold 22 px; nền chanh khi tốt, nền `#E8B04A` khi cần để ý, nền `#E0664A` khi khẩn | mới, cho video |

Màn hình điện thoại dựng lại bằng giao diện thật của app (chụp bản web `flutter run -d chrome`, hoặc dựng lại bằng HTML theo đúng màu, font, bố cục ở trên). Không vẽ giao diện khác app.

---

## 3. Số liệu dùng trong video

**Thửa mẫu Trà Cú, vụ Lúa Thu Đông 2019**, lấy từ gói demo `app/assets/demo/fields/thua-mau/` và bản chụp `app/test/fixtures/demo_snapshots.json`. Mọi số dưới đây có trong dữ liệu; số nào là minh họa thì ghi rõ.

| Ngày (ngày trong vụ) | Sự kiện | Loại |
|---|---|---|
| 3/10/2019 (0) | Vệ tinh thấy ruộng ngập nước → gieo. Vụ dài dự kiến 95 ngày, gặt khoảng 6/1/2020 | thật (NASA HLS, OPERA) |
| 15/10 (12) | Bản tin sáng: "Lúa đẻ nhánh, ngày 12/95. Hôm nay chưa có việc gấp." | thật |
| 22/10 (19) | Vệ tinh thấy mặt nước giảm | thật |
| 1/11 (29) | **Dễ bị đốm nâu**, mức "Cần để ý": 2 ngày liền trời thuận cho bệnh, dự báo 2 ngày tới còn thuận, độ ẩm 86 %, 3 ngày tới mưa khoảng 40 mm | thật |
| 2/11 (30) | **Rút nước phơi ruộng** (3 lựa chọn) | thật |
| 12/11 (40) | Vệ tinh thấy ruộng xanh lên; độ xanh 0,9 (9/10) | thật |
| 6/12 (64) | **Cho nước vào ruộng**: 10 ngày qua mưa 1 mm, mọi năm 24 mm; thiếu nước 7 ngày 20 mm | **thật** (đã bật trên app) |
| 15/12 (73) | **Trữ nước ngọt**: mặn ở cống gần ruộng 1,2 phần ngàn (trạm mặn Rynan) | **thật** (đã bật trên app) |
| 16/12 (74) | **Đã đến lúc chọn cách làm vụ tới. Còn khoảng 21 ngày là gặt.** | thật |
| 1/1/2020 (90) | Vệ tinh thấy ruộng đã gặt | thật |

**3 cách làm ở ngày 16/12/2019** (số tính theo công thức của app, chờ đối chiếu, xem điểm chốt 5). Số tiền lời trong kho tri thức đang mang nhãn **[chưa xác minh]**, chỉ là số tham khảo.

| | A · Lúa như cũ (cách đang làm) | B · Cho đất nghỉ, phủ rơm | C · Trồng đậu xanh rồi quay lại lúa |
|---|---|---|---|
| Hợp với ưu tiên (Tự chỉnh theo ruộng) | **12**/100 | **86**/100 | **54**/100 |
| Nước cần cả vụ | 5.500 m³/ha | 0 | 3.200 m³/ha |
| Chịu mặn tới | 1,5 ‰ | (không trồng) | 1,5 ‰ |
| Đạm để lại cho đất | 0 kg/ha | 0 kg/ha | 20 kg/ha |
| Tiền lời tham khảo | ~3 triệu/ha | 0 (không tốn tiền đầu tư) | ~20 triệu/ha |
| Lịch | Chờ vụ Hè Thu: gieo 15/4, gặt 19/7/2020 | Nghỉ 7/1 → làm lại 7/3/2020 (60 ngày) | Gieo 14/1, gặt 24/3/2020 (70 ngày) |

Các cách khác trong bảng xếp hạng: Bắp ~50/100; **Dưa hấu Tết bị khóa** ("Mặn ở kênh đã từ 1,2‰: tưới vào dưa thì quả sượng, nứt, cháy dây").

**4 thanh ưu tiên** (0–10), và điểm khi kéo (dùng ở cảnh 3.5):

| Trạng thái thanh (Mặn / Nước / Đất / Lời) | Thứ hạng hiện ra |
|---|---|
| Tự chỉnh theo ruộng: **9 / 9 / 9 / 5** | B Nghỉ đất 86 · C Đậu xanh 54 · A Lúa 12 |
| Kéo Lời lên 10, các thanh khác xuống 2: **2 / 2 / 2 / 10** | B Đậu xanh 68 · C Bắp 61 · A Lúa 10 |
| Kéo tiếp Nước lên 10: **2 / 10 / 2 / 10** | B Nghỉ đất 74 · C Đậu xanh 60 · A Lúa 7 |

4 lý do app tự đưa ra khi bấm "Tự chỉnh theo ruộng" (số thật ngày 16/12/2019): mặn ở kênh 1,24 ‰ (từ 1 ‰ là cống phải đóng); đất cả vùng khô hơn mọi năm 18 % (NASA SMAP); 7 ngày qua ruộng thiếu 21 mm nước; ruộng đã làm lúa 8 vụ liền (ảnh vệ tinh từ 2016).

**Số của vụ vừa xong** (dùng ở cảnh ăn mừng, đều có trong dữ liệu):

- 90 ngày, gieo 3/10/2019 → vệ tinh thấy gặt 1/1/2020.
- Độ xanh cao nhất 9/10 (NASA HLS, tuần 6).
- Mưa cả vụ 292 mm, mọi năm 427 mm (NASA POWER): năm thiếu mưa.
- Mặn ở cống theo dõi mỗi ngày, cao nhất 1,86 ‰ (30/12, trạm mặn Rynan).
- Trong video: 3 việc nhắc đúng lúc, 1 bệnh báo sớm, 1 mốc chọn vụ tới.

**Không đưa vào:** năng suất (tấn/ha), tiền lời thực tế của vụ, số phần trăm "tăng năng suất". App không có các số này.

---

## 4. Kịch bản từng cảnh

Quy ước: thời gian tính bằng giây, lưới **0,25 giây** (nửa phách của nhạc 120 BPM). "Nhãn" là nhãn chú thích kiểu video tham khảo. Chữ trong ngoặc kép là chữ hiện trên màn hình; chữ gốc của app ở cột cuối để đối chiếu.

### PHẦN 1 · 0,00 – 3,00 · Vấn đề thực tế

Nguồn hình: `NASA_VID/source/shot1.mp4` (10 giây, 1280×720, 24 fps; có 3 đoạn: cận mặt 0,00–0,92; qua vai nhìn lúa đổ 0,92–2,00; toàn cảnh 2,00–10,00).

| Thời gian | Hình | Nhãn / chữ | Tiếng |
|---|---|---|---|
| 0,00 – 0,92 | shot1 từ 0,00 tới 0,92: cận mặt người nông dân lo lắng, trời mây xám. Phóng chậm 100 % → 105 %. | Nhãn cam đỏ ở 0,25: "Lúa đổ trước ngày gặt." | Tiếng gió đồng, côn trùng (lấy từ shot1). Một nốt đàn bầu luyến xuống, buồn. Âm lượng 100 %. |
| 0,92 – 2,00 | shot1 từ 0,92 tới 2,00: qua vai, lúa chín đổ rạp. | Nhãn cam đỏ ở 1,00: "Mưa trái mùa. Mặn về sớm." | Nền nhỏ dần còn 60 %. Sấm xa rất nhỏ. |
| 2,00 – 3,00 | shot1 từ 3,40 tới 4,40: toàn cảnh, hai tay ôm đầu. Từ 2,50 hình rút màu dần và phóng nhanh vào ruộng phía sau. 2,90 lóe trắng. | Nhãn cam đỏ ở 2,00: "Kinh nghiệm cũ không còn đủ." | Nền nhỏ còn 15 %. 2,25 bắt đầu tiếng cymbal ngược, dâng lên. 2,90 – 3,00 cắt hết tiếng (lặng 0,1 giây để "hít vào"). |

### PHẦN 2 · 3,00 – 15,00 · Chọn ruộng, Hôm nay, Sơ đồ vụ

Nhạc **bùng lên đúng 3,00**. Từ đây mọi hành động có tiếng riêng (bảng mục 5).

#### Cảnh 2.1 · 3,00 – 4,50 · Chọn ruộng

| Thời gian | Hình | Nhãn / chữ | Tiếng |
|---|---|---|---|
| 3,00 | Lóe trắng tan, hiện bản đồ vệ tinh nhìn từ trên xuống ở Trà Cú, khung chữ nhật xanh chanh trên một thửa ruộng, 4 nút tròn ở 4 góc. Bản đồ đập vào (phóng 115 % → 100 % trong 0,25 giây). | Nhãn chanh: "Chạm ruộng. Kéo khung. Xong." | DROP: trống, bass, câu đàn chính. |
| 3,25 | Con trỏ (ngón tay tròn) kéo nút góc trên phải, khung giãn ra. | | Tiếng chạm + tiếng kéo (hạt tick nhỏ theo đường kéo). |
| 3,50 | Kéo nút góc dưới trái, khung khớp bờ ruộng. | | Như trên, cao độ khác. |
| 3,75 | Bấm nút ↻, khung xoay nhẹ cho thẳng bờ. | | Bánh cóc 3 tiếng. |
| 4,00 | Hiện chip diện tích, số chạy lên. | "Khoảng … công (… ha)" (lấy số trên app) | Tiếng số chạy. |
| 4,25 | Ngón tay bấm nút xanh chanh. Nút lún xuống, nảy lên. | "Xong, đây là ruộng nhà tôi" | **Tiếng bấm chữ ký** + tiếng xác nhận. |

#### Cảnh 2.2 · 4,50 – 5,00 · Vào tab Hôm nay

| Thời gian | Hình | Nhãn / chữ | Tiếng |
|---|---|---|---|
| 4,50 | Lướt ngang sang tab "Hôm nay", máy quay lao vào thẻ tiến độ vụ: số to "0", thanh 4 màu, mốc gieo và gặt dưới thanh. | "Lúa · Nảy mầm" · "ngày 0/95" · "gieo 3/10" · "gặt khoảng 6/1" | Tiếng gió lướt. |

#### Cảnh 2.3 · 5,00 – 6,50 · Ba vòng nhanh: thông báo ↔ Sơ đồ vụ

Bộ đếm ngày chạy liên tục, thanh tiến độ đầy dần, mỗi ngày một tiếng tick. Mỗi vòng 0,5 giây: 0,25 giây thông báo, 0,25 giây cắt sang tab "Sơ đồ vụ" thấy nút mốc sáng lên.

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 5,00 | Thông báo vệ tinh trượt xuống từ mép trên. | "Vệ tinh thấy ruộng ngập nước · 3/10" | Tiếng vệ tinh (blip). |
| 5,25 | Sơ đồ vụ: mốc "Gieo · Nảy mầm" sáng xanh chanh. | "xong · 3/10" | Tiếng mốc cập nhật (bụp + chuông nhỏ). |
| 5,50 | Bộ đếm chạy 0 → 12. Thông báo bản tin sáng. | "Bản tin sáng 15/10 · Ổn" / "Lúa đẻ nhánh, ngày 12/95." | **Tiếng thông báo** (bản thường). |
| 5,75 | Sơ đồ vụ: mốc "Đẻ nhánh" thành "đang ở đây". | "ĐANG Ở ĐÂY · ngày 12/95" | Tiếng mốc cập nhật. |
| 6,00 | Bộ đếm 12 → 19. Thông báo vệ tinh. | "Vệ tinh thấy mặt nước giảm · 22/10" | Tiếng vệ tinh. |
| 6,25 | Sơ đồ vụ: thêm một dòng sự kiện, chấm nháy. | "Vệ tinh vừa kiểm" | Tiếng mốc cập nhật. Bộ đếm chạy tiếp 19 → 29, tick dày dần. |

#### Cảnh 2.4 · 6,50 – 8,50 · Bệnh cây

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 6,50 | Bộ đếm dừng ở 29. Thông báo viền vàng cam trượt xuống, máy quay phóng vào. | Nhãn vàng cam: "Cần để ý" · "Dễ bị đốm nâu" · "2 ngày liền trời thuận cho bệnh" | **Tiếng thông báo bản cảnh báo** + một tiếng trống trầm. |
| 6,75 | Ngón tay chạm thông báo. | | Tiếng bấm chữ ký. |
| 7,00 | Thẻ bệnh mở: khung ảnh lá có 4 góc trắng (như khung quét lá trong app). Ảnh `benh-dom-nau-1` hiện, một vạch sáng quét từ trên xuống. 7,25 đổi sang ảnh `-2`, 7,50 sang ảnh `-3`. | Tên bệnh to: "Đốm nâu" | Tiếng quét (sóng sin lên xuống ngắn). |
| 7,25 | Tiêu đề 1 đập vào, nội dung gõ nhanh bên dưới (0,2 giây). | **"Vì sao app báo"** → "Nóng ẩm 2 ngày liền, 3 ngày tới mưa ~40 mm." | Tiếng đập tiêu đề + tiếng gõ phím nhanh. |
| 7,50 | Tiêu đề 2. | **"Nhìn thế nào"** → "Đốm tròn nâu, giữa xám, viền nâu đỏ." | Như trên. |
| 7,75 | Tiêu đề 3. | **"Nên làm ngay"** → "Bón đủ lân, kali. Giữ nước ruộng." | Như trên. |
| 8,00 | Tiêu đề 4. | **"Nếu đã thấy bệnh"** → "Báo cán bộ BVTV xã." | Như trên. |
| 8,25 | Vuốt thẻ đi lên, quay về thanh tiến độ. | | Tiếng gió lướt. |

#### Cảnh 2.5 · 8,50 – 9,75 · Việc 1: chọn một cách làm (cảnh phóng to kỹ nhất)

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 8,50 | Bộ đếm 29 → 30. Thông báo việc trượt xuống, có 3 nút. | "Hôm nay: Rút nước phơi ruộng" / "Lúa ngày 30, cuối đẻ nhánh." / [Rút nước] [Để sau] [Không làm] | Tiếng thông báo. |
| 8,75 | Phóng 2 lần vào hàng 3 nút. Nút đầu viền chanh nhấp nháy nhẹ. | | Tiếng gió ngắn. |
| 9,00 | Ngón tay bấm "Rút nước". Nút đổ đầy màu chanh, hiện dấu ✓. | "Rút nước" ✓ | **Tiếng bấm chữ ký** + nốt xác nhận. |
| 9,25 | Cắt sang Sơ đồ vụ: một dòng mới trượt vào đúng vị trí ngày 30, viền chanh lan ra một vòng sáng. | "Rút nước phơi ruộng" / "Đã chọn: Rút nước" | Tiếng mốc cập nhật (bản to hơn). |

#### Cảnh 2.6 · 9,75 – 10,50 · Vòng nhanh: vệ tinh thấy lúa xanh lên

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 9,75 | Bộ đếm 30 → 40. Thông báo vệ tinh, kèm chip độ xanh. | "Vệ tinh thấy ruộng xanh lên · 12/11" · "Độ xanh 9/10" | Tiếng vệ tinh. |
| 10,25 | Sơ đồ vụ: mốc "Làm đòng" sáng. | "ĐANG Ở ĐÂY · ngày 40/95" | Tiếng mốc cập nhật. |

#### Cảnh 2.7 · 10,50 – 11,50 · Việc 2: Cho nước vào ruộng

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 10,50 | Bộ đếm 40 → 64 rất nhanh. Thông báo việc. | "Cho nước vào ruộng" / "10 ngày qua mưa 1 mm, mọi năm 24 mm." / [Bơm hôm nay] [Chờ triều] [Không làm] | Tiếng thông báo. |
| 10,75 | Bấm "Bơm hôm nay". | ✓ | Tiếng bấm chữ ký. |
| 11,00 | Sơ đồ vụ: dòng mới trượt vào. | "Đã chọn: Bơm hôm nay" | Tiếng mốc cập nhật. |

#### Cảnh 2.8 · 11,50 – 12,50 · Việc 3: Trữ nước ngọt

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 11,50 | Bộ đếm 64 → 73. Thông báo việc, kèm chip nguồn nhỏ "Trạm mặn địa phương". | "Trữ nước ngọt" / "Mặn về tới cống: 1,2 phần ngàn." / [Bơm trữ nước] [Đóng cống] [Không làm] | Tiếng thông báo. |
| 11,75 | Bấm "Đóng cống". | ✓ | Tiếng bấm chữ ký. |
| 12,00 | Sơ đồ vụ: dòng mới trượt vào. | "Đã chọn: Đóng cống" | Tiếng mốc cập nhật. |

#### Cảnh 2.9 · 12,50 – 15,00 · Tới mốc chọn vụ tới

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 12,50 – 13,25 | Quay về thẻ tiến độ, quay chậm: số 73 → 74, vạch "hôm nay" trên thanh tiến sát dấu ◆. | "ngày 74/95" | Nhạc lọc dần (nghe như sau bức tường), 2 tiếng tim đập trầm ở 12,50 và 13,00, tiếng dâng lên. |
| 13,25 | Thông báo lớn, viền chanh, có nút. Máy quay phóng sát. | "Đã đến lúc chọn cách làm vụ tới" / "Còn khoảng 21 ngày là gặt." / [Xem 3 cách] | **Tiếng thông báo bản mốc quyết định** (đủ 3 nốt). |
| 13,75 | Cắt sang Sơ đồ vụ: nút ◆ nhấp nháy, các nhánh vụ tới mọc ra từ ◆: lúa (chanh), đậu xanh (nâu nhạt), bắp (vàng), nghỉ đất (nâu xám, nét đứt), dưa hấu (mờ, nhãn "khóa"). | "Chọn cách làm vụ tới · Đang mở" | Mỗi nhánh mọc một tiếng gảy đàn, đi lên. |
| 14,50 | Bấm "Xem 3 cách". | | Tiếng bấm chữ ký. |
| 14,75 – 15,00 | Màn hình co vào, chuyển cảnh. | | Tiếng dâng lên đỉnh, cắt. |

### PHẦN 3 · 15,00 – 25,00 · Luân canh: 3 cách làm

#### Cảnh 3.1 · 15,00 – 15,75 · Soạn 3 cách

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 15,00 | Màn chờ "Đang soạn 3 cách làm". Các chip nguồn bay từ mép vào giữa, mỗi chip một nửa nhịp ngắn (0,125 giây). | "NASA POWER" · "NASA HLS" · "NASA OPERA" · "NASA SMAP" · "Trạm mặn Rynan" · "Bảng luân canh Nông học" | Nhạc vào đoạn 2 (đầy hơn). Mỗi chip một tiếng blip, cao dần. |
| 15,50 | 3 thẻ A, B, C được chia ra như chia bài. | | 3 tiếng lật thẻ ở 15,50 – 15,625 – 15,75. |

#### Cảnh 3.2 – 3.4 · 15,75 – 18,75 · Đi từng cách (mỗi cách 1 giây)

Mỗi thẻ cùng một nhịp:
- +0,00: thẻ phóng to chiếm khung, số điểm chạy từ 0 lên.
- +0,25: 4 thanh ngắn mọc ra (nước, mặn, đạm, lời), số đi kèm.
- +0,50: chữ **"VÌ SAO?"** đập vào thật to, màu chanh.
- +0,625: một dòng giải thích gõ nhanh dưới chữ "Vì sao?".
- +0,75: thanh lịch (gặt vụ này → nghỉ → gieo → gặt) trượt qua.

| Thời gian | Thẻ | Chữ |
|---|---|---|
| 15,75 – 16,75 | **A · Lúa như cũ**, nhãn nhỏ "cách đang làm" | **12**/100 · Nước 5.500 m³/ha · Chịu mặn 1,5 ‰ · Đạm 0 · Lời ~3 tr/ha · **VÌ SAO?** "Quen làm. Nhưng mặn kênh đã 1,24‰, sát ngưỡng lúa 1,5‰." · "chờ vụ Hè Thu · gieo 15/4" |
| 16,75 – 17,75 | **B · Cho đất nghỉ, phủ rơm** | **86**/100 · Nước 0 · Đạm 0 · Lời 0, không tốn vốn · **VÌ SAO?** "Năm hạn mặn. Lúa đã 8 vụ liền. Giữ vốn, cho đất thở." · "nghỉ 7/1 → làm lại 7/3" |
| 17,75 – 18,75 | **C · Trồng đậu xanh rồi quay lại lúa** | **54**/100 · Nước 3.200 m³/ha · Chịu mặn 1,5 ‰ · Đạm để lại 20 kg/ha · Lời ~20 tr/ha · **VÌ SAO?** "Đỡ nước, né đỉnh mặn tháng 3, rễ đậu để lại đạm." · "gieo 14/1 · gặt 24/3" |

Tiếng mỗi thẻ: lật thẻ → số điểm chạy (tick nhanh, cao dần, kết bằng tiếng "ting") → 4 tiếng gảy cho 4 thanh → tiếng đập "VÌ SAO?" → gõ phím nhanh → gió lướt cho thanh lịch.

#### Cảnh 3.5 · 18,75 – 21,75 · Kéo thanh ưu tiên, app tính lại

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 18,75 | Máy quay lia lên khung ưu tiên phía trên: 4 thanh trượt, mỗi thanh ghi "Hạng" và mức. | "Bạn coi trọng điều gì?" · Chịu mặn 9 · Nước 9 · Lợi cho đất 9 · Tiền lời 5 | Tiếng lia. |
| 19,00 – 19,50 | Ngón tay kéo "Tiền lời" lên 10, rồi gạt nhanh 3 thanh kia xuống 2. | Nhãn chanh: "Muốn lời nhiều?" | Mỗi nấc thanh một tiếng tick, cao lên khi kéo lên, thấp xuống khi kéo xuống. |
| 19,50 – 20,00 | 3 thẻ thu nhỏ ở dưới đổi chỗ, số điểm chạy lại. | B Đậu xanh **68** · C Bắp **61** · A Lúa **10** | Tiếng đổi chỗ (vút + cạch khi thẻ hạ xuống), số chạy. |
| 20,00 – 20,50 | Kéo "Nước" lên 10. | Nhãn chanh: "Tiết kiệm nước?" | Tick đi lên. |
| 20,50 – 21,00 | Thẻ đổi chỗ lần 2. | B Nghỉ đất **74** · C Đậu xanh **60** · A Lúa **7** | Tiếng đổi chỗ, số chạy. |
| 21,00 | Bấm nút có biểu tượng lấp lánh. Cả 4 thanh tự trượt về 9 / 9 / 9 / 5. | "Tự chỉnh theo ruộng" → "Đang tự chỉnh theo ruộng" | Tiếng bấm chữ ký + tiếng lấp lánh, 4 thanh trượt kèm tiếng vút đi lên. |
| 21,125 – 21,50 | 4 chip lý do bật ra lần lượt, mỗi chip 0,125 giây. | "Mặn kênh 1,24‰" · "Đất khô hơn mọi năm 18%" · "Thiếu 21 mm nước" · "Lúa 8 vụ liền" | 4 tiếng bụp, cao dần. |
| 21,50 – 21,75 | Thẻ về chỗ cuối. | B Nghỉ đất **86** · C Đậu xanh **54** · A Lúa **12** | Tiếng cạch chắc. |

#### Cảnh 3.6 · 21,75 – 23,00 · Bày 3 cách, chọn B

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 21,75 | Khung rộng: 3 cột A, B, C xếp ngang (bố cục màn hình rộng của app). Cột B sáng viền chanh, nhãn "Hợp nhất". | | Nhạc rút còn trống và bass. |
| 22,25 | Con dấu đóng xuống góc trên. | "Code đã kiểm 6/6 luật · Đạt" | Tiếng đóng dấu. |
| 22,50 | Ngón tay bấm nút dưới cột B. | "Chọn cách B" | **Tiếng bấm chữ ký** (bản to nhất). Nhạc ngừng 0,25 giây ngay sau. |
| 22,75 | Hiện dòng xác nhận. | "Đã lưu cách B. Vệ tinh sẽ kiểm ngày gieo." | Nốt xác nhận vang trong khoảng lặng. |

#### Cảnh 3.7 · 23,00 – 25,00 · Gặt và ăn mừng

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 23,00 | Cắt về thẻ tiến độ, thanh vọt từ 74 tới 90, số chạy rất nhanh. | "ngày 90" | Tick dồn dập như cuộn trống, dâng lên. |
| 23,50 | Thông báo vệ tinh, mốc "Gặt" trên thanh nổ sáng. | "Vệ tinh thấy ruộng đã gặt · 1/1/2020" | Tiếng vệ tinh + **cú đập lớn** (trống, chũm chọe). |
| 23,50 – 25,00 | Hạt lúa vàng và đốm sáng chanh tung lên, rơi chậm. Chữ to hiện giữa khung. | **"Chúc mừng một vụ mùa thành công!"** | Nhạc bùng lên đỉnh. Tiếng lắc (shaker) như hạt lúa rơi. |
| 24,00 – 24,50 | 4 ô số bật ra lần lượt (mỗi ô 0,125 giây), số chạy lên. | "90 ngày · gieo 3/10 → gặt 1/1" · "Độ xanh cao nhất 9/10" · "Mưa cả vụ 292 mm (mọi năm 427)" · "Mặn theo dõi mỗi ngày, cao nhất 1,86‰" | 4 tiếng ting cao dần. |
| 24,50 – 25,00 | Dòng nhỏ dưới các ô. | "3 việc nhắc đúng lúc · 1 bệnh báo sớm · 1 mốc chọn vụ tới" | Nhạc giữ, chuẩn bị chuyển. |

### PHẦN 4 · 25,00 – 30,00 · Dữ liệu được dùng thế nào

#### Cảnh 4.1 · 25,00 – 27,50 · Các lớp dữ liệu phủ lên thửa ruộng

Thửa ruộng Trà Cú dựng 3D nghiêng (nhìn chéo từ trên). Mỗi lớp dữ liệu là một tấm mỏng rơi từ trên xuống, xếp chồng lên ruộng, nhãn tên ở cạnh tấm. Mỗi tấm rơi đúng một nửa phách (0,25 giây).

| Thời gian | Lớp | Nhãn | Tiếng |
|---|---|---|---|
| 25,00 | Ảnh độ xanh (dải xanh lá) | "NASA HLS · độ xanh · 30 m" | Nhạc đổi sang đoạn không khí: bass trầm, nhịp tick đều. Mỗi tấm rơi: tiếng "thụp" trầm, tấm sau thấp hơn tấm trước nửa cung. |
| 25,25 | Radar (xám xanh, thấy mặt nước) | "NASA OPERA radar · nước trên ruộng · 30 m" | |
| 25,50 | Ẩm đất (ô vuông to, xanh dương) | "NASA SMAP · ẩm đất · 9 km" | |
| 25,75 | Mưa, nắng, nhiệt (ô rất to) | "NASA POWER · mưa, nắng, nhiệt · ~50 km" | |
| 26,00 | Nhiệt mặt ruộng và độ cao (hai tấm mỏng cùng lúc) | "NASA ECOSTRESS · 70 m" · "NASADEM · 30 m" | |
| 26,25 | Một cột trạm mọc lên từ cống cạnh ruộng, tỏa vòng sóng. | "Trạm mặn IoT · cống gần ruộng" | Tiếng sóng âm (sonar) 2 lần. |
| 26,50 | Hai tấm thẻ giấy bay vào từ hai bên. | "Bản tin Cục BVTV" · "Bảng luân canh Nông học (FAO-56, Sở NN Trà Vinh)" | Tiếng lật giấy. |
| 26,75 – 27,50 | Mọi lớp ép lại thành một tia sáng chanh, bắn vào một chiếc điện thoại ở giữa khung. | | Tiếng hút ngược dâng lên, kết bằng tiếng nổ trầm ở 27,50. |

#### Cảnh 4.2 · 27,50 – 29,25 · Vụ mới, trợ lý vẫn ở đó

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 27,50 | Màn hình khóa Android, ô trợ lý (widget) trên màn hình chính đổi sang trạng thái nghỉ. | Widget: "Ruộng nghỉ giữa vụ" | Nhạc vào lại nhẹ. |
| 28,00 | Một thông báo mới trượt xuống, máy quay phóng nhẹ. | "Bản tin sáng 7/1 · Ổn" / "Ruộng đang nghỉ giữa hai vụ." / "Đã chọn: Cho đất nghỉ, phủ rơm. Vệ tinh sẽ tự kiểm." | **Tiếng thông báo bản thường**, giống hệt các lần trước, để người xem nhận ra. |
| 28,75 | Giữ hình. | | Nhạc giữ hợp âm. |

#### Cảnh 4.3 · 29,25 – 30,00 · Logo

| Thời gian | Hình | Chữ | Tiếng |
|---|---|---|---|
| 29,25 | Điện thoại mờ đi, logo hiện giữa khung, chữ chanh trên nền tối. | **FieldMate** · "Trợ lý mùa vụ cho nông hộ" · "NASA Space Apps Challenge 2026 · Field Shift" · "field-mate.web.app" | **Tiếng logo**: đủ 3 nốt chữ ký, hợp âm ngân dài tới hết video. |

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
| Bấm nút (tiếng bấm chữ ký) | "Cốc" gỗ ngắn 30 ms + "tách" cao rất nhỏ | Nút quan trọng (Xong, chọn cách làm, Chọn cách B) thêm một nốt Mi gảy nhẹ |
| Kéo nút tròn trên bản đồ | Chuỗi tick hạt nhỏ theo đường kéo | |
| Xoay khung | Bánh cóc 3 tiếng | |
| Kéo thanh ưu tiên | Mỗi nấc 1 tick, cao độ theo mức 0–10 | Kéo lên thì tiếng cao dần |
| Bộ đếm ngày chạy | Hi-hat đóng, mỗi ngày một tiếng, kèm chuỗi nốt gỗ cao lên từng bậc theo nửa phách khi thanh tiến độ dài ra (học từ video tham khảo) | Đếm nhanh thì tiếng dày như cuộn trống |
| Thông báo vệ tinh | "Blip" điện tử ngắn kèm vệt quét sonar | Khác hẳn tiếng thông báo để phân biệt "vệ tinh thấy" với "app báo việc" |
| Mốc trên Sơ đồ vụ cập nhật | "Bụp" mềm + chuông nhỏ | Lần đầu chọn việc (9,25) to hơn |
| Lướt, chuyển cảnh | Tiếng gió ngắn 150 ms | |
| Quét ảnh bệnh | Sóng sin lên xuống ngắn | |
| Tiêu đề đập vào ("Vì sao app báo", "VÌ SAO?") | Trống tom trầm + tiếng giấy đập | |
| Chữ gõ nhanh | Bàn phím mềm, rất nhanh, theo đúng số chữ | |
| Số điểm chạy | Tick nhanh, cao dần, kết bằng "ting" | |
| Thẻ đổi chỗ | "Vút" + "cạch" khi thẻ hạ xuống | |
| Chip bật ra | "Bụp" nhỏ, cao dần theo thứ tự | |
| Đóng dấu "6/6 luật" | Tiếng con dấu cao su | |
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
| 22,50 – 22,75 | Lặng nửa phách sau khi bấm "Chọn cách B". |
| 23,00 – 25,00 | Cao trào ăn mừng. |
| 25,00 – 27,50 | Không khí: bỏ trống, giữ bass trầm, tick đều, các tiếng lớp dữ liệu. Từ 26,75 tiếng gió dâng lên, trống vào lại ở 27,50. |
| 27,50 – 30,00 | Vào lại nhẹ, kết bằng tiếng logo và hợp âm ngân. |

### 5.4 Trộn tiếng

- Tiếng hành động luôn nổi trên nhạc. Mỗi khi có tiếng hành động, nhạc tự hạ 3–4 dB trong 100 ms (sidechain).
- Độ to cả bài khoảng −14 LUFS (chuẩn web), đỉnh không quá −1 dBTP.
- Xuất hai bản: bản có nhạc, và bản chỉ có tiếng hành động (để dễ sửa sau).
- Chỉ dùng nhạc và tiếng có giấy phép dùng tự do (CC0 hoặc tự làm). Ghi nguồn vào `submission/`.

---

## 6. Bộ chữ rút gọn (để kiểm soát nội dung)

Chữ trên app thường dài, cảnh chỉ 0,25–1 giây nên rút gọn. Cột "Chữ gốc trong app" để đối chiếu. Sửa chữ thì sửa ở bảng này trước.

| Cảnh | Chữ trong video | Chữ gốc trong app (ARB hoặc kho tri thức) |
|---|---|---|
| 2.1 | "Xong, đây là ruộng nhà tôi" | `setupPickDone` (giữ nguyên) |
| 2.2 | "Lúa · Nảy mầm" · "ngày 0/95" · "gieo 3/10" · "gặt khoảng 6/1" | thẻ tiến độ vụ (giữ nguyên) |
| 2.3 | "Vệ tinh thấy ruộng ngập nước · 3/10" | `eventFlooded` + ngày |
| 2.3 | "Bản tin sáng 15/10 · Ổn" / "Lúa đẻ nhánh, ngày 12/95." | bản tin sáng 15/10 (rút còn 2 dòng) |
| 2.3 | "Vệ tinh thấy mặt nước giảm · 22/10" | `eventWaterDown` + ngày |
| 2.4 | "Cần để ý" · "Dễ bị đốm nâu" · "2 ngày liền trời thuận cho bệnh" | `statusWatch`, `diseaseLikely`, `diseaseDays` |
| 2.4 | "Vì sao app báo" → "Nóng ẩm 2 ngày liền, 3 ngày tới mưa ~40 mm." | `whyAppWarns`; số từ dữ liệu 1/11/2019 |
| 2.4 | "Nhìn thế nào" → "Đốm tròn nâu, giữa xám, viền nâu đỏ." | `diseaseLook`; rút từ mục `look` của đốm nâu |
| 2.4 | "Nên làm ngay" → "Bón đủ lân, kali. Giữ nước ruộng." | `diseaseNow`; rút từ mục `now` |
| 2.4 | "Nếu đã thấy bệnh" → "Báo cán bộ BVTV xã." | `diseaseIfSeen`; rút từ mục `if_seen` |
| 2.5 | "Hôm nay: Rút nước phơi ruộng" / "Lúa ngày 30, cuối đẻ nhánh." / [Rút nước] [Để sau] [Không làm] | việc `rut_nuoc_phoi_ruong`; nút dùng tên ngắn (`short`) |
| 2.5 | "Đã chọn: Rút nước" | `chosenLine` |
| 2.6 | "Vệ tinh thấy ruộng xanh lên · 12/11" · "Độ xanh 9/10" | `eventGreenUp`; độ xanh trên thang 10 |
| 2.7 | "Cho nước vào ruộng" / "10 ngày qua mưa 1 mm, mọi năm 24 mm." / [Bơm hôm nay] [Chờ triều] [Không làm] | việc `cho_nuoc` (minh họa) |
| 2.8 | "Trữ nước ngọt" / "Mặn về tới cống: 1,2 phần ngàn." / [Bơm trữ nước] [Đóng cống] [Không làm] | việc `tru_nuoc_ngot` (minh họa) |
| 2.9 | "Đã đến lúc chọn cách làm vụ tới" / "Còn khoảng 21 ngày là gặt." / [Xem 3 cách] | `notifDecisionTitle`, `notifDecisionBody`, `notifDecisionAction` (giữ nguyên) |
| 2.9 | "Chọn cách làm vụ tới · Đang mở" · nhánh "khóa" | `decisionNode`, `branchLocked` |
| 3.1 | "Đang soạn 3 cách làm" | `composing` |
| 3.2 | "Lúa như cũ" · "cách đang làm" | kho tri thức, `currentPractice` |
| 3.2 | "Quen làm. Nhưng mặn kênh đã 1,24‰, sát ngưỡng lúa 1,5‰." | rút từ lợi ích của cách A và số mặn, sức chịu mặn của lúa |
| 3.3 | "Cho đất nghỉ, phủ rơm" | kho tri thức (giữ nguyên) |
| 3.3 | "Năm hạn mặn. Lúa đã 8 vụ liền. Giữ vốn, cho đất thở." | rút từ gợi ý luân canh lúa → nghỉ đất |
| 3.4 | "Trồng đậu xanh rồi quay lại lúa" | kho tri thức (giữ nguyên) |
| 3.4 | "Đỡ nước, né đỉnh mặn tháng 3, rễ đậu để lại đạm." | rút từ gợi ý luân canh lúa → đậu xanh |
| 3.2–3.4 | "VÌ SAO?" | `why` ("Vì sao?"), viết hoa cho video |
| 3.5 | "Bạn coi trọng điều gì?" · "Chịu mặn" · "Nước" · "Lợi cho đất" · "Tiền lời" | `weightsTitle`, tên 4 thanh |
| 3.5 | "Muốn lời nhiều?" · "Tiết kiệm nước?" | nhãn chú thích, chỉ có trong video |
| 3.5 | "Tự chỉnh theo ruộng" · "Đang tự chỉnh theo ruộng" | `weightsAutoButton`, `weightsAutoOn` |
| 3.5 | "Mặn kênh 1,24‰" · "Đất khô hơn mọi năm 18%" · "Thiếu 21 mm nước" · "Lúa 8 vụ liền" | rút từ 4 lý do tự chỉnh |
| 3.6 | "Hợp nhất" · "Code đã kiểm 6/6 luật · Đạt" · "Chọn cách B" | `scoreBest`, `rulesChecked`, `rulesPassed`, `chooseOption` |
| 3.6 | "Đã lưu cách B. Vệ tinh sẽ kiểm ngày gieo." | `optionSaved` (giữ nguyên) |
| 3.7 | "Vệ tinh thấy ruộng đã gặt · 1/1/2020" | `eventHarvested` + ngày |
| 3.7 | "Chúc mừng một vụ mùa thành công!" | chỉ có trong video |
| 3.7 | 4 ô số và dòng tóm tắt | số ở mục 3 |
| 4.1 | Tên các lớp dữ liệu | `srcHls`, `srcOpera`, `srcSmap`, `srcPower`, `srcEcostress`, `srcDem` (rút gọn) |
| 4.2 | "Ruộng nghỉ giữa vụ" | `widgetFallow` |
| 4.2 | "Bản tin sáng 7/1 · Ổn" / "Ruộng đang nghỉ giữa hai vụ." / "Đã chọn: Cho đất nghỉ, phủ rơm. Vệ tinh sẽ tự kiểm." | `notifBriefTitle`, `notifFallowLine`, `notifChosenLine` |
| 4.3 | "FieldMate" · "Trợ lý mùa vụ cho nông hộ" · "NASA Space Apps Challenge 2026 · Field Shift" · "field-mate.web.app" | |

---

## 7. Ghi chú cho người dựng (Opus 5.5)

1. **Bảng thời gian ở mục 4 là nguồn sự thật.** Dựng một file mốc thời gian (JSON hoặc tương tự) liệt kê mọi hành động hình và tiếng theo giây, rồi dựng hình và tiếng cùng đọc từ file đó, để tiếng luôn khớp hình.
2. **Giao diện phải giống app thật**: màu, font, bo góc, bố cục ở mục 2. Có thể chụp bản web (`flutter run -d chrome`, chế độ demo, tua tới từng ngày ở mục 3) rồi tách lớp, hoặc dựng lại bằng HTML theo đúng các thông số.
3. **Không thêm số nào ngoài mục 3.** Nếu cần thêm số, lấy trong gói demo và ghi vào mục 3 trước.
4. **Chữ chỉ lấy từ bảng mục 6.** Không viết thêm câu mới cho nông hộ.
5. **Cảnh minh họa** (việc ngày 64 và 73) chỉ cần ghi chú trong file này, không cần hiện chữ "minh họa" trên video, nếu nhóm chốt giữ (điểm chốt 2).
6. **Ảnh bệnh** dùng 3 ảnh đốm nâu trong `app/assets/knowledge/`; kiểm tra giấy phép ảnh ở `NGUON-ANH-BENH.md` trước khi đưa vào video.
7. **Cảnh 1** cắt từ `NASA_VID/source/shot1.mp4` đúng các mốc ở bảng Phần 1 (đổi 24 fps sang 30 fps).
8. Xuất: MP4 H.264, 1920×1080, 30 fps, tiếng AAC 48 kHz, khoảng −14 LUFS.
