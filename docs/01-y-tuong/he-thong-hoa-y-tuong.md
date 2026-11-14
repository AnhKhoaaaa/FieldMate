# Hệ thống hóa ý tưởng: Trợ lý mùa vụ cho nông hộ

**Ý tưởng một câu.** App Android cho nông hộ Đồng bằng sông Cửu Long: biết ruộng đang ở giai đoạn nào, báo việc cần làm tiếp theo kèm lý do, cảnh báo trước rủi ro. Thông tin tự đến với nông hộ qua thông báo đẩy và widget trên màn hình điện thoại, không cần mở app. Mỗi khi gần hết vụ, app đưa ra 3 cách làm cho vụ tới, chọn trong một kho 7 cây, kèm lý do nói bằng lời của nông dân. Mỗi cách làm nói rõ được gì cho đất của ruộng nhà mình qua nhiều vụ, dựa trên "sổ đất" app tự lập từ lịch sử vệ tinh. Dữ liệu chủ yếu lấy từ NASA và nguồn địa phương. App cũng báo trước những bệnh cây có khả năng xảy ra theo mùa và thời tiết. Ngày nào có nguy cơ thì bệnh được báo chung trong bản tin sáng. Nông hộ gần như không phải nhập gì: lúc cài app thì chọn ruộng trên bản đồ, mỗi sáng thì chọn một phương án cho việc app đề xuất. Code tính các chỉ số, AI dựa vào chỉ số để soạn cách làm và lời giải thích.

