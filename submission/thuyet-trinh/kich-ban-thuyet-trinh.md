# Kịch bản thuyết trình: Trợ lý mùa vụ cho nông hộ

**Dự án:** Trợ lý mùa vụ cho nông hộ (Field Shift: Adapting Farms with NASA Data, NASA Space Apps Challenge 2026)  
**Thời lượng dự kiến:** khoảng 3 phút (7 phân cảnh)  
**Thửa và năm demo:** thửa mẫu ở Trà Cú, Trà Vinh cũ (nay thuộc Vĩnh Long); năm demo 9/2019 – 8/2020  
**Giọng đọc:** đọc bằng giọng tiếng Việt của trình duyệt trong `presentation.html`, hoặc người đọc thật.

Đã sửa theo tài liệu ý tưởng: bỏ cách làm Lúa–Tôm; nông hộ chọn phương án ngay trong bản tin sáng (không còn nút "Đã làm / Bỏ qua"); thêm báo trước bệnh cây và cảnh chọn ruộng bằng ô lưới; luân canh, sức khỏe đất và báo bệnh là ba phần chính. Mọi con số lấy từ gói demo thật hoặc có ghi nguồn (bảng ở Phần 2). Bản này sinh cùng lúc với `kich-ban-thuyet-trinh.json` và `presentation.html`: sửa file JSON rồi sinh lại, không sửa tay từng file.

---

## Phần 1: Các phân cảnh

### Phân cảnh 1: Mùa khô 2019–2020: mặn về sớm ở Đồng bằng sông Cửu Long
* **Nhãn:** THỰC TRẠNG
* **Hình ảnh:** Bản đồ ĐBSCL, chấm đỏ ở Trà Cú (Trà Vinh cũ). Hai con số thiệt hại có ghi nguồn.
* **Chữ trên màn hình:**
  - Mùa khô 2019–2020: Trà Vinh mất 14.300 ha lúa, cả vùng hơn 58.000 ha (báo SGGP)
  - Dữ liệu vệ tinh NASA có sẵn, nhưng nông hộ không có thời gian đọc bản đồ hay đồ thị
  - Câu hỏi: làm sao để dữ liệu tự tìm đến từng thửa ruộng, bằng lời mộc mạc?
* **Lời đọc:**
  > "Mùa khô năm 2019 sang 2020, mặn về sớm ở Đồng bằng sông Cửu Long. Riêng Trà Vinh mất mười bốn nghìn ba trăm héc ta lúa, cả vùng hơn năm mươi tám nghìn héc ta. Dữ liệu vệ tinh của Na-sa có đủ để thấy trước nhiều điều, nhưng người nông dân không có thời gian đọc bản đồ hay đồ thị. Làm sao để dữ liệu ấy tự tìm đến từng thửa ruộng, bằng lời mộc mạc?"

---

### Phân cảnh 2: Trợ lý mùa vụ: thông tin tự tìm đến nông hộ
* **Nhãn:** GIẢI PHÁP
* **Hình ảnh:** Màn hình chọn ruộng trên bản đồ vệ tinh, kéo ô lưới phủ thửa; rồi widget trên màn hình chính.
* **Chữ trên màn hình:**
  - Cài đặt: chọn ruộng trên bản đồ vệ tinh, kéo ô lưới phủ thửa, xác nhận cây, chọn ưu tiên
  - Sau đó nông hộ không phải nhập gì: ngày gieo, vụ, nước trên ruộng đều đọc từ vệ tinh
  - Bản tin sáng và widget: liếc mắt là thấy việc hôm nay
* **Lời đọc:**
  > "Trợ lý mùa vụ là ứng dụng Android cho nông hộ. Lúc cài đặt, bà con chọn ruộng trên bản đồ vệ tinh, kéo ô lưới phủ thửa ruộng nhà mình, xác nhận cây đang trồng và chọn điều mình ưu tiên. Sau đó không phải nhập gì nữa. Ngày gieo, vụ lúa, ruộng có nước hay không, ứng dụng đều đọc từ ảnh vệ tinh. Mỗi sáng một bản tin, và widget trên màn hình chính cho biết việc hôm nay."

