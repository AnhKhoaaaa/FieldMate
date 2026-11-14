# Hướng dẫn thiết lập: các phần cần tài khoản

Code đã sẵn tới chỗ cần tài khoản. Làm xong bước nào thì báo người code (hoặc Claude) để nối nốt phần còn lại. Giao diện các trang web dưới đây có thể khác đôi chút so với lúc viết **[chưa xác minh từng nút bấm]**.

Thứ tự nên làm: 1 → 2 → 3. Bước 4 (AI) và 5 (Earthdata) làm song song được.

**Xong bước nào thì đánh dấu `[x]` dòng tương ứng trong mục "Thiết lập tài khoản" của [bảng việc](tien-do/bang-viec.md)**, rồi commit. Bảng việc là nơi chính để cả nhóm xem tiến độ.

| Bước | Mở khóa việc | Ai làm |
|---|---|---|
| 1. Dự án Firebase | `repo-firebase` | Người giữ tài khoản Google của nhóm |
| 2. Firebase Hosting | `pipeline-chay-hang-ngay`, app tải dữ liệu trực tiếp | Dev1 |
| 3. Nối Firebase vào app (FCM) | `app-nhan-fcm`, `pipeline-gui-fcm` | Dev3 |
| 4. Khóa Gemini API | `app-goi-ai` | Người giữ tài khoản Google |
| 5. Earthdata Login | dữ liệu vệ tinh (`pipeline-ingest-appeears`) | Dev1, Dev2 (mỗi người một tài khoản) |

---

## 1. Tạo dự án Firebase (gói miễn phí Spark)

1. Vào https://console.firebase.google.com, bấm **Create a project** (Tạo dự án).
2. Đặt tên, ví dụ `field-mate`. Ghi lại **Project ID** (dạng `field-mate-xxxxx`).
3. Google Analytics: tắt cũng được.
4. Giữ gói **Spark** (miễn phí). **Không** nâng lên Blaze. Lưu ý: gói Spark không dùng được Cloud Storage for Firebase; dự án chỉ dùng **Hosting** và **FCM**, cả hai đều miễn phí trên Spark (xem `docs/kien-truc.md` mục 6).
5. Thêm thành viên nhóm: **Project settings → Users and permissions**.

**Xong:** đánh dấu "Tạo dự án Firebase gói Spark" trong bảng việc, và ghi Project ID vào `docs/kien-truc.md` mục 6.

## 2. Firebase Hosting: chỗ đặt file chỉ số hằng ngày

Máy đã có Node.js. Chạy trong Terminal, ở thư mục gốc của repo:

```bash
npx firebase-tools login # đăng nhập bằng tài khoản Google của dự án; lần đầu trả lời y để tải công cụ
```

Dùng `npx` để khỏi phải cài toàn cục (cài bằng `npm install -g` hay bị lỗi quyền EACCES trên macOS). Dự án của nhóm: **`field-mate`**, địa chỉ https://field-mate.web.app (đã tạo và đẩy thử theo thiết kế; ghi trong `.firebaserc`).

File `firebase.json` đã có sẵn trong repo (thư mục phát hành là `pipeline/out`, `latest.json` không lưu đệm), nên không cần chạy `firebase init`.

Đẩy thử một file chỉ số lên:

```bash
cd pipeline
.venv/bin/python run_day.py --date 2026-10-31 --sow-date 2026-08-27 --source power
cd ..
npx firebase-tools deploy --only hosting
```

Mở thử `https://field-mate.web.app/fields/thua-mau/latest.json` trên trình duyệt; thấy JSON là được. Rồi chạy app với dữ liệu thật:

```bash
cd app
flutter run --dart-define-from-file=.env # .env có HOSTING_BASE_URL, xem app/.env.example
```

Giữ dung lượng dưới 10 GB của gói Spark: trong Firebase Console → **Hosting**, đặt giới hạn số bản phát hành lưu lại (ví dụ 10 bản) **[chưa xác minh vị trí mục cài đặt]**.

`firebase.json` và `.firebaserc` được commit bình thường (không có bí mật).

**Xong:** đánh dấu "Firebase Hosting" trong bảng việc.

## 3. Nối Firebase vào app để nhận FCM

```bash
dart pub global activate flutterfire_cli
cd app
flutterfire configure --project=field-mate --platforms=android
```

Lệnh này sinh `app/lib/firebase_options.dart` và `app/android/app/google-services.json`. Theo Firebase, hai file này không phải bí mật, repo lại đang private, nên commit được.

Lệnh này cũng thêm plugin `google-services` vào `app/android/settings.gradle.kts` và `app/android/app/build.gradle.kts` (file cấu hình dùng chung).

Phần nhận tin đã viết xong : `app/lib/platform/push.dart`. App đăng ký topic `field-<field_id>` (thửa mẫu: `field-thua-mau`). Định dạng tin: mục "Tin đẩy FCM" của `contracts/README.md`.

**Gửi tin thử** (chưa cần khóa tài khoản dịch vụ):