**Đề phù hợp nhất:** [Field Shift: Adapting Farms with NASA Data](https://www.spaceappschallenge.org/2026/challenges/adapting-farms-with-nasa-data/).


> Ký hiệu **[chưa xác minh]** nghĩa là thông tin chưa được kiểm tra trên trang nguồn. Mọi ngưỡng nông học và lịch thời vụ trong file chỉ là ví dụ minh họa, phải thay bằng số có nguồn trước khi dùng.

---

## 1. Ý tưởng gốc và những gì đã chốt

Ý tưởng gốc (từ [y-tuong-goc.md](y-tuong-goc.md)):

1. Main: ứng dụng thông báo hành vi tiếp theo của người dùng.
2. Dùng các model AI có sẵn, xử lý dữ liệu NASA rồi nạp làm context cho AI.
3. Thống kê sự phát triển của cây trồng.
4. Cảnh báo mối nguy.
5. UI/UX: hiển thị tiến độ hiện tại và xem trước các công việc tương lai.
6. Dữ liệu và context tự cập nhật mỗi chu kỳ.

| Vấn đề | Trạng thái | Nội dung |
|---|---|---|
| Người dùng | **Đã chốt** | Chỉ nông hộ. App cá nhân trên điện thoại, một người có thể quản lý một hoặc vài thửa. |
| Nền tảng | **Đã chốt, đổi 14/11/2026** | **Một bộ code Flutter (Dart) cho hai bản.** **Bản web** là bản nộp chính: build bằng Flutter Web, đặt ở Firebase Hosting (`https://field-mate.web.app`) để Ban giám khảo mở là dùng được. Bản web luôn chạy gói demo Trà Cú đóng gói sẵn, không cần máy chủ. **Bản Android** dùng để quay video thông báo và widget. Bỏ phần chạy thật hằng ngày cho nhiều thửa (mục 14). Bản iOS để sau thi. |
| Vùng | **Đã chốt** | **Đồng bằng sông Cửu Long.** Thửa mẫu: **Trà Cú, Trà Vinh cũ** (nay thuộc Vĩnh Long), tâm 9.7245, 106.2250, câu chuyện ven biển bị mặn. Giữ 3 thửa dự phòng ở Long Phú, Thoại Sơn, Tháp Mười (mục 12; chi tiết: `docs/tien-do/viec/docs-chot-4-chi-tiet-demo.md`). |
| Kho cây đề xuất | **Đã chốt số lượng** | **7 cây** cho demo: lúa, đậu xanh, bắp theo dõi được trọn vụ; thêm **dưa leo, khổ qua, đậu phộng, mè** làm lựa chọn cho vụ tới (lịch gieo, độ dài vụ có nguồn [chưa xác minh cho ĐBSCL], nhánh luân canh theo bảng của Nông học). Chưa thêm khoai, cà, tôm, cá, sen: cần chỉ số mặn. |
| Nguồn dữ liệu | **Đã chốt** | Ưu tiên dữ liệu NASA, rồi tới dữ liệu địa phương. Nông hộ nhập càng ít càng tốt (mục 2.2). |
| Chọn ruộng | **Đã chốt** | Lúc cài app, nông hộ bấm "Ruộng tôi ở đây", app mở bản đồ vệ tinh ngay vị trí GPS của máy. Chưa đúng chỗ thì lia bản đồ hoặc tìm xã. Chạm vào ruộng nhà mình thì hiện khung chữ nhật có nút tròn ở góc và cạnh; kéo, xoay khung cho khớp bờ ruộng (thay cho cách tô ô lưới). Ruộng không vuông thì bấm "Sửa từng góc" để kéo riêng từng góc, thêm hay bỏ góc. Có ô tìm địa chỉ (xã, ấp, huyện). Ngoài bước này, cài đặt chỉ còn hai chạm: xác nhận cây, chọn ưu tiên (mục 2.2). |
| Phản hồi | **Đã chốt** | Mỗi sáng, bản tin đề xuất việc trong ngày kèm các phương án. Nông hộ **chọn một phương án** trước khi bắt đầu làm, không phải bấm "Đã làm" sau đó. Hệ thống tự kiểm lại bằng ảnh vệ tinh và tin địa phương, nên kết quả ít phụ thuộc vào lựa chọn của nông hộ (mục 8). |
| Lý do của mỗi cách làm | **Đã chốt** | Phải nêu lý do cụ thể (ngày, so với mọi năm, dựa trên chỉ số nào) nhưng viết mộc mạc, dễ hiểu (mục 4.3). |
| Bệnh cây trồng | **Đã chốt** | **Một phần chính** của sản phẩm. App **chủ động báo trước** các bệnh có khả năng xảy ra, dựa trên kho bệnh của cây, mùa, giai đoạn cây và thời tiết NASA. Nông hộ không phải chụp ảnh hay hỏi. Mỗi ngày code kiểm mùa, giai đoạn cây, thời tiết mấy ngày qua và dự báo mưa, ẩm mấy ngày tới. **Ngày nào có nguy cơ** thì bệnh được báo chung trong bản tin sáng, cùng việc và tình trạng ruộng hôm đó. Không có nguy cơ thì không nhắc. Bấm vào cảnh báo thì xem nguyên nhân, ảnh bệnh, cách phòng và xử lý. Làm cho lúa trước (mục 9). Cách cũ (nông hộ gửi ảnh để hỏi bệnh) đã bỏ khỏi bản nộp. |
| Giải thích khái niệm | **Đã chốt** | Bấm vào chữ khó là có giải thích ngắn (mục 10). Bỏ phần nghe đọc to (N1). Chạm trực tiếp vào thẻ việc để mở ra lý do đầy đủ ngay tại chỗ. |
| Màn hình trong app | **Đã chốt** | 4 tab: **Hôm nay**, **Sơ đồ vụ** (đã làm, đang ở đây, làm gì tiếp; ba nhánh vụ tới mở ra ở mốc quyết định cuối luồng), **Tình trạng cây** (biểu đồ và số so với mọi năm, để dễ nhìn và so sánh), **Sổ đất**. Bỏ mục "Chữ khó" (mục 7.5, 10). |
| Cách nhận tin | **Đã chốt, đổi 14/11/2026** | Nông hộ ít rành công nghệ nên nhận tin **thụ động**: thông báo và widget, chạm một lần là vào thẳng đúng màn hình (mục 7). Bản tin sáng hẹn giờ trong máy. **Bỏ FCM và Firestore** (14/11/2026): không còn máy chủ gửi tin hay nhận ranh thửa (mục 14). |
| Vai trò AI | **Đã chốt** | Code tính các chỉ số. AI đọc chỉ số rồi soạn 3 cách làm. Người dùng chọn một (mục 4). |
| Mốc quyết định | **Đã chốt** | Khoảng 3–4 tuần trước thu hoạch, không đợi đến ngày thu hoạch (mục 6). |
| Đổi cây giữa các vụ | **Đã chốt** | Kế hoạch cuốn chiếu: chỉ vụ kế tiếp được chọn thật, các vụ sau tạm tính (mục 6). |
| Điều kiện chuyển đổi | **Đã chốt** | Có bảng chuyển đổi cây trước → cây sau. Nhánh không đủ điều kiện thì bị khóa (mục 5.3). |
| Sức khỏe đất | **Đã chốt** | Mỗi thửa có **sổ đất** lập từ lịch sử vệ tinh, nông hộ không phải nhập gì. Mỗi cách làm nêu lợi cho đất và lợi để lại cho vụ sau, số có nguồn (mục 3.1). Luân canh, sức khỏe đất và báo bệnh là ba phần chính khi thuyết trình. |
| Nhận diện nhóm cây từ vệ tinh | **Đã chốt** | **Tính năng chính.** Code tự nhận ra ruộng trồng nhóm cây gì (lúa nước, cây màu, cây lâu năm, mặt nước, đất trống) từ chuỗi chỉ số vệ tinh, nông hộ không phải nhập. Dùng cho ba chỗ: đoán cây lúc cài đặt, lịch sử các vụ để lập sổ đất, và tìm ruộng xung quanh cùng nhóm cây để so tình trạng cây. Sau mốc quyết định, vệ tinh kiểm lại cây nông hộ đã chọn có đang được trồng không (mục 3.4). Cách phối chỉ số cho đúng nhất: đang nghiên cứu. |
| Ruộng xung quanh | **Đã chốt** | Trước khi mở nhánh cây màu, app xem ruộng xung quanh còn ngập nước hay không. Thửa nhỏ dùng số liệu của cụm ruộng quanh đó nhưng ghi rõ (mục 3.2, 5.3). Vẫn chỉ có một loại người dùng là nông hộ. |
| Radar xuyên mây | **Đã chốt** | Bản nộp dùng radar Sentinel-1, ưu tiên sản phẩm OPERA `RTC-S1` của NASA, để vệ tinh vẫn tự kiểm được trong mùa mưa nhiều mây (mục 8.2). Radar NISAR để sau thi (D1). |
| ECOSTRESS | **Đã chốt** | Dùng làm lớp xác nhận stress nước, chủ yếu cho cây màu mùa khô. Không làm xương sống vì ảnh nhiệt cũng bị mây che và pixel 70 m lớn hơn thửa (mục 3.3). |
| Demo | **Đã chốt cách làm** | Cho dữ liệu chạy qua 365 ngày (mục 11). Thanh tua và lịch chạy nền gọi **cùng một hàm** cập nhật thông báo và widget (đồng hồ dùng chung, mục 11.1). **Năm demo: 9/2019 – 8/2020**, mùa mặn lịch sử. Thanh demo nằm ở đầu màn hình, tự chạy hết năm và dừng ở ngày sự kiện. Bản web cho Ban giám khảo chính là bản demo này (đổi 14/11/2026). |
| Model AI | **Đã chốt** | **Gemini**, gọi qua Gemini API. Tạm dùng `gemini-2.5-flash` vì nhóm đã quen. Dòng 2.5 đang bị Google ngừng dần; gặp lỗi thì đổi sang model Gemini mới hơn, chỉ sửa `AI_MODEL` trong `app/.env`. AI chỉ soạn 3 cách làm (mục 4); mất mạng hay API lỗi thì app dùng mẫu câu cố định. |

> **Định hướng thiết kế cốt lõi:**
> - Sản phẩm tập trung giải quyết trọn vẹn 3 nhu cầu thiết yếu: **Luân canh thích ứng**, **Theo dõi sức khỏe đất ("sổ đất")** và **Báo trước bệnh cây dựa trên dữ liệu viễn thám NASA kết hợp nguồn địa phương**.
> - Nông hộ tương tác tối thiểu: Chọn ruộng bằng cách kéo khung trực quan trên bản đồ vệ tinh; mỗi sáng chọn 1 phương án hành động đề xuất; hệ thống tự động kiểm chứng lại thông qua ảnh vệ tinh đa thời gian.
> - Hỗ trợ tối đa cho nông hộ: Tùy chọn Chữ to 1,25x (N2), biểu tượng minh họa rõ ràng, chạm mở giải thích thuật ngữ tại chỗ.

---

## 2. Kiến trúc tổng thể

```
 ① DỮ LIỆU ──▶ ② CHỈ SỐ ──▶ ③ AI ĐỀ XUẤT ──▶ ④ NÔNG HỘ ──▶ ⑤ TRỢ LÝ ──▶ ⑥ HIỂN THỊ
 NASA (chính) (code tính) 3 cách làm CHỌN 1 TRONG VỤ thông báo,
 + địa phương (code kiểm lại) việc tiếp theo widget,
 + kho bệnh + cảnh báo sơ đồ vụ,
 tình trạng cây
 ▲ │
 └─── ⑦ PHẢN HỒI: chọn phương án mỗi sáng + vệ tinh tự kiểm ◀────┘
```

| Lớp | Việc của lớp | Ý gốc tương ứng |
|---|---|---|
| ① Dữ liệu | Tự lấy dữ liệu mới theo 3 nhịp: hằng ngày, 5–16 ngày, cuối vụ. Nguồn chính là NASA, sau đó là địa phương. Kho bệnh của cây (nhóm tự thu thập, mục 9) là dữ liệu nền. | Ý 6 |
| ② Chỉ số | Code tính chỉ số từ dữ liệu thô. Mọi con số app đưa ra đều xuất phát từ lớp này. | Ý 2 (xử lý dữ liệu NASA), ý 3 |
| ③ AI đề xuất | Đọc chỉ số, kho cây và bảng chuyển đổi, soạn 3 cách làm. Code kiểm lại trước khi hiện cho người dùng. | Ý 2 (nạp context cho AI) |
| ④ Nông hộ chọn | Người dùng so 3 cách làm rồi chọn một | Ý 1 |
| ⑤ Trợ lý trong vụ | Từ cách làm đã chọn, sinh lịch việc, việc tiếp theo và cảnh báo | Ý 1, ý 4 |
| ⑥ Hiển thị | Thông báo đẩy, widget, sơ đồ vụ (đã làm, đang ở đây, sắp tới, các nhánh vụ tới), tab tình trạng cây (mục 7.5) | Ý 5 |
| ⑦ Phản hồi | Ghi việc nông hộ đã làm hay không. Vệ tinh và tin địa phương kiểm lại, rồi đo kết quả thật. Dùng để hiệu chỉnh cho lần sau (mục 8). | Ý 6 |

### 2.1. Ba nhịp cập nhật dữ liệu

| Nhịp | Dữ liệu mới | Thứ được tính lại |
|---|---|---|
| **Hằng ngày** | Thời tiết NASA POWER, mưa GPM IMERG, ẩm đất SMAP L4, điểm cháy NASA FIRMS, dự báo mặn hoặc thời tiết địa phương | Cảnh báo, việc tiếp theo, nhiệt tích lũy, nguy cơ từng bệnh (mục 9), đốt rơm sau gặt (mục 3.1) |
| **5–16 ngày** | NDVI và chỉ số nước từ HLS 30 m, NDVI MODIS `MOD13Q1` 250 m, radar Sentinel-1 (OPERA `RTC-S1`, 30 m, xuyên mây) | Giai đoạn sinh trưởng thực tế, sức khỏe cây, ruộng xung quanh (mục 3.2), kiểm lại việc đã làm (mục 8) |
| **Không đều** | ECOSTRESS 70 m, chỉ khi trời quang và trạm ISS bay qua | Xác nhận stress nước, chủ yếu cho cây màu mùa khô (mục 3.3) |
| **Cuối vụ / mốc quyết định** | Toàn bộ dữ liệu của vụ, dự báo mới nhất, tín hiệu dài hạn, thống kê địa phương nếu có | Tổng kết vụ, sổ đất (mục 3.1), 3 cách làm cho vụ tới |

### 2.2. Nguyên tắc dữ liệu: NASA trước, địa phương sau, nông hộ nhập ít nhất

Thông tin nông hộ tự khai dễ sai (nhớ nhầm ngày, ước chừng năng suất) và tốn công của người ít rành điện thoại. Vì vậy app lấy dữ liệu theo thứ tự ưu tiên:

1. **NASA:** khách quan, tự động, có chuỗi nhiều năm để so "với mọi năm".
2. **Địa phương (nguồn chính thức):** dự báo mặn của Viện Khoa học Thủy lợi miền Nam (SIWRR), dự báo của Đài Khí tượng Thủy văn khu vực Nam Bộ, lịch thời vụ và bản tin sâu bệnh của Sở Nông nghiệp và Chi cục Trồng trọt và Bảo vệ thực vật tỉnh, thống kê năng suất và thiệt hại của tỉnh **[chưa xác minh cách truy cập từng nguồn]**.
3. **Nông hộ:** chỉ khi hai nguồn trên không có. Phần lớn chỉ cần một chạm.

**Nông hộ phải nhập những gì:**

| Thông tin | App tự lấy thế nào | Nông hộ phải làm |
|---|---|---|
| Vị trí và ranh giới thửa | Bấm "Ruộng tôi ở đây": app mở bản đồ vệ tinh, bay tới vị trí GPS của máy. Nông hộ lia bản đồ hoặc tìm xã nếu chưa đúng chỗ, chạm vào ruộng nhà mình thì hiện một khung chữ nhật. Kéo các nút tròn ở góc và cạnh, xoay khung, như kéo hình trong Word, cho khung khớp bờ ruộng (thay cho cách tô ô lưới). Ruộng méo hay nhiều góc thì bấm "Sửa từng góc": kéo riêng từng góc, kéo dấu + giữa cạnh để thêm góc, giữ lâu để bỏ góc. Muốn tìm xã, ấp thì gõ vào ô tìm địa chỉ. App tự suy ra các pixel 30 m của HLS nằm trong khung, để biết đúng pixel nào thuộc thửa **[chưa xác minh: ô 30 m có quá thô cho thửa 2–3 công không]**. Cách dùng chi tiết: mục 8.10 của `docs/03-thiet-ke/phong-cach-giao-dien.md` | Một lần, lúc cài app |
| Cây đang trồng | Vệ tinh đoán lúa hay cây màu từ đường NDVI và việc ruộng có ngập nước hay không | Một chạm để xác nhận. Bấm "Không phải" thì chọn cây khác (đậu xanh, bắp, cây khác); app ghi "nông hộ báo", bản nộp vẫn chỉ tính cho lúa |
| Ngày gieo | Vệ tinh phát hiện ruộng ngập rồi bắt đầu xanh lên; mùa mưa dùng radar xuyên mây (mục 8.2). Nếu vẫn không rõ thì hỏi "Gieo khoảng tuần nào?", chọn 1 trong 4 nút. | Thường không phải làm gì |
| Các vụ trước | Chuỗi NDVI từ 2015 tới nay: mỗi năm mấy vụ, bao nhiêu vụ lúa liền nhau | Không |
| Ưu tiên (đề Field Shift yêu cầu) | Một câu hỏi, hai nút: "An toàn là chính" / "Lời nhiều là chính" | Một chạm |
| Vốn, công lao động | **Không hỏi.** App dùng chi phí trung bình của vùng và ghi rõ trong mục "Cần chuẩn bị" của mỗi cách làm, để nông hộ tự cân | Không |
| Làm việc theo cách nào | Vệ tinh kiểm lại (mục 8) | Chọn một phương án trong bản tin sáng, trước khi làm; không bắt buộc |
| Sâu bệnh | **Không hỏi.** App tự tính nguy cơ từ kho bệnh, thời tiết NASA, giai đoạn cây và bản tin sâu bệnh của tỉnh, rồi báo trước (mục 9) | Không |
| Năng suất cuối vụ | **Không hỏi.** App ước từ độ xanh cả vụ và thống kê địa phương (mục 8.4) | Không |

**Luật:** thông tin do nông hộ nhập luôn mang nhãn "nông hộ báo". Nó không bao giờ ghi đè dữ liệu vệ tinh hay địa phương đã đủ chắc. Khi hai bên khác nhau, xử lý theo mục 8.3.

---

## 3. Lớp chỉ số (code tính)

Code chỉ đưa cho AI **chỉ số đã tính**, kèm đơn vị và độ tin cậy, không đưa dữ liệu thô. Nhờ vậy context gọn, và AI không phải tự tính nên khó bịa số.

| Chỉ số | Cách tính (ý tưởng) | Nguồn | Dùng cho |
|---|---|---|---|
| Giai đoạn sinh trưởng | Số ngày sau gieo + nhiệt tích lũy (GDD) theo ngưỡng của từng cây; NDVI dùng để kiểm chứng | POWER `T2M`, HLS/MODIS | Việc tiếp theo, sơ đồ vụ |
| Lệch tiến độ | Giai đoạn thực tế so với giai đoạn kỳ vọng ở cùng ngày | GDD, NDVI | Tab tình trạng cây, cảnh báo cây chậm |
| Thiếu hụt nước | ET₀ × Kc của cây − mưa, cộng dồn theo tuần. Khi có ảnh ECOSTRESS trời quang thì dùng ESI để xác nhận và nâng độ tin cậy (mục 3.3) | POWER, IMERG; ECOSTRESS `ECO_L4T_ESI`, `ECO_L3T_JET` | Việc tưới, cảnh báo hạn |
| Stress nước của cây màu | ESI của thửa hoặc cụm ruộng ở các kỳ trời quang, chủ yếu mùa khô (tháng 12–4) **[chưa xác minh tháng]** | ECOSTRESS 70 m; nền liên tục: ET `MOD16A2GF` 500 m | Cảnh báo tưới đậu xanh, bắp; "ký ức stress" làm bằng chứng cho câu hỏi cây nào tốn ít nước (mục 3.3) |
| Dị thường ẩm đất | SMAP hiện tại so với trung bình 2015–nay cùng thời điểm | SMAP `SPL4SMGP` | Bối cảnh khô hạn vùng (pixel 9 km, không dùng cho từng thửa) |
| Dị thường NDVI | NDVI so với trung bình nhiều năm ở cùng giai đoạn | HLS, MODIS | Cảnh báo cây yếu, nâng mức cảnh báo bệnh (mục 9.4), tab tình trạng cây |
| Nước trên ruộng | Chỉ số nước (ví dụ LSWI hoặc NDWI) của thửa từ HLS **[chưa xác minh chỉ số nào hợp ruộng lúa ĐBSCL]**. Khi ảnh HLS bị mây thì dùng tín hiệu radar kênh VH: ruộng ngập cho tín hiệu rất thấp (mục 8.2) | HLS; Sentinel-1 (OPERA `RTC-S1`) | Phát hiện gieo sạ, cho nước, rút nước (mục 8.2) |
| Mốc vụ phát hiện từ vệ tinh | Ngày ruộng ngập → xanh lên (gieo), ngày NDVI sụt mạnh (gặt). Mùa mưa dùng radar: tín hiệu tăng dần khi lúa lớn, đổi đột ngột khi gặt hoặc cày | HLS, MODIS, Sentinel-1 | Ngày gieo không cần hỏi, kiểm lại việc đã làm |
| Ruộng xung quanh còn ngập | Phần trăm diện tích trong bán kính khoảng 300–500 m quanh thửa đang ngập nước, ở đúng khoảng thời gian cây màu sẽ nằm trên ruộng **[chưa xác minh bán kính]** | HLS, Sentinel-1 | Điều kiện mở nhánh cây màu (mục 3.2, 5.3) |
| Tần suất ngập | Số năm thửa bị ngập ngoài ý muốn trong mùa lũ | HLS, MODIS | Khóa nhánh chuyển sang cây màu (mục 5.3) |
| Rủi ro mặn | Ngày dự báo mặn vượt ngưỡng của cây so với ngày cây vào giai đoạn nhạy mặn | Dự báo mặn địa phương (không đo từ vệ tinh) | Cảnh báo, xếp hạng cách làm |
| Rủi ro nhiệt | Số ngày `T2M_MAX` vượt ngưỡng trong giai đoạn trổ hoặc ra hoa | POWER | Cảnh báo |
| Nguy cơ từng bệnh | Mỗi bệnh trong kho bệnh có một luật: số ngày liền thời tiết nằm trong điều kiện phát bệnh, cộng với cây đang ở giai đoạn dễ nhiễm (mục 9.4) **[chưa xác minh ngưỡng]** | POWER `T2M`, `T2M_MIN`, `RH2M`, `WS2M`, mưa IMERG, dự báo thời tiết và bản tin sâu bệnh địa phương | Báo trước bệnh (mục 9) |
| Ngày bắt đầu mùa mưa | Ngày mưa tích lũy đạt ngưỡng, so với trung bình nhiều năm | IMERG | Lịch gieo |
| Ký ức thiệt hại | Số năm trong khoảng 2015–nay mà NDVI của thửa hoặc xã sụt bất thường | MODIS, HLS | Bằng chứng cho từng cách làm |
| Cường độ canh tác | Số vụ mỗi năm, số vụ lúa liên tục, số ngày ruộng nghỉ mỗi năm | Chuỗi NDVI, radar | Sổ đất (mục 3.1), lợi ích luân canh |
| Đốt rơm sau gặt | Có điểm cháy trong vài ngày sau ngày gặt, gần thửa | NASA FIRMS (VIIRS 375 m) **[chưa xác minh bắt được đám cháy rơm nhỏ]** | Sổ đất (mục 3.1) |
| Nền đất | Độ sét, độ chua (pH), chất hữu cơ của tầng mặt; thửa có nằm trong vùng đất phèn không | ISRIC SoilGrids 250 m (bổ trợ, không phải NASA); bản đồ đất phèn của tỉnh **[chưa xác minh nguồn]** | Sổ đất (mục 3.1), điều kiện của cây màu |
| Xác suất theo khí hậu nền | Tần suất một sự kiện trong 20+ năm, ví dụ "mặn tới trước 1/2" | POWER, IMERG, lịch sử địa phương | Phần tạm tính của kế hoạch (mục 6) |

Mỗi chỉ số có 3 trường bắt buộc: **giá trị**, **đơn vị**, **độ tin cậy** (cao / trung bình / thấp, kèm lý do, ví dụ "ảnh bị mây 3 kỳ liên tiếp").

### 3.1. Sổ đất: sức khỏe đất của từng thửa

Đề Field Shift xoay quanh luân canh và lợi ích cho đất **[chưa xác minh câu chữ trên trang đề]**. Vì vậy mỗi thửa có một **sổ đất**, lập tự động từ lịch sử vệ tinh 2015 tới nay. Nông hộ không phải nhập gì.

| Dòng trong sổ đất | Lấy từ | Hiện cho nông hộ (ví dụ, số minh họa) |
|---|---|---|
| Số vụ lúa liền nhau | Cường độ canh tác | "Ruộng nhà mình làm lúa liền 9 vụ, 3 năm chưa nghỉ." |
| Số ngày ruộng nghỉ mỗi năm | Cường độ canh tác | "Mỗi năm ruộng chỉ nghỉ chừng 15 ngày." |
| Số vụ cây màu, vụ đậu trong 5 năm | Chuỗi NDVI và radar (lúa nước hay cây màu) | "5 năm qua chưa có vụ đậu nào." |
| Đốt rơm sau gặt | FIRMS | "3 trong 6 vụ gần đây có đốt rơm." |
| Nền đất | SoilGrids, bản đồ đất phèn | "Đất sét nặng, hơi chua." Ghi rõ "số ước tính cho cả vùng, không đo tại ruộng nhà mình". |

**Không chấm một con số "điểm sức khỏe đất".** Vệ tinh không đo được chất hữu cơ hay đạm của từng thửa. Một con số điểm trông rất chính xác nhưng thực chất là bịa. App chỉ dùng hai cách hiển thị:

- **Trạng thái 3 mức:** "Đất được nghỉ đủ" / "Đất làm liên tục" / "Đất làm liên tục lâu năm". Luật xếp mức dựa trên số vụ lúa liền nhau và số ngày nghỉ **[chưa xác minh ngưỡng]**.
- **Lợi để lại cho vụ sau**, gắn vào từng cách làm (mục 4.2) và hiện trên sơ đồ vụ (mục 6.2). Ví dụ với nhánh đậu xanh: "Vụ lúa sau bớt được khoảng X kg phân đạm mỗi công", "Cắt vòng rầy nâu của lúa". Con số X **phải lấy từ tài liệu có nguồn**, đưa vào `knowledge/` **[chưa xác minh: lượng đạm cây đậu xanh để lại cho đất ở ĐBSCL]**.

Kho bệnh (mục 9) cũng phục vụ câu chuyện này: đổi sang cây khác họ giúp cắt vòng sâu bệnh của lúa. Lợi đó được ghi vào "Được gì" của cách làm, lấy từ kho bệnh (mục 9.2) và phải có nguồn.

### 3.2. Ruộng xung quanh và thửa nhỏ

Ở ĐBSCL, một thửa 2–3 công nằm giữa cánh đồng lúa khó trồng cây màu một mình. Nếu ruộng xung quanh vẫn giữ nước, nước thấm qua bờ dễ làm úng rễ đậu xanh hay bắp **[chưa xác minh mức độ]**. Vì vậy:

- **Chỉ số "ruộng xung quanh còn ngập"** (bảng trên) là một điều kiện của bảng chuyển đổi (mục 5.3).
- **Ranh giới ô bao thủy lợi** chưa có dữ liệu sẵn. Bản nộp dùng bán kính quanh thửa. Có thể ghép thêm các thửa có lịch ngập giống nhau qua nhiều năm, vì các thửa đó thường cùng một ô bao **[chưa xác minh]**.
- **Thửa nhỏ.** Một pixel HLS 30 m rộng 900 m², gần bằng 1 công. Pixel ở mép thửa lẫn cả bờ và ruộng bên cạnh. Luật:
 - Thửa là các ô lưới nông hộ kéo lúc cài đặt (mục 2.2). Chỉ dùng pixel nằm trọn trong thửa, cách bờ một khoảng.
 - Thửa dưới 0,5 ha (5 công), hoặc còn quá ít pixel sạch, thì lấy trung bình của **cụm ruộng đồng nhất xung quanh** (khoảng 3–5 ha, cùng lịch ngập và cùng đường NDVI) **[chưa xác minh ngưỡng]**.
 - Số theo cụm dùng được cho **chỉ số nền**: dị thường NDVI, ký ức thiệt hại, tần suất ngập, sổ đất.
 - Số theo cụm **không đủ để chứng minh việc của chính thửa**. Khi tự kiểm (mục 8) bằng số theo cụm thì ghi "kiểm theo cánh đồng", không bao giờ ghi "đã làm (chắc)".
- Đây vẫn là app cho nông hộ. Dùng số liệu của vùng để trả lời cho một nông hộ không làm phát sinh loại người dùng mới.

### 3.3. ECOSTRESS: dùng ở đâu, không dùng ở đâu

Đề Field Shift nêu tên ECOSTRESS. Sản phẩm `ECO_L4T_ESI` (chỉ số stress bốc hơi) và `ECO_L3T_JET` (bốc thoát hơi) có độ phân giải 70 m, có từ 7/2018 tới nay. Lấy qua AppEEARS, cùng đường với HLS và MODIS.

**Không làm xương sống,** vì ba lý do:
- Ảnh nhiệt cũng không nhìn xuyên mây. Mùa mưa ECOSTRESS mù như HLS, nên không thay được radar (mục 8.2).
- Trạm ISS bay qua không đều, giờ chụp cũng không cố định.
- Pixel 70 m rộng 4.900 m², tức khoảng 5 công, lớn hơn cả thửa 2–3 công. Ruộng lúa đang ngập thì nhiệt đo được chủ yếu là nhiệt của mặt nước, nên ESI ít ý nghĩa.

**Dùng ở chỗ nó mạnh:**
- **Cây màu mùa khô.** Đậu xanh và bắp không ngập nước, stress nước hiện rõ trên ảnh nhiệt. Đây cũng là cây của cách B và C.
- **Bằng chứng thứ hai** cho chỉ số "Thiếu hụt nước". Có ảnh trời quang thì độ tin cậy lên "cao". Không có ảnh thì giữ ước tính ET₀ × Kc, độ tin cậy "vừa".
- **Ký ức stress 2018 tới nay:** đếm số kỳ ESI thấp trong mùa khô theo loại cây trên cụm ruộng. Đây là bằng chứng cho câu hỏi "cây nào tốn ít nước".
- **Nền liên tục khi thiếu ảnh:** ET `MOD16A2GF` (500 m, 8 ngày, đã lấp chỗ trống) cho lịch sử và năm demo. Bản này trễ khoảng 1 năm, nên khi vận hành thật thì dùng `MOD16A2` **[chưa xác minh độ trễ]**.

Câu "nhiệt tán lá tăng trước khi lá vàng trên NDVI 1–2 tuần" chỉ được nói trong bài nộp nếu tìm được một ca thật trong năm demo **[chưa xác minh]**.

### 3.4. Nhận diện nhóm cây từ vệ tinh (tính năng chính)

Code tự biết mỗi thửa và mỗi điểm ảnh quanh thửa đang trồng nhóm cây gì, qua từng vụ, không hỏi nông hộ. Một điểm ảnh, hay cụm ruộng với thửa nhỏ (mục 3.2), được xếp vào một nhóm: **lúa nước**, **cây màu** (đậu, bắp, rau), **cây lâu năm** (vườn, dừa), **mía**, **mặt nước** (ao tôm, kênh), **đất trống hay đất ở**, hoặc **chưa rõ**. Mỗi kết quả có độ tin cậy và lý do bằng lời thường. Tách đậu với bắp chỉ ở mức "có thể", độ tin cậy thấp.

**Dùng ở ba chỗ:**
1. **Cài đặt:** đoán cây của ruộng đang có cây, nông hộ chỉ xác nhận (mục 2.2, bước "Không phải" đã có). Ruộng vừa gieo mà chưa đủ dấu hiệu thì hỏi một câu.
2. **Lịch sử, sổ đất:** xếp nhóm cho từng vụ đã qua từ 2015 tới nay, ra số vụ lúa liền nhau, số vụ màu, kiểu canh tác ("lúa 3 vụ", "lúa – màu – lúa"), dải 15 vụ (mục 3.1).
3. **Ruộng xung quanh cùng cây:** lấy các điểm ảnh cùng nhóm cây, cùng giai đoạn trong bán kính quanh thửa để so tình trạng cây: ruộng mình kém hơn mọi năm, hay kém hơn ruộng bên cạnh. Từ đó tách được chuyện "cả vùng" với chuyện "riêng ruộng mình", nâng mức cảnh báo bệnh (mục 9.4), và đếm tỉ lệ ruộng quanh đây đã gieo hay còn ngập (mục 3.2).

**Thêm: kiểm lại cây đã chọn.** Sau mốc quyết định app đã biết cây nông hộ chọn, nên không đoán từ đầu. Vệ tinh chỉ kiểm các dấu hiệu nên thấy, ví dụ chọn đậu xanh: không ngập sau khi gặt lúa, ruộng trống khô 7–10 ngày, xanh lên mà không ngập, độ xanh giảm sau khoảng 60–75 ngày **[chưa xác minh khoảng ngày]**. Dấu hiệu khớp thì độ tin cậy tăng dần (mục 8.2).

**Nhận ra được lúc nào sau khi gieo:**

| Sau khi gieo | Lúa nước | Cây màu |
|---|---|---|
| 0–7 ngày | Được: ruộng ngập (radar, chỉ số nước) | Chưa: chỉ thấy đất trống |
| 2–4 tuần | Chắc hơn: ngập rồi xanh lên | "Cây màu", độ tin cậy vừa: xanh lên mà không ngập |
| 5–8 tuần | Chắc | Có thể tách cây thấp với cây cao (radar VV), độ tin cậy thấp |
| Hết vụ | Chắc, có độ dài vụ | Chắc ở mức nhóm |

**Chỉ số và cách phối:** NDVI, EVI, LSWI và cờ ngập (LSWI + 0,05 ≥ EVI, Xiao 2005), NDWI cho mặt nước (lớp có sẵn của HLS VI, 30 m); radar Sentinel-1 VH, VV (OPERA `RTC-S1`); độ cao tương đối từ NASADEM (SRTM xử lý lại), chỉ làm bằng chứng phụ để chỉnh độ tin cậy, không đo mức nước . Hai tầng: tầng 1 là luật theo chu kỳ sinh trưởng (đã làm, `pipeline/indices/crop_type.py`), tầng 2 là Random Forest cho phần khó tách (chưa làm). Nguồn, luật từng nhóm và kế hoạch chấm điểm: `docs/02-nghien-cuu/nhan-dien-nhom-cay.md`. Từ chuỗi theo thời gian tính đặc trưng của từng vụ (độ dài vụ, đỉnh xanh, tốc độ lên xanh, ngập đầu vụ, tỉ lệ lượt thấy nước) và của cả năm (độ xanh thấp nhất, biên độ, số vụ). Mọi ngưỡng **[chưa xác minh]**. Phải đối chiếu với bản đồ cây trồng có sẵn trước khi tin (ví dụ ESA WorldCereal, bản đồ hiện trạng sử dụng đất của tỉnh) và ghi tỉ lệ đúng vào bài nộp.

---

## 4. Lớp AI: soạn 3 cách làm để nông hộ chọn

### 4.1. Đầu vào của AI

- Các chỉ số ở mục 3 của thửa, tính tại thời điểm hiện tại, gồm cả sổ đất (mục 3.1) và chỉ số ruộng xung quanh (mục 3.2).
- Cây đang trồng và các vụ trước, lấy từ vệ tinh (mục 2.2).
- Kho cây và bảng chuyển đổi (mục 5).
- Ưu tiên của nông hộ: "an toàn là chính" hay "lời nhiều là chính".
- Chi phí và giá bán tham khảo của vùng.
- Các luật cứng (mục 4.4).

### 4.2. Đầu ra của AI

Luôn có đúng 3 cách làm:

- **Cách A luôn là "giữ cách đang làm".** Đề Field Shift bắt buộc điều này, và nó làm mốc để so với hai cách còn lại.
- **Cách B và C do AI đề xuất**, chọn từ kho cây (mục 5).

Mỗi cách làm có các trường sau. Cột giữa là tên đề Field Shift dùng; cột phải là tên hiện trên màn hình cho nông hộ:

| Trường | Tên đề dùng | Hiện cho nông hộ |
|---|---|---|
| Cây hoặc mô hình vụ tới | Strategy | Tên cách làm, ví dụ "Gieo lúa sớm 2 tuần" |
| Lịch vụ (làm đất, gieo, gặt, khoảng ruộng bỏ trống) | Fallow timing | "Lịch làm" |
| Bằng chứng (chỉ số nào ủng hộ, giá trị bao nhiêu) | Evidence | "Vì sao nên làm" |
| Lợi ích (thu nhập, rủi ro giảm được, lợi cho đất và lợi để lại cho vụ sau, lấy từ sổ đất ở mục 3.1) | Benefits | "Được gì" |
| Rủi ro còn lại và xác suất (nếu có) | Risks | "Có thể gặp" |
| Khoảng trống thông tin, chỗ cần hỏi khuyến nông | Information gaps | "App chưa biết chắc" |
| Điều kiện cần (vốn, nước, giống, làm đất) | | "Cần chuẩn bị" |
| Độ tin cậy | Uncertainty | "Chắc cỡ nào" |

AI trả kết quả theo định dạng có cấu trúc (JSON), để code kiểm tra được và giao diện hiện được.

### 4.3. Lý do phải cụ thể nhưng mộc mạc

Mỗi cách làm có **2–3 dòng "Vì sao nên làm"**. Mỗi dòng theo 5 luật:

1. **Dựa trên đúng một chỉ số** code đã đưa. Bấm "Xem số liệu" thì hiện chỉ số đó, nguồn và độ tin cậy.
2. **Có mốc cụ thể:** ngày, tuần, hoặc "sớm hơn mọi năm chừng 3 tuần". Không viết "sắp tới", "có khả năng".
3. **So với thứ nông hộ đã biết:** mọi năm, năm mặn 2020, ruộng xung quanh.
4. **Lời nông dân:** câu ngắn (khoảng 20 chữ), không thuật ngữ. Chữ khó không tránh được thì gạch chân để bấm vào xem giải thích (mục 10).
5. **Đơn vị quen thuộc:** "phần ngàn" thay cho ‰, "công" (1.000 m²) thay cho ha, "độ xanh 7 trên 10" thay cho NDVI 0,7 **[chưa xác minh đơn vị nông hộ từng tỉnh quen dùng]**.

Ví dụ màn hình một cách làm (số liệu minh họa):

> **B. Gieo lúa sớm 2 tuần, dùng giống chịu mặn**
>
> **Vì sao nên làm**
> - Năm nay mặn về sớm: dự báo tới cống gần ruộng khoảng 10/2, sớm hơn mọi năm chừng 3 tuần.
> - Gieo sớm thì lúa trổ bông xong trước khi mặn về. Gieo như cũ thì lúa trổ đúng lúc mặn.
> - 4 trong 9 năm qua, ruộng quanh đây bị kém vì mặn, đều là năm mặn về sớm như năm nay.
>
> **Được gì:** ít bị mặn hại lúc trổ, giữ được năng suất gần như mọi năm.
> **Có thể gặp:** nếu mặn về còn sớm hơn dự báo, lúa vẫn có thể bị hại lúc cuối vụ.
> **Cần chuẩn bị:** giống chịu mặn, giá cao hơn giống thường; làm đất gấp ngay sau gặt.
> **App chưa biết chắc:** giống chịu mặn nào hợp ruộng nhà mình. Nên hỏi cán bộ khuyến nông xã.
> **Chắc cỡ nào:** vừa. Dự báo mặn còn có thể đổi, app sẽ báo nếu đổi.
>
> **[Xem số liệu] [Chọn cách này]**

Ví dụ phần lý do và lợi cho đất của một cách làm cây màu (số liệu minh họa):

> **C. Trồng đậu xanh vụ tới, rồi quay lại lúa**
>
> **Vì sao nên làm**
> - Ruộng nhà mình làm lúa liền 9 vụ, 3 năm chưa nghỉ.
> - Vụ tới mưa ít hơn mọi năm, mà đậu xanh cần ít nước hơn lúa nhiều.
>
> **Được gì:** đất được đổi cây; vụ lúa sau bớt được một phần phân đạm; cắt vòng rầy nâu của lúa.
> **Cần chuẩn bị:** ruộng xung quanh vẫn giữ nước làm lúa, nên phải lên liếp cao và đào rãnh quanh bờ.

Cách A cũng phải có lý do rõ như vậy, kể cả khi A là cách tốt nhất ("Năm nay mưa đủ, mặn về muộn. Làm như cũ là ổn.").

### 4.4. Luật cứng và bước code kiểm lại

AI chỉ được **soạn và giải thích**, không được tự đặt số. Sau khi AI trả kết quả, code kiểm tra:

1. Cây đề xuất phải có trong kho cây.
2. Chuyển từ cây hiện tại sang cây đề xuất phải hợp lệ theo bảng chuyển đổi.
3. Ngày gieo và gặt phải nằm trong cửa sổ thời vụ của cây.
4. Mọi con số AI nhắc tới phải khớp với một chỉ số code đã đưa, kể cả các số về lợi cho đất trong sổ đất (mục 3.1).
5. Cách A phải đúng là cách đang làm.
6. Mỗi dòng "Vì sao nên làm" phải gắn với một chỉ số, và không chứa thuật ngữ trong danh sách cấm (NDVI, GDD, ET…) trừ chỗ đã gạch chân.

Vi phạm một luật thì code gọi AI soạn lại, tối đa 2 lần. Nếu vẫn sai, app quay về mẫu câu cố định do code sinh ra. Phương án dự phòng này cũng dùng khi mất mạng hoặc API lỗi lúc demo.

### 4.5. Các việc khác AI làm

- Viết thẻ việc tiếp theo và thông báo bằng tiếng Việt dễ hiểu (mục 7).
- Viết phần "giải thích thêm" khi nông hộ muốn hiểu sâu hơn một khái niệm (mục 10). Phần giải thích chính được viết sẵn, không do AI sinh.

---

## 5. Kho cây đề xuất: 7 cây (xem mục 5.4)

### 5.1. Vì sao chỉ 2–3 cây

Kho cây nhỏ giúp nhóm tìm hiểu kỹ từng cây: ngưỡng mặn, nhiệt, nước theo từng giai đoạn, lịch thời vụ, sâu bệnh hay gặp, giá. Mỗi con số phải có nguồn. Với 3 cây vẫn đủ ra 3 cách làm, vì một cây có thể đi theo nhiều lịch hoặc nhiều giống khác nhau (ví dụ lúa gieo sớm, giống chịu mặn).

### 5.2. Danh sách đề xuất (chờ nhóm xác nhận)

| | Lúa | Đậu xanh | Bắp (ngô) |
|---|---|---|---|
| Vai trò | Cây đang trồng của đa số nông hộ, là cách A. Biến thể: giống chịu mặn, gieo sớm hoặc muộn. | Cây luân canh chính | Cây thứ 3, **tùy sức nhóm** |
| Vì sao chọn | Không có lúa thì không có mốc so sánh. Biến thể giống và lịch gieo cho thêm cách làm mà không phải học thêm cây mới. | Ngắn ngày, cần ít nước, hợp vụ khô. Cây họ Đậu giữ đạm cho đất, giúp vụ lúa sau. Đây là câu chuyện luân canh rõ nhất cho đề. | Cây màu phổ biến trên đất lúa chuyển đổi ở ĐBSCL **[chưa xác minh]**. Có đầu ra (thức ăn chăn nuôi), giá dễ tìm, chịu hạn khá hơn lúa. |
| Họ thực vật | Hòa thảo | Đậu | Hòa thảo |
| Thời gian sinh trưởng | 90–105 ngày (giống ngắn ngày) **[chưa xác minh]** | 60–75 ngày **[chưa xác minh]** | 85–100 ngày **[chưa xác minh]** |
| Giai đoạn nhạy mặn | Mạ và trổ bông **[chưa xác minh]** | Nhạy mặn, cần nguồn nước tưới ngọt **[chưa xác minh]** | Chịu mặn trung bình **[chưa xác minh]** |
| Kho bệnh (mục 9) | **Làm trước**: 4–6 bệnh và sâu hại chính | Làm sau | Làm sau |

Thêm một lựa chọn không cần cây: **bỏ trống có chủ đích** (cho ruộng nghỉ khi rủi ro quá cao).

Mỗi cây cần đủ các trường sau trước khi dùng, mỗi trường có nguồn: cửa sổ thời vụ của vùng, ngưỡng GDD theo giai đoạn, ngưỡng mặn theo giai đoạn, hệ số Kc theo FAO-56, ngưỡng nhiệt lúc trổ hoặc ra hoa, chi phí và giá bán tham khảo, điều kiện cần.

Nếu nhóm muốn cây thứ 3 khác họ với lúa thì có thể đổi bắp sang mè hoặc dưa hấu. Kho cây vẫn giữ 2–3 cây.

### 5.3. Bảng chuyển đổi cây trước → cây sau

| Cây trước → cây sau | Bỏ trống tối thiểu | Điều kiện cần | Ghi chú |
|---|---|---|---|
| Lúa → lúa | Vài ngày | | Từ vụ lúa thứ 3 liên tiếp trở đi, app nêu lợi ích của việc đổi cây (dựa trên chỉ số cường độ canh tác) |
| Lúa → đậu xanh | 7–10 ngày làm đất, lên luống **[chưa xác minh]** | Ruộng thoát nước được, có nước tưới ngọt, ruộng xung quanh không còn ngập nhiều | Bị khóa nếu tần suất ngập của thửa cao, hoặc ruộng xung quanh còn ngập nhiều (bảng dưới) |
| Lúa → bắp | 7–10 ngày **[chưa xác minh]** | Ruộng thoát nước được, ruộng xung quanh không còn ngập nhiều | Bị khóa nếu tần suất ngập cao, hoặc ruộng xung quanh còn ngập nhiều |
| Đậu xanh → lúa | Vài ngày | | Được ưu tiên: đất có thêm đạm (ghi vào lợi để lại của sổ đất, mục 3.1) |
| Bắp → lúa | Vài ngày | | |
| Đậu xanh ↔ bắp | Vài ngày | | |
| Đậu xanh → đậu xanh | | | Hạn chế: sâu bệnh tích tụ **[chưa xác minh]** |

Điều kiện khóa nhánh lấy từ dữ liệu khách quan khi có thể, không hỏi nông hộ. Ví dụ "ruộng thoát nước được" suy ra từ tần suất ngập trên ảnh vệ tinh nhiều năm. Nhánh bị khóa vẫn hiện trên sơ đồ vụ nhưng mờ đi, kèm lý do, ví dụ "Ruộng hay ngập vào tháng 10, trồng bắp dễ bị úng".

**Ruộng xung quanh (mục 3.2).** Khi chuyển từ lúa sang cây màu, code xét phần trăm ruộng xung quanh còn ngập trong khoảng thời gian cây màu sẽ nằm trên ruộng. Lấy theo dự báo lịch vụ của cụm, hoặc theo các năm trước cùng thời điểm (ngưỡng chỉ là minh họa, **[chưa xác minh]**):

| Ruộng xung quanh còn ngập | Xử lý | Ví dụ lời hiện cho nông hộ |
|---|---|---|
| Dưới 30% | Mở nhánh bình thường | |
| 30–70% | Mở nhánh. Thêm vào "Cần chuẩn bị" và hạ độ tin cậy một mức. | "Ruộng xung quanh vẫn giữ nước làm lúa. Trồng đậu thì phải lên liếp cao, đào rãnh thoát nước quanh bờ." |
| Trên 70% | Khóa nhánh, hiện mờ | "Gần hết ruộng quanh đây còn giữ nước. Trồng đậu một mình dễ úng rễ." |

---

### 5.4. Mở rộng danh mục 7 cây cho demo

Kho 7 cây đa dạng hóa lựa chọn ở màn hình 3 cách làm, gồm 4 cây có dòng trong bảng luân canh của Nông học, khóa theo ngập đọc được bằng chỉ số app có, và hợp vùng ven biển Trà Vinh:

| Cây | Độ dài vụ | Lịch gieo | Nguồn chính |
|---|---|---|---|
| Dưa leo | 60–75 ngày | 11–3, 5–8 | ĐH Nông Lâm TP.HCM (thu quả từ 34–35 ngày sau gieo) |
| Khổ qua | 90–110 ngày | 10–3 | Bài kỹ thuật khổ qua (thu từ 40–45 ngày, kéo dài khoảng 60 ngày) |
| Đậu phộng | 90–100 ngày | 12–2 | Giống L14 (gap.org.vn, Khuyến nông Đắk Lắk, VAAS); tháng gieo chưa có nguồn cho ĐBSCL |
| Mè | 70–80 ngày | 2–4/15, ngay sau lúa Đông Xuân | ĐH Cần Thơ (VDM2, VDM10: 73–75 ngày) |

Mọi số **[chưa xác minh cho ĐBSCL]**, nguồn ghi ở `source` của từng cây trong `app/assets/knowledge/catalog.json`. Bốn cây này **chỉ là lựa chọn cho vụ tới**: app chưa theo dõi được trọn vụ của chúng (pipeline chưa có thông số nhiệt, giai đoạn; kho bệnh chỉ có lúa). Nhận diện nhóm cây từ vệ tinh vẫn chỉ ra "cây màu", không tách được từng cây. Chưa thêm khoai, cà, bắp cải, tôm, cá, sen: bảng luân canh khóa các cây này theo mặn, app chưa có chỉ số mặn nên sẽ không khóa được.

## 6. Mốc quyết định và kế hoạch cuốn chiếu

### 6.1. Mốc quyết định

Mốc đặt khoảng **3–4 tuần trước gặt** dự kiến. Nếu đợi đến ngày gặt mới chọn thì không còn thời gian mua giống hay làm đất. Tới mốc, app gửi thông báo "Đã đến lúc chọn cách làm cho vụ tới" và mở màn hình 3 cách làm.

### 6.2. Đổi cây khi dự báo chỉ xa vài tháng

Ba nhánh hiện ở cuối sơ đồ vụ, mở ra từ bước mốc quyết định (mục 7.5). Mỗi nhánh vẫn vẽ đủ một năm, nhưng chỉ vụ kế tiếp được chọn thật. Các vụ sau là bản tạm tính, được tính lại ở mốc quyết định tiếp theo.

| Khoảng thời gian | Căn cứ | Hiển thị |
|---|---|---|
| **Vụ kế tiếp** (0–3 tháng) | Dự báo: mặn trước tới khoảng 2 tháng, mưa, nhiệt | Đường liền, **chọn thật** |
| **Vụ sau nữa** (3–6 tháng) | Tín hiệu dài hạn: trạng thái El Niño, dự báo mùa của NASA GMAO **[chưa xác minh cách truy cập]** | Đường đứt, **tạm tính** |
| **Phần còn lại của năm** | Khí hậu nền 20+ năm, ký ức thiệt hại | Vùng mờ, dạng **xác suất** |

```
 Vụ hiện tại (lúa) MỐC QUYẾT ĐỊNH Gặt
 ───●──────●──────●─────────────────────◆─────────────────●
 gieo (~3–4 tuần trước) │
 ├─▶ A. Lúa như cũ ━━━━━ ┄┄┄┄ ░░░░
 ├─▶ B. Lúa gieo sớm ━━━━━ ┄┄┄┄ ░░░░
 └─▶ C. Đậu xanh ━━━━━ ┄┄┄┄ ░░░░
 chọn thật tạm tính xác suất
```

**Lợi để lại hiện trên sơ đồ vụ.** Ở vụ sau của mỗi nhánh có một dòng ngắn lấy từ sổ đất (mục 3.1). Ví dụ nhánh C: "Vụ lúa sau: bớt được một phần phân đạm." Nhánh A làm lúa liên tục thì ghi: "Đất làm liên tục thêm một vụ." Nhờ vậy người xem thấy được lợi của luân canh kéo dài qua nhiều vụ, chứ không chỉ trong một vụ.

**Đổi cây chỉ xảy ra ở mốc quyết định.** Mỗi năm có 2–3 mốc, tùy số vụ. Tới mỗi mốc, app nạp dự báo mới rồi xếp hạng lại. Nhánh đứng đầu ở mốc trước có thể tụt hạng ở mốc sau khi dự báo thay đổi.

### 6.3. Sau khi chọn

- App chuyển sang lịch việc của cách đã chọn, trở thành trợ lý trong vụ.
- Hai cách không chọn được giữ lại dưới dạng "nếu như".
- Vệ tinh kiểm xem nông hộ thật sự trồng gì (mục 8.2). Nếu khác cách đã chọn, app tự đổi sang lịch việc của cây thật, không hỏi lại.
- Cuối vụ, app so kết quả thật đo bằng vệ tinh (mục 8.4) với ước tính của hai cách kia. Phần so sánh này vào tab tình trạng cây, và làm căn cứ cho mốc quyết định sau.

---

## 7. Trợ lý trong vụ: việc tiếp theo, cảnh báo và kênh nhận tin

Mỗi thẻ việc có 4 phần: **việc, lý do, độ tin cậy, các phương án**.

> **Việc:** Bơm trữ nước ngọt vào ruộng trước 12/12
> **Lý do:** mặn khoảng 4 phần ngàn sẽ tới cống gần ruộng ngày 15/12; lúa đang <u>làm đòng</u>, lúc này dễ bị mặn hại nhất
> **Chắc cỡ nào:** vừa (dự báo mặn ra cách đây 5 ngày)
> **Chọn cách làm:** [Bơm trữ nước hôm nay] [Đóng cống giữ nước đang có] [Không làm lần này]

Lý do trong thẻ việc theo cùng 5 luật ở mục 4.3. Thẻ hiện sẵn câu đầu của lý do; **chạm vào thẻ** thì thẻ mở ra ngay tại chỗ với lý do đầy đủ, chỉ số đã dùng và độ tin cậy (chạm vào thẻ để xem chi tiết). Không có nút riêng cho việc này.

Cảnh báo có 3 mức:

| Mức | Khi nào | Cách báo |
|---|---|---|
| Theo dõi | Chỉ số bắt đầu lệch, chưa cần làm gì | Hiện trong app và trên widget (màu vàng), **không** gửi thông báo |
| Chuẩn bị | Rủi ro dự kiến trong 1–2 tuần | Thông báo đẩy thường, gom vào bản tin buổi sáng |
| Khẩn | Rủi ro trong vài ngày, cần làm ngay | Thông báo đẩy ưu tiên cao, gửi ngay, nổi lên đầu màn hình, âm báo riêng; widget chuyển đỏ |

Các phương án có ngay trong thông báo và trên widget, nên nông hộ chọn được mà không cần mở app. Nông hộ chọn trước khi bắt đầu làm, nên không phải quay lại bấm "Đã làm". Không chọn cũng không sao: vệ tinh vẫn tự kiểm (mục 8).

### 7.1. Nguyên tắc: nông hộ không cần mở app vẫn biết việc chính

Người dùng là nông hộ ít rành công nghệ, nên app không chờ họ tự mở ra xem. Thông tin quan trọng **tự đến** với họ qua hai kênh ngoài app:

| Kênh | Khi nào nông hộ thấy | Vai trò |
|---|---|---|
| **Thông báo đẩy** | Điện thoại sáng lên, hiện trên màn hình khóa | Báo **cái mới**: việc cần làm, cảnh báo, mốc quyết định |
| **Widget màn hình chính** | Mỗi lần mở khóa điện thoại | Cho thấy **tình trạng hiện tại**: cây đang ở đâu, việc tiếp theo, có rủi ro gì không |

Bốn luật chung cho cả hai kênh:

1. **Đọc là hiểu, không cần bấm.** Việc, hạn và lý do ngắn phải đọc được ngay trên màn hình khóa hoặc widget.
2. **Chạm một lần là tới nơi.** Bấm vào thông báo hay một vùng trên widget thì mở thẳng đúng màn hình đó (thẻ việc, màn hình 3 cách làm), không qua trang chủ.
3. **Lời lẽ của nông dân.** Câu ngắn, chữ to, không thuật ngữ (không viết "NDVI", "GDD"). Có ngày cụ thể thay cho "sắp tới".
4. **Màu đi kèm chữ.** Xanh / vàng / đỏ luôn có chữ đi cùng ("Ổn", "Cần để ý", "Làm ngay"), không để người dùng phải đoán theo màu.

### 7.2. Thông báo đẩy

| Loại | Nội dung hiện trên màn hình khóa | Nút ngay trong thông báo | Bấm vào thì mở |
|---|---|---|---|
| Bản tin sáng (gửi mỗi ngày: việc và tình trạng ruộng hôm đó, mức "chuẩn bị"; thêm dòng bệnh vào ngày có nguy cơ) | "Hôm nay: bơm trữ nước ngọt. Mặn sắp về khoảng 15/12. Bệnh: dễ bị đạo ôn tuần này." | Các phương án của việc chính, ví dụ **Bơm hôm nay** · **Đóng cống** · **Không làm** (Android cho tối đa 3 nút) | Thẻ việc đó |
| Cảnh báo khẩn | "⚠ Mặn 4 phần ngàn tới cống gần ruộng trong 2 ngày. Đóng cống, trữ nước ngay." | Phương án làm ngay, ví dụ **Đóng cống ngay** · **Gọi khuyến nông** *(nếu có số)* | Thẻ cảnh báo |
| Mốc quyết định | "Còn khoảng 3 tuần là gặt. Đã đến lúc chọn cách làm vụ tới." | **Xem 3 cách** | Màn hình 3 cách làm |
| Nhắc lại việc chưa làm | Chỉ nhắc một lần, khi việc sắp quá hạn, nông hộ chưa chọn phương án và vệ tinh chưa thấy dấu hiệu đã làm | Các phương án của việc · **Không làm** | Thẻ việc đó |

**Chống "nhờn" thông báo.** Gửi nhiều quá thì nông hộ sẽ tắt hoặc gỡ app. Vì vậy:

- Việc thường, tình trạng ruộng và cảnh báo bệnh (nếu hôm đó có) gom lại, gửi **đúng 1 bản tin mỗi ngày**, vào một giờ cố định trước khi ra đồng. Giờ gửi do nông hộ chọn (tùy chỉnh trong cài đặt mở từ chip tên thửa); mặc định 5:30 **[chưa xác minh, nên hỏi nông dân thật]**. Bản tin soạn sẵn từ lần cập nhật gần nhất; app chạy nền khoảng 1 tiếng trước giờ bản tin để kịp tải số mới, và cuối bản tin ghi "Số liệu tính đến…".
- Chỉ cảnh báo khẩn mới được gửi ngay, ngoài giờ bản tin. Cảnh báo khẩn đi qua FCM nên tới được cả khi app đang tắt. Các cảnh báo khẩn cùng một chuyện thì cập nhật đè lên thông báo cũ, không gửi thêm cái mới.
- Mức "theo dõi" không bao giờ gửi thông báo, chỉ hiện trên widget.

### 7.3. Widget màn hình chính

Hai cỡ, cùng một nội dung cốt lõi:

```
 Cỡ nhỏ (2×2) Cỡ vừa (4×2)
┌────────────────┐ ┌──────────────────────────────────┐
│ Lúa · Làm đòng │ │ Lúa · Làm đòng ● Cần để ý │
│ Ngày 52/95 │ │ ▓▓▓▓▓▓▓▓▓▓▓░░░░░░ ngày 52/95 │
│ ● Cần để ý │ │ Việc tới: Bơm trữ nước ngọt │
│ Bơm trữ nước │ │ Hạn: trước 12/12 │
│ trước 12/12 │ │ Mặn về 15/12 [Bơm hôm nay] │
└────────────────┘ └──────────────────────────────────┘
```

- **Bấm vào từng vùng thì mở đúng chỗ:** dòng việc → thẻ việc, dòng cảnh báo → thẻ cảnh báo, thanh tiến độ → sơ đồ vụ. Tới mốc quyết định, dòng việc đổi thành "Chọn cách làm vụ tới" và mở màn hình 3 cách làm.
- **Nút phương án ngay trên widget** (cỡ vừa): hiện phương án app đề xuất trước, chọn được mà không cần mở app. Muốn chọn cách khác thì chạm vào dòng việc để mở thẻ việc.
- **Dùng được khi mất sóng:** widget đọc dữ liệu đã lưu trong máy và luôn ghi "Cập nhật lúc 6:02 sáng nay". Dữ liệu cũ quá 2 ngày thì ghi rõ "Chưa cập nhật được, mở app khi có sóng".
- **Nhịp làm mới:** dữ liệu của app chỉ đổi theo ngày (mục 2.1), nên widget làm mới vài lần mỗi ngày là đủ, và làm mới ngay khi có cảnh báo khẩn. Android cũng giới hạn số lần làm mới widget, nên không cần nhanh hơn.

**Nông hộ không tự thêm widget được, nên app phải làm giúp.** Ở bước cài đặt, app có một màn hình "Đưa trợ lý ra màn hình chính" với một nút bấm. Từ Android 8, app tự gắn widget lên màn hình chính sau một lần bấm xác nhận (API `requestPinAppWidget`).

Cùng màn hình này, app xin quyền gửi thông báo và quyền vị trí (để mở bản đồ đúng chỗ ruộng, mục 2.2), mỗi quyền giải thích bằng một câu ("Để báo mặn về, báo việc cần làm"). Từ Android 13, app bắt buộc phải xin quyền thông báo thì mới gửi được thông báo.

### 7.4. Yêu cầu kỹ thuật kéo theo

| Vấn đề | Hệ quả | Đề xuất |
|---|---|---|
| Widget màn hình chính | Web app không làm được, chỉ app cài đặt mới có widget | App Android cài đặt, viết bằng Flutter. Riêng widget viết bằng Kotlin (Jetpack Glance), nhận dữ liệu từ phần Flutter (mục 14) |
| Thông báo đẩy | Thông báo của web app không đáng tin với người dùng no-tech | App cài đặt. Bản tin sáng đặt lịch ngay trong máy. |
| Máy Android tiết kiệm pin | Một số hãng (Xiaomi, Oppo…) chặn app chạy nền nên thông báo hẹn giờ có thể tới trễ **[chưa xác minh mức độ]** | Màn hình cài đặt hướng dẫn tắt tiết kiệm pin cho app. Cảnh báo khẩn đi qua FCM nên ít bị chặn hơn (mục 14). |
| Phản hồi từ thông báo, widget | Chọn phương án mà không mở app thì vẫn phải ghi vào lớp phản hồi ⑦ | Lưu trong máy trước, đồng bộ lên khi có mạng |

### 7.5. Màn hình trong app

App có 4 tab. Thông báo và widget vẫn là kênh chính; các tab dành cho lúc nông hộ muốn xem kỹ hơn.

| Tab | Cho thấy gì |
|---|---|
| **Hôm nay** | Tình trạng ruộng, việc hôm nay kèm phương án, bệnh đang có nguy cơ, việc vệ tinh vừa kiểm |
| **Sơ đồ vụ** | Các bước của vụ theo thứ tự: đã làm, đang ở đây, làm gì tiếp |
| **Tình trạng cây** | Biểu đồ và số của vụ này, đặt cạnh mọi năm để so sánh |
| **Sổ đất** | Mục 3.1 |

**Sơ đồ vụ.** Các bước của vụ xếp từ trên xuống. Ví dụ với lúa: làm đất, gieo sạ, cho nước, bón thúc, làm đòng, trổ, rút nước, gặt.
- **Bước đã làm:** dấu ✓, ngày, phương án nông hộ đã chọn, kết quả vệ tinh kiểm (mục 8).
- **Bước đang ở đây:** tô nổi, kèm ngày thứ mấy của vụ.
- **Bước sắp tới:** ngày dự kiến. Việc đã thấy trước, cảnh báo, giai đoạn dễ nhiễm bệnh (mục 9) gắn vào đúng bước.
- **Mốc quyết định ◆** nằm trước bước gặt. Từ đây mở ra ba nhánh vụ tới, vẽ theo kế hoạch cuốn chiếu (mục 6.2). Ruộng bỏ trống giữa hai vụ hiện rõ trên mỗi nhánh.
- Thanh tiến độ trên widget mở thẳng sơ đồ vụ (mục 7.3).

**Tình trạng cây.** Tab này trình bày bằng biểu đồ và số, không viết thành câu dài, để nông hộ dễ nhìn và so sánh. Mỗi mục đặt số của vụ này cạnh mọi năm cùng lúc:
- **Tiến độ:** cây nhanh hay chậm so với dự kiến, tính bằng ngày (chỉ số lệch tiến độ).
- **Độ xanh:** đường của vụ này và đường trung bình mọi năm (dị thường NDVI).
- **Mưa:** lượng mưa từng tuần so với mọi năm.
- **Nóng:** nhiệt tích lũy so với dự kiến, số ngày nóng quá ngưỡng.
- **Bệnh:** nguy cơ từng bệnh trong vụ.
- **Việc:** số việc đã chọn phương án, số việc vệ tinh đã kiểm khớp.

Mọi số lấy từ lớp chỉ số (mục 3), mỗi số có độ tin cậy. Nhãn ngắn. Nhãn chuyên môn được gạch chân, bấm vào là có thẻ giải thích (mục 10).

---

## 8. Phản hồi: nông hộ bấm ít, hệ thống tự kiểm

Mục tiêu: kết quả phản hồi **ít phụ thuộc vào người dùng nhất**. Nông hộ có thể quên chọn, chọn nhầm, hoặc chọn một phương án rồi không làm hay làm cách khác. Vì vậy lựa chọn của nông hộ chỉ là một tín hiệu. Hệ thống ghi nhận khác biệt chủ yếu bằng ảnh vệ tinh và tin địa phương.

### 8.1. Nông hộ chỉ chọn phương án

- Mỗi sáng, bản tin đề xuất việc trong ngày. Mỗi việc có 1–3 phương án, cộng lựa chọn "Không làm lần này".
- Nông hộ chọn phương án **trước khi bắt đầu làm**. Không phải quay lại bấm "Đã làm" sau khi làm xong.
- Phương án do luật sinh việc đưa ra, lấy từ kho cây và kho bệnh (có nguồn). AI chỉ diễn đạt lời, không tự thêm phương án.
- Mỗi phương án có **dấu hiệu kiểm** riêng (mục 8.2), vì mỗi cách làm để lại dấu hiệu khác nhau trên ảnh vệ tinh.
- Chọn được trong thông báo, trên widget và trên thẻ việc.
- Không hỏi lý do, không bắt nhập số, không bắt chụp ảnh xác nhận.
- Không chọn gì thì ghi "chưa rõ", và hệ thống vẫn tự kiểm như bình thường.

### 8.2. Hệ thống tự kiểm bằng vệ tinh

Mỗi phương án của luật sinh việc có thêm một trường **"dấu hiệu kiểm"**: nếu việc đã được làm thì vệ tinh sẽ thấy gì, và sau bao lâu.

| Loại việc | Dấu hiệu kiểm | Nguồn | Kiểm được không |
|---|---|---|---|
| Làm đất, gieo sạ | Ruộng ngập nước rồi bắt đầu xanh lên | HLS (chỉ số nước, NDVI); khi mây: radar Sentinel-1 | Được, kể cả mùa mưa nhờ radar; trễ 1–2 tuần |
| Cho nước vào, bơm trữ nước | Mặt nước trên thửa tăng | HLS chỉ số nước 30 m; khi mây: radar | Có thể, nếu có ảnh HLS không mây hoặc một kỳ radar trong vài ngày **[chưa xác minh độ chính xác ở thửa nhỏ]** |
| Rút nước, phơi ruộng | Mặt nước trên thửa giảm | HLS; khi mây: radar | Có thể |
| Gặt | NDVI sụt mạnh trong một kỳ ảnh; radar đổi đột ngột | HLS, MODIS, radar | Được |
| Trồng đúng cây đã chọn | Đường NDVI, đường radar và việc ruộng có ngập hay không khác nhau giữa lúa nước và cây màu | Chuỗi HLS và radar | Được ở mức "lúa hay cây màu" |
| Bón phân, phun thuốc | Không thấy trực tiếp. Chỉ thấy cây có khá lên sau 1–2 tuần không. | NDVI | Không kiểm trực tiếp, chỉ ghi kết quả |
| Đóng cống, né mặn | Không thấy trực tiếp. Xem số đo mặn của trạm gần nhất và độ xanh của lúa sau đợt mặn. | Địa phương, NDVI | Gián tiếp |

Thửa nhỏ mà phải dùng số theo cụm ruộng (mục 3.2) thì ghi "kiểm theo cánh đồng", độ tin thấp hơn, không ghi "chắc".

#### Radar xuyên mây trong bản nộp

Mùa mưa ở ĐBSCL (khoảng tháng 5–11) trùm hết vụ Hè Thu và Thu Đông, trời nhiều mây **[chưa xác minh tỉ lệ mây]**. Chỉ dùng ảnh quang học (HLS, MODIS) thì bước tự kiểm và phát hiện ngày gieo, gặt sẽ mù suốt mấy tháng. Vì vậy bản nộp dùng **radar Sentinel-1**, nhìn xuyên mây:

- **Nguồn ưu tiên:** OPERA `RTC-S1` của NASA, làm từ ảnh Sentinel-1 của ESA, 30 m, có từ 4/2016. Dùng chung tài khoản Earthdata Login, giữ đúng nguyên tắc "NASA trước" (mục 2.2). **Dự phòng:** `COPERNICUS/S1_GRD` trên Google Earth Engine, nếu nhóm đã quen GEE và có tài khoản.
- **`DSWx-S1`** (bản đồ mặt nước làm sẵn từ radar) chỉ có từ 12/2023. Dùng được khi vận hành thật, hoặc nếu năm demo từ 2023 trở đi; không dùng được cho năm 2019–2020.
- **Đọc tín hiệu kênh VH:** ruộng ngập cho tín hiệu rất thấp; lúa lớn dần thì tín hiệu tăng dần; gặt hoặc cày thì tín hiệu đổi đột ngột **[chưa xác minh ngưỡng cho ĐBSCL]**.
- **Chỉnh ngưỡng bằng ảnh quang học:** ở các kỳ mùa khô có cả ảnh HLS trời quang lẫn ảnh radar, dùng HLS làm chuẩn để đặt ngưỡng cho radar. Việc này cần khoảng nửa ngày cho một người (lọc nhiễu, đặt ngưỡng, kiểm), không phải vài dòng code.
- **Giới hạn phải ghi rõ:**
 - Ảnh radar bị nhiễu lốm đốm trên thửa nhỏ. Phải lấy trung bình theo thửa hoặc theo cụm (mục 3.2).
 - Mưa to, gió làm gợn mặt nước có thể làm sai tín hiệu **[chưa xác minh mức độ]**.
 - Vệ tinh Sentinel-1B hỏng từ cuối 2021, nên giai đoạn 2022–2024 khoảng 12 ngày mới có một ảnh; năm 2019–2020 có cả 1A và 1B, khoảng 6 ngày một ảnh **[chưa xác minh tần suất trên ĐBSCL]**.

Khi cả ảnh quang học lẫn radar đều chưa có thì vẫn ghi "chưa kiểm được", **không** coi là "không làm". Radar NISAR băng L (D1, mục 15) là bước nâng cấp về sau.

### 8.3. Khi lựa chọn và vệ tinh khác nhau

| Nông hộ chọn | Vệ tinh thấy | Hệ thống ghi |
|---|---|---|
| Một phương án | Có dấu hiệu của phương án đó | **Đã làm** theo phương án đó (chắc) |
| Một phương án | Có dấu hiệu của phương án khác | **Đã làm** theo phương án vệ tinh thấy, ghi "khác lựa chọn" |
| Một phương án | Ảnh rõ nhưng không có dấu hiệu | **Chưa khớp**, độ tin thấp. Không dùng lần này để hiệu chỉnh. |
| Không làm, hoặc không chọn | Có dấu hiệu | **Đã làm** (theo vệ tinh) |
| Không làm | Không có dấu hiệu | **Không làm** (chắc) |
| Gì cũng được | Ảnh bị mây, hoặc việc không kiểm được | Theo lựa chọn, đánh dấu "chưa kiểm" |

App không trách và không hỏi lại nông hộ khi lựa chọn và vệ tinh khác nhau. Sai lệch chỉ được ghi lại để hiệu chỉnh.

### 8.4. Ghi nhận khác biệt: kết quả thật đo bằng gì

App không hỏi năng suất. Kết quả mỗi vụ được đo bằng:

- **Vệ tinh:** độ xanh cao nhất của vụ, tổng độ xanh cả vụ (dùng thay cho năng suất), ngày gặt, độ xanh có sụt sau đợt mặn hay đợt nóng không.
- **Thửa xung quanh làm đối chứng:** so với các thửa cùng xã ở cùng thời điểm, cũng đo bằng vệ tinh. Các thửa này không cần người dùng app. Ví dụ: "Ruộng nhà mình gieo sớm, ít bị mặn hơn ruộng gieo muộn cùng xã."
- **Tin địa phương nếu có:** thống kê năng suất của huyện, báo cáo thiệt hại mặn của tỉnh, số đo mặn của trạm.

Các kết quả này dùng để hiệu chỉnh luật sinh việc cho từng thửa (ví dụ "ruộng này nước vào chậm hơn trung bình 2 ngày"), vào tổng kết năm, và vào phần so sánh với các nhánh "nếu như" (mục 6.3).

---

## 9. Bệnh cây trồng: app báo trước, nông hộ không phải hỏi

**Quy ước đã chốt:** nông hộ không phải chụp ảnh hay gõ câu hỏi "lúa tôi bị bệnh gì". Nhóm thu thập sẵn dữ liệu về các bệnh của từng cây. Tới mùa, khi thời tiết đo từ NASA hợp với điều kiện phát bệnh, app **chủ động báo trước** những bệnh có khả năng xảy ra. Nông hộ bấm vào cảnh báo thì xem được nguyên nhân, ảnh bệnh, cách phòng và cách xử lý.

Cách này hợp với nguyên tắc ở mục 2.2: nông hộ không phải nhập gì. Nó cũng báo **trước khi bệnh lan**, thay vì đợi ruộng đã bệnh rồi mới hỏi.

**Vị trí trong sản phẩm:** Báo bệnh là **một phần chính**, ngang với luân canh và sức khỏe đất (mục 3.1). Ngày nào có nguy cơ thì bệnh được báo chung trong bản tin sáng (mục 9.1). Trong thuyết trình và video, phần bệnh cây không còn bị giới hạn ở một cảnh ngắn. Kho bệnh còn được dùng cho câu chuyện luân canh: đổi cây giúp cắt vòng sâu bệnh của lúa.

### 9.1. Cách hoạt động

```
 Kho bệnh của lúa ───┐
 (nhóm thu thập) │
 Thời tiết NASA ─────┼──▶ Code tính nguy cơ ──▶ Cảnh báo ──▶ Bấm vào: thẻ bệnh
 + dự báo địa phương │ từng bệnh mỗi ngày 3 mức (nguyên nhân, ảnh, dấu hiệu,
 Giai đoạn cây ──────┤ cách phòng, cách xử lý)
 Bản tin BVTV tỉnh ──┘
```

App báo theo **hai nhịp**:

| Nhịp | Khi nào | Nội dung | Mức cảnh báo |
|---|---|---|---|
| **Báo đầu vụ** | Lúc gieo, hoặc ở mốc quyết định khi nông hộ chọn cách làm | "Vụ Đông Xuân, lúa ở vùng mình hay gặp: đạo ôn, rầy nâu." Gồm 2–3 bệnh theo mùa, dựa trên kho bệnh và khí hậu nền nhiều năm. Kèm lịch các giai đoạn lúa dễ nhiễm từng bệnh trên sơ đồ vụ. | Theo dõi |
| **Báo theo thời tiết** | Mỗi ngày code kiểm: đang là mùa hay gặp bệnh nào, lúa có đang ở giai đoạn dễ nhiễm không, điều kiện phát bệnh đã kéo dài mấy ngày, và dự báo mưa, ẩm mấy ngày tới (mục 9.4). Có nguy cơ thì báo, không có thì không nhắc. | "Mấy ngày nay trời âm u, ẩm, đêm mát. Lúa đang đẻ nhánh: dễ bị đạo ôn trong tuần này." | Chuẩn bị hoặc Khẩn (mục 9.4) |

Ngày có nguy cơ (mức "chuẩn bị"), bệnh đi chung bản tin sáng với việc và tình trạng ruộng hôm đó, không thêm thông báo riêng (luật chống "nhờn" ở mục 7.2). Ngày không có nguy cơ thì bản tin không nhắc tới bệnh. Chỉ mức "khẩn" mới gửi ngay, ngoài giờ bản tin. Mỗi lần chỉ nêu **1–2 bệnh có nguy cơ cao nhất** để không rối.

### 9.2. Kho bệnh: mỗi bệnh một dòng

Nhóm tự thu thập dữ liệu, làm **lúa trước** (4–6 bệnh và sâu hại chính), sau đó mới tới đậu xanh và bắp. Mỗi bệnh có các trường:

| Trường | Ví dụ: đạo ôn **[chưa xác minh toàn bộ]** |
|---|---|
| Tên thường gọi, tên khác | Đạo ôn (cháy lá; trên cổ bông gọi là thối cổ bông) |
| Tác nhân, loại | Nấm *Pyricularia oryzae* |
| Mùa hay gặp ở ĐBSCL | Đông Xuân |
| Giai đoạn cây dễ bị | Đẻ nhánh (đạo ôn lá), trổ (đạo ôn cổ bông) |
| Điều kiện thời tiết thuận lợi | Trời mát (khoảng 20–28 °C), ẩm cao, sương nhiều, mưa phùn kéo dài vài ngày |
| Biến NASA dùng để tính | `T2M`, `T2M_MIN`, `RH2M` (POWER), mưa IMERG |
| Yếu tố làm bệnh nặng hơn (app không đo được) | Bón thừa đạm, sạ dày, giống dễ nhiễm. App nêu trong phần "cách phòng". |
| Dấu hiệu nhận biết | Vết bệnh hình thoi, giữa xám trắng, viền nâu |
| Ảnh bệnh | 2–3 ảnh: vết bệnh cận cảnh, ruộng bị nặng, so với lá khỏe |
| Nguyên nhân (lời mộc mạc) | "Nấm bám lên lá, lây nhanh khi trời ẩm mát nhiều ngày liền." |
| Cách phòng (trước khi có bệnh) | Thăm đồng sáng sớm; tạm ngưng bón phân đạm khi trời ẩm mát; không sạ quá dày |
| Cách xử lý (khi đã thấy bệnh) | Báo cán bộ BVTV xã; phun thuốc theo hướng dẫn của họ |
| Khi nào gọi cán bộ | Thấy vết bệnh lan nhanh, hoặc bệnh ở cổ bông lúc lúa trổ |
| Luật tính nguy cơ | Xem mục 9.4 |
| Nguồn | Mỗi trường phải ghi nguồn |

### 9.3. Danh sách bệnh lúa khởi đầu (nháp, chờ nhóm thu thập và kiểm)

| Bệnh / sâu hại | Loại | Mùa, giai đoạn hay gặp | Thời tiết thuận lợi | NASA tính được không |
|---|---|---|---|---|
| Đạo ôn (lá, cổ bông) | Nấm | Đông Xuân; đẻ nhánh, trổ | Mát, ẩm cao, sương, mưa phùn | **Được:** nhiệt, ẩm, mưa |
| Bạc lá (cháy bìa lá) | Vi khuẩn | Hè Thu, sau mưa bão | Nóng ẩm; mưa to, gió mạnh làm rách lá | **Được:** mưa IMERG, gió `WS2M`, nhiệt |
| Khô vằn | Nấm | Hè Thu; đẻ nhánh đến làm đòng | Nóng ẩm, ruộng rậm | **Một phần:** nhiệt, ẩm; độ rậm suy từ NDVI |
| Lem lép hạt | Nhiều tác nhân | Trổ đến chín, khi mưa nhiều | Mưa, ẩm cao lúc lúa trổ | **Được:** mưa, ẩm theo giai đoạn |
| Rầy nâu (kèm vàng lùn, lùn xoắn lá do rầy truyền) | Côn trùng, virus | Theo đợt rầy di trú | Nóng ẩm; phụ thuộc mật độ rầy | **Ít:** dựa chủ yếu vào bản tin đèn bẫy rầy của BVTV tỉnh |
| Sâu cuốn lá | Côn trùng | Theo lứa sâu | | **Ít:** dựa vào bản tin BVTV |

Toàn bộ bảng là **[chưa xác minh]**. Với bệnh do nấm và vi khuẩn, thời tiết NASA là nguồn chính. Với sâu hại và côn trùng truyền bệnh, bản tin sâu bệnh địa phương là nguồn chính, vì mật độ sâu không đo được từ vệ tinh.

### 9.4. Tính nguy cơ

**Luật cho từng bệnh.** Bản nộp dùng luật đơn giản viết từ kho bệnh, code tính mỗi ngày. Ví dụ với đạo ôn **[chưa xác minh ngưỡng]**:

| Điều kiện | Mức |
|---|---|
| Đang là mùa hay gặp, lúa sắp tới giai đoạn dễ nhiễm | Theo dõi (báo đầu vụ, hiện trên sơ đồ vụ) |
| Từ 3 ngày liền ẩm `RH2M` ≥ 90% và nhiệt trong khoảng 20–28 °C, lúa đang đẻ nhánh hoặc trổ | Chuẩn bị |
| Điều kiện trên kéo dài từ 5 ngày, **hoặc** bản tin BVTV tỉnh đang báo đạo ôn ở huyện mình | Khẩn |

Về sau có thể thay luật bằng mô hình dự báo bệnh đã được công bố.

**Báo "trước" dựa vào đâu.** NASA POWER và IMERG là số đo của những ngày đã qua (trễ vài giờ đến vài ngày), không phải dự báo. Vì vậy app báo trước bằng ba lớp:
1. **Mùa và khí hậu nền nhiều năm** (POWER, IMERG từ 20+ năm): bệnh nào hay gặp ở vùng mình vào tháng nào. Dùng cho "báo đầu vụ".
2. **Dự báo thời tiết vài ngày tới** của nguồn địa phương **[chưa xác minh nguồn máy đọc được]**: điều kiện phát bệnh sắp tới.
3. **Số đo NASA của mấy ngày vừa qua:** điều kiện phát bệnh đã kéo dài bao lâu.

**Tăng độ tin cậy.** Ba tín hiệu làm cảnh báo chắc hơn:
- Bản tin sâu bệnh của Chi cục Trồng trọt và BVTV tỉnh đang báo bệnh đó.
- Độ xanh của thửa sụt bất thường (dị thường NDVI). Vệ tinh không biết là bệnh gì, nhưng xác nhận ruộng đang có vấn đề.
- Các thửa cùng xã cũng sụt độ xanh cùng lúc.

**Giới hạn.** Dữ liệu thời tiết POWER có ô lưới khoảng 50 km, nên nguy cơ tính được là của **cả vùng**, không riêng từng thửa **[chưa xác minh độ phân giải]**. App luôn nói "dễ bị", "có nguy cơ", không bao giờ nói "ruộng đã bị bệnh".

### 9.5. Thẻ bệnh: khi nông hộ bấm vào cảnh báo

Ví dụ (số liệu minh họa):

> **Dễ bị đạo ôn trong tuần này** · ● Cần để ý
>
> **Vì sao app báo:** 4 ngày qua trời âm u, ẩm, đêm mát. Lúa nhà mình đang đẻ nhánh, lúc dễ nhiễm đạo ôn nhất. Chi cục BVTV tỉnh cũng đang báo đạo ôn ở huyện mình.
> **Bệnh này là gì:** nấm hại lá lúa, lây nhanh khi trời ẩm mát nhiều ngày liền.
> **Nhìn thế nào:** *[2 ảnh]* vết hình thoi, giữa xám trắng, viền nâu.
> **Nên làm ngay:** thăm đồng sáng sớm, xem kỹ lá; tạm ngưng bón phân đạm; giữ nước ruộng.
> **Nếu đã thấy bệnh:** báo cán bộ BVTV xã, phun thuốc theo hướng dẫn của họ.
> **Chắc cỡ nào:** vừa. App tính từ thời tiết, chưa biết chắc ruộng nhà mình đã có bệnh.
>
> **Chọn cách làm:** [Thăm đồng sáng nay] [Tạm ngưng bón đạm] [Không làm lần này]
> **[Gọi khuyến nông]**

Luật cho thẻ bệnh:
- **Lý do** theo đúng 5 luật ở mục 4.3: dẫn số thời tiết cụ thể, so với giai đoạn lúa, viết mộc mạc.
- **Nội dung bệnh do nhóm viết sẵn và kiểm**, lấy từ kho bệnh, không để AI tự sinh. Code chỉ điền phần "Vì sao app báo" bằng số của thửa.
- **Không đưa tên thuốc hay liều thuốc.** App chỉ hướng nông hộ tới cán bộ BVTV. Nếu sau này có nội dung chính thức của cơ quan BVTV thì mới thêm.
- **Ảnh bệnh phải rõ quyền dùng:** ảnh nhóm tự chụp, ảnh cơ quan cho phép dùng, hoặc ảnh có giấy phép mở **[chưa xác minh nguồn ảnh]**.
- **Dùng được khi mất sóng:** kho bệnh và ảnh đóng gói sẵn trong app.
- Các phương án lấy từ mục "Nên làm ngay" của kho bệnh, chọn theo mục 8.1. Việc phòng bệnh không kiểm trực tiếp bằng vệ tinh được; app chỉ ghi độ xanh của thửa trong 1–2 tuần sau đó.

### 9.6. Nguồn gợi ý để thu thập kho bệnh

| Nguồn | Lấy gì | Ghi chú |
|---|---|---|
| Cục Bảo vệ thực vật; Chi cục Trồng trọt và BVTV các tỉnh ĐBSCL | Quy trình phòng trừ, bản tin dịch hại hằng tuần | Bản tin cũng là nguồn địa phương cho mục 9.4 **[chưa xác minh dạng phát hành]** |
| Viện Lúa ĐBSCL | Bệnh và sâu hại theo vụ, giống chống chịu | |
| IRRI Rice Knowledge Bank | Mô tả bệnh, dấu hiệu, ảnh | **[chưa xác minh giấy phép ảnh]** |
| Bài báo khoa học về mô hình dự báo bệnh lúa theo thời tiết | Ngưỡng nhiệt, ẩm, số ngày | Thay cho các ngưỡng ví dụ ở mục 9.4 |

---

## 10. Giải thích khái niệm

Đề Field Shift yêu cầu giải thích các khái niệm như bốc thoát hơi, dị thường ẩm đất, NDVI, nguy cơ sương giá. App giải thích mọi chữ khó mà nông hộ gặp, bằng lời mộc mạc.

### 10.1. Hai lối vào

1. **Chữ gạch chân** trong thẻ việc, cảnh báo, màn hình 3 cách làm: bấm vào là hiện thẻ giải thích ngắn ngay tại chỗ.
2. **Chạm vào thẻ việc:** thẻ mở ra tại chỗ với lý do đầy đủ, chữ khó trong đó vẫn gạch chân (thay cho nút "Vì sao?").

Chữ khó được tích hợp giải thích tại chỗ thay vì trang tra cứu riêng. Chữ gạch chân có cả trong tab tình trạng cây.

### 10.2. Một thẻ giải thích gồm gì

- **Tên thường gọi** trước, tên chuyên môn sau. Ví dụ "Độ xanh của ruộng (NDVI)".
- **1–2 câu giải thích**, không dùng thêm chữ khó nào khác.
- **Ví dụ bằng số của chính ruộng mình**, code tự điền vào mẫu câu. Ví dụ "Tuần này ruộng xanh 7 trên 10. Mọi năm cùng lúc này khoảng 8."
- **Hình minh họa** đơn giản.
- Nút **"Giải thích thêm"**: AI viết thêm vài câu khi nông hộ muốn hiểu sâu hơn. Phần này cần mạng.

Phần giải thích chính được **nhóm viết sẵn và duyệt**, không để AI tự sinh định nghĩa. Nhờ vậy nội dung đúng, nhất quán, và đọc được khi mất sóng.

### 10.3. Danh sách khái niệm (bản nháp)

| Khái niệm | Tên thường gọi trong app | Giải thích mộc mạc (nháp) |
|---|---|---|
| NDVI | Độ xanh của ruộng | Vệ tinh chụp ruộng từ trên cao và đo xem ruộng xanh tốt cỡ nào. Lúa đang lớn khỏe thì xanh cao; lúa yếu, bệnh hoặc mới gặt thì thấp. |
| Bốc thoát hơi (ET) | Nước ruộng mất mỗi ngày | Nắng gió làm nước trên ruộng bay hơi, cây cũng hút nước rồi thải qua lá. Cộng lại là lượng nước ruộng mất mỗi ngày. Trời càng nắng gió, mất càng nhiều. |
| Dị thường ẩm đất | Đất khô hay ướt hơn mọi năm | Vệ tinh đo độ ẩm đất cả vùng rộng, không riêng ruộng nhà mình, rồi so với mọi năm cùng thời điểm. |
| Độ mặn (‰) | Phần ngàn | 4 phần ngàn là 4 gam muối trong 1 lít nước. Lúa bắt đầu bị hại khi nước mặn hơn mức này **[chưa xác minh ngưỡng]**. |
| Nhiệt tích lũy (GDD) | Độ ấm cây đã nhận | Cây lớn theo độ ấm chứ không chỉ theo số ngày. Trời ấm thì lúa trổ sớm hơn, trời mát thì trổ muộn hơn. |
| Dị thường | So với mọi năm | Lấy số năm nay trừ đi số trung bình của nhiều năm trước, cùng thời điểm. |
| Độ tin cậy | Chắc cỡ nào | App chắc cỡ nào về điều mình nói. Ảnh bị mây hay dự báo còn xa thì app ghi "chắc vừa" hoặc "chưa chắc". |
| Dự báo và khí hậu nền | Đường liền, đường đứt, vùng mờ | Gần thì có dự báo (đường liền). Xa hơn chỉ đoán theo xu hướng (đường đứt). Xa nữa chỉ biết theo kinh nghiệm nhiều năm (vùng mờ). |
| Luân canh | Đổi cây giữa các vụ | Trồng cây khác sau vụ lúa để đất nghỉ, cắt vòng sâu bệnh của lúa, có khi còn giúp đất tốt lên. |
| Nguy cơ bệnh | Dễ bị bệnh | App tính từ thời tiết và giai đoạn của lúa xem bệnh nào dễ phát. "Dễ bị" chưa có nghĩa là ruộng đã bị, nên cần ra thăm đồng. |
| Bỏ trống (fallow) | Cho ruộng nghỉ | Khoảng thời gian ruộng không trồng gì, để làm đất hoặc tránh lúc rủi ro cao. |
| Sương giá | Sương giá | Nước đóng băng trên lá khi trời rất lạnh. Ở ĐBSCL gần như không bao giờ có, nên app không cảnh báo sương giá. |
| Ảnh radar | Vệ tinh nhìn xuyên mây | Có loại vệ tinh tự phát sóng xuống rồi đo sóng dội lại, nên trời mây vẫn thấy ruộng có nước hay không. |
| Chỉ số stress bốc hơi (ESI) | Cây khát nước cỡ nào | Vệ tinh đo độ nóng của lá. Cây thiếu nước thì lá nóng hơn bình thường. Chỉ đo được hôm trời quang. |
| Sổ đất | Sổ đất | App xem lại ảnh vệ tinh nhiều năm của ruộng: làm lúa liền mấy vụ, có cho đất nghỉ không, có đốt rơm không. |
| Ruộng xung quanh | Ruộng xung quanh | Các ruộng gần nhà mình, cùng bờ bao. Ruộng xung quanh còn giữ nước thì nước dễ thấm sang ruộng trồng đậu, bắp. |

---

## 11. Demo: cho dữ liệu chạy qua 365 ngày

### 11.1. Cách chạy

- Một thanh thời gian 365 ngày có nút **chạy / dừng / tua**. App tự dừng ở mỗi mốc quyết định và mỗi cảnh báo quan trọng.
- Chạy 1 ngày giả lập mỗi giây thì hết khoảng 6 phút, quá dài cho video. Nên tua nhanh giữa các sự kiện và dừng ở các mốc.
- **Luật không nhìn trước:** ở ngày giả lập D, app chỉ thấy dữ liệu tới ngày D, và dự báo đúng như bản được phát hành ở ngày D. Thiếu luật này thì demo mất tính thuyết phục.
- Bản dự báo lịch sử có thể không được lưu trữ ở dạng máy đọc được. Nếu thiếu, dùng quan trắc thật cộng sai số để mô phỏng dự báo, và **ghi rõ điều này trong bài nộp**.
- **Mục đích:** quét 365 ngày là cách thu gọn một năm vận hành thật (dữ liệu cập nhật hằng ngày, mục 14) vào vài phút. Đây không phải cách app chạy với nông hộ.
- **Cho thấy kênh thụ động trong demo:** thanh thời gian chạy tới cảnh báo nào thì thông báo hiện lên màn hình khóa, widget đổi theo ngày giả lập. Người xem thấy được nông hộ biết tin mà không cần mở app.
- **Cho thấy phản hồi tự kiểm:** ở một việc, nông hộ chọn một phương án trong bản tin sáng, vài ngày giả lập sau ảnh vệ tinh hiện ruộng có nước và thẻ việc chuyển sang "đã kiểm" (mục 8).
- **Đồng hồ dùng chung.** Bộ máy của app không bao giờ đọc giờ hệ thống trực tiếp, mà đọc từ một nguồn ngày duy nhất:
 - Vận hành thật: nguồn ngày là hôm nay.
 - Demo: nguồn ngày là ngày đang chọn trên thanh tua.

 Mỗi khi ngày đổi, app gọi **cùng một hàm**: tính việc và cảnh báo của ngày đó, đăng thông báo, rồi làm mới widget (phần Flutter báo qua gói `home_widget`, phía Kotlin gọi `GlanceAppWidget.updateAll()`). WorkManager chỉ là một trong hai thứ kích hoạt hàm này; thanh tua là thứ kích hoạt còn lại. Lý do: lịch chạy định kỳ của WorkManager tối thiểu 15 phút một lần, không chạy theo từng giây của thanh tua được. Cách này vẫn giữ đúng luật "hai chế độ, một bộ máy" (mục 14).
- **Chống nghẽn khi tua:**
 - Android chặn bớt khi một app đăng hoặc cập nhật thông báo quá dày **[chưa xác minh giới hạn]**. Vì vậy chỉ đăng thông báo ở ngày có sự kiện, và thanh tua tự dừng ở các ngày đó.
 - Trong lúc đang kéo, widget chỉ làm mới khoảng 300–500 ms một lần; thả tay thì làm mới lần cuối.
- **Nơi đặt thanh tua: chưa chốt.** Ba cách (đồng hồ dùng chung chạy được với cả ba):
 - **(a)** Đặt trong app, ẩn trong một menu riêng cho demo. Thông báo và widget là thật.
 - **(b)** Đặt ở một trang điều khiển riêng, ví dụ trên laptop, ra lệnh cho app trên điện thoại. App giữ sạch như bản cho nông hộ, thông báo vẫn thật. Cách gọn nhất là laptop gửi lệnh qua cáp bằng `adb shell am broadcast`, không cần dựng mạng.
 - **(c)** Chỉ có trên bản web mô phỏng.
 - **Đề xuất:** (a), vì ít trục trặc nhất; thêm lệnh `adb` của (b) nếu muốn app trông sạch trong video.
- Bản web mô phỏng màn hình khóa và widget vẫn giữ để dự phòng khi điện thoại gặp sự cố.
- Riêng cho chế độ demo: tính sẵn chỉ số cho cả 365 ngày của năm demo, bằng đúng pipeline hằng ngày, để không phụ thuộc API lúc trình bày. Phần AI soạn cách làm có thể gọi trực tiếp, kèm phương án dự phòng là kết quả đã lưu sẵn.

### 11.2. Năm demo: 9/2019 – 8/2020

Dòng 2023–2024 giữ làm dự phòng, đi với thửa dự phòng Thoại Sơn (An Giang).

| Năm gợi ý | Điểm mạnh | Lưu ý |
|---|---|---|
| **9/2019 – 8/2020** | Mặn lịch sử: hơn 58.000 ha lúa thiệt hại, mặn đến sớm khoảng một tháng. So được lời khuyên của app với thiệt hại thật. Radar có cả Sentinel-1A và 1B; có ECOSTRESS. | Số liệu thiệt hại mỗi nguồn một khác, phải ghi nguồn. Hợp thửa mẫu ở ven biển. Chưa có `DSWx-S1`, phải tự đọc `RTC-S1`. |
| **9/2023 – 8/2024** | Năm El Niño, thể hiện được tín hiệu dài hạn. Có `DSWx-S1` từ 12/2023. | Thiệt hại lúa ở ĐBSCL thấp (~800–1.189 ha), khó tạo kịch tính. Radar chỉ còn Sentinel-1A, ảnh thưa hơn. |
| **9/2015 – 8/2016** | Hạn mặn nặng nhất trong chuỗi dữ liệu | SMAP mới có từ 3/2015, Sentinel-2 trong HLS từ 11/2015; `RTC-S1` từ 4/2016; chưa có ECOSTRESS (từ 7/2018). Dữ liệu đầu chuỗi mỏng. |
| **11/2025 – 11/2026** | Dữ liệu mới nhất, gần thực tế vận hành | Không có cú sốc lớn; IMERG Final dừng 30/9/2025, phải dùng bản Late |

### 11.3. Kịch bản demo mẫu (ven biển ĐBSCL, chỉ để minh họa)

| Ngày giả lập | Sự kiện trên màn hình |
|---|---|
| Ngày 0 | Nông hộ đang làm vụ Thu Đông, lúa thường. App đã tự nhận ra ngày gieo từ ảnh vệ tinh. Sơ đồ vụ hiện tiến độ. Báo đầu vụ: "Vụ này lúa ở vùng mình hay gặp bạc lá, khô vằn", kèm các giai đoạn dễ nhiễm. |
| ~Ngày 40 | Cảnh báo mức "chuẩn bị": mưa ít hơn trung bình. Bản tin sáng đề xuất cho nước vào ruộng. Nông hộ chọn "Bơm nước vào hôm nay". Đang mùa mưa, ảnh quang học bị mây 4 kỳ liền, nhưng ảnh radar thấy ruộng có nước, nên thẻ chuyển sang "đã kiểm (radar)". |
| ~Ngày 50 | Sau mấy ngày mưa to, gió mạnh, bản tin sáng báo: "Lúa đang làm đòng, dễ bị bạc lá tuần này." Bấm vào thì mở thẻ bệnh: nguyên nhân, ảnh bệnh, cách phòng và xử lý. Vài ngày sau vệ tinh thấy ruộng kém xanh, cảnh báo nâng lên mức khẩn, khuyên thăm đồng và báo cán bộ BVTV. |
| ~Ngày 60 | **Mốc quyết định 1.** Dự báo mặn về sớm. A (lúa Đông Xuân như cũ) rủi ro cao; B (lúa giống chịu mặn, gieo sớm); C (đậu xanh). Mỗi cách có 2–3 dòng lý do mộc mạc. Sổ đất hiện "làm lúa liền 9 vụ"; nhánh C ghi lợi để lại cho vụ lúa sau, kèm điều kiện "lên liếp cao" vì ruộng xung quanh còn giữ nước. Bằng chứng nước của C dẫn "ký ức stress" từ ảnh ECOSTRESS các mùa khô trước (mục 3.3). Người dùng chọn B. |
| ~Ngày 150 | Cảnh báo khẩn: mặn vượt ngưỡng sớm. Lúa B đã gần gặt nên né được. |
| ~Ngày 170 | **Mốc quyết định 2.** Ba cách làm cho vụ Hè Thu; xếp hạng thay đổi vì mưa đã về. |
| ~Ngày 300 | **Mốc quyết định 3.** Tiếp tục chuỗi vụ. |
| Ngày 365 | Tổng kết năm: kết quả thật đo bằng vệ tinh, so với hai nhánh "nếu như" và với các thửa cùng xã. Sổ đất cập nhật: số vụ lúa liền nhau, số ngày đất được nghỉ trong năm. |

Các ngày trên là minh họa **[chưa xác minh]**. Phải căn lại theo lịch thời vụ thật của tỉnh và năm được chọn.

---

## 12. Vùng: Đồng bằng sông Cửu Long

**Đã chốt:** ĐBSCL. Kho 3 cây (lúa, đậu xanh, bắp) dùng được cho cả vùng.

**Thửa mẫu đã chọn:** Trà Cú, Trà Vinh cũ, câu chuyện ven biển bị mặn. Bảng dưới giữ lại để so với các thửa dự phòng:

| Tiểu vùng | Câu chuyện | Hợp năm demo |
|---|---|---|
| **Ven biển** (ví dụ Trà Vinh, Bến Tre, Sóc Trăng) | Mặn về sớm, đổi lịch gieo hoặc đổi sang cây màu để né mặn (hướng "Lịch Mặn") | 2019–2020, 2015–2016 |
| **Vùng lúa 3 vụ** (An Giang, Đồng Tháp) | Đất mệt vì độc canh lúa, xen một vụ đậu xanh hoặc bắp (hướng "Nợ Đất") | 2023–2024, 2025–2026 |

Tiêu chí chọn tỉnh: có cú sốc lịch sử đo được; ruộng không quá nhỏ so với pixel 30 m; có dữ liệu địa phương (dự báo mặn, bản tin sâu bệnh, lịch thời vụ); có chuyện luân canh để nói.

Phân tích chi tiết có trong [Field Shift: ba hướng đi](../02-nghien-cuu/field-shift-ba-huong-di.md).

---

## 13. Đối chiếu với yêu cầu của đề Field Shift

| Yêu cầu của đề | Chỗ đáp ứng trong app |
|---|---|
| So sánh ít nhất 3 chiến lược luân canh, có cách đang làm | 3 cách làm ở mốc quyết định; A luôn là cách đang làm (mục 4.2) |
| Luân canh để cải thiện sức khỏe đất **[chưa xác minh câu chữ trên trang đề]** | Sổ đất của từng thửa; lợi cho đất và lợi để lại cho vụ sau trong mỗi cách làm và trên sơ đồ vụ (mục 3.1, 6.2) |
| Mỗi chiến lược nêu bằng chứng, lợi ích, khoảng trống thông tin, rủi ro | Các trường bắt buộc của mỗi cách làm, hiện bằng lời mộc mạc (mục 4.2, 4.3) |
| Chỉ ra thời điểm ruộng bỏ trống | Khoảng bỏ trống trên sơ đồ vụ và trong bảng chuyển đổi (mục 5.3, 6.2) |
| Giải thích khái niệm: bốc thoát hơi, dị thường ẩm đất, NDVI, nguy cơ sương giá | Chức năng giải thích khái niệm (mục 10). Sương giá gần như không xảy ra ở ĐBSCL; app nói rõ điều này thay vì bỏ qua. |
| Thể hiện độ bất định | Độ tin cậy của mỗi chỉ số và cách làm; 3 lớp liền / đứt / mờ (mục 3, 6.2); "chưa kiểm được" khi cả ảnh quang học và radar đều thiếu (mục 8.2); "kiểm theo cánh đồng" ở thửa nhỏ (mục 3.2); giới hạn mây và pixel của ECOSTRESS (mục 3.3) |
| Dùng các bộ dữ liệu NASA mà đề nêu tên (SMAP, ECOSTRESS, GPM, Landsat, MODIS, POWER…) | SMAP L4, ECOSTRESS (mục 3.3), IMERG, HLS (gồm Landsat), MODIS, POWER; thêm OPERA `RTC-S1` và FIRMS của NASA (mục 3, 8.2) |
| Chỉ ra chỗ cần chuyên gia địa phương kiểm chứng | Trường "App chưa biết chắc", gợi ý hỏi khuyến nông, thẻ bệnh hướng nông hộ tới cán bộ BVTV (mục 4.2, 9.5) |
| Dùng dữ liệu NASA, có ưu tiên của nông dân | Nguyên tắc dữ liệu NASA trước (mục 2.2); ưu tiên của nông hộ là một câu hỏi một chạm, làm đầu vào của AI (mục 4.1) |

---

## 14. Phạm vi bản nộp: Flutter web và Android

**Đổi hướng ngày 14/11/2026 (nhóm quyết định).** Đề Field Shift chấm tác động nông học, cách dùng dữ liệu NASA, chiến lược luân canh bảo vệ đất và sự thân thiện với nông dân, không chấm hạ tầng máy chủ. Vì vậy:

- **Bản nộp chính là bản web** (Flutter Web trên Firebase Hosting, `https://field-mate.web.app`). Bản web luôn chạy gói 365 ngày của thửa Trà Cú đóng gói trong app, nên mở là dùng được, không chờ máy chủ hay vệ tinh. Giao diện co giãn cho máy tính; màn hình 3 cách làm xếp 3 cột.
- **Bản Android** giữ thông báo trong máy và widget Glance để quay video.
- **Mọi phép tính vẫn là code thật:** lớp chỉ số (pipeline đã tính sẵn cho năm demo), luật sinh việc, mốc quyết định, bảng chuyển đổi, bộ kiểm 6 luật. AI Gemini được gọi thẳng từ trình duyệt ở mốc quyết định; khóa API nằm trong bản web nên phải giới hạn theo tên miền và hạn mức.
- **Bỏ:** Cloud Firestore và Đăng nhập ẩn danh (gửi ranh thửa), FCM (tin đẩy), lịch chạy pipeline hằng ngày cho mọi thửa, bản web HTML dự phòng (`web-fallback/`).
- **Chưa chốt, cần nhóm quyết:** (1) lựa chọn của người dùng ở bản tin sáng có làm đổi số của các ngày sau không (số liệu năm demo là quan trắc thật, đổi theo lựa chọn là số mô phỏng, phải ghi rõ "mô phỏng"; luật cứng 1); (2) đổi cây ở bước cài đặt có tính lại chỉ số trong app không (hiện pipeline chỉ tính cho lúa).

Phần dưới đây là phạm vi ban đầu. Những dòng về chạy hằng ngày, FCM, pipeline tự chạy giờ thuộc phần sau thi.


**Đã chốt:**
- Bản nộp là **ứng dụng Android hoàn chỉnh**, có thông báo đẩy và widget màn hình chính. Chỉ làm Android cho bản nộp.
- **Dữ liệu cập nhật hằng ngày** khi app chạy thật. Quét 365 ngày chỉ là cách demo cho thấy app vận hành trong một năm.
- Hai nâng cấp N2, N3 (mục 15.1) có trong bản nộp. N1 (đọc to) đã bỏ để tập trung vào trải nghiệm cốt lõi.

**Chưa chốt:** nơi đặt thanh tua 365 ngày. Thửa mẫu Trà Cú (Trà Vinh cũ) và năm demo 9/2019 – 8/2020 đã chốt. Model AI đã chốt theo thiết kế: Gemini.

**Hai chế độ chạy, dùng chung một bộ máy.** Lớp chỉ số, luật sinh việc, AI và giao diện là một. Hai chế độ chỉ khác nhau ở nguồn dữ liệu đưa vào.

| Chế độ | Dữ liệu đưa vào | Dùng khi |
|---|---|---|
| **Vận hành thật** | Pipeline chạy hằng ngày: lấy dữ liệu NASA và địa phương mới nhất theo 3 nhịp ở mục 2.1, tính chỉ số, xuất file. App tải bản mới mỗi ngày rồi lưu trong máy, nên lúc mất sóng vẫn xem được bản gần nhất. | Nông hộ dùng hằng ngày |
| **Demo 365 ngày** | Dữ liệu lịch sử của năm demo, phát lại từng ngày theo luật không nhìn trước (mục 11.1). Mỗi ngày giả lập đi qua đúng các bước mà một ngày vận hành thật đi qua. | Trình bày và quay video |

Mỗi nguồn dữ liệu có độ trễ riêng, tức là số liệu của hôm nay vài giờ đến vài ngày sau mới có (ví dụ IMERG bản Late, SMAP L4). Vì vậy "cập nhật hằng ngày" nghĩa là mỗi ngày lấy bản mới nhất đang có, và app ghi rõ số liệu tính đến ngày nào **[chưa xác minh độ trễ từng nguồn]**.

**Làm:**
- Một tỉnh ở ĐBSCL, một thửa mẫu.
- Pipeline dữ liệu chạy hằng ngày, cộng gói dữ liệu lịch sử cho năm demo.
- 6–8 chỉ số: giai đoạn sinh trưởng, thiếu hụt nước, dị thường NDVI, nước trên ruộng, rủi ro mặn hoặc nhiệt, ký ức thiệt hại, xác suất theo khí hậu nền, nguy cơ từng bệnh của lúa.
- Các thành phần nâng cao: sổ đất (cường độ canh tác, đốt rơm, nền đất; mục 3.1), ruộng xung quanh còn ngập và luật thửa nhỏ (mục 3.2), stress nước của cây màu từ ECOSTRESS (mục 3.3).
- Radar Sentinel-1 cho chỉ số nước trên ruộng, mốc vụ và bước tự kiểm trong mùa mưa (mục 8.2).
- Đồng hồ dùng chung cho thanh tua và lịch chạy nền (mục 11.1).
- Kho 7 cây (mục 5; 3 cây theo dõi trọn vụ, 4 cây chỉ là lựa chọn vụ tới), bảng chuyển đổi theo bảng luân canh của Nông học, 3–5 luật sinh việc và cảnh báo, mỗi luật có "dấu hiệu kiểm".
- Cài đặt gần như không phải nhập: chọn ruộng trên bản đồ và kéo ô lưới phủ khu ruộng, một chạm xác nhận cây, một chạm chọn ưu tiên (mục 2.2).
- AI soạn 3 cách làm với lý do mộc mạc, có bước code kiểm lại và phương án dự phòng.
- Phản hồi bằng chọn phương án trong bản tin sáng, và bước tự kiểm bằng vệ tinh (mục 8).
- Kho bệnh lúa (4–6 bệnh và sâu hại, có ảnh) và cảnh báo bệnh trước theo hai nhịp: báo đầu vụ, báo theo thời tiết chung trong bản tin sáng vào ngày có nguy cơ (mục 9).
- Giải thích khái niệm: chữ gạch chân, chạm thẻ việc để mở lý do đầy đủ (mục 10).
- Các màn hình trong app: 4 tab Hôm nay, Sơ đồ vụ (có ba nhánh vụ tới), Tình trạng cây, Sổ đất; màn hình 3 cách làm; thẻ việc (mục 7.5).
- Thông báo đẩy đủ 4 loại (mục 7.2), có nút ngay trong thông báo, bấm vào thì mở thẳng đúng màn hình.
- Widget 2 cỡ (mục 7.3), app tự gắn widget lên màn hình chính sau một lần bấm.
- N2 biểu tượng việc + chữ to, N3 thông báo ghim mùa nguy hiểm (mục 15.1).

**Công nghệ đề xuất:**

| Phần | Đề xuất | Lý do |
|---|---|---|
| Ngôn ngữ, giao diện | **Flutter (Dart)** , quản lý trạng thái bằng Riverpod, mã app `vn.fieldmate.app` | Dev3, Dev4 đã quen Flutter. Một bộ code, sau thi build thêm iOS được. Bản nộp chỉ build Android |
| Widget | Jetpack Glance (Kotlin), nối với Flutter qua gói `home_widget` **[đề xuất]** | Flutter không tự vẽ được widget màn hình chính. Phần Kotlin chỉ lo widget; dữ liệu và luật nằm bên Flutter |
| Thông báo đẩy từ máy chủ | **FCM tối thiểu**, gói Spark miễn phí. Sau mỗi lần chạy, pipeline gửi một tin tới topic của thửa: tin "có dữ liệu mới" đánh thức app tải file và gọi hàm cập nhật chung; tin khẩn hiện ngay. App nhận qua gói `firebase_messaging` | Cảnh báo khẩn tới được cả khi máy chặn chạy nền. FCM chỉ thêm một thứ kích hoạt hàm cập nhật chung, không thêm đường code riêng (mục 11.1) |
| Thông báo trong máy | Gói `flutter_local_notifications` **[đề xuất]** | Cần nút ngay trong thông báo, thông báo ghim (N3), bản tin hẹn giờ. Kiểm tra gói làm đủ ba việc này trên Android 8 trở lên trước khi dùng |
| Pipeline dữ liệu | Python, chạy theo lịch mỗi ngày; xuất file chỉ số lên Firebase Hosting, gói miễn phí Spark, app tải về qua link công khai | Gọi API NASA và tính NDVI, chỉ số nước quá nặng để làm trên điện thoại |
| Cập nhật trong máy | WorkManager (gọi từ Flutter qua gói `workmanager` **[đề xuất]**) mỗi ngày tải dữ liệu mới, rồi gọi hàm cập nhật chung (sinh việc và cảnh báo, đăng thông báo, làm mới widget, đặt giờ bản tin sáng) | Không cần máy chủ đẩy thông báo; app tự kéo dữ liệu về |
| Đồng hồ dùng chung | Một nguồn ngày duy nhất cho cả bộ máy: hôm nay (vận hành thật) hoặc ngày trên thanh tua (demo). Thanh tua gọi thẳng hàm cập nhật chung, không qua WorkManager (mục 11.1) | WorkManager tối thiểu 15 phút mới chạy một lần, không theo kịp thanh tua; dùng một hàm chung thì demo và vận hành thật đi cùng một đường code |
| Dữ liệu trong máy | SQLite (gói `sqflite`; file chỉ số lưu nguyên JSON theo ngày) lưu bản chỉ số mới nhất, lịch sử của thửa và phương án nông hộ đã chọn | Mất sóng vẫn xem được bản gần nhất |
| Kho bệnh | File dữ liệu (JSON) và ảnh bệnh đóng gói sẵn trong app; luật nguy cơ chạy trong pipeline hằng ngày | Thẻ bệnh xem được khi mất sóng |
| Gọi AI | Gọi API từ app (soạn cách làm); có kết quả lưu sẵn làm dự phòng (mục 4.4) | Lúc demo mất mạng vẫn chạy |

**Cần chuẩn bị:** cài Flutter SDK và Android Studio (đã kèm JDK và Android SDK; Android Studio dùng để build phần Android và viết widget Kotlin). Yêu cầu môi trường phát triển: Android Studio và Flutter SDK. Android SDK sẽ được tải ở lần mở Android Studio đầu tiên. Có ít nhất một điện thoại Android 8 trở lên để chạy thử và quay video. Lý tưởng là thêm một máy của hãng hay chặn app chạy nền (Xiaomi, Oppo) để thử thông báo.

**Chưa làm trong bản nộp:** bản iOS hoàn chỉnh (project Flutter có sẵn iOS để thành viên dùng iPhone chạy phần lõi; demo và video quay trên Android bằng máy ảo hoặc máy mượn; trên iPhone không có thông báo ghim, app không tự gắn widget được, giờ chạy nền không bảo đảm), đẩy cảnh báo khẩn ngay khi có dự báo mới ngoài lịch chạy hằng ngày, nhiều tỉnh, nhiều thửa, đăng nhập, Zalo/SMS thật, radar NISAR, kho bệnh cho đậu xanh và bắp, nhận diện bệnh qua ảnh. Các việc này nằm trong đề xuất nâng cấp ở mục 15.

**Dữ liệu tối thiểu:** POWER API (không cần khóa); IMERG; HLS 30 m và NDVI `MOD13Q1` trích qua AppEEARS; SMAP `SPL4SMGP` làm bối cảnh; dự báo mặn của SIWRR; bản tin sâu bệnh của Chi cục Trồng trọt và BVTV tỉnh. Cần **Earthdata Login** (miễn phí), nên đăng ký ngay.

**Dữ liệu mở rộng:**
- Radar OPERA `RTC-S1` (tìm bằng `asf_search`, cùng Earthdata Login); dự phòng `COPERNICUS/S1_GRD` trên Google Earth Engine.
- ECOSTRESS `ECO_L4T_ESI`, `ECO_L3T_JET` và ET `MOD16A2GF`, thêm vào cùng yêu cầu AppEEARS.
- Điểm cháy NASA FIRMS.
- ISRIC SoilGrids (REST API) và bản đồ đất phèn của tỉnh.

**Thứ tự làm trong 48 giờ.** Phạm vi ở trên giữ nguyên. Thứ tự dưới đây chỉ để phần quyết định demo chạy được xong trước:

| Thứ tự | Việc | Lý do |
|---|---|---|
| 1 | Đồng hồ dùng chung; demo đọc file chỉ số tính sẵn đóng gói trong app; kết quả AI của các mốc demo lưu sẵn | Quyết định demo có chạy được hay không |
| 2 | Radar Sentinel-1 trong pipeline | Bước tự kiểm và chỉ số ruộng xung quanh đều cần |
| 3 | Sổ đất | Chủ yếu là nội dung (Nông học cùng Dev2), giám khảo chấm nặng |
| 4 | Ruộng xung quanh, luật thửa nhỏ | Dùng lại chỉ số nước của bước 2 |
| 5 | ECOSTRESS | Chỉ thêm vào yêu cầu AppEEARS, dùng làm lớp xác nhận |

Trong phần giao diện, làm widget 4×2 trước rồi tới 2×2; gọi AI trực tiếp lúc demo là phần thêm, sau khi kết quả lưu sẵn đã chạy.

---

## 15. Đề xuất nâng cấp (không tính giới hạn thời gian)

Các đề xuất bám theo người dùng chính là nông hộ ít rành công nghệ, và theo nguyên tắc nông hộ nhập càng ít càng tốt.

**Trạng thái:** N2, N3 **đã chốt**, có trong bản nộp (mục 14). N1 **đã bỏ**. Các nâng cấp còn lại **để riêng, chưa chốt**. Cột "Khi nào" của chúng chỉ là gợi ý:
- **Sau thi:** làm khi phát triển tiếp.
- **Dài hạn:** cần đối tác hoặc chi phí.

### 15.1. Nhận tin thụ động hơn nữa

| # | Nâng cấp | Lợi ích cho nông hộ | Công sức | Khi nào |
|---|---|---|---|---|
| N1 | **Đọc to thông báo bằng tiếng Việt.** Có nút "🔊 Nghe" trong thông báo, trên thẻ việc và thẻ giải thích, dùng bộ đọc giọng nói có sẵn trong Android. | Người lớn tuổi, mắt kém hoặc ngại đọc vẫn hiểu. Nghe được lúc đang làm ruộng. | Thấp | **Đã bỏ** |
| N2 | **Biểu tượng hình cho từng loại việc** (bơm nước, bón phân, phun thuốc, gặt) và chế độ chữ to. | Liếc qua là biết việc gì, không cần đọc hết câu | Thấp | **Đã chốt: bản nộp** |
| N3 | **Thông báo ghim trong mùa nguy hiểm.** Ví dụ trong mấy tuần mặn cao điểm, thanh thông báo luôn có dòng "Dự báo mặn ở cống gần ruộng hôm nay: 3,2 phần ngàn, chưa nguy hiểm". | Không cần chờ cảnh báo mới biết tình hình. Kéo thanh thông báo xuống là thấy. | Thấp–vừa | **Đã chốt: bản nộp** |
| N4 | **Người thân đồng hành.** Con cháu ở xa cài app, liên kết với thửa của cha mẹ, nhận cùng cảnh báo khẩn, gọi nhắc hoặc cài đặt giúp. | Khắc phục chuyện nông hộ không tự cài, không tự xử lý được | Vừa (cần máy chủ) | Sau thi |
| N5 | **Hỏi bằng giọng nói.** Bấm giữ nút micro, nói "ruộng tôi sao rồi", app trả lời bằng tiếng. | Không phải gõ chữ | Vừa | Sau thi |
| N6 | **Kênh Zalo và SMS.** Gửi cảnh báo khẩn qua Zalo; dùng SMS cho người chỉ có điện thoại "cục gạch". | Tới được cả người không dùng smartphone | Vừa; tốn phí mỗi tin **[chưa xác minh giá]** | Dài hạn |
| N7 | **Rủ hàng xóm.** Ở cách làm cây màu, nút "Gửi cho hàng xóm" chia sẻ tóm tắt qua Zalo bằng hộp chia sẻ có sẵn của Android, không cần máy chủ. Lời gợi ý: "Nếu các nhà liền bờ cùng chuyển thì không cần lên liếp cao." | Gỡ được ràng buộc ruộng xung quanh (mục 3.2) mà app vẫn chỉ dành cho nông hộ | Thấp | Chưa chốt |

### 15.2. Dữ liệu chính xác hơn

| # | Nâng cấp | Lợi ích | Công sức | Khi nào |
|---|---|---|---|---|
| D1 | **Radar băng L (NISAR).** Radar xuyên mây băng C (Sentinel-1) đã có trong bản nộp (mục 8.2). NISAR dùng sóng dài hơn, có thể thấy rõ hơn dưới tán lúa dày **[chưa xác minh]**; có thể so song song băng C và băng L. | Tự kiểm chắc hơn khi lúa đã lớn | Cao **[chưa xác minh mức sẵn có của dữ liệu]** | Sau thi |
| D2 | **Số đo mặn thời gian thực.** Lấy từ trạm đo của địa phương, hoặc cảm biến mặn giá rẻ đặt ở cống. | Cảnh báo mặn theo số đo thật, không chỉ theo dự báo | Cao, cần đối tác | Dài hạn |
| D3 | **Tự hiệu chỉnh theo từng thửa.** Học từ các việc đã được vệ tinh kiểm (mục 8.3) và kết quả vụ đo bằng vệ tinh (mục 8.4). | Lời khuyên sát với ruộng nhà mình qua từng vụ, không cần nông hộ nhập gì thêm | Vừa | Sau thi |
| D4 | **Nhận diện bệnh qua ảnh.** Nông hộ chụp lá, AI đoán bệnh, dùng để bổ sung cho cảnh báo trước ở mục 9. Đã bỏ khỏi bản nộp. | Xác nhận bệnh tại ruộng, thứ vệ tinh không thấy | Vừa | Chưa chốt |
| D5 | **Mô hình dự báo bệnh có công bố** thay cho luật đơn giản ở mục 9.4 | Cảnh báo bệnh chính xác hơn | Vừa | Sau thi |
| D6 | **Nhận diện nhóm cây tầng 2 (máy học, Random Forest)** . Bản nộp dùng tầng 1: luật theo chu kỳ sinh trưởng có nguồn (Xiao 2005, Nguyen 2016), giải thích được bằng lời thường (mục 3.4). Tầng 2 chỉ chạy cho phần tầng 1 ghi "chưa rõ", và tách cây màu thân thấp (đậu) với thân cao (bắp), vườn, ao. Đặc trưng theo vụ từ HLS (NDVI, EVI, red-edge) và radar (VH, VV); nhãn từ bản đồ lúa 30 m ESSD và vài trăm điểm Nông học xác nhận trên ảnh rõ; xác suất thấp thì vẫn ghi "chưa rõ" để app hỏi nông hộ. Chi tiết: `docs/02-nghien-cuu/nhan-dien-nhom-cay.md` mục 3, 5 | Tách được cây màu, vườn, ao; có số độ đúng đo trên nhãn thật | Vừa: khoảng 2–3 ngày, phần lớn là làm nhãn | Sau thi |

### 15.3. Mở rộng phạm vi

| # | Nâng cấp | Công sức | Khi nào |
|---|---|---|---|
| M1 | Máy chủ đẩy cảnh báo khẩn ngay khi có dự báo mới qua Firebase, không đợi lần tải hằng ngày (mục 7.4) | Vừa | **Bản tối thiểu vào bản nộp:** pipeline gửi tin sau mỗi lần chạy hằng ngày. Đẩy ngay khi có dự báo mới (ngoài lịch chạy) vẫn để sau thi |
| M2 | Nhiều thửa, nhiều tỉnh, kho cây lớn hơn; kho bệnh cho đậu xanh và bắp | Vừa | Sau thi |
| M3 | AI chạy ngay trên điện thoại, dùng khi sóng yếu **[chưa xác minh máy nào hỗ trợ]** | Cao | Dài hạn |
| M4 | **Dữ liệu dùng chung theo vùng khi nhiều người dùng** . Dữ liệu ô to (NASA POWER, SMAP, NASADEM) lấy theo ô lưới cho cả nước; ảnh 30 m (HLS, radar, ECOSTRESS) lấy theo ô vuông 2 × 2 km có người dùng, các thửa trong ô dùng chung; khi phủ kín vùng lớn thì chuyển lên máy chủ gần kho NASA và tính theo cả mảng ảnh. App và hợp đồng dữ liệu không đổi. Chi tiết, số đo và ước lượng: `docs/kien-truc.md` mục 7 | Vừa (bước 1–2 khoảng 1 ngày code); cao (máy chủ) | Sau thi. Bản nộp giữ cách lấy theo từng thửa, đủ cho thửa mẫu Trà Cú và vài người thử |

### 15.4. Lợi ích kinh tế và kết nối

| # | Nâng cấp | Lợi ích | Khi nào |
|---|---|---|---|
| K1 | **Nhật ký canh tác tự động.** Mỗi việc đã làm (và đã được vệ tinh kiểm) thành một dòng nhật ký, xuất ra được khi cần chứng nhận hay truy xuất nguồn gốc (ví dụ VietGAP). | Nông hộ có hồ sơ mà không phải ghi chép | Sau thi |
| K2 | **Giá nông sản.** Lấy giá thu mua thật để tính thu nhập của 3 cách làm. | Xếp hạng cách làm sát túi tiền hơn | Sau thi |
| K3 | **Nối với khuyến nông.** Nút "Gửi tình hình ruộng cho cán bộ" kèm tóm tắt chỉ số và cảnh báo bệnh đang có. Về sau có trang tổng hợp cả xã cho cán bộ. | Có người thật kiểm chứng (đề Field Shift có yêu cầu). Lưu ý: trang cho cán bộ là đối tượng mới, khác chốt "chỉ nông hộ" ở mục 1. | Dài hạn |
| K4 | **Bảo hiểm, tín dụng.** Dùng nhật ký và chỉ số vệ tinh làm bằng chứng thiệt hại. | Dễ được bồi thường, dễ vay vốn | Dài hạn |