---

### Phân cảnh 3: Code tính số, AI chỉ diễn đạt
* **Nhãn:** DỮ LIỆU NASA
* **Hình ảnh:** Sơ đồ ba tầng: các bộ dữ liệu NASA → code tính chỉ số kèm độ tin cậy → AI soạn lời, có bộ kiểm.
* **Chữ trên màn hình:**
  - NASA POWER (thời tiết và mưa), ẩm đất SMAP, ảnh HLS (Landsat và Sentinel-2), ECOSTRESS, radar OPERA RTC-S1
  - Code tính chỉ số; mỗi số có giá trị, đơn vị và độ tin cậy kèm lý do
  - AI chỉ diễn đạt số đã có; code kiểm lại câu chữ của AI theo 6 luật
* **Lời đọc:**
  > "Ứng dụng dùng nhiều bộ dữ liệu của Na-sa: thời tiết và mưa POWER, ẩm đất SMAP, ảnh HLS gồm cả Landsat, ảnh nhiệt ECOSTRESS, và radar nhìn xuyên mây OPERA. Code tính ra từng chỉ số, mỗi số đều kèm độ tin cậy và lý do. Trí tuệ nhân tạo chỉ diễn đạt những con số đã có thành lời dễ hiểu, và code kiểm lại từng câu theo sáu luật, để không bao giờ có số bịa."

---

### Phân cảnh 4: Ngày 18/1/2020, thửa Trà Cú: cho nước vào ruộng
* **Nhãn:** MỘT NGÀY THẬT
* **Hình ảnh:** Màn hình khóa: bản tin sáng 18/1 và thông báo nhắc lại, ba nút phương án. Lấy đúng chữ trong bản xuất của app (web-fallback/data/snapshots.json).
* **Chữ trên màn hình:**
  - Bản tin sáng: lúa đẻ nhánh, ngày 12/95. Hôm nay: cho nước vào ruộng
  - Vì sao: 10 ngày qua mưa 1 mm, mọi năm cùng lúc khoảng 6 mm
  - Chọn ngay trên thông báo: bơm nước hôm nay / chờ triều lên, mở cống / không làm lần này. Vệ tinh tự kiểm lại
* **Lời đọc:**
  > "Đây là một ngày thật trong năm demo, ngày mười tám tháng một năm 2020, trên một thửa ruộng ở Trà Cú. Bản tin sáng báo lúa đang đẻ nhánh, ngày thứ mười hai của vụ, và việc hôm nay là cho nước vào ruộng. Lý do: mười ngày qua chỉ mưa một li, mọi năm cùng lúc khoảng chín li. Bà con chọn ngay trên thông báo: bơm nước hôm nay, chờ triều lên rồi mở cống, hay không làm lần này. Không cần bấm đã làm: vệ tinh tự kiểm xem ruộng đã có nước chưa, và nhắc lại nếu chưa thấy."

---

### Phân cảnh 5: Báo trước bệnh lúa trong bản tin sáng
* **Nhãn:** BÁO TRƯỚC BỆNH CÂY
* **Hình ảnh:** Thẻ bệnh: tên bệnh, ảnh, giai đoạn dễ nhiễm, cách phòng. Kho bệnh khởi đầu: đạo ôn, bạc lá, khô vằn.
* **Chữ trên màn hình:**
  - Nguy cơ từng bệnh tính từ thời tiết NASA, giai đoạn của lúa và bản tin bảo vệ thực vật của tỉnh
  - Ngày có nguy cơ thì báo chung trong bản tin sáng, chạm vào để mở thẻ bệnh
  - Thẻ bệnh hướng bà con tới cán bộ bảo vệ thực vật khi cần
