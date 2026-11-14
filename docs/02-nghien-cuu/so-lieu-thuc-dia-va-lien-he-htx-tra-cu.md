# Số liệu thực địa ngày sạ – ngày trổ (2015–nay) và Danh bạ liên hệ HTX Trà Cú

- **Liên kết kho tri thức:** [`knowledge/crops/lua.json`](../../knowledge/crops/lua.json), báo cáo hiệu chỉnh GDD Trà Cú (`pipeline/calibrate/`)
- **Mục đích:** Tìm số liệu thực địa công khai (ngày sạ, ngày trổ thật, ngày chín/gặt) tại Trà Cú / Trà Vinh cũ (nay thuộc tỉnh Vĩnh Long từ 01/07/2025) và ĐBSCL từ năm 2015 đến nay để kiểm tra khả năng hiệu chỉnh các mốc `stages` (`0 / 10 / 40 / 60 / 75` ngày sau sạ) và `stages_gdd` (`0 / 170 / 680 / 1.020 / 1.275` °C·ngày, nền `10 °C`) trong `knowledge/crops/lua.json`; đồng thời tổng hợp danh bạ HTX/cơ quan địa phương và thư mẫu xin số liệu thực tế.
- **Quy ước trạng thái nguồn:**
  - `[toàn văn]`: đã mở và đọc trực tiếp bản gốc (chỉ nguồn `[toàn văn]` mới được dùng cho con số chính thức của dự án).
  - `[tóm tắt]`: chỉ đọc được phần tóm tắt (abstract).
  - `[đoạn trích]`: chỉ thấy gián tiếp qua trang/bài khác hoặc kết quả tìm kiếm.

---

## 1. Bảng số liệu ngày sạ – ngày trổ – ngày chín/gặt (2015–nay)

