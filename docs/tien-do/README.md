# Sổ tiến độ

Mỗi việc của nhóm là một file trong [viec/](viec/). File ghi việc đó đã làm tới đâu, bước kế tiếp là gì, ai đang giữ, code nằm ở nhánh nào. Nhờ vậy ai pull về cũng làm tiếp được việc người khác đang dở, không cần chia việc cứng theo người.

Một file cho mỗi việc, để hai người sửa hai việc khác nhau không bị xung đột khi merge.

Thứ tự giữa các việc, việc nào chờ việc nào và luồng nối các phần: xem [lo-trinh.md](lo-trinh.md).

Nhìn nhanh việc nào xong, chia theo nhóm FE, BE, Data, Demo: xem [bang-viec.md](bang-viec.md). Xong việc thì đánh dấu `[x]` ở đó.

## Dùng với Claude Code

| Lệnh | Việc |
|---|---|
| `/tien-do` | Xem việc nào đang làm, dở dang, sẵn sàng nhận. Đọc cả bản mới trên nhánh của người khác. |
| `/tien-do nhan <ma-viec>` | Nhận việc. Chuyển sang nhánh của việc đó (làm tiếp phần người trước) hoặc tạo nhánh mới. |
| `/tien-do ghi` | Cuối phiên: ghi đã làm gì, bước tiếp theo, vướng mắc. |
| `/tien-do tha <ma-viec>` | Không làm nữa: ghi bàn giao đủ rồi thả cho người khác nhận. |
| `/tien-do tao <mo-ta>` | Thêm việc mới. |

Không dùng Claude Code thì sửa file tay theo [mau-viec.md](mau-viec.md).

## Thói quen

1. **Đầu phiên:** `git pull`, rồi `/tien-do` để chọn việc.
2. **Nhận việc xong:** đẩy nhánh lên ngay, để người khác thấy việc đã có người giữ.
3. **Xong một việc:** đánh dấu `[x]` dòng đó trong [bang-viec.md](bang-viec.md), cùng commit với phần việc. Đây là nơi chính để cả nhóm xem tiến độ.
4. **Cuối phiên, hoặc trước khi đi ngủ:** `/tien-do ghi`, commit, đẩy nhánh. Code dở cũng đẩy lên nhánh, đừng để lại trong máy.

## Định dạng một file việc

Tên file là mã việc: `<khu-vuc>-<mo-ta-ngan>.md`, ví dụ `app-dong-ho-dung-chung.md`. Khu vực theo danh sách trong [CLAUDE.md](../../CLAUDE.md).

Phần đầu file:

| Trường | Ý nghĩa |
|---|---|
| `ma` | Mã việc, trùng tên file |
| `tieu-de` | Một câu ngắn |
| `khu-vuc` | `pipeline`, `app`, `ai`, `knowledge`, `contracts`, `web`, `docs`, `submission`, `repo` |
| `trang-thai` | Xem bảng dưới |
| `nguoi-giu` | Tên người đang làm (`git config user.name`). Trống nếu chưa ai giữ |
| `nhanh` | Nhánh Git chứa code của việc. Giữ lại cả khi thả việc |
| `can-xong-truoc` | Danh sách mã việc phải xong trước |
| `cap-nhat` | Ngày sửa cuối, dạng `YYYY-MM-DD` |

Các mục trong thân file: **Mục tiêu**, **Xong khi**, **Nguồn**, **Đã làm**, **Việc tiếp theo**, **Vướng mắc**, **Nhật ký bàn giao** (mới nhất ở trên).

## Trạng thái

| Trạng thái | Nghĩa | Ai nhận được |
|---|---|---|
| `chua-lam` | Chưa ai bắt đầu | Ai cũng được, khi các việc cần trước đã xong |
| `dang-lam` | Có người giữ | Hỏi người giữ trước |
| `do-dang` | Đã làm một phần, người giữ đã thả | Ai cũng được, làm tiếp trên nhánh ghi trong file |
| `bi-chan` | Kẹt vì việc khác hoặc chờ ai đó | Xem mục Vướng mắc |
| `cho-duyet` | Đã mở PR | Người duyệt |
| `xong` | Đã merge vào `main` | |