* **Lời đọc:**
  > "Ứng dụng còn báo trước bệnh lúa. Nguy cơ từng bệnh được tính từ thời tiết của Na-sa, giai đoạn của cây lúa và bản tin bảo vệ thực vật của tỉnh. Ngày nào có nguy cơ, bản tin sáng nhắc luôn, ví dụ lúa đang ở giai đoạn dễ nhiễm bạc lá. Chạm vào thì mở thẻ bệnh: dấu hiệu, ảnh, cách phòng, và khi nào nên báo cán bộ bảo vệ thực vật."
* **Còn chờ:** Gói demo chưa có chỉ số nguy cơ bệnh (chờ kho bệnh, việc knowledge-kho-benh-lua). Cảnh này chưa quay được bằng app; lời đọc không nêu con số.

---

### Phân cảnh 6: Ngày 20/3/2020: còn khoảng 21 ngày là gặt, chọn cách làm vụ tới
* **Nhãn:** SỔ ĐẤT VÀ MỐC QUYẾT ĐỊNH
* **Hình ảnh:** Sổ đất của thửa, rồi ba cách làm A, B, C. A luôn là cách đang làm.
* **Chữ trên màn hình:**
  - Sổ đất từ ảnh vệ tinh: lúa liền 9 vụ từ 7/2016, chưa thấy vụ màu nào: "đất làm liên tục lâu năm"
  - Ba cách: A giữ lúa như cũ, B lúa giống chịu mặn gieo sớm, C đậu xanh. Mỗi cách nêu bằng chứng, lợi cho đất, rủi ro, và chỗ app chưa biết chắc
  - Năm 2020 mưa vào mùa ngày 22/5, gần như mọi năm (10 năm); vậy mà ruộng bỏ trống từ 30/4 tới 6/7
* **Lời đọc:**
  > "Ngày hai mươi tháng ba năm 2020, còn khoảng hai mươi mốt ngày là gặt, ứng dụng mở mốc quyết định. Sổ đất cho thấy thửa này làm lúa liền chín vụ từ năm 2016, chưa thấy vụ màu nào. Ứng dụng đưa ra ba cách cho vụ tới: giữ lúa như cũ, lúa giống chịu mặn gieo sớm, hoặc chuyển sang đậu xanh. Mỗi cách nêu bằng chứng từ vệ tinh, lợi cho đất, rủi ro, và cả những chỗ ứng dụng chưa biết chắc. Năm đó mưa vào mùa gần đúng như mọi năm, vậy mà vệ tinh thấy ruộng bỏ trống hơn hai tháng."
* **Còn chờ:** Nội dung chi tiết của 3 cách do AI soạn từ chỉ số; gói demo hiện chỉ có thông báo mở mốc. Tên 3 cách theo mục 11.3 của tài liệu ý tưởng.

---

### Phân cảnh 7: Dữ liệu NASA cho từng thửa ruộng, nói rõ chỗ chưa chắc
* **Nhãn:** NÓI THẬT VỀ ĐỘ BẤT ĐỊNH
* **Hình ảnh:** Bốn ô số: 366 ngày năm demo thật, 5 bộ dữ liệu NASA, 10 năm để so, 3 cách làm ở mỗi mốc.
* **Chữ trên màn hình:**
  - Năm demo là năm thật 9/2019 – 8/2020, phát lại 366 ngày, mỗi ngày chỉ dùng dữ liệu tới ngày đó
  - Mỗi số có độ tin cậy; thửa nhỏ thì ghi "kiểm theo cánh đồng"; chỗ cần khuyến nông kiểm thì nói rõ
  - Thử ở Đồng bằng sông Cửu Long, cùng một bộ máy cho bản chạy thật hằng ngày
