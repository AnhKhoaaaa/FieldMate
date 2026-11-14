# CLAUDE.md

Ngữ cảnh cho Claude khi làm việc trong repo này. Trả lời và viết tài liệu bằng tiếng Việt, câu ngắn, từ phổ thông.

## Dự án

**FieldMate, trợ lý mùa vụ cho nông hộ**: app Flutter (bản web cho Ban giám khảo và bản Android) cho nông hộ Đồng bằng sông Cửu Long, dự thi NASA Space Apps Challenge 2026, đề **Field Shift: Adapting Farms with NASA Data**. App báo việc tiếp theo, cảnh báo rủi ro, báo trước bệnh cây, và gần hết vụ thì đưa 3 cách làm cho vụ tới. Nông hộ nhận tin qua thông báo đẩy và widget, gần như không phải nhập gì.

- Dự thi NASA Space Apps Challenge 2026, đề Field Shift: Adapting Farms with NASA Data. Đối chiếu danh sách dữ liệu với `docs/02-nghien-cuu/du-lieu-nasa-field-shift.md`.
- Nhóm 6 người: **Dev1** dữ liệu NASA, **Dev2** chỉ số, **Dev3** app lõi và AI, **Dev4** giao diện, **Nông học**, **Bài nộp**. Chi tiết: `docs/phan-cong.md`.

## Nguồn sự thật

| Câu hỏi | Đọc ở đâu |
|---|---|
| Sản phẩm làm gì, cái gì đã chốt | `docs/01-y-tuong/he-thong-hoa-y-tuong.md`: mục 1 (đã chốt / chưa chốt), mục 14 (phạm vi bản nộp, công nghệ) |
| Phần nào nối với phần nào | `docs/kien-truc.md` |
| Giao diện trông thế nào (màu, chữ, thành phần, từng màn hình) | `docs/03-thiet-ke/phong-cach-giao-dien.md` |
| Định dạng dữ liệu giữa pipeline, app, AI | `contracts/README.md` |
| Tên biến, độ phân giải, cách lấy dữ liệu NASA | `docs/02-nghien-cuu/du-lieu-nasa-field-shift.md` |
| Ai sở hữu thư mục nào | `docs/phan-cong.md` |
| Việc nào đang làm, dở tới đâu, bước tiếp theo | `docs/tien-do/viec/` (skill `/tien-do`) |

**Ý tưởng đã chốt** trong `docs/01-y-tuong/he-thong-hoa-y-tuong.md`. Code, giao diện và bài nộp phải theo đúng tài liệu này; thấy chỗ nào lệch thì sửa theo tài liệu. Không đề xuất mở lại phần đã chốt. Chỉ hỏi người dùng khi chính tài liệu có vẻ sai hoặc thiếu.

## Trạng thái

- **Kiến trúc dự án:** `app/` (Flutter) và `pipeline/` (Python). Cấu trúc và nhiệm vụ xem trong README từng thư mục; tiến độ chung theo dõi tại `docs/tien-do/bang-viec.md`. Các thư mục khác mới có README mô tả việc cần làm.
- **Đổi hướng 14/11/2026** (tài liệu ý tưởng mục 1 và 14): bản nộp chính là Flutter Web trên Firebase Hosting (`https://field-mate.web.app`), luôn chạy gói demo Trà Cú đóng gói trong app; bản Android để quay video widget và thông báo. Đã bỏ Firestore, FCM, lịch chạy pipeline hằng ngày và bản web HTML dự phòng. Còn hai điểm chờ nhóm chốt, ghi ở mục 14.
- Thửa mẫu (Trà Cú, Trà Vinh cũ) và năm demo (9/2019 – 8/2020) đã chốt. Model AI đã chốt: Gemini (tạm dùng `gemini-2.5-flash`), gọi thẳng từ app; khóa nằm trong bản web nên phải giới hạn theo tên miền và hạn mức (mục 6 của `docs/kien-truc.md`).
- Khi dựng xong khung pipeline hoặc app, thêm lệnh build, chạy, test vào mục **Lệnh** ở cuối file này.

## Luật cứng

