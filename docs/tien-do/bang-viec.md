# Bảng việc theo nhóm: FE, BE, Data, Demo

**Đây là nơi chính để xem tiến độ của cả nhóm.** Ai làm xong việc gì (code, thiết lập, nội dung, bài nộp) thì đánh dấu ở đây ngay, trong cùng commit hoặc PR với phần việc đó. Chỉ đánh dấu khi đã làm thật và đã chạy test (nếu có test).

Xong việc nào thì đổi `- [ ]` thành `- [ ]`. GitHub và VS Code (chế độ xem trước) hiện thành ô đã đánh dấu. Việc đang làm thì thêm *(đang làm, tên người)* ở cuối dòng.

Chi tiết từng việc (đã làm gì, bước tiếp theo, ai giữ) nằm trong [viec/](viec/), theo mã việc trong ngoặc. Thứ tự làm và việc nào chờ việc nào: [lo-trinh.md](lo-trinh.md). Phạm vi bản nộp: mục 14 của [tài liệu ý tưởng](../01-y-tuong/he-thong-hoa-y-tuong.md).

| Nhóm | Gồm | Thư mục |
|---|---|---|
| **FE** | Màn hình app, widget, giao diện thông báo | `app/lib/ui/`, widget Kotlin trong `app/android/` |
| **BE** | Logic trong app, chạy nền, thông báo, FCM, AI, Firebase | `app/lib/` (trừ `ui/`), `ai/` |
| **Data** | Lấy dữ liệu NASA, tính chỉ số, xuất file, kho tri thức | `pipeline/`, `knowledge/`, `contracts/` |
| **Demo** | Gói 365 ngày, thanh tua, bản web, video, bài nộp | `pipeline/demo/`, `app/lib/demo/`, `app/web/`, `submission/` |

Bảng việc khởi động theo dõi tiến độ dự án. Các việc cần tài khoản (Firebase, FCM, model AI, Earthdata): xem [huong-dan-thiet-lap.md](../huong-dan-thiet-lap.md).

---

## Chốt trước (cả nhóm)

- [ ] Tỉnh và tọa độ thửa mẫu: Trà Cú, Trà Vinh cũ (nay thuộc Vĩnh Long), tâm 9.7245, 106.2250; giữ 3 thửa dự phòng (`docs-chot-4-chi-tiet-demo`)
- [ ] Năm demo: 9/2019 – 8/2020 
- [ ] Nơi đặt thanh tua 365 ngày
- [ ] Demo mở bằng bước cài đặt (cảnh mở đầu): bản đồ mở sẵn ở thửa mẫu Trà Cú (không hỏi vị trí máy), người trình bày tự chạm vẽ khung, vệ tinh đoán cây bằng gói demo ngày đầu, ưu tiên, quyền thông báo, widget, rồi mới chạy năm demo; lời hướng dẫn ghi số liệu demo luôn là của thửa mẫu; nút "Bỏ qua cài đặt (demo)" để tập dượt; thửa demo lưu trong bộ nhớ; chuẩn bị kịch bản kiểm thử; sửa lỗi bước đoán cây ghi mốc xanh lên của vụ trước; test 
- [ ] Model AI: Gemini, tạm dùng `gemini-2.5-flash` 
- [ ] Bản đồ nền: `flutter_map` + ảnh vệ tinh Esri World Imagery, ghi nguồn trên bản đồ; đọc lại điều khoản Esri trước khi phát hành thật 
- [ ] Công nghệ app: Flutter, Riverpod, sqflite, FCM tối thiểu, Firebase Hosting
- [ ] Đọc quy định Space Apps về việc làm trước hackathon (`submission-kiem-tra-quy-dinh`)

## Thiết lập tài khoản

Làm theo [huong-dan-thiet-lap.md](../huong-dan-thiet-lap.md), đúng số bước trong ngoặc.

- [ ] Tạo dự án Firebase gói Spark: `field-mate` (bước 1)
- [ ] Thêm thành viên nhóm vào dự án Firebase (bước 1)
- [ ] Firebase Hosting: đẩy thử được `latest.json` lên https://field-mate.web.app (bước 2)
- [ ] Nối Firebase vào app: `flutterfire configure` (bước 3)
- [ ] Khóa tài khoản dịch vụ Firebase để trong GitHub Secrets (bước 3)
- [ ] Tạo khóa Gemini API, ghi vào `app/.env` theo `app/.env.example` (bước 4)
- [ ] Earthdata Login và `~/.netrc` cho người làm Data (bước 5): chuẩn bị đăng nhập AppEEARS và tải file 
- [ ] Earthdata Login và `~/.netrc` trên gửi lại 8 yêu cầu AppEEARS (A1–A3 có thêm lớp EVI, A4a–c, B, C), task_id ghi ở `docs/huong-dan-lay-du-lieu-earthdata.md` mục 4 
- [ ] Tài khoản dữ liệu: chấp nhận điều khoản ASF cho radar OPERA 
- [ ] Tài khoản dữ liệu: cấp quyền ứng dụng "NASA GESDISC DATA ARCHIVE" (IMERG báo 403) 

## FE: giao diện