* **Lời đọc:**
  > "Năm demo là một năm thật, từ tháng chín năm 2019 tới tháng tám năm 2020, phát lại đủ ba trăm sáu mươi sáu ngày, mỗi ngày chỉ dùng dữ liệu có tới ngày đó. Mỗi con số đều nói rõ độ tin cậy, thửa nhỏ thì ghi kiểm theo cánh đồng, chỗ nào cần khuyến nông kiểm thì ứng dụng nói thẳng. Trợ lý mùa vụ đưa dữ liệu của Na-sa về từng thửa ruộng, để bà con chọn cách làm vụ tới sớm hơn và chắc hơn. Xin cảm ơn."

---

## Phần 2: Nguồn của từng con số

| Con số | Lấy từ |
|---|---|
| Trà Vinh mất 14.300 ha lúa, cả vùng hơn 58.000 ha (mùa khô 2019–20) | Báo SGGP, ghi trong `docs/tien-do/viec/docs-chot-4-chi-tiet-demo.md` |
| Mưa NASA POWER; 10 năm để so | `pipeline/data/cache/` (POWER), chỉ số `rain_10d`, `rain_onset` (mưa chỉ lấy từ POWER) |
| 18/1/2020: lúa đẻ nhánh, ngày 12/95; 10 ngày mưa 1 mm, mọi năm khoảng 6 mm; ba phương án; nhắc lại sau 3 ngày | `web-fallback/data/snapshots.json` ngày 2020-01-18 (app xuất từ gói demo) |
| 20/3/2020: còn khoảng 21 ngày là gặt | `web-fallback/data/snapshots.json` ngày 2020-03-20 |
| Lúa liền 9 vụ từ 7/2016, chưa thấy vụ màu, "đất làm liên tục lâu năm" | `consecutive_rice_seasons`, `cash_crop_seasons_5y`, `soil_rest_status`, file ngày 2020-03-20 của gói demo |
| Mưa vào mùa 22/5/2020, muộn 1 ngày so với mọi năm (10 năm, khoảng 21/5) | `rain_onset`, `rain_onset_lag_days`, file ngày 2020-06-20 |
| Ruộng bỏ trống 30/4 – 6/7/2020 | Mốc vụ vệ tinh (`season_events`) và ngày gieo trong `manifest.json` của gói demo |
| 366 ngày; 6 bộ dữ liệu NASA (POWER, SMAP, HLS, ECOSTRESS, OPERA RTC-S1) | `pipeline/demo/goi/tra-cu-2019-2020/` và `data_as_of` trong file ngày |
| 6 luật kiểm câu chữ của AI | Mục 4.4 của tài liệu ý tưởng |

Gói demo: `pipeline/demo/goi/tra-cu-2019-2020/`. Bản web dự phòng đọc `web-fallback/data/snapshots.json`; mở ngày tương ứng (ví dụ `#2020-01-18`) để quay cảnh 4.

## Phần 3: Chỗ còn chờ trước khi quay

- Cảnh 5 (bệnh): gói demo chưa có nguy cơ bệnh. Chờ kho bệnh (`knowledge-kho-benh-lua`) rồi `pipeline-nguy-co-benh`.
- Cảnh 6 (3 cách làm): app mới có thông báo mở mốc. Nội dung 3 cách do AI soạn khi có khóa Gemini (`ai-ket-qua-du-phong`).
- Lịch thời vụ Trà Vinh 2019–20 chưa đối chiếu với 4 vụ vệ tinh thấy **[chưa xác minh]**.
- Ngưỡng ngày vào mùa mưa (5 ngày đạt 40 mm) chưa có nguồn **[chưa xác minh]**; ngày vào mùa 22/5/2020 phụ thuộc ngưỡng này.
- Mưa chỉ lấy từ NASA POWER (ô 0,5°). Ở ô Trà Cú, POWER cho mưa cao hơn nhiều so với vệ tinh IMERG (0,1°): 10 ngày tới 20/6/2020 là 462 so với 88 mm; cả năm 2020 POWER là 2.558 mm. Chưa đối chiếu với trạm đo **[chưa xác minh]**.