1. **Không bịa số.** Mọi con số app hiện ra phải đến từ lớp chỉ số (code tính) hoặc từ `knowledge/` (có nguồn). AI chỉ diễn đạt chỉ số đã có; code kiểm lại đầu ra của AI theo 6 luật ở mục 4.4 của tài liệu ý tưởng.
2. **Giữ nhãn [chưa xác minh].** Ngưỡng nông học và lịch thời vụ trong tài liệu chỉ là minh họa. Đưa vào code thì giữ chú thích nguồn hoặc nhãn này. Không tự thay bằng số khác khi chưa có nguồn.
3. **NASA trước, địa phương sau, nông hộ nhập ít nhất** (mục 2.2). Không thêm ô nhập liệu cho nông hộ. Thông tin nông hộ nhập luôn mang nhãn "nông hộ báo" và không ghi đè dữ liệu vệ tinh.
4. **Mỗi chỉ số có 3 trường:** giá trị, đơn vị, độ tin cậy (mức + lý do).
5. **Luật không nhìn trước ở chế độ demo:** ở ngày giả lập D, chỉ dùng dữ liệu tới ngày D và dự báo đúng như bản phát hành ngày D (mục 11.1).
6. **Hai chế độ, một bộ máy:** vận hành thật và demo 365 ngày dùng chung lớp chỉ số, luật sinh việc, AI và giao diện; chỉ khác nguồn dữ liệu đưa vào (mục 14). Không viết đường code riêng cho demo.
7. **Bí mật không vào repo:** Earthdata Login, khóa API của AI, keystore ký app, khóa tài khoản dịch vụ Firebase. Dùng `~/.netrc`, `.env`, `local.properties` hoặc `secrets.properties` (đã có trong `.gitignore`).
8. **Không commit dữ liệu thô NASA** (HDF5, NetCDF, GeoTIFF). Chỉ commit file đã xử lý, nhỏ, cần cho demo.
9. **Lời cho nông hộ phải mộc mạc:** cụ thể (ngày, so với mọi năm, dựa vào chỉ số nào) nhưng không dùng thuật ngữ (mục 4.3). Thuật ngữ nào phải hiện thì phải có thẻ giải thích (mục 10).

## Quy ước

- **Ngôn ngữ:** tài liệu và chữ hiện trên app bằng tiếng Việt; tên biến, hàm, lớp, file code bằng tiếng Anh; chú thích trong code tiếng Việt hoặc tiếng Anh đều được. Tên file tài liệu viết không dấu, nối bằng gạch ngang.
- **App:** Flutter (Dart), mã app `vn.fieldmate.app`, Riverpod, SQLite (`sqflite`; bản web và demo lưu trong bộ nhớ). Project có web, Android và iOS; bản nộp chính là web, video quay trên Android (máy ảo hoặc máy mượn), minSdk 26 (Android 8). Giao diện co giãn: màn hình rộng giữ cột đọc 720 px, 3 cách làm xếp 3 cột (`lib/ui/widgets/responsive.dart`). Phần riêng của hệ điều hành (thông báo, widget, chạy nền) gói sau interface để sau này thêm iOS. Widget viết bằng Kotlin (Jetpack Glance), nối với Flutter qua `home_widget`. Chạy nền bằng WorkManager, lưu trong máy bằng SQLite. Tên gói cụ thể xem `app/README.md`. Chữ hiển thị để trong file ARB (`lib/l10n/`), chữ của widget trong `res/values/strings*.xml`; không viết cứng trong code.
- **Pipeline:** Python, chạy theo lịch mỗi ngày, xuất file theo `contracts/`.
- **Commit:** `[khu-vuc] mô tả ngắn bằng tiếng Việt`, khu vực là một trong `pipeline`, `app`, `ai`, `knowledge`, `contracts`, `web`, `docs`, `submission`, `repo`.
- **Nhánh:** `<khu-vuc>/<mo-ta-ngan>`, mở PR vào `main`. Chi tiết: `CONTRIBUTING.md`.

## Cách làm việc trong repo

- **Bảng việc `docs/tien-do/bang-viec.md` là nơi chính để xem tiến độ.** Làm xong việc nào (kể cả khi người dùng tự làm và báo lại, ví dụ đã thiết lập Firebase) thì đánh dấu `[x]` dòng đó ngay, trong cùng lượt; việc mới phát sinh thì thêm dòng. Chỉ đánh dấu khi đã làm thật và test đạt; làm được một phần thì tách dòng cho đúng.
- **Đầu phiên** chạy `/tien-do` (hoặc đọc `docs/tien-do/`) để biết việc đang dở. Làm tiếp việc nào thì đọc mục "Việc tiếp theo" của việc đó. **Cuối phiên**, hoặc khi người dùng dừng một việc, đề nghị chạy `/tien-do ghi` để người sau làm tiếp được.
- Xác định người đang nhờ là vai trò nào (xem `docs/phan-cong.md`; chưa rõ thì hỏi). Chỉ sửa trong thư mục của vai trò đó. Cần sửa thư mục của người khác thì nói rõ cho người dùng để họ báo chủ thư mục.
- Sửa `contracts/` thì cập nhật cả file mẫu (`*.example.json`) và ghi trong PR bên nào bị ảnh hưởng. Đổi hợp đồng cần cả bên tạo và bên dùng duyệt.
- Chỉ đổi điều đã chốt trong tài liệu ý tưởng khi người dùng yêu cầu, và cập nhật bảng ở mục 1 kèm ngày.
- File dùng chung trong app (`pubspec.yaml`, `AndroidManifest.xml`, file Gradle, theme) dễ đụng nhau: sửa ít, báo trước.
- Nêu tên biến, độ trễ hay URL của dữ liệu NASA thì kiểm tra trên trang nguồn hoặc ghi **[chưa xác minh]**.
- Commit do Claude tạo vẫn theo định dạng ở trên và thêm dòng `Co-Authored-By` theo hướng dẫn của Claude Code.

## Lệnh

**App** (chạy trong `app/`, Flutter 3.44.0 stable, Dart 3.12.0; cách cài: mục "Cài môi trường" trong `app/README.md`):