| Nguồn (link) | Trạng thái | Địa điểm | Vụ/năm | Giống | Ngày sạ | Ngày trổ | Ngày chín/gặt | Số ngày sạ→trổ | Ghi chú |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| [Tran et al. (2023), *Sci. Tech. Dev. J.* 26(3):2943-2949](https://doi.org/10.32508/stdj.v26i3.4088) ([PDF](https://vjol.info.vn/JSTD/vi/article/download/224988/199077)) | `[toàn văn]` | Vườn thí nghiệm ĐHKHTN ĐHQG-HCM (VNUHCM-US), trồng thùng xốp (`30–35 °C` ngày / `24–26 °C` đêm; hạt giống từ Viện Lúa ĐBSCL) | Thí nghiệm chậu (công bố 2023) | OM5451 | Ngày 0 quy ước | `62,04 ± 0,20` ngày (Bảng 1; Hình 1E minh họa ngày `61`) | `84,23 ± 0,18` ngày (Bảng 1; Hình 1F minh họa ngày `81`) | `62,04 ± 0,20` | Bảng 1 còn ghi: đẻ nhánh `21,77 ± 0,29` ngày, vươn lóng `30,29 ± 0,59` ngày, phân hóa đòng `35,52 ± 0,34` ngày (Hình 1D: ngày `36`), làm đòng `45,15 ± 0,53` ngày. **Không phải ruộng ĐBSCL ngoài trời**, không dùng thay dữ liệu hiệu chỉnh Trà Cú. |
| [Ngan et al. (2023), *F1000Research* 10:1145](https://pmc.ncbi.nlm.nih.gov/articles/PMC10835106/) | `[toàn văn]` | Long Tuyền, Cần Thơ | Thu Đông (WS) 2018 | OM4900 | `16/08/2018` | Không có | Rút nước `08/11/2018` (`85 DAS`); thu hoạch `18/11/2018` (`95 DAS`) | Không có | Bảng 1 có ngày sạ và ngày gặt thật (`95 DAS`), nhưng **thiếu ngày trổ** nên chưa tách được mốc `tro_bong`. |
| [Ngan et al. (2023), *F1000Research* 10:1145](https://pmc.ncbi.nlm.nih.gov/articles/PMC10835106/) | `[toàn văn]` | Long Tuyền, Cần Thơ | Đông Xuân (DS) 2019 | OM6976 | `29/01/2019` | Không có | Rút nước `23/04/2019` (`85 DAS`); thu hoạch `04/05/2019` (`95 DAS`) | Không có | Như trên: có ngày sạ và ngày gặt thật (`95 DAS`), thiếu ngày trổ. |
| [Lâm Văn Thông & cs. (2020)](https://sj.ctu.edu.vn/ql/docgia/download/baibao-69588/07-KHD-07-LAM%20VAN%20THONG(58-65)069.pdf) | `[toàn văn]` | Thới Lai, Cần Thơ | Đông Xuân 2018–2019 & Hè Thu 2019 | OM 5451 | Không nêu ngày dương lịch | Thu mẫu cố định `60 NSS` | Thu hoạch `90 NSS` | `60` *(mốc thu mẫu định sẵn)* | Bài ghi TGST `OM 5451` là `90–95 ngày` (lúa sạ); mốc tượng khối sơ khởi thu mẫu ở `44 NSS`. Mốc `60 NSS` là lịch lấy mẫu cố định của thí nghiệm, không phải ngày quan sát trổ 50% biến động theo thời tiết từng vụ. |
| [Lê Công Nhất Phương & cs. (2020)](https://sj.ctu.edu.vn/ql/docgia/download/baibao-69590/09-KHD-09-LE%20CONG%20NHAT%20PHUONG(74-81)071.pdf) | `[toàn văn]` | Thới Lai (Cần Thơ) & Tam Hiệp, Châu Thành (Tiền Giang) | Hè Thu 2018 (`5–8/2018`, cấy) & Hè Thu 2019 (`6–9/2019`, sạ tay) | OM 5451 | Chỉ nêu khoảng tháng (`5–8/2018`, `6–9/2019`) | Thu mẫu cố định `60 NSS` | Thu hoạch `95 NSS` | `60` *(mốc thu mẫu định sẵn)* | Bài ghi TGST `OM 5451` là `90–95 ngày`; mốc tượng đòng thu mẫu `45 NSS`. Không có ngày sạ dương lịch cụ thể và không ghi ngày trổ thực đo theo từng hộ/ô. |
| [Nguyễn Văn Chương (2021)](https://vjol.info.vn/dhnl/vi/article/view/212861/187068) | `[toàn văn]` | TP. Long Xuyên, An Giang | Đông Xuân & Hè Thu 2019–2020 | OM18 | Không có | Không nêu số ngày (lần 2 ghi "lúa bắt đầu trổ") | Giữ ẩm `80–100 NSS` | Không có | Ghi mốc làm đòng `40–45 NSS`. |
| [SSC / Báo NNVN (12/12/2016)](https://ssc.com.vn/vi/news/m124/lua-dai-thom-8-chong-chiu-tot-151.htm) | `[toàn văn]` | Phước Lưu, Trảng Bàng, Tây Ninh | Thu Đông `[2016]` | Đài Thơm 8 | `02/09` `[2016]` | Không có | Tham quan `02/12`, gặt `07/12` `[2016]` (`96 ngày`) | Không có | Có ngày sạ và ngày gặt thật (`96 ngày`), nhưng thuộc Đông Nam Bộ và thiếu ngày trổ. TGST chung nêu trong bài: `90–95 ngày`. |
| [An Phát Nông (09/11/2022)](https://anphatnong.com.vn/lua-co-dong-som-va-giai-phap-bao-ve-nang-suat) | `[toàn văn]` | `[...] Phú`, Sóc Trăng | Vụ năm 2022 (so với mọi năm) | ST25 | Không có | Không có | Không có | Không có | Chỉ có số ngày tới làm đòng (tim đèn): mọi năm `46–47 ngày`, năm 2022 sớm ở `42 ngày`. |
| [TT Khuyến nông QG (16/07/2024)](https://khuyennongvn.gov.vn/hoat-dong-khuyen-nong/chuyen-giao-tbkt/tra-vinh-mo-hinh-san-xuat-lua-chat-luong-cao-giam-phat-thai-thap-gan-voi-tang-truong-xanh-27207.html) | `[toàn văn]` | HTX NN Phát Tài & HTX NN Phước Hảo, Châu Thành, Trà Vinh | Hè Thu 2024 | OM 5451 (Phát Tài), ST24 (Phước Hảo) | Không có | Không có | Không có | Không có | Tính đến ngày `16/07/2024`, bài chỉ nêu lúa đang đẻ nhánh `30–35 ngày`. |
| [Nguyen-Thi et al. (2026), *RARS* 3(1)](https://www.recentadvancesin.com/wp-content/uploads/2026/01/rars26001.pdf) | `[toàn văn]` | An Giang, Bạc Liêu, Trà Vinh (`85` ruộng thực địa) | 2024–2025 | Không nêu riêng từng ruộng | Không lập bảng trong bài | Không lập bảng trong bài | Không lập bảng trong bài | Không có | Nghiên cứu viễn thám có khảo sát 85 ruộng ở Trà Vinh, Bạc Liêu, An Giang nhưng không công bố bảng dữ liệu từng ruộng trong PDF. Dẫn lại `Phan et al. (2021)` (đỉnh tán xạ VH/VV quanh `60 DAS`) và `Phan et al. (2018)` (`~65 DAS`). Email tác giả liên hệ: `thi-thao.nguyen2@utoulouse.fr`. |

### Ghi chú đối chứng ngoài khung 2015–nay và bản tin lịch thời vụ (không đưa vào bảng chính)

- **Ngoài khung thời gian (< 2015):** [Phan et al. (2018)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5795876/) `[toàn văn]` khảo sát `40` ruộng ở An Giang vụ Thu Đông `2013` (Bảng 3 có ngày sạ và ngày gặt từng ruộng; phần văn bản nêu thời điểm trổ bông chung khoảng `55 DAS` đối với `IR 50404` có chu kỳ `80–86` ngày và `65 DAS` đối với `OM 4218` / `Jasmine` có chu kỳ `90–110` ngày). Không dùng trực tiếp cho giai đoạn 2015–nay vì trước mốc 2015 và khác nhóm giống chính hiện nay.
- **Lịch xuống giống cấp tỉnh Trà Vinh (chỉ có khung ngày khuyến cáo xuống giống, không có ngày trổ thực đo từng ruộng):**
  - [Bnews (26/07/2021)](https://bnews.vn/tra-vinh-khuyen-cao-nong-dan-tuan-thu-lich-thoi-vu-xuong-giong/204504.html) `[toàn văn]`
  - [SGGP (10/12/2021)](https://www.sggp.org.vn/tra-vinh-tranh-thu-xuong-giong-trong-thang-12-de-ne-man-post620058.html) `[toàn văn]`
  - [Báo NN&MT (29/04/2025)](https://nongnghiepmoitruong.vn/tra-vinh-se-xuong-giong-67500-ha-lua-vu-he-thu-2025-d750797.html) `[toàn văn]`

---

## 2. Bảng thời gian sinh trưởng theo giống (tổng hợp `[toàn văn]`)

| Giống | Vụ / Điều kiện | Tổng TGST (ngày) | Số ngày tới trổ | Nguồn |
| --- | --- | --- | --- | --- |
| **OM5451** | Đông Xuân (ĐBSCL) | `88–93` | Chưa có số đo ruộng ĐBSCL công khai riêng | [Tây Đô JSC](https://www.taydojsc.com.vn/nhung-dieu-can-biet-truoc-khi-sa-giong-lua-om-5451/) `[toàn văn]` |
| **OM5451** | Hè Thu / Lúa sạ chung (ĐBSCL) | `90–95` | Thu mẫu thí nghiệm CTU cố định ở `60 NSS`; chậu thùng xốp VNUHCM-US đo `62,04 ± 0,20` ngày (chín `84,23 ± 0,18` ngày) | [Tây Đô JSC](https://www.taydojsc.com.vn/nhung-dieu-can-biet-truoc-khi-sa-giong-lua-om-5451/) `[toàn văn]`, [Vietfood](https://vietfood.org.vn/giong-lua-om5451/) `[toàn văn]`, [Lâm Văn Thông & cs. (2020)](https://sj.ctu.edu.vn/ql/docgia/download/baibao-69588/07-KHD-07-LAM%20VAN%20THONG(58-65)069.pdf) `[toàn văn]`, [Lê Công Nhất Phương & cs. (2020)](https://sj.ctu.edu.vn/ql/docgia/download/baibao-69590/09-KHD-09-LE%20CONG%20NHAT%20PHUONG(74-81)071.pdf) `[toàn văn]`, [Tran et al. (2023)](https://doi.org/10.32508/stdj.v26i3.4088) `[toàn văn]` |
| **Đài Thơm 8** | ĐBSCL | `90–95` *(mô hình Tây Ninh gặt thực tế `96` ngày)* | Chưa có công bố riêng | [Vinarice PDF](https://storage.vinarice.vn/Data/2023/11/15/2023-11-14-ky-thuat-canh-tac-giong-lua-dai-thom-8-638356520413682628.pdf) `[toàn văn]`, [Vietfood](https://vietfood.org.vn/giong-lua-dai-thom-8/) `[toàn văn]`, [SSC (12/12/2016)](https://ssc.com.vn/vi/news/m124/lua-dai-thom-8-chong-chiu-tot-151.htm) `[toàn văn]` *(tham khảo khác vùng miền Bắc: Xuân `135–138`, Mùa `105–115` — [Sở KH&CN Hải Phòng](https://dost.haiphong.gov.vn/ung-dung-cgtb-khcn/chuyan-giao-ang-dang-tian-ba-khoa-hac-va-cang-ngha-trong-san-xuat-giang-laa-dai-thom-8-13791.html) `[toàn văn]`)* |
| **OM18** | ĐBSCL thông thường | `95–100` | Chưa có số ngày trổ; làm đòng `40–45 NSS` | [Vietfood](https://vietfood.org.vn/giong-lua-om18/) `[toàn văn]`, [Báo Cần Thơ / QĐ 725/QĐ-BNN-TT](https://baocantho.com.vn/co-3-giong-lua-moi-duoc-bo-nong-nghiep-va-phat-trien-nong-thon-cong-nhan-chinh-thuc-a107217.html) `[toàn văn]`, [Nguyễn Văn Chương (2021)](https://vjol.info.vn/dhnl/vi/article/view/212861/187068) `[toàn văn]` |
| **OM18** | Vùng tôm – lúa ĐBSCL | `105–120` | Chưa có | [ACIAR SMCN/2010/083](https://www.aciar.gov.au/sites/default/files/2021-11/final-report-SMCN-2010-083_0.pdf) `[toàn văn]` |
| **ST24** | Đông Xuân / Hè Thu | ĐX `95–100`; HT `100–105` | Chưa có | [TT Khuyến nông QG](https://khuyennongvn.gov.vn/chuong-trinh-nganh-nong-nghiep/tai-co-cau-nganh-nong-nghiep/tay-ninh-hoi-thao-danh-gia-ket-qua-san-xuat-giong-lua-st24-20317.html) `[toàn văn]` |
| **ST24** | Vùng tôm – lúa ĐBSCL | `103–105` | Chưa có | [ACIAR SMCN/2010/083](https://www.aciar.gov.au/sites/default/files/2021-11/final-report-SMCN-2010-083_0.pdf) `[toàn văn]` |
| **ST25** | Vùng tôm – lúa ĐBSCL | `103–105` | Chưa có số ngày trổ; làm đòng `46–47` ngày (2022 sớm `42` ngày) | [ACIAR SMCN/2010/083](https://www.aciar.gov.au/sites/default/files/2021-11/final-report-SMCN-2010-083_0.pdf) `[toàn văn]`, [An Phát Nông (2022)](https://anphatnong.com.vn/lua-co-dong-som-va-giai-phap-bao-ve-nang-suat) `[toàn văn]` |

---

## 3. Danh bạ liên hệ HTX và cơ quan địa phương

| Đơn vị | MST / Người đại diện | Địa chỉ công khai | Kênh liên hệ (ĐT / Email) | Nguồn & Trạng thái |
| --- | --- | --- | --- | --- |
| **HTX Nông nghiệp Tập Sơn** | MST `2100642082` · Đại diện: `Nguyễn Văn Chiến` | Ấp Trà Mềm, xã Tập Sơn, huyện Trà Cú, Trà Vinh (nay thuộc xã Tập Sơn, tỉnh Vĩnh Long) | Chưa thấy SĐT/email văn bản trên nguồn mở | [Information.com.vn](https://information.com.vn/ma-so-thue/tra-vinh/huyen-tra-cu/xa-tap-son) `[toàn văn]`, [TraTênCôngTy](https://www.tratencongty.com/company/b6585462-hop-tac-xa-nong-nghiep-tap-son/) `[toàn văn]` |
| **HTX Nông nghiệp Tân Sơn** *(xã cũ sáp nhập vào xã Tập Sơn mới từ 01/07/2025)* | Đại diện: `Trần Văn Nhờ` · MST `2100634691` `[đoạn trích]` | Ấp Thốt Nốt, xã Tân Sơn, huyện Trà Cú, Trà Vinh | SĐT hiển thị dạng ảnh PNG trên trang danh bạ (chưa trích được dạng văn bản) | [TraTênCôngTy](https://www.tratencongty.com/company/b6583783-hop-tac-xa-nong-nghiep-tan-son/) `[toàn văn]` |
| **HTX Nông nghiệp Phước Hưng** *(xã cũ sáp nhập vào xã Tập Sơn mới)* | Đại diện: `Kim Minh Hoàng` | Ấp Chòm Chuối, xã Phước Hưng, huyện Trà Cú, Trà Vinh | Chưa có kênh liên hệ trực tiếp *(lưu ý: trang `thuvienphapluat.vn` trả HTTP 403 ghi MST `2100233971` đã chấm dứt — mâu thuẫn trạng thái hoạt động)* | [TraTênCôngTy](https://www.tratencongty.com/company/b6584859-hop-tac-xa-nong-nghiep-phuoc-hung/) `[toàn văn]` |
| **HTX Nông nghiệp Long Hiệp** *(xã lân cận cùng huyện Trà Cú cũ)* | MST `2100638600` · Đại diện: `Trầm Minh Thuần` | Ấp Chợ, xã Long Hiệp, huyện Trà Cú, Trà Vinh | ĐT: `0979923292` · Email: `tramminhthuan@gmail.com` | [HTX Long Hiệp](https://www.htxlonghiep.vn/tong-quan) `[toàn văn]` |
| **Sở Nông nghiệp và Môi trường (NN&MT) tỉnh Vĩnh Long** *(đơn vị kế nhiệm cấp tỉnh sau sáp nhập)* | Cơ quan chủ quản cấp tỉnh | Số 1B Nguyễn Trung Trực, phường Tân Hạnh, tỉnh Vĩnh Long | ĐT: `02703.822223` · Email: `snnmt@vinhlong.gov.vn` | [Sở NN&MT Vĩnh Long](https://snnmt.vinhlong.gov.vn/menufooter/thong-tin-lien-he) `[toàn văn]` |
| **Chi cục Trồng trọt và BVTV tỉnh Vĩnh Long** | Đơn vị chuyên môn trực thuộc Sở NN&MT | Thuộc Sở NN&MT tỉnh Vĩnh Long | ĐT: `02703.822375` · Email: `chicucttbvtv.snnmt@vinhlong.gov.vn` | [Sở NN&MT Vĩnh Long](https://snnmt.vinhlong.gov.vn/gioi-thieu/cac-%C4%91on-vi-truc-thuoc/chi-cuc-trong-trot-va-bao-ve-thuc-vat) `[toàn văn]` |
| **Trung tâm Khuyến nông tỉnh Vĩnh Long** | Đơn vị khuyến nông cấp tỉnh | Thuộc Sở NN&MT tỉnh Vĩnh Long | ĐT: `02703.880210` · Email: `banbientap.snnmt@vinhlong.gov.vn` | [Sở NN&MT Vĩnh Long](https://snnmt.vinhlong.gov.vn/gioi-thieu/cac-%C4%91on-vi-truc-thuoc/chi-cuc-trong-trot-va-bao-ve-thuc-vat) `[toàn văn]` |
| **UBND xã Tập Sơn** *(sau sáp nhập 01/07/2025)* | Chủ tịch UBND xã: `Thái Hoàng Giang` · MST `2100191312` | Trụ sở tại Ấp Đông Sơn (theo Wikipedia); hồ sơ thuế ghi ấp Bà Tây A, xã Tập Sơn, Trà Cú | Đường dây nóng Công an xã Tập Sơn (hỗ trợ liên hệ địa phương khi cần): `02943.877.352` | [Báo Vĩnh Long](https://baovinhlong.com.vn/tin-moi/202506/danh-sach-chu-tich-124-xa-phuong-tinh-vinh-long-8e843b4/) `[toàn văn]`, [Wikipedia Tập Sơn](https://vi.wikipedia.org/wiki/T%E1%BA%ADp_S%C6%A1n) `[toàn văn]`, [Information.com.vn](https://information.com.vn/ma-so-thue/2100191312-uy-ban-nhan-dan-xa-tap-son.html) `[toàn văn]`, [Công an tỉnh Vĩnh Long](https://congan.vinhlong.gov.vn/trang/duong-day-nong.html) `[toàn văn]` |
| **Phòng NN&PTNT huyện Trà Cú (cũ)** *(đã giải thể/chuyển giao cấp huyện khi sáp nhập)* | MST `2100388083` | Khóm 7, thị trấn Trà Cú, huyện Trà Cú, Trà Vinh | SĐT `(02943) 874075` chỉ thấy qua đoạn trích `dauthau.asia` (trang gốc HTTP 403) | [Information.com.vn](https://information.com.vn/ma-so-thue/2100388083-phong-nong-nghiep-va-phat-trien-nong-thon-huyen-tra-cu.html) `[toàn văn]` |

---

## 4. Thư mẫu xin số liệu HTX (dự kiến ~200 chữ)

> **Chủ đề:** Xin tham khảo sổ ghi chép mùa vụ lúa (2016–2025) phục vụ đồ án học thuật phi lợi nhuận
>
> Kính gửi Ban Giám đốc Hợp tác xã Nông nghiệp Tập Sơn *(hoặc Hợp tác xã Nông nghiệp Long Hiệp)*,
>
> Em là {{tên người gửi}}, đại diện nhóm sinh viên {{trường}}, hiện đang thực hiện ứng dụng học thuật phi lợi nhuận "Trợ lý mùa vụ" (cuộc thi NASA Space Apps 2026) nhằm hỗ trợ bà con trồng lúa vùng Đồng bằng sông Cửu Long theo dõi giai đoạn sinh trưởng và phòng tránh thời tiết bất lợi.
>
> Hiện nay, ứng dụng cần đối chiếu các mốc ngày sinh trưởng thực tế ngoài ruộng để không dùng con số ước lượng chung. Vì vậy, nhóm em kính xin quý Hợp tác xã hỗ trợ chia sẻ bản sao hoặc trích xuất sổ ghi chép các vụ lúa giai đoạn 2016–2025 với 6 thông tin cơ bản cho từng vụ: **(1) Tên vụ/năm, (2) Giống lúa, (3) Ngày sạ, (4) Ngày trổ (khoảng 50% bông trổ), (5) Ngày gặt, và (6) Ghi chú đặc biệt (nếu có)**.
>
> Nhóm cam kết số liệu chỉ sử dụng cho mục đích nghiên cứu học thuật, hoàn toàn phi lợi nhuận, bảo mật thông tin cá nhân của xã viên và ghi rõ nguồn đóng góp từ quý Hợp tác xã trong báo cáo cũng như tài liệu ứng dụng.
>
> Rất mong nhận được sự giúp đỡ của quý Hợp tác xã. Mọi phản hồi xin gửi về {{liên hệ}}.
>
> Trân trọng cảm ơn!  
> {{tên người gửi}}

---

## 5. Đánh giá khả năng hiệu chỉnh mốc trổ & Hướng tìm tiếp

1. **Kết luận hiệu chỉnh (`stages` / `stages_gdd`):**
   - **Chưa đủ dữ liệu để hiệu chỉnh mốc trổ.** Theo tiêu chí cần tối thiểu khoảng `6` vụ có đủ cả ngày sạ thật và ngày trổ thật ở Trà Cú hoặc vùng ven biển ĐBSCL tương đồng, hiện chưa tìm được bộ ruộng ngoài trời công khai nào từ 2015–nay đạt yêu cầu (`0` vụ ĐBSCL ngoài trời có cả ngày sạ dương lịch và ngày trổ thực đo; các bài CTU dùng mốc lấy mẫu cố định `60 NSS`, bài `Ngan et al. (2023)` có ngày sạ và ngày gặt `95 DAS` nhưng thiếu ngày trổ, bài `Tran et al. (2023)` là thí nghiệm thùng xốp ở TP.HCM đo `62,04 ± 0,20` ngày).
   - Do đó, trong `knowledge/crops/lua.json`, hai trường `stages` (`0 / 10 / 40 / 60 / 75`) và `stages_gdd` (`0 / 170 / 680 / 1.020 / 1.275`) **vẫn giữ trạng thái `"nhom"` (`stages_status: "nhom"`, `stages_gdd_status: "nhom"`)**, chưa chuyển sang `"nguon"`.

2. **Hướng tìm tiếp khuyến nghị:**
   - **Kênh địa phương (ưu tiên cao nhất):** Gửi thư mục 4 tới **HTX Nông nghiệp Tập Sơn** (qua UBND xã Tập Sơn hoặc trực tiếp) và **HTX Nông nghiệp Long Hiệp** (`0979923292` / `tramminhthuan@gmail.com`); đồng thời gửi công văn/email tới **Chi cục Trồng trọt và BVTV tỉnh Vĩnh Long** (`chicucttbvtv.snnmt@vinhlong.gov.vn`) xin nhật ký đồng ruộng các mô hình khuyến nông/cánh đồng lớn giai đoạn 2016–2025.
   - **Kênh tác giả khoa học:** Liên hệ email tác giả `Nguyen-Thi et al. (2026)` (`thi-thao.nguyen2@utoulouse.fr`) xin bảng ngày sạ – ngày trổ (nếu có) trong tập dữ liệu `85` ruộng thực địa tại Trà Vinh, Bạc Liêu, An Giang (2024–2025).
   - **Kênh luận văn / báo cáo nội bộ ĐBSCL:** Tra cứu kho luận văn thạc sĩ/tốt nghiệp của **Đại học Trà Vinh** và **Đại học Cần Thơ** về mô hình canh tác lúa tại huyện Trà Cú, nơi thường đính kèm phụ lục ngày xuống giống, ngày trổ 50% và ngày thu hoạch của từng hộ nông dân.