- [ ] Khởi tạo khung app Flutter chạy trên nền tảng Android (`app-dung-khung`)
- [ ] Tài liệu phong cách giao diện theo ảnh mẫu: [phong-cach-giao-dien.md](../03-thiet-ke/phong-cach-giao-dien.md) 
- [ ] Nút giữa thanh điều hướng: mở 3 cách làm, mờ đi khi chưa tới mốc 
- [ ] Chuẩn bị ảnh nền: 2 ảnh dọc, cắt và nén WebP (`assets/images/`)
- [ ] Ghi nguồn và giấy phép 2 ảnh nền vào `app/assets/images/NGUON.md`: Pexels, giấy phép Pexels 
- [ ] Thêm đường dẫn trang Pexels của riêng từng ảnh nền vào `NGUON.md` (nên có, để người khác kiểm lại được)
- [ ] Theme dùng chung: màu, chữ Be Vietnam Pro, kính mờ (`app/lib/ui/theme/`, `app/lib/ui/widgets/`)
- [ ] Thanh điều hướng nổi 4 tab
- [ ] Tab Hôm nay theo phong cách mẫu: tiến độ vụ, thời tiết mấy ngày tới, hàng 3 số, mốc quyết định, việc, bệnh, vệ tinh vừa kiểm 
- [ ] Tab Sơ đồ vụ: các bước của vụ, việc theo đợt, nhánh vụ tới ở mốc quyết định (`app-ui-so-do-vu`)
- [ ] Tab Tình trạng cây: ô số, biểu đồ độ xanh và mưa so với mọi năm, bệnh, việc trong vụ (`app-ui-tinh-trang-cay`)
- [ ] Gọn giao diện theo mẫu: thẻ ít chữ, ghi chú vào nút ⓘ, mục trống thì ẩn, cỡ chữ gần mẫu và tùy chọn Chữ to; đồ thị theo tuần kiểu bản demo HTML 
- [ ] Sửa lại phần gọn: bỏ nút ⓘ và "Vì sao?", chạm vào thẻ hay dòng thì mở ra tại chỗ; mục không có gì vẫn hiện và ghi "không có" hay "Chưa có số"; Sổ đất có lại "Từng dòng", dòng chưa có số gộp lại và chạm để mở; chuẩn bị luồng kiểm thử 
- [ ] Tab Sổ đất: bản đồ thửa, trạng thái đất 3 mức, các dòng sổ đất; dòng chưa có số ghi "Chưa có số" (`app-ui-so-dat`)
- [ ] Xây dựng màn hình 3 cách làm và màn hình chờ AI; kết nối Gemini API (`app-ui-3-cach-lam`)
- [ ] Thẻ việc, thẻ bệnh, thẻ giải thích chữ khó (`app-ui-the-benh-khai-niem`)
- [ ] Ảnh bệnh: 23 ảnh của 9 bệnh đang xét, cắt vuông 720 px, WebP, đặt ở `app/assets/knowledge/benh-<mã>-<số>.webp` (số 1 là ảnh chính); ghi vào `knowledge/benh.json` (`image`, `images`) và 3 bệnh đang có trong kho của app; chuẩn bị hiển thị trên Android 
- [ ] Nguồn và giấy phép từng ảnh bệnh (`app/assets/knowledge/NGUON-ANH-BENH.md`): ảnh lấy trên mạng, nhiều ảnh có logo công ty; ảnh không rõ giấy phép phải thay trước khi nộp (`knowledge-kho-benh-lua`)
- [ ] Xây dựng luồng cài đặt: chọn ruộng bằng khung chữ nhật trên bản đồ, xác nhận cây, chọn ưu tiên, xin quyền (`app-ui-cai-dat`)
- [ ] Sửa ruộng và ưu tiên sau khi đã cài đặt: chạm chip tên thửa mở cài đặt nhỏ 
- [ ] Ô tìm địa chỉ ở bước chọn ruộng: Photon, dự phòng Nominatim, chỉ tìm khi bấm, ghi nguồn OpenStreetMap; chuẩn bị luồng kiểm thử 
- [ ] Ruộng không vuông: nút "Sửa từng góc" (kéo riêng từng góc, thêm góc bằng dấu +, giữ lâu để bỏ góc); chuẩn bị luồng kiểm thử 
- [ ] Hợp đồng thửa 0.1.1 (`contracts/field.example.json`): ranh thửa (`boundary.corners`), tâm (`centroid`), diện tích (`area_ha`), dữ liệu nông hộ báo (`farmer_reported: {crop_confirmed, reported_crop, sow_date, priority}`); app dựng file thửa và đồng bộ Firestore (`app-ui-cai-dat`)
- [ ] Chốt cách gửi file thửa: Cloud Firestore gói Spark, đăng nhập ẩn danh 
- [ ] App ghi file thửa lên Firestore khi xong cài đặt hay sửa thửa (không gửi khi chỉ đổi chữ to, giờ bản tin); luật `firestore.rules` 
- [ ] Tạo Firestore (bản Standard) và đẩy luật `firestore.rules` lên dự án `field-mate` 
- [ ] Bật Đăng nhập ẩn danh và thử trên máy: chọn lại ruộng thì có tài liệu trong bộ `fields` 
- [ ] Xây dựng widget màn hình chính bằng Jetpack Glance (tự thích ứng cỡ 4×2 và 2×2) (`app-widget`)
- [ ] Bấm thử nút phương án trên widget trên máy (nút chạy nền, lưu lựa chọn không mở app). Cần một ngày có việc mà chưa tới mốc quyết định, ví dụ gói demo (`app-widget`)
- [ ] Thiết kế giao diện thông báo đẩy: phân cấp mức độ ưu tiên, biểu tượng trực quan (`app-thong-bao`)
- [ ] Xem biểu tượng thông báo mới trên máy: nếu app đã gửi thông báo trong ngày thì không gửi lại (`app-thong-bao`)
- [ ] Thông báo hướng A : chữ mức ở tiêu đề, ảnh nhỏ bên phải (biểu tượng việc, ảnh bệnh, 3 nhánh), dòng phụ vụ và ngày, bản tin kéo xuống chia dòng có dòng trời 3 ngày tới, tin bệnh có ảnh lớn, thanh tiến độ, màu theo mức; có test (`app-thong-bao`)
- [ ] Widget kiểu ảnh ruộng : nền ảnh phủ lớp tối, 3 cỡ (2×2 vòng tiến độ, 4×2, 4×3 có thời tiết, ảnh bệnh, 3 nút nhãn ngắn); Kotlin biên dịch đạt, có test khóa dữ liệu (`app-widget`)
- [ ] Xem thông báo hướng A và widget kiểu ảnh ruộng trên máy ảo: ảnh nhỏ, bản tin kéo xuống, ảnh bệnh, 3 cỡ widget (kéo cao thành 4×3)
- [ ] Chạm thông báo hoặc widget thì mở đúng màn hình (`viec:<mã>`, `benh:<mã>`, `moc`, `tien_do`), cả khi app đang chạy lẫn đang tắt; widget chuẩn bị luồng kiểm thử (dòng việc → 3 cách làm, thanh tiến độ → Sơ đồ vụ), thông báo đã có test (`app-widget`)
- [ ] Thiết kế tên app FieldMate và bộ biểu tượng thích ứng (adaptive icon) 
- [ ] Biểu tượng cho iOS (bản nộp chỉ Android, làm sau)
- [ ] N2 chữ to: tùy chọn Chữ to trong cài đặt, phóng 1,25 lần cả app 
- [ ] N2 biểu tượng hình cho từng loại việc: trường `icon` của mẫu việc trong kho tri thức, hiện trên thẻ việc và màn hình thẻ việc (`app-doc-to-chu-to`; N1 đọc to đã bỏ)
- [ ] Thẻ "Đang theo dõi" bệnh ở tab Hôm nay: chạm thì sổ ra từng bệnh, chạm bệnh thì mở thẻ bệnh 
- [ ] Sổ đất đồng bộ theo hợp đồng `daily-indices` 0.1.1: hiển thị `fallow_days_annual`, `cash_crop_count_5y`, `consecutive_rice_seasons`, `soil_texture` và dải 15 vụ (`season_history` gồm `crop_group`, `straw_burned`, `confidence`) 
- [ ] Soát FE, đã hoàn thiện: chip "Chưa cập nhật được" ở đầu tab khi số cũ hơn 2 ngày; 3 cách làm nhận ra cách đã chọn theo cây và ngày gieo (không theo chữ A/B/C) và không gọi AI lại khi mở lại trong cùng lần mở app; việc mức theo dõi không vào thông báo; gỡ dấu chữ khó khỏi thông báo và widget; ô nhiệt tích lũy có đơn vị 
- [ ] Bấm "Không phải" ở bước xác nhận cây thì chọn cây khác (đậu xanh, bắp, cây khác), ghi "nông hộ báo", hiện trong cài đặt nhỏ; chỉ giao diện, bản nộp vẫn tính cho lúa 
- [ ] Vệ tinh không rõ ngày gieo thì hỏi "Gieo khoảng tuần nào?" bằng 4 nút, bỏ qua được; lưu ngày giữa khoảng, nhãn "nông hộ báo" 
- [ ] Chấm độ tin cậy cạnh mọi ô số (Hôm nay, Tình trạng cây, Sổ đất): xanh lá chắc, vàng vừa, đỏ chưa chắc; chạm thì hiện lý do; có dòng chú thích màu 
- [ ] Lúc tải lần đầu: thẻ kính có vệt sáng chạy ngang thay cho vòng xoay 
- [ ] Xem trên máy ảo các phần làm theo thiết kế (chấm độ tin cậy, chọn cây khác, hỏi tuần gieo, thẻ tải): test đã đạt, chưa xem tận mắt vì máy ảo đã tắt