```bash
flutter pub get # cài gói
flutter gen-l10n # sinh chữ hiển thị từ lib/l10n/app_vi.arb
flutter analyze # kiểm code
flutter test # chạy test
flutter emulators --launch Pixel_10 # mở máy ảo Android
flutter run # chạy app lên máy ảo hoặc thiết bị Android
flutter run --dart-define=DEMO=true # chế độ demo 365 ngày, đọc gói trong assets/demo/; mở bằng bước cài đặt ở thửa mẫu Trà Cú
flutter run --dart-define-from-file=.env --dart-define=FIELD_ID=thua-mau # chế độ kết nối trực tiếp với file chỉ số trên Hosting
flutter test test/web_export_test.dart --dart-define=XUAT_WEB=test/fixtures # xuất lại bản chụp từng ngày demo (khóa kết quả)
flutter build apk --debug # build bản cài thử
flutter run -d chrome # chạy bản web (web luôn ở chế độ demo)
flutter build web --release --dart-define=AI_API_KEY=<khóa> # build bản web; deploy: firebase deploy --only hosting (ở gốc repo), hoặc GitHub Actions `.github/workflows/web-deploy.yml` khi merge vào main
```

Sửa `contracts/daily-indices.example.json` thì chép lại sang `app/assets/sample/`; test sẽ báo nếu hai bản lệch nhau. Sửa bảng luật hành động `pipeline/config/action_hash_table.json` thì chép sang `app/assets/knowledge/action_rules.json` (app sinh việc từ bảng này; test báo khi lệch). Làm mới gói demo trong app: chạy lệnh gói demo của pipeline (dưới đây) với `--out ../app/assets/demo`.

**Pipeline** (chạy trong `pipeline/`, Python 3.11+):

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt # cài một lần
.venv/bin/python -m pytest # chạy test
.venv/bin/python run_day.py --date 2026-10-01 --sow-date 2026-08-27 --source synthetic # một ngày, dữ liệu giả
.venv/bin/python run_day.py --date 2026-10-31 --sow-date 2026-08-27 --source power # một ngày, NASA POWER thật
.venv/bin/python -m demo.build_year --start 2026-08-27 --end 2027-08-26 --sow-date 2026-08-27 --sow-date 2026-12-15 --sow-date 2027-04-20 --source synthetic # gói demo 365 ngày, dữ liệu giả, mỗi vụ một --sow-date
.venv/bin/python -m demo.build_year --start 2019-09-01 --end 2020-08-31 --source power --sat-dir data/raw/tra-cu/appeears-A-evi --radar-dir data/raw/tra-cu/rtc-s1-thua/clip --smap-dir data/raw/tra-cu/appeears-C --dem data/raw/tra-cu/nasadem/n09e106.hgt --forecast-archive demo/du-bao/tra-cu-2019-2020.json # gói demo thửa Trà Cú, ngày gieo và nhóm cây từ vệ tinh (dữ liệu: đầu file demo/build_year.py)
```

Kho dự báo mô phỏng của gói demo (quan trắc POWER cộng sai số, mục 11.1), dựng một lần, có commit: `.venv/bin/python -m demo.forecast_archive --start 2019-09-01 --end 2020-08-31 --out demo/du-bao/tra-cu-2019-2020.json`. Chạy `run_day.py --source power` cho đúng hôm nay thì tự lấy dự báo Open-Meteo. Bản tin sâu bệnh BVTV đọc từ `knowledge/local-sources/bvtv-*.json`.

**Sau thi (đã bỏ khỏi bản nộp 14/11/2026, code còn giữ):** chạy hằng ngày cho mọi thửa (đọc Firestore, cập nhật ảnh vệ tinh quanh từng thửa, tính, ghi `pipeline/out` cho Hosting): `.venv/bin/python run_daily.py --from-firestore --key <khóa tài khoản dịch vụ> --fields data/fields --out out --satellite` (`--satellite` cần `~/.netrc` Earthdata; mỗi thửa lấy HLS, radar OPERA, ECOSTRESS, SMAP qua AppEEARS và NASADEM vào `data/sat/<field_id>/`, lần đầu lùi 5 năm, không commit). Chỉ cập nhật ảnh một thửa: `.venv/bin/python -m ingest.field_sat --field ../contracts/field.example.json --out data/sat`. Sau khi đẩy Hosting thì gửi tin: `.venv/bin/python -m export.fcm --key <khóa> --out out --date <YYYY-MM-DD>`. Workflow chạy hằng ngày đã gỡ; app không còn gửi thửa lên Firestore.

File xuất ra ở `pipeline/out/fields/<field_id>/`; gói demo ở `pipeline/out/demo/` (`manifest.json` và `fields/<field_id>/<ngày>.json`). Cả hai không commit. Gói demo của năm demo được lưu ở `pipeline/demo/goi/tra-cu-2019-2020/` (dựng lại: thêm `--out demo/goi/tra-cu-2019-2020`); app và bản web đọc gói từ đây. Trên Windows dùng `.venv/Scripts/python` và đặt `PYTHONUTF8=1` trước lệnh, không thì dòng báo bằng tiếng Việt lỗi mã chữ.