1. Mở app trên máy ảo / thiết bị Android để app đăng ký topic. Trong `flutter run` hoặc `adb logcat` thấy dòng `[fcm] đã đăng ký nhận tin của field-thua-mau`.
2. Firebase Console → **Messaging** (Engage → Messaging) → **Create your first campaign** → **Firebase Notification messages**.
3. Điền tiêu đề và nội dung bất kỳ. Ở **Target** chọn **Topic**, gõ `field-thua-mau`.
4. Ở **Additional options**, để trống ô **Android Notification Channel**. Ở **Custom data** (ô trái là Key, ô phải là Value), thêm 3 cặp: `type` = `data_updated`, `field_id` = `thua-mau`, `date` = ngày hôm nay (YYYY-MM-DD).
5. Bấm **Review → Publish**. Tin tới trong khoảng một phút. Trong log thấy dòng `[fcm]` hoặc `[nền]`, app tải bản mới từ Hosting.

Gửi lại bằng **Duplicate campaign** thì phải chọn lại **Now** ở mục Scheduling, nếu không Firebase báo lỗi `target_time ... at least 10seconds into the future`.

Tin gửi từ Console luôn kèm phần thông báo, nên máy hiện thêm một thông báo do Firebase tạo. Pipeline sau này gửi tin chỉ có `data`, không hiện gì; app tự quyết định có báo hay không.

**Khóa tài khoản dịch vụ** (để pipeline tự đẩy Hosting và gửi FCM, sau này chạy trên GitHub Actions): **Project settings → Service accounts → Generate new private key**. File JSON này **là bí mật**: không commit (`.gitignore` đã chặn `service-account*.json`), để trong GitHub Secrets.

**Xong:** đánh dấu "Nối Firebase vào app" và "Khóa tài khoản dịch vụ" trong bảng việc. Gửi tin thử thành công thì đánh dấu dòng "Gửi tin thử từ Firebase Console" ở mục BE.

## 4. Khóa Gemini API

Nhóm đã chốt **Gemini** theo thiết kế, tạm dùng `gemini-2.5-flash`. Module mã nguồn (`app/lib/ai/gemini_client.dart`); chỉ còn khóa.

1. Vào Google AI Studio: https://aistudio.google.com/ , đăng nhập bằng tài khoản Google của nhóm.
2. Tạo khóa API (mục **Get API key** hoặc **API keys**) **[chưa xác minh tên nút]**.
3. Trong thư mục `app/`, chép file mẫu rồi điền khóa:
 ```bash
 cd app
 cp .env.example .env
 ```
 Mở `app/.env`, điền `AI_API_KEY=...`. File `app/.env` không bao giờ được commit (`.gitignore` đã chặn).
4. Chạy app với khóa:
 ```bash
 flutter run --dart-define-from-file=.env
 ```
5. Báo người code để chạy bộ ca kiểm thử `ai/eval/` với Gemini thật (có tốn lượt gọi API, hỏi trước khi chạy).

**Về Gemini 2.5:** Google đang ngừng dần dòng này (đã gỡ khỏi AI Studio cho người dùng mới, ngừng trên Google Cloud từ 20/10/2026). Nếu tạo khóa xong mà gọi `gemini-2.5-flash` bị lỗi 404, hoặc AI Studio không còn cho chọn 2.5, thì chọn một model Gemini mới hơn đang có trong AI Studio, rồi sửa `AI_MODEL=` trong `app/.env`. Không cần sửa code. Trong lúc lỗi, app không đổ: tự dùng mẫu câu cố định (đạt cả 6 luật).

Khóa nằm trong APK thì lấy ra được, nên cách này **chỉ dùng cho demo**. Bản phát hành thật phải gọi AI qua máy chủ trung gian (`app/README.md`).

Prompt: `ai/prompts/soan-3-cach-lam.md` (app đóng gói bản chép ở `app/assets/ai/`, có test giữ hai bản khớp nhau). Ca kiểm thử: `ai/eval/`.

**Xong:** đánh dấu "Tạo khóa Gemini API" trong bảng việc. Khi chạy thử với khóa thật đạt thì đánh dấu thêm "Chạy thử Gemini với khóa thật" ở mục BE.

## 5. Earthdata Login (dữ liệu vệ tinh)

1. Đăng ký miễn phí: https://urs.earthdata.nasa.gov/
2. Tạo file `~/.netrc` (không nằm trong repo):
 ```bash
 cat > ~/.netrc <<'EOF'
 machine urs.earthdata.nasa.gov login TÊN_ĐĂNG_NHẬP password MẬT_KHẨU
 EOF
 chmod 600 ~/.netrc
 ```
3. Đăng nhập AppEEARS một lần để chấp nhận điều khoản: https://appeears.earthdatacloud.nasa.gov/

**Xong:** đánh dấu "Earthdata Login" trong bảng việc.

## 6. Các việc khác còn chờ

Các việc này cũng có dòng trong bảng việc (mục "Chốt trước" và "Demo và bài nộp"); xong thì đánh dấu ở đó.

- Đọc quy định Space Apps về việc làm trước hackathon (`submission-kiem-tra-quy-dinh`).
- Chốt tỉnh và tọa độ thửa mẫu, năm demo, nơi đặt thanh tua.
- Thử app trên điện thoại Android thật, nhất là máy Xiaomi, Oppo (hay chặn chạy nền).