## BE: logic trong app và máy chủ

- [ ] Đồng hồ dùng chung và hàm cập nhật chung (`app-dong-ho-dung-chung`)
- [ ] Đọc file chỉ số theo hợp đồng, luật không nhìn trước
- [ ] Kho tri thức dạng JSON: luật, ngưỡng, phương án, bảng chuyển đổi
- [ ] Luật sinh việc, mỗi việc 1–3 phương án
- [ ] Lưu phương án đã chọn trong máy (`app-phan-hoi-tu-kiem`)
- [ ] Tự kiểm bằng vệ tinh theo bảng mục 8.3, phần logic (`app-phan-hoi-tu-kiem`)
- [ ] Nối kết quả tự kiểm vào kết quả của ngày để thẻ việc hiện được
- [ ] Mốc quyết định, bảng chuyển đổi, khóa nhánh (`app-moc-quyet-dinh`)
- [ ] Lưu cách làm nông hộ chọn ở mốc quyết định
- [ ] Bộ kiểm 6 luật cho kết quả AI (`app-goi-ai`)
- [ ] Vòng soạn lại tối đa 2 lần, kết quả lưu sẵn, mẫu câu dự phòng (`app-goi-ai`)
- [ ] Viết `GeminiAiClient`: gọi Gemini, khóa đọc từ `app/.env`, lỗi thì dùng dự phòng; đã test với máy chủ giả (`app-goi-ai`)
- [ ] Chạy thử Gemini 2.5 Flash với khóa thật: đạt 6 luật (`app-goi-ai`)
- [ ] Prompt bản đầu và ca kiểm thử AI trong `ai/`, chưa chạy với model thật (`ai-prompt-eval`)
- [ ] Tải file chỉ số từ Firebase Hosting, lưu trong máy (`app-room-tai-du-lieu`)
- [ ] Chạy nền mỗi ngày: tải bản mới rồi gọi hàm cập nhật chung (`app-room-tai-du-lieu`)
- [ ] Mở app thì tải bản mới từ Hosting, tải xong màn hình tự tính lại; kết nối dữ liệu viễn thám trên máy ảo (`app-room-tai-du-lieu`)
- [ ] Gửi thông báo thật: bản tin sáng hẹn giờ, khẩn, mốc quyết định, ghim; nút chọn phương án trong thông báo (`app-thong-bao`)
- [ ] Thông báo nhắc lại việc chưa làm, một lần mỗi đợt (`app-thong-bao`)
- [ ] Thử bấm nút chọn phương án trong thông báo trên máy (`app-thong-bao`)
- [ ] Nối dữ liệu sang widget; chạm vào widget mở app, kèm tên màn hình cần mở (`app-widget`)
- [ ] Nhận tin FCM, phần code: đăng ký topic `field-<field_id>`, tin `data_updated` gọi hàm cập nhật chung khi app mở hoặc tắt; đã thấy đăng ký thành công trên máy ảo (`app-nhan-fcm`)
- [ ] Gửi tin thử từ Firebase Console tới topic `field-thua-mau`, app đang mở nhận tin và tải bản mới (`app-nhan-fcm`)
- [ ] Gửi tin thử lúc app ở nền hoặc đã tắt (`app-nhan-fcm`)

- [ ] Nông hộ chọn giờ bản tin sáng: một dòng trong cài đặt nhỏ, chạm thì mở đồng hồ chọn giờ (mặc định 5:30 từ kho tri thức); đổi giờ thì hẹn lại bản tin, gỡ lịch chạy nền cũ và đặt lịch mới 
- [ ] Chạy nền lần đầu 1 tiếng trước giờ bản tin rồi mỗi 12 giờ, để tải số mới trước bản tin khi tin FCM không tới; cuối bản tin ghi "Số liệu tính đến…" 
- [ ] Kiểm thử hiển thị thông báo bản tin sáng và tiến trình chạy nền trên Android (xem log `[nền]`) 
- [ ] Số điện thoại khuyến nông của xã cho nút "Gọi khuyến nông" (đang ghi "chưa có số của xã"), lấy từ nguồn địa phương 

## Data: dữ liệu, chỉ số, kho tri thức

- [ ] Hợp đồng dữ liệu: file chỉ số, thửa, 3 cách làm; đường dẫn trên Hosting (`contracts-file-mau`, chờ duyệt)
- [ ] Khung pipeline Python (`pipeline-dung-khung`)
- [ ] Xây dựng module lấy dữ liệu NASA POWER cho một tọa độ (`pipeline-power-thua-mau`)
- [ ] POWER ở thửa Trà Cú, đo độ trễ thật: 3 ngày (`pipeline-power-thua-mau`)
- [ ] Sửa 2 lỗi review PR #2: mưa 10 ngày tính tới ngày cuối có số; cache POWER theo năm 
- [ ] Bộ đọc mưa IMERG và ẩm đất SMAP, có test (`pipeline-ingest-thoi-tiet`)
- [ ] Tải chuỗi IMERG 1998 – 8/2020: đủ 8.279 ngày (`pipeline-ingest-thoi-tiet`)
- [ ] Nối IMERG vào chỉ số mưa (`pipeline-ingest-thoi-tiet`). Đã thôi dùng theo thiết kế: mọi chỉ số mưa chỉ lấy từ NASA POWER để chế độ demo và chế độ vận hành tính cùng một cách (IMERG Final trễ vài tháng). Bộ đọc IMERG vẫn giữ
- [ ] Đối chiếu mưa POWER với trạm đo Trà Vinh: ở ô Trà Cú POWER cho cao hơn IMERG nhiều (10 ngày tới 20/6/2020: 462 so với 88 mm; năm 2020: 2.558 mm) (`pipeline-chi-so-thoi-tiet`)
- [ ] Dị thường ẩm đất SMAP trong file chỉ số, `--smap-dir` (`pipeline-ingest-thoi-tiet`)
- [ ] Bộ đọc HLS, MOD13Q1, MOD16A2GF, ECOSTRESS qua AppEEARS, lọc mây, có test (`pipeline-ingest-appeears`)
- [ ] Tải đủ 8 task AppEEARS, số file khớp máy chủ (`pipeline-ingest-appeears`)
- [ ] Tải thử OPERA RTC-S1 12/2019: 5 lượt, VH khoảng 7 MB mỗi file (`pipeline-radar`)
- [ ] Tải cả chuỗi OPERA 2016 – 8/2020: 243 lượt, bản cắt 2,5 MB; đặt ngưỡng VH (`pipeline-radar`)
- [ ] Chỉ số thời tiết: nhiệt tích lũy, thiếu hụt nước, mưa và ngày nóng so với mọi năm (`pipeline-chi-so-thoi-tiet`)
- [ ] Giai đoạn theo nhiệt tích lũy và lệch tiến độ so với mọi năm, có test (`pipeline-chi-so-thoi-tiet`)
- [ ] Ngày vào mùa mưa so với mọi năm và xác suất mưa vào mùa trong 15 ngày tới, so với 10 năm mưa POWER (thay cho khí hậu nền IMERG) (`pipeline-chi-so-thoi-tiet`)
- [ ] Rủi ro mặn: chờ dự báo mặn SIWRR (`knowledge-nguon-dia-phuong`) (`pipeline-chi-so-thoi-tiet`)
- [ ] Nông học hoặc Đài KTTV cho ngưỡng ngày vào mùa mưa có nguồn (đang dùng 5 ngày đạt 40 mm, [chưa xác minh]) (`pipeline-chi-so-thoi-tiet`)
- [ ] Mốc vụ vệ tinh (`season_events`) và ngày gieo từ vệ tinh trong file chỉ số (`pipeline-chi-so-ve-tinh`)
- [ ] Nước trên ruộng, mốc cho nước / rút nước, tần suất ngập (cách đếm tạm) (`pipeline-chi-so-ve-tinh`)
- [ ] Nông học kiểm cách đếm tần suất ngập ("ngập ngoài ý muốn") và ngưỡng lúa giao tán (`pipeline-chi-so-ve-tinh`)
- [ ] Pipeline đọc file thửa từ Firestore: `pipeline/ingest/firestore_fields.py` gọi API REST bằng khóa tài khoản dịch vụ, ghi mỗi thửa một file, mã thửa là mã máy (uid); 5 test với dữ liệu giả 
- [ ] Chạy thật bộ đọc Firestore với khóa tài khoản dịch vụ (cần cài `google-auth` trong `.venv`: `pip install -r requirements.txt`)
- [ ] App dùng mã thửa riêng cho mỗi máy (uid đăng nhập ẩn danh) thay cho `thua-mau` chung: mã lưu trong hồ sơ thửa sau lần gửi thửa đầu tiên, tải `fields/<uid>/latest.json`, đăng ký topic `field-<uid>`; demo giữ `thua-mau`; `--dart-define=FIELD_ID=` để xem một thửa cố định; thửa mới chưa có số thì ghi "đang đọc ảnh vệ tinh, lần đầu khoảng 1–2 giờ"; test 
- [ ] Pipeline chạy thêm mỗi giờ cho thửa mới (`run_daily.py --only-new --report`, `export.fcm --only`), workflow có lịch `15 * * * *`, không có thửa mới thì không đẩy Hosting, không gửi tin; test 
- [ ] Ảnh vệ tinh theo từng thửa khi chạy hằng ngày: `ingest/field_sat.py` đọc thẳng mẩu ảnh HLS VI (NDVI, NDMI, NDWI, EVI, Fmask) và radar OPERA (VH, VV, mask) quanh thửa trên kho NASA, ghi tên file kiểu AppEEARS để `run_day` đọc bằng đường cũ; lần đầu 3 năm, sau đó chỉ lượt mới; `run_daily.py --satellite`, thửa chưa có ngày gieo thì lấy từ vệ tinh; 11 test 
- [ ] Chạy thật `run_daily.py --satellite` cho thửa Trà Cú theo thiết kế: 3 năm ảnh (HLS 148 lượt có ảnh, radar 222 lượt), sổ đất ra 8 vụ lúa liền từ 1/2024, gặt khoảng 22/10/2026, ruộng đang nghỉ; lần đầu khoảng 25 phút, các ngày sau khoảng 3 phút. Sửa kèm: lượt OPERA cũ chỉ có đường dẫn datapool (403) đổi sang kho cumulus; dự báo Open-Meteo dùng chứng chỉ certifi như POWER 
- [ ] Dữ liệu thật còn lại theo từng thửa trong `field_sat`: ECOSTRESS ESI (đọc từng mẩu như HLS, từ 9/7/2018), SMAP (yêu cầu điểm AppEEARS cho tâm thửa, 10 năm, lần sau lấy kết quả rồi chỉ gửi phần mới), NASADEM (một ô 1°, tải một lần); HLS và radar lần đầu lùi 5 năm + 120 ngày (số vụ màu 5 năm, đất nghỉ 3 năm trọn); một nguồn lỗi không làm dừng nguồn khác; 16 test 
- [ ] Chạy thật cho Trà Cú với mốc 5 năm: thêm `cash_crop_seasons_5y` = 2, `flood_frequency` 1/5 mùa lũ, `fallow_days_per_year` 55 ngày (3 năm), 7 vụ lúa liền từ 11/2021; ECOSTRESS 75 lượt, NASADEM thấp hơn xung quanh 2,0 m 
- [ ] Lấy kết quả SMAP của thửa Trà Cú khi AppEEARS xử lý xong (qua AppEEARS), xem `soil_moisture_anomaly` có số
- [ ] Nông học hoặc Bài nộp kiểm 2 vụ cây màu trong 5 năm ở thửa Trà Cú (có thể là vụ lúa bị mây, xếp nhầm)
- [ ] Thêm bí mật `EARTHDATA_USER`, `EARTHDATA_PASSWORD` vào GitHub Secrets cho workflow hằng ngày
- [ ] Ghi hướng mở rộng khi nhiều người dùng (dữ liệu dùng chung theo vùng): `docs/kien-truc.md` mục 7, tài liệu ý tưởng mục 15.3 (M4); bản nộp giữ cách lấy theo từng thửa 
- [ ] Bài nộp nêu hướng mở rộng ở `docs/kien-truc.md` mục 7 (phần lộ trình) (`submission-trang-mo-ta`)
- [ ] Chạy thật phần radar của `field_sat`: tài khoản dữ liệu đã chấp nhận điều khoản ASF; Trà Cú 3/11/2026 VH −19,1 dB, VV −11,0 dB, tự chọn dải quét T018-037534-IW1 
- [ ] Sửa lỗi "quá ngày vụ" (màn hình hiện "ngày 127/95"): ngày gieo lấy lần cuối thấy ngập khi lần đầu thấy nước quá sớm; đóng vụ quá hạn khi mây che, mốc gặt ước tính độ tin cậy thấp; gói demo không còn ngày nào quá 95 + 15 (`pipeline-chi-so-ve-tinh`)
- [ ] App hiện "quá ngày gặt dự kiến N ngày" ở thẻ tiến độ; sửa luôn lỗi số ngày 3 chữ số làm ẩn dòng "còn khoảng N ngày nữa là gặt" 
- [ ] Nguy cơ từng bệnh lúa (`pipeline-nguy-co-benh`): `pipeline/indices/disease.py` tính theo `risk_rule` của `knowledge/benh.json`, ghi khóa `disease_risk` trong file chỉ số hằng ngày; 13 test
- [ ] Gói demo Trà Cú 2019–2020 có `disease_risk` (cả `app/assets/demo` và bản web): đốm nâu chuẩn bị 20 ngày, đạo ôn, bạc lá, vàng lùn, thối bẹ theo dõi; năm này không có ngày khẩn 
- [ ] Bản tin sâu bệnh để nâng mức và độ tin cậy : 31 bản tin tuần của Cục BVTV (1–9/2020, ppd.gov.vn) lọc bệnh lúa có ghi Trà Vinh, ở `knowledge/local-sources/bvtv-cuc-2020-tra-vinh.json`; pipeline đọc ở `ingest/bulletin.py`. Chỉ có cấp tỉnh, chưa có cấp huyện
- [ ] Bản tin BVTV 9–12/2019 (vụ Thu Đông 2019) đã bị gỡ khỏi ppd.gov.vn; bản số 2, 3, 4, 29, 34 năm 2020 chưa tìm được link. Có thì thêm vào file bản tin
- [ ] Bản tin BVTV cho chạy thật hằng ngày: chưa có nguồn máy đọc được, hiện chỉ có file tay cho năm demo
- [ ] Dự báo thời tiết mấy ngày tới cho nguy cơ bệnh : khối `forecast` theo bản phát hành ngày D (`ingest/forecast.py`); chạy thật lấy Open-Meteo, gói demo dùng kho mô phỏng `pipeline/demo/du-bao/tra-cu-2019-2020.json` (quan trắc cộng sai số, ghi ở `forecast_substitutes` của manifest)
- [ ] Bài nộp ghi rõ: dự báo trong demo là quan trắc NASA POWER cộng sai số (mục 11.1); bản tin BVTV là bản tin tuần của Cục BVTV cấp tỉnh
- [ ] Tên vụ `season.season_name` (Lúa Đông Xuân, Hè Thu, Thu Đông) theo tháng gieo; Sơ đồ vụ ghi "dễ nhiễm" ở các giai đoạn sắp tới theo vụ hay gặp (báo đầu vụ)
- [ ] Tăng độ tin cậy khi độ xanh thửa hoặc các thửa cùng xã sụt bất thường (mục 9.4): bỏ qua lần này, chưa có chỉ số độ xanh so với mọi năm theo ngày
- [ ] Nông học thay khung tháng gieo → vụ (`SEASON_BY_SOW_MONTH` trong `pipeline/indices/disease.py`) bằng lịch thời vụ Trà Vinh 2019–2020 có nguồn; hiện đã ghi nguồn lịch Trà Vinh các năm 2023–2025, vẫn [chưa xác minh] cho năm demo
- [ ] Bảng băm luật `pipeline/config/action_hash_table.json` bản 1.0.2: thêm 12 luật lúa (4 việc còn thiếu 1.4, 2.1, 2.3, 2.4; mưa bão lúc trổ; giữ ẩm lúc ngậm sữa; 6 bệnh theo `knowledge/benh.json`), thêm nhánh cho chuẩn bị đất, rơm rạ, rút nước trước gặt, phơi lúa; có test `pipeline/tests/test_action_hash_table.py` 
- [ ] Viết `suggest_actions(daily_indices)` đọc bảng băm; xuất `rain_24h`, `t2m`, `t2m_min`, `ws2m` từ POWER; quyết định nguồn cho các ô ngoài/thực địa mới (`days_to_sow`, `seed_germination_pct`, `field_water_depth_cm`...) 
- [ ] Radar Sentinel-1 cho mùa mưa: VH dùng cho mốc vụ, ngày gieo, nước trên ruộng, đóng vụ quá hạn khi mây che; còn mã lớp mask chưa tra tài liệu (`pipeline-radar`)
- [ ] Sổ đất phần đếm vụ: số vụ lúa liền nhau, ngày ruộng nghỉ, vụ cây màu, trạng thái 3 mức; có test (`pipeline-so-dat`)
- [ ] Tính toán lịch sử canh tác cho sổ đất: áp dụng luật Xiao và radar VH (`pipeline-so-dat`)
- [ ] Sổ đất: Nông học kiểm ngưỡng trạng thái 3 mức; đốt rơm, nền đất (`pipeline-so-dat`)
- [ ] Luật thửa nhỏ và ruộng xung quanh còn ngập, phần code và test (`pipeline-ruong-xung-quanh`)
- [ ] Ruộng xung quanh ra số thật trong năm demo, sửa ngưỡng ngập (`pipeline-ruong-xung-quanh`)
- [ ] Gộp HLS L30 (Landsat) vào chồng ảnh ruộng xung quanh (`pipeline-ruong-xung-quanh`)
- [ ] Stress nước cây màu từ ECOSTRESS, phần code và test; năm demo để trống vì ruộng trồng lúa (`pipeline-ecostress`)
- [ ] Ký ức stress của cụm ruộng cây màu (ECOSTRESS): chờ có ruộng màu quanh thửa và thêm ảnh (`pipeline-ecostress`)
- [ ] Xuất file chỉ số theo hợp đồng, bản đầu (`pipeline-export`)
- [ ] Script chạy hằng ngày cho mọi thửa `pipeline/run_daily.py` (đọc Firestore, tính file hôm nay giờ Việt Nam, ghi vào `pipeline/out` cho Hosting) và GitHub Actions `.github/workflows/pipeline-hang-ngay.yml` (3 giờ sáng giờ Việt Nam: tính, đẩy Hosting, rồi mới gửi FCM); có test (`pipeline-chay-hang-ngay`)
- [ ] Chạy thử GitHub Actions lần đầu (cần bí mật `FIREBASE_SERVICE_ACCOUNT` trong repo, xem dòng GitHub Secrets ở trên) và Dev1 chốt chỗ chạy pipeline (`docs/kien-truc.md` mục 6) (`pipeline-chay-hang-ngay`)
- [ ] Gửi tin FCM `data_updated` theo hợp đồng: `pipeline/export/fcm.py`, chạy sau khi đẩy Hosting; có test với dữ liệu giả, chưa gửi thật (`pipeline-gui-fcm`)
- [ ] Kho cây và bảng chuyển đổi có nguồn (`knowledge-kho-cay`; app và pipeline đang dùng bản mẫu)
- [ ] Kho việc có 4 việc chạy được (mục 14: 3–5): cho nước, rút nước phơi ruộng (ngày 30–40), tháo cạn nước trước gặt (7–15 ngày trước), chờ mưa rồi mới sạ (ruộng đang nghỉ); "trữ nước ngọt" ghi `pending_data` chờ dự báo mặn. Mẫu việc thêm lọc theo ngày trong vụ, số ngày tới gặt, ruộng đang nghỉ; năm demo không ngày nào hai việc trái nhau; có test (`knowledge-kho-viec`)
- [ ] Nông học xác nhận ngưỡng và lời của 3 việc mới (ngày phơi ruộng, ngày tháo nước, ngưỡng 50% khả năng mưa) (`knowledge-kho-viec`)
- [ ] Demo tự dừng ở ngày có sự kiện: chọn cách dừng tối ưu cho video thuyết trình (ví dụ chỉ dừng ở mốc quyết định, việc khẩn và lần đầu mỗi việc trong vụ)
- [ ] App đọc thẳng bảng luật hành động của Nguyên (`pipeline/config/action_hash_table.json`, chép ở `app/assets/knowledge/action_rules.json`, test báo khi lệch): điều kiện lồng AND/OR, nhiều nhánh có mức riêng, chặn, bỏ qua, nâng mức, phương án có điều kiện hiện; đọc các mã `disease_risk.<bệnh>`, `days_in_condition.<bệnh>`, `bulletin_active.<bệnh>`, `days_to_expected_harvest`, `season_name`; giai đoạn `truoc_vu`/`sau_gat` là ruộng nghỉ; thiếu số thì không bật; chưa có mặn thì điều kiện "mặn dưới ngưỡng" coi là đạt, tin cậy thấp, ghi "chưa xét độ mặn". Không lấy luật đã có chỗ khác lo (việc trùng kho, bệnh, luân canh). Thẻ việc hiện "Cần làm", "Ra đồng xem". Năm demo: 8 việc mới bật (chuẩn bị đất, rút nước trước sạ, cỏ và ốc, bón thúc 1, 2, dặm tỉa, bón đón đòng, giữ ẩm); 11 test 
- [ ] Bảng luật 1.0.3: `catalog_task_id` của `rut_nuoc_chot_gat` → `thao_nuoc_truoc_gat`, `awd_rut_nuoc` → `rut_nuoc_phoi_ruong` (trùng việc trong kho), `quyet_dinh_luan_canh_dat` → `transitions` (đồng bộ bảng luật)
- [ ] Bảng luật: các luật cần số chưa có (`t2m`, `ph`, `rain_24h`, `snail_per_m2`, `bph_per_tiller`, `days_to_sow`, mặn…) chưa bật được; pipeline xuất thêm số đo được (nhiệt ngày `t2m`, mưa 24 giờ), số nông hộ phải đếm thì để chờ (luật cứng 3) 
- [ ] Kho bệnh lúa có ảnh: 9 bệnh trong kho của app (`knowledge-kho-benh-lua`)
- [ ] Chuyển bảng bệnh của Nông học sang `knowledge/benh.json`: 9 bệnh đủ tiêu chí tính từ thời tiết, lời cho nông hộ viết lại mộc mạc, bỏ phần nhắc thuốc; 7 mục không đưa vào có ghi lý do 
- [ ] File Excel mẫu bảng luân canh (1 bảng) đã gửi Nông học, không lưu trong repo; điều kiện chỉ dùng chỉ số app đọc được, điền sẵn 8 cặp cây app đang dùng và 1 dòng gợi ý "Lúa → Bỏ trống" 
- [ ] Nông học gửi bảng luân canh : chép nguyên 12 dòng vào `knowledge/luan-canh/bang-luan-canh-2026-11-13.json`; đưa 3 nhánh app có cây vào `transitions` (lúa → lúa nghỉ 20 ngày; lúa → đậu xanh, lúa → bắp nghỉ 15 ngày, khóa khi `flood_frequency` ≥ 0,15, lưu ý khi ruộng quanh ngập ≥ 20% / 30%), mỗi nhánh có "Nên đổi khi", lời gợi ý, "Được gì", nguồn 
- [ ] App dùng bảng luân canh: nhánh có `suggested` khi "Nên đổi khi" đúng; Sơ đồ vụ ghi "nên nghỉ lúa" / "nên đổi" và "được gì"; AI nhận `switch_hint`, `switch_gain` (prompt hai bản); mẫu câu dự phòng đưa "được gì" vào lợi ích; luật 4 chấp nhận số của bảng chỉ khi chép nguyên câu; file mẫu `contracts/` sửa cho khớp (tần suất ngập 0,1, ngày nghỉ 25/20/15); test 
- [ ] Thêm 4 cây làm lựa chọn vụ tới cho demo: dưa leo, khổ qua, đậu phộng, mè (lịch gieo, độ dài vụ có nguồn [chưa xác minh cho ĐBSCL]; nhánh lúa → cây đó theo bảng luân canh, dưa leo → lúa; mẫu câu dự phòng cho dưa leo, mè; màu cây); đổi điều đã chốt "kho 2–3 cây" theo yêu cầu, tài liệu ý tưởng mục 1, 5.4, 14 
- [ ] Nông học kiểm lịch gieo, độ dài vụ của dưa leo, khổ qua, đậu phộng, mè cho Trà Vinh (đậu phộng chưa có nguồn tháng gieo cho ĐBSCL) 
- [ ] Bảng luân canh còn chờ: khóa và lưu ý theo mặn (`salinity_forecast`) chờ dự báo mặn SIWRR; cột "early_rain_prob" đang đọc bằng `rain_onset_15d_prob`, Nông học xác nhận; các cây chưa có trong kho (rau màu, tôm, cá, sen, dưa leo, khoai, cà) để sau thi; dòng dưa leo → bắp có lời gợi ý "khuyên sạ lúa" không khớp nhánh, Nông học xem lại 
- [x] Luân canh theo bảng của Luồng A (PR #16): số từng cây (nước FAO-56, đạm, ngưỡng mặn, lời, tiền đầu tư, điểm cắt vòng sâu bệnh) vào `profile` trong `app/assets/knowledge/catalog.json`; thêm dưa hấu Tết và nghỉ đất; khóa theo mặn kênh `salinity_canal`, ngập 0,5, ruộng quanh ngập > 70%; nghỉ 14 / 7 ngày; test (`ui/rotation-matrix-and-science-cards`)
- [x] 4 thanh ưu tiên 0–10 (mặn, nước, đất, lời; mặc định theo trọng số MCDA của Luồng A), xếp theo hạng, nút "Tự chỉnh theo ruộng" (luật trong `rotation_scoring.auto`, có lý do kèm số), bảng xếp hạng mọi cách làm (cách bị khóa ghi lý do, cách phải chờ lịch gieo); cài đặt và cài đặt nhanh chọn Tự chỉnh / Lời nhiều / Tốt cho đất; test
- [ ] Chờ Luồng B đưa `salinity_canal` vào file chỉ số (hiện trục mặn so ngưỡng đóng cống 1‰ của QĐ 829, các nhánh có khóa mặn hạ độ tin cậy); Nông học xác minh tiền lời, điểm cắt vòng sâu bệnh, cách gộp 6 tiêu chí thành 4 trục và mức cộng của luật tự chỉnh
- [ ] Nông học xác nhận các số tạm trong `unverified` của từng bệnh (ngưỡng ẩm, mưa, số ngày, vụ ĐBSCL), ghi nguồn cụ thể (tên bài, năm, đường dẫn), kiểm lại tác nhân khô vằn và cách viết tên nấm đạo ôn 
- [ ] Ghép `knowledge/benh.json` vào kho tri thức của app (thay 3 bệnh mẫu); test `app/test/disease_catalog_test.dart` báo khi hai bản lệch nhau 
- [ ] Nông học xem lại 2 câu "Nếu đã thấy bệnh" đã sửa để bỏ chữ "thuốc" (bạc lá, vàng lùn) 
- [ ] Thẻ giải thích khái niệm (`knowledge-khai-niem`)
- [ ] Nông học đọc duyệt câu trả lời thật của Gemini trong `ai/eval/that/` (`ai-prompt-eval`)
- [ ] Sửa prompt: dữ kiện gửi AI có `data_as_of` và `period` ("10 ngày qua, tính tới …"), lời dặn nói rõ mọi chỉ số là số đã đo, không viết "tới"; có test (`ai-prompt-eval`)
- [ ] Chạy lại Gemini thật với prompt mới và lưu câu trả lời vào `ai/eval/that/` để xem còn viết sai thời gian không (`ai-prompt-eval`)
- [ ] Pipeline xuất khối `forecast` (dự báo mưa, ẩm, nhiệt) để thẻ thời tiết ở tab Hôm nay có số thật: chạy thật lấy Open-Meteo, gói demo dùng kho mô phỏng (`pipeline-chay-hang-ngay`)
- [ ] Pipeline xuất chuỗi theo tuần (`weekly_series`): mưa và nhiệt tích lũy từ NASA POWER, kèm mọi năm 
- [ ] Thêm độ xanh vào chuỗi theo tuần khi có ảnh HLS: `ndvi`, `ndvi_normal` (trung bình ảnh trời quang trong tuần, cùng tuần 5 năm trước), `indices/soil_log.weekly_greenness`; test (`pipeline-chi-so-ve-tinh`)
- [ ] Pipeline xuất các dòng sổ đất còn thiếu theo khóa đã định trong hợp đồng 0.1.1: `fallow_days_per_year`, `cash_crop_seasons_5y`, `straw_burn_count`, `soil_texture`, `season_history` (`pipeline-so-dat`)
- [ ] Nguồn địa phương: dự báo mặn, bản tin BVTV, dự báo mưa (`knowledge-nguon-dia-phuong`)
- [ ] Đối chiếu tab Resources của đề (tài nguyên chính thức): 24 mục: 6 mục dự án đã dùng, 5 mục dùng được thêm cho ĐBSCL (SRTM, NLDAS/GLDAS, FAO GAEZ, ERA5, GEDI), 13 mục chỉ có ở Mỹ; ghi ở `docs/02-nghien-cuu/du-lieu-nasa-field-shift.md` mục 3 (`docs-doi-chieu-resources`)
- [ ] Xem lại tab Resources ngày 14/11 (ban tổ chức ghi có thể thêm tài nguyên trước hackathon)
- [ ] Độ cao tương đối từ NASADEM (mục SRTM của tab Resources) làm bằng chứng phụ khi nhận diện nhóm cây: `ingest/dem.py`, `crop_type.apply_elevation` (hợp nhóm cây thì nâng tối đa tới vừa, trái thì hạ một bậc, không đổi nhóm); có test (`pipeline-nhan-dien-cay`)
- [ ] Tải NASADEM_HGT v001 ô `n09e106` vào `pipeline/data/raw/tra-cu/nasadem/` (dữ liệu NASADEM); `relative_elevation` đọc được, tâm thửa thấp hơn xung quanh 1,5 m 
- [ ] Truyền độ cao tương đối vào nhận diện nhóm cây khi chạy thật: `run_day.py --dem`, `run_daily` truyền ô NASADEM của thửa 
- [ ] Cân nhắc FAO GAEZ làm nguồn cho bảng luân canh
- [ ] Chốt tính năng chính "Nhận diện nhóm cây từ vệ tinh": cài đặt, lịch sử cho sổ đất, ruộng xung quanh cùng cây để so tình trạng, kiểm lại cây đã chọn sau mốc quyết định (tài liệu ý tưởng mục 1 và 3.4)
- [ ] Nghiên cứu cách phối chỉ số để nhận diện nhóm cây, có nguồn: hai tầng (luật theo chu kỳ sinh trưởng, rồi Random Forest), ghi ở `docs/02-nghien-cuu/nhan-dien-nhom-cay.md` (`pipeline-nhan-dien-cay`)
- [ ] Tầng 1 `pipeline/indices/crop_type.py`: lúa, cây màu, mía, cây lâu năm, mặt nước, đất trống, chưa rõ; độ tin cậy theo số nguồn thấy ngập; ngưỡng có nguồn ở `rules.sample.json` mục `crop_type`; 15 test trên chuỗi giả (`pipeline-nhan-dien-cay`)
- [ ] Đọc thêm lớp EVI của HLS VI và kênh VV của OPERA RTC-S1 (`ingest/appeears.py`, `ingest/opera_rtc.py`), có test 
- [ ] Chạy kiểm thử tầng 1 trên dữ liệu thửa Trà Cú 11/2021–11/2026 (dữ liệu theo thửa của bản chạy thật): luật gốc 7/14 vụ là lúa vì mây; chỉnh cho mây (mây che quãng giữa ngập và xanh thì không loại; độ dài vụ là một khoảng; vụ dài bất thường vẫn là lúa tin cậy thấp), không đổi ngưỡng: 12/14 vụ là lúa, 2 vụ ngắn bất thường chưa rõ; 4 test mới; ghi ở `docs/02-nghien-cuu/nhan-dien-nhom-cay.md` 
- [ ] Chạy tầng 1 trên năm demo 2019–2020 (dữ liệu AppEEARS có EVI đã xong trên tài khoản dữ liệu, chưa tải) (`pipeline-nhan-dien-cay`)
- [ ] Gắn `crop_group`, `peer_same_crop_pct`, `peer_ndvi_gap` vào `run_day.run()` (bộ máy chung), `peer_ndvi_gap` truyền vào phần tính bệnh; chạy kiểm thử Trà Cú: lúa (vừa), 100% ruộng nhận ra quanh đây trồng lúa; test `run()` với ảnh giả 
- [ ] Dựng lại gói demo theo dữ liệu lịch sử để có `crop_group`, `peer_*` (cần dữ liệu thô; gói đổi thì test khóa gói báo; so ruộng xung quanh tính cho khoảng 800 điểm ảnh mỗi ngày nên gói 365 ngày sẽ chạy lâu, có thể cần đệm) (`pipeline-nhan-dien-cay`)
- [ ] Quyết tầng 2 Random Forest để sau thi, ghi vào lộ trình: tài liệu ý tưởng mục 15.2 (D6), `docs/02-nghien-cuu/nhan-dien-nhom-cay.md` mục 3 
- [ ] (Sau thi) Tầng 2 Random Forest và xử lý chuỗi (gộp 10 ngày, làm mượt) (`pipeline-nhan-dien-cay`)
- [ ] Bài nộp nêu tầng 2 trong phần lộ trình (D6), cùng hướng mở rộng ở `docs/kien-truc.md` mục 7 (`submission-trang-mo-ta`)
- [ ] Chấm điểm: so phần lúa với bản đồ lúa 30 m của ESSD 2026 (Nam và Đông Nam Á 1995–2024), Nông học xác nhận vài trăm điểm cây màu, vườn, ao; ghi tỉ lệ đúng (`pipeline-nhan-dien-cay`)
- [ ] So ruộng mình với ruộng xung quanh cùng nhóm cây, cùng đợt gieo: `pipeline/indices/peers.py` (`peer_same_crop_pct`, `peer_ndvi_gap`), 7 test (`pipeline-nhan-dien-cay`)
- [ ] Cảnh báo bệnh tăng độ tin cậy một bậc khi ruộng mình kém xanh hơn ruộng cùng cây quanh đây (mục 9.4), có test 
- [ ] App đoán cây lúc cài đặt từ `crop_group`: lúa thì hỏi xác nhận kèm lý do của vệ tinh; cây màu thì chọn thẳng đậu hay bắp; ao, vườn, mía, đất trống thì cho chọn lại ruộng (`app/lib/domain/crop_guess.dart`), có test 
- [ ] Ruộng xung quanh dùng thêm radar từng điểm ảnh (lưới radar lệch lưới HLS, cần nắn lưới) để bớt ruộng "chưa rõ" (Trà Cú: 298/789) (`pipeline-nhan-dien-cay`)
- [ ] App: thẻ "So với ruộng bên cạnh" ở tab Tình trạng cây (kém hơn, ngang, xanh hơn; % ruộng cùng cây), ngưỡng trong kho tri thức, có test (`pipeline-nhan-dien-cay`)
- [ ] App kiểm lại cây đã chọn ở mốc quyết định khi sang vụ mới: lúa cần thấy ngập; cây màu cần không ngập mà cây lên; quá ngày gieo 30 ngày chưa thấy gì thì báo (`app/lib/domain/plan_check.dart`, `DecisionStore.latest`), hiện ở mục "Vệ tinh vừa kiểm", có test (`pipeline-nhan-dien-cay`)

## Demo và bài nộp

- [ ] Prototype web bấm được (số minh họa): https://claude.ai/artifact/5kLJ4Eur7RdSTW8MGY51pc
- [ ] Gói demo 365 ngày theo luật không nhìn trước, bản chạy bằng dữ liệu giả, có test (`pipeline-goi-demo`)
- [ ] Gói demo 365 ngày bằng dữ liệu thật của năm demo: 366 ngày, đúng schema, ngày gieo từ vệ tinh (`pipeline-goi-demo`)
- [ ] Chốt chỗ đặt gói demo: commit ở `pipeline/demo/goi/tra-cu-2019-2020/`, có Firebase thì đẩy nguyên thư mục lên Hosting (`pipeline-goi-demo`)
- [ ] App chạy chế độ demo bằng gói 365 ngày, có test, chưa chạy thử trên máy (`app-che-do-demo`)
- [ ] Tích hợp gói dữ liệu demo Trà Cú 2019–2020 vào assets app (`app-che-do-demo`)
- [ ] Chạy thử chế độ demo trên máy ảo `Pixel_10` bằng main `2811789`: mở đúng ngày 1/9/2019, "Lúa · Chín, ngày 87/95", ngày gieo 6/6/2019 (`app-che-do-demo`)
- [ ] Logic thanh tua 365 ngày, có test (`app-thanh-tua`)
- [ ] Giao diện thanh tua (`app-ui-thanh-tua`): thanh demo ở đầu màn hình, tự chạy 366 ngày trong khoảng 20 giây, dừng 5 giây ở mốc chọn cách làm vụ tới, bệnh khẩn và việc mới rồi chạy tiếp; bấm dừng hay kéo để tua tay. Gói thật dừng 5 lần, cả demo khoảng 45 giây
- [ ] Thông báo theo ngày giả lập khi chạy demo: lớp thông báo nhận `simulatedDay` (chỉ demo), lịch tính theo ngày thanh tua, bản tin ngày đó hiện ngay; nút chọn phương án lưu qua chỗ lưu của app (demo: bộ nhớ, ngày demo), app tắt mà là bản demo thì không ghi SQLite; cập nhật đè không kêu lại nhờ `onlyAlertOnce`; test (`app-thong-bao-che-do-demo`)
- [ ] Kết quả AI lưu sẵn cho từng mốc của năm demo (`ai-ket-qua-du-phong`)
- [ ] App xuất dữ liệu widget và thông báo cho bản web, có test (`app-xuat-ban-chup-web`)
- ~~Bản web HTML dự phòng (`web-ban-du-phong`)~~: bỏ 14/11/2026, thay bằng bản Flutter Web ở mục dưới
- [ ] Soạn thảo kịch bản thuyết trình: 7 phân cảnh bám sát dữ liệu demo (`submission-sua-kich-ban`)
- [ ] Kịch bản: cảnh bệnh và cảnh 3 cách làm chờ kho bệnh và kết quả AI (`submission-sua-kich-ban`)
- [ ] Thử demo trên điện thoại thật (`submission-thu-may-that`)
- [ ] Quay và dựng video (`submission-quay-video`)
- [ ] Trang mô tả dự án (`submission-trang-mo-ta`)

## Đổi hướng 14/11/2026: bản web Flutter

Theo tài liệu ý tưởng mục 14. Mỗi dòng ghi nhánh chứa code.

- [x] Gỡ Firestore, Đăng nhập ẩn danh, FCM khỏi app; 362 test đạt; APK debug build được (`app/flutter-web`)
- [x] Bật Flutter Web: thư mục `app/web/`, tên và biểu tượng FieldMate; web luôn chạy gói demo Trà Cú (`app/flutter-web`)
- [x] `firebase.json`, `.firebaserc` (dự án `field-mate`) và GitHub Actions `web-deploy.yml`; CI chạy analyze, test, build web (`app/flutter-web`)
- [x] Kiểm Gemini gọi được thẳng từ `field-mate.web.app` (CORS đạt) (`app/flutter-web`)
- [x] Giao diện co giãn: cột đọc 720 px trên màn hình rộng, 3 cách làm xếp 3 cột; có test cỡ laptop; đã xem bằng Chrome (`app/responsive-ui`)
- [x] Gỡ bản web HTML dự phòng, giữ bản chụp 365 ngày làm dữ liệu khóa kết quả trong `app/test/fixtures/` (`web/remove-fallback`)
- [x] Chép tài liệu thiết kế, báo cáo nghiên cứu, hướng dẫn Earthdata, bảng luân canh, kịch bản thuyết trình; bỏ tên người và ngày cũ (`docs/strategy-pivot`)
- [ ] Tạo bí mật `FIREBASE_SERVICE_ACCOUNT` (quyền Firebase Hosting Admin, dự án `field-mate`) và `GEMINI_API_KEY` trên GitHub, rồi deploy lần đầu
- [ ] Giới hạn khóa Gemini trong Google Cloud: chỉ tên miền `field-mate.web.app`, chỉ Generative Language API, đặt hạn mức
- [x] Nút chuyển tiếng Anh / tiếng Việt cho Ban giám khảo: chữ giao diện (`app_en.arb`), câu của kho tri thức và bảng luật (`app/assets/knowledge/translations_en.json`, 612 câu), câu lý do trong file chỉ số dịch theo từng vế (110 mẫu); bố cục giữ nguyên; test báo câu chưa dịch và chữ tiếng Việt còn sót trên màn hình (`app/i18n-english`)
- [ ] Tiếng Anh cho chữ widget Android (`res/values/strings*.xml`) và thông báo đẩy trên Android
- [ ] Nhóm chốt: lựa chọn ở bản tin sáng có đổi số các ngày sau không; đổi cây lúc cài đặt có tính lại chỉ số không (tài liệu ý tưởng mục 14)
- [ ] Nông học: "Được gì" của nhánh lúa → lúa (lúa gieo sớm, lúa chịu mặn) đang ghi "Cắt đứt mầm bệnh rầy nâu…", không hợp với lúa nối lúa
- [x] Viết lại kịch bản video 30 giây theo hướng mới (Bài nộp): bản nháp `submission/video-demo/kich-ban-video-30s.md`
- [ ] Nhóm chốt 6 điểm ở mục 0 của kịch bản video 30 giây, rồi đối chiếu điểm 3 cách làm trên bản web ngày 16/12/2019
- [ ] Dựng video demo 30 giây theo kịch bản đã chốt (hình và âm thanh)

