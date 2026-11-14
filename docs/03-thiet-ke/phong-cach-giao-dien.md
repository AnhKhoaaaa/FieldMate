# Phong cách giao diện

Mô tả cách app trông ra sao, để FE dựng màn hình và theme.

Hai nguồn, mỗi nguồn lo một việc:

| Lấy gì | Từ đâu |
|---|---|
| **Phong cách:** màu, bố cục thẻ, kính mờ, bo góc, chữ, thanh điều hướng nổi | Ảnh mẫu [mau-tham-khao.png](mau-tham-khao.png) |
| **Nội dung:** mỗi màn hình hiện gì, theo thứ tự nào, bấm vào đâu thì mở gì | Bản demo HTML: https://claude.ai/artifact/5kLJ4Eur7RdSTW8MGY51pc, và mục 7.5 của [tài liệu ý tưởng](../01-y-tuong/he-thong-hoa-y-tuong.md) |

Vài phần không có trong bản demo nhưng học được từ mẫu và hợp với app, mục 8 ghi rõ **[thêm từ mẫu]**.

Ảnh mẫu chỉ để tham khảo phong cách. Không đưa ảnh này, ảnh nền hay biểu tượng trong ảnh vào app.

Mã màu dưới đây lấy mẫu từ ảnh (trung bình 5×5 điểm ảnh), rồi làm tròn cho dễ dùng.

---

## 1. Nguyên tắc

1. **Giữ phong cách, đổi nội dung.** Lấy kính mờ, bo góc, màu, bố cục thẻ và thanh điều hướng của mẫu. Thời tiết Anh, ruộng lúa mì, độ ẩm, chỉ số UV thì thay bằng chỉ số của app mình.
2. **Luật của nông hộ đứng trên phong cách.** Chữ to hơn mẫu (N2). Màu luôn đi kèm chữ ("Ổn", "Cần để ý", "Làm ngay"). Không thuật ngữ. Mọi số có độ tin cậy (luật cứng 4).
3. **Không bịa số cho đẹp.** Mẫu có "Plant Health 98%", "Predicted Harvest 3.4 tons". App mình không có các số đó, nên không vẽ ô tương tự. Ô nào không có số thật thì ghi lời ("Đất làm liên tục") hoặc ghi "Chưa có số".
4. **Một phong cách tối duy nhất.** Nền ảnh tối, thẻ kính mờ tối, chữ trắng. Không làm thêm theme sáng cho bản nộp.
5. **Chạm vào mục để xem thêm, không thêm nút.** Phần chính luôn hiện sẵn. Chi tiết (lý do đầy đủ, ghi chú, cách đọc biểu đồ, các dòng gộp) nằm ngay trong mục đó: chạm vào thẻ hay dòng thì nó mở ra tại chỗ, chạm lần nữa thì thu lại. Không dùng nút ⓘ hay nút "Vì sao?" riêng. Chỉ có mũi tên nhỏ ⌄ báo là mở được.
6. **Mục không có gì vẫn hiện.** Hôm nay không có bệnh, không có việc, chưa có dự báo, vệ tinh chưa thấy gì mới: mục vẫn nằm đó và ghi một câu "không có" hay "chưa có". Ô chưa có số ghi "Chưa có số".

## 2. Màu

### 2.1. Màu nền và kính

| Tên token | Mã | Dùng cho |
|---|---|---|
| `bgScrim` | `#000000` độ đục 35% → 55% (dải từ trên xuống) | Lớp phủ lên ảnh nền để chữ đọc được |
| `glass` | `#2C2C14` độ đục 35%, cộng làm mờ ảnh phía sau (độ mờ 28) | Thẻ lớn (thẻ thời tiết trong mẫu) |
| `glassDeep` | `#2A2814` độ đục 65% | Thẻ nằm trên vùng ảnh sáng, khung dưới cùng |
| `glassTile` | `#FFFFFF` độ đục 16% | Ô nhỏ bên trong thẻ (ô Soil, Water, Plant Health trong mẫu) |
| `glassBar` | `#62635F` độ đục 55% | Thanh điều hướng, nút "Cancel" |
| `glassBorder` | `#FFFFFF` độ đục 15% | Viền 1 px của mọi thẻ kính |
| `chip` | `#7A7856` độ đục 70% | Nhãn nhỏ trên ảnh ("Pest Alert"), chip vị trí |

### 2.2. Màu nhấn

| Tên token | Mã | Dùng cho |
|---|---|---|
| `lime` | `#D2F76C` | Nút giữa thanh điều hướng, phần đã qua của thanh tiến độ, nút chính |
| `limeSoft` | `#BDC47A` | Nút chính nằm trên ảnh (nút "60% Analyse" trong mẫu) |
| `onLime` | `#1F2410` | Chữ và biểu tượng nằm trên nền `lime` |
| `mint` | `#BFF2BA` | Nhãn "tốt hơn mọi năm" (nhãn "+15% vs last month" trong mẫu) |
| `mintText` | `#2F6B2C` | Chữ trên nền `mint` |

### 2.3. Màu trạng thái (luôn có chữ đi kèm)

| Mức | Chữ | Mã | Lấy từ mẫu |
|---|---|---|---|
| Ổn | "Ổn" | `#84AC64` | Đầu xanh của thanh nhiệt độ |
| Cần để ý | "Cần để ý" | `#C0B56F` → `#E8B04A` | Giữa thanh nhiệt độ; đậm lên cho dễ thấy |
| Làm ngay | "Làm ngay" | `#CB8562` → `#E0664A` | Đầu đỏ của thanh nhiệt độ; đậm lên |
| Thẻ cảnh báo | | Dải `#8A5A26` → `#503B1E`, chấm tròn `#E88C3E` | Thẻ "Irrigation Needed" |

Thẻ cảnh báo mức "Làm ngay" đổi dải sang `#8A3A26` → `#4A2016` (nâu đỏ) để khác mức "Cần để ý".

Mức của từng việc và bệnh (chip trên thẻ, theo bản demo):

| Mức | Chữ | Màu chấm |
|---|---|---|
| Theo dõi | "Theo dõi" | `#8FC1D4` (xanh nước) |
| Chuẩn bị | "Chuẩn bị" | `#E8B04A` |
| Khẩn | "Khẩn" | `#E0664A` |

### 2.4. Chữ

| Tên token | Mã |
|---|---|
| `textPrimary` | `#FFFFFF` |
| `textSecondary` | `#FFFFFF` độ đục 72% |
| `textMuted` | `#FFFFFF` độ đục 50% (chỉ cho chữ phụ không quan trọng, như mục thanh điều hướng chưa chọn) |
| `textOnLight` | `#1E1E1E` (chữ trên bong bóng trắng của bản đồ) |

## 3. Chữ (font và cỡ)

Mẫu dùng một font không chân, nét tròn, hiện đại. App dùng **Be Vietnam Pro** (giấy phép mở OFL, vẽ dấu tiếng Việt đẹp). Đóng gói font trong app (`assets/fonts/`), không tải qua mạng, vì app phải chạy khi mất sóng.

Cỡ chữ to hơn mẫu khoảng 2 điểm, vì người đọc là nông hộ lớn tuổi:

| Tên | Cỡ | Độ đậm | Dùng cho | Trong mẫu |
|---|---|---|---|---|
| `display` | 40 | 300 (mảnh) | Số lớn nhất của màn hình, ví dụ "ngày 35" | "22°" |
| `number` | 28 | 400 | Số trong thẻ, ví dụ "12 mm" | "3.4 tons", "78%" |
| `title` | 20 | 500 | Tên thẻ: "Ruộng hôm nay", "Sổ đất" | "Weather", "Wheat Field" |
| `body` | 17 | 400 | Lý do, câu trong thẻ | "AI detected nutrient…" |
| `label` | 15 | 400 | Nhãn ô số: "Mưa 10 ngày", "mọi năm 45 mm" | "Humidity", "Clay type" |
| `caption` | 13 | 500 | Chữ trong chip, mục thanh điều hướng | "Pest Alert", "Home" |

Không dùng cỡ nhỏ hơn 13. Khi bật chữ to (N2), mọi cỡ nhân 1,25.

## 4. Hình khối

| Thứ | Giá trị | Trong mẫu |
|---|---|---|
| Bo góc thẻ lớn | 28 | Thẻ thời tiết, khung dưới cùng ở bản đồ |
| Bo góc ô trong thẻ | 18 | Ô Soil / Water / Plant Health |
| Bo góc thẻ cảnh báo, nút chính | tròn hết (bằng nửa chiều cao) | "Irrigation Needed", "60% Analyse" |
| Bo góc chip | tròn hết | "Pest Alert", "Yorkshire, UK" |
| Nút tròn | đường kính 44, nền trắng, biểu tượng đen | Nút chuông, nút quay lại |
| Lề hai bên màn hình | 16 | |
| Khoảng cách giữa các thẻ | 12 | |
| Đệm trong thẻ | 18 | |
| Kính mờ | làm mờ thật ảnh phía sau (độ mờ 28), cộng lớp màu `glass` nhạt | Mọi thẻ, viên cảnh báo, thanh điều hướng |
| Bóng | không dùng bóng; tách lớp bằng viền `glassBorder` và độ mờ | |

## 5. Ảnh nền

- Mỗi màn hình có ảnh nền phủ kín, phủ thêm `bgScrim`. Thẻ kính nằm trên.
- **Tab Hôm nay, Sơ đồ vụ, Tình trạng cây:** ảnh ruộng lúa ĐBSCL, chụp từ trên cao hoặc ngang tầm mắt, tông xanh vàng như mẫu.
- **Tab Sổ đất:** ảnh vệ tinh của chính thửa ruộng, lấy từ dữ liệu NASA, có viền thửa nét đứt. Như vậy phong cách bản đồ của mẫu gắn luôn với câu chuyện NASA của đề. Chưa có ảnh vệ tinh thì dùng ảnh ruộng chung.
- **Thẻ bệnh, màn hình đang soạn 3 cách làm:** ảnh làm mờ mạnh (làm mờ 30), như màn hình thứ ba của mẫu.
- Ảnh phải rõ quyền dùng: nhóm tự chụp, hoặc ảnh có giấy phép mở (ghi nguồn trong `assets/images/NGUON.md`). Nén WebP, mỗi ảnh dưới 300 KB, đóng gói trong app.

## 6. Thành phần dùng chung

Mỗi thành phần ghi tên lớp Flutter đề xuất, để mọi màn hình dùng chung.

**`GlassCard`.** Thẻ kính: kính mờ, màu `glass`, viền `glassBorder`, bo 28, đệm 18. Có tiêu đề bên trái (biểu tượng nhỏ + chữ `title`) và một chip bên phải nếu cần (như chip "Today ▾" của mẫu).

**`StatRow`.** Hàng 3 ô số, ngăn bằng vạch dọc mảnh (`#FFFFFF` độ đục 20%). Mỗi ô: biểu tượng, nhãn `label`, số `number`, dòng "mọi năm …" `label` màu `textSecondary`. Lấy theo hàng Humidity / Clouds / UV Index.

**`StatTile`.** Ô số đứng riêng (nền `glassTile`, bo 18): nhãn trên, lời phụ, số to ở dưới. Lấy theo ô Soil / Water / Plant Health.

**`AlertPill`.** Thẻ cảnh báo dạng viên thuốc: chấm tròn màu cam có dấu ⚠ bên trái, tiêu đề `title`, một dòng lý do `body`. Màu theo mục 2.3. Chạm vào mở thẻ việc hoặc thẻ bệnh. Lấy theo "Irrigation Needed".

**`StatusChip`.** Chip trạng thái: chấm màu + chữ ("● Cần để ý"). Không bao giờ chỉ có màu.

**`ImageTagCard`.** Thẻ có ảnh ở trên, chip nhãn đè góc trên trái ảnh, tên và dòng phụ ở dưới. Lấy theo thẻ "Soybean Field / Pest Alert". Dùng khi một người có nhiều thửa: danh sách thửa, mỗi thửa một thẻ, chip ghi tình trạng ("Cần để ý", "Dễ bị bạc lá").

**`OptionButton`.** Nút chọn phương án, rộng hết thẻ, bo tròn hết, nền `glassTile`, chữ `body` đậm 500. Có thể thêm dòng nhỏ dưới ("vệ tinh kiểm: mặt nước tăng"). Đã chọn: nền `lime`, chữ `onLime`, bên phải ghi "đã chọn".

**`SeasonChips`.** Hàng chip cuộn ngang để chọn vụ đang xem (Sơ đồ vụ, Tình trạng cây). Chip đang chọn nền `lime`, chữ `onLime`; chip khác nền `chip`.

**`IndexTag`.** Nhãn nhỏ ghi chỉ số hay nguồn đã dùng ("thiếu hụt nước", "sổ đất", "FIRMS"). Nền `#FFFFFF` độ đục 10%, chữ `caption` màu `textSecondary`, bo 8. Theo bản demo.

**`GlassSheet`.** Khung kính trượt từ dưới lên, bo 28 ở hai góc trên, có vạch kéo nhỏ ở giữa. Dùng cho thẻ giải thích chữ khó và khung dưới bản đồ Sổ đất.

**`FieldRectEditor`.** Khung chữ nhật trên bản đồ có 4 nút góc, 4 nút giữa cạnh và nút xoay, để chọn ruộng ở bước cài đặt. Ruộng không vuông dùng `FieldPolygonEditor`: nút ở mỗi góc, dấu + giữa cạnh để thêm góc. Cách dùng ở mục 8.10.

**`ProgressGradient`.** Thanh tiến độ bo tròn, cao 40. Một dải màu chạy suốt thanh như thanh nhiệt độ của mẫu, theo màu lúa từ non tới chín: `#6FA35A` → `lime` → `#E9C85E` → `#D99A45` (token `seasonBar`). Phần đã qua tô đậm; phần chưa tới cùng dải màu nhưng tối hơn, có sọc mảnh. Có vạch đứng nét đứt đánh dấu "hôm nay". Số ngày to đặt giữa ngay trên vạch; bên còn trống ghi "còn khoảng 19 ngày nữa là gặt" để thẻ không trống một nửa. Lấy theo thanh nhiệt độ của thẻ Weather và thanh "Predicted Harvest". Dùng cho tiến độ vụ. Thanh này chỉ nói về thời gian, nên không đổi màu theo tình trạng ruộng.

**`SegmentTicks`.** Hàng vạch đứng nhỏ, vạch đã qua màu `lime`. Lấy theo thanh tiến độ phân tích ở màn hình thứ ba. Dùng khi chờ AI soạn 3 cách làm.

**`MapBubble`.** Bong bóng trắng bo 12, có mũi nhọn, biểu tượng và chữ `textOnLight`. Dùng ghi tên thửa trên bản đồ. Nhãn ruộng xung quanh dùng chữ trắng nhỏ, không có bong bóng.

**`CircleButton`.** Nút tròn trắng 44 (quay lại, về vị trí của tôi). Đặt ở góc trên.

**`TermText`.** Chữ khó gạch chân chấm (mục 10), màu `textPrimary`. Chạm vào mở thẻ giải thích từ dưới lên.

**`ConfidenceDot`.** Chấm tròn 10 cạnh một con số, màu theo độ tin cậy: xanh lá `ok` là chắc, vàng `watch` là vừa, đỏ `act` là chưa chắc, xám là chưa rõ. Màu không đứng một mình: chạm vào chấm thì hiện "Chắc cỡ nào: … (lý do)", và tab nào có chấm thì có dòng chú thích `ConfidenceLegend` "Chấm cạnh số: ● chắc ● vừa ● chưa chắc". Ô "Chưa có số" thì không có chấm. Chip "chắc: …" trên thẻ đồ thị dùng cùng màu.

**`ShimmerCard`.** Thẻ kính rỗng có vệt sáng chạy ngang, dùng lúc tải lần đầu thay cho vòng xoay (mục 9).

**`TapToExpand`.** Bọc một thẻ hay một dòng: chạm vào thì mở phần chi tiết ngay bên dưới, chạm lần nữa thì thu lại. Nút chọn và chữ gạch chân bên trong vẫn nhận chạm của chúng. Đi kèm `ExpandHint` (mũi tên ⌄ màu `textSecondary`, xoay lên khi mở). Dùng cho nguyên tắc 5.

## 7. Thanh điều hướng dưới

Lấy nguyên kiểu của mẫu: thanh kính hình viên thuốc nổi, cách đáy và hai bên 16, cao 68, màu `glassBar`, làm mờ 24.

```
┌──────────────────────────────────────────────────┐
│  ⌂         ⟲          ( ◉ )        ▤         ▦   │
│ Hôm nay  Sơ đồ vụ    nút giữa   Tình trạng Sổ đất│
└──────────────────────────────────────────────────┘
```

- 4 tab, 2 bên trái, 2 bên phải: **Hôm nay**, **Sơ đồ vụ**, **Tình trạng cây** (chữ dưới biểu tượng ghi "Cây"), **Sổ đất**.
- Tab đang mở: biểu tượng và chữ trắng hẳn. Tab khác: `textMuted`.
- **Nút giữa:** tròn 60, nền `lime`, biểu tượng `onLime`, nhô cao hơn thanh. Mẫu dùng nút này để quét lá; app mình không chụp ảnh (nông hộ nhập ít nhất), nên **nút giữa mở màn hình 3 cách làm**. Chưa tới mốc quyết định thì nút mờ đi, bấm vào thì báo ngày mốc mở.
- Tới mốc quyết định mà chưa chọn cách làm thì có chấm `lime` nhỏ trên biểu tượng Sơ đồ vụ.

## 8. Từng màn hình

Thứ tự các phần trong mỗi màn hình theo bản demo HTML. Số trong khung chỉ để minh họa bố cục; màn hình lấy số thật từ kết quả của ngày (`DayResult`). Dòng nào ghi **[thêm từ mẫu]** là phần bản demo chưa có.

### 8.1. Đầu mỗi tab (chung cho 4 tab)

```
 ┌ 📍 Thửa mẫu · 0,3 ha ▾ ┐           ● Cần để ý
 Ruộng nhà mình · 1/10
```

- Chip kính bên trái: tên thửa và diện tích (theo chip "Yorkshire, UK" của mẫu). Có nhiều thửa thì bấm chip để đổi thửa **[thêm từ mẫu]**. Tài liệu ý tưởng cho phép một người có vài thửa.
- Bấm chip mở **cài đặt nhỏ** (khung kính trượt từ dưới lên, cuộn được): những gì nông hộ đã báo (cây, ngày gieo, nhãn "nông hộ báo"), Chữ to, **giờ nhận bản tin sáng** (một dòng như "Chữ to", bên phải ghi giờ đang dùng, ví dụ "5:30"; chạm vào thì mở đồng hồ chọn giờ 24 giờ, màu `lime`), ưu tiên, Chọn lại ruộng. Không có tab hay nút cài đặt riêng.
- Bên phải: `StatusChip` tình trạng ruộng hôm nay.
- Dòng nhỏ dưới: ngày hôm nay (ở chế độ demo là ngày đang tua tới), kèm ⌄. Chạm vào thì hiện "Số liệu tính đến: thời tiết 7/10, ảnh vệ tinh 5/10".

### 8.2. Hôm nay (bố cục theo màn hình thứ nhất của mẫu)

Thứ tự theo bản demo: tiến độ vụ → mốc quyết định (nếu đang mở) → việc hôm nay → bệnh cây → vệ tinh vừa kiểm → số liệu tính đến ngày nào.

```
 ╭────────────────────────────────────────────╮
 │ 🌾 Lúa · Đẻ nhánh                ngày 35/95 │   ← GlassCard, chỗ thẻ Weather của mẫu
 │              35                            │   ← display, như "22°"
 │ nảy mầm  đẻ nhánh ┆ làm đòng  trổ   chín     │   ← tên giai đoạn, như hàng 20°…27°
 │ ███████████████▌┆░░░░░░░░░░░░░░░░░░░░░░░   │   ← ProgressGradient
 │ 27/8            1/10                  30/11 │   ← ngày, như hàng 9 AM…1 PM
 │ Lúa Thu Đông                                │
 ╰────────────────────────────────────────────╯
 ╭────────────────────────────────────────────╮   [thêm từ mẫu] hàng Humidity/Clouds/UV
 │ 💧 Mưa 10 ngày │ 🌡 Thiếu nước │ ☀ Ngày nóng  │   ← StatRow, chạm vào thì mở tab
 │     12 mm      │    26 mm      │   0 ngày     │     Tình trạng cây
 │ mọi năm 45 mm  │               │  mọi năm 1   │
 ╰────────────────────────────────────────────╯
 ( ◆ Đã đến lúc chọn cách làm vụ tới  [Xem 3 cách] )   ← chỉ khi mốc đang mở; viên lime
 Việc hôm nay
 ╭────────────────────────────────────────────╮
 │ ● Chuẩn bị                               ⌄ │   ← chạm vào thẻ thì mở ra tại chỗ
 │ Cho nước vào ruộng                          │   ← title
 │ Mưa ít hơn mọi năm.                         │   ← câu đầu của lý do
 │ (mở ra: lý do đầy đủ, IndexTag, Chắc cỡ nào)│
 │ Chọn cách làm (chọn trước khi bắt đầu):     │
 │ ( Bơm nước vào hôm nay               )      │   ← OptionButton
 │ ( Chờ triều lên, mở cống lấy nước    )      │
 │ ( Không làm lần này                  )      │
 ╰────────────────────────────────────────────╯
 Bệnh cây
 (⚠ Dễ bị bạc lá trong tuần này              )    ← AlertPill, như "Irrigation Needed";
 (  Mưa to, gió mạnh, lúa đang làm đòng…     )      chạm vào mở thẻ bệnh
 Vệ tinh vừa kiểm
 ╭────────────────────────────────────────────╮
 │ 6/10  Kiểm việc: cho nước vào ruộng         │   ← dòng ngày + chữ, như feed của demo
 │       Đã làm (chắc): "Bơm nước vào hôm nay" │
 ╰────────────────────────────────────────────╯
```

- Thẻ việc: thu lại thì có mức, tên việc, câu đầu của lý do, dòng nhắc "Chọn cách làm trước khi bắt đầu. Vệ tinh sẽ tự kiểm." và các nút chọn. Chạm vào thẻ thì mở ra lý do đầy đủ, chỉ số đã dùng và "Chắc cỡ nào" (bỏ nút "Vì sao?").
- Chưa có bản dự báo: thẻ thời tiết vẫn hiện, ghi "Chưa có bản dự báo mới." Vệ tinh chưa thấy gì mới trong 2 tuần: mục "Vệ tinh vừa kiểm" ghi "Hai tuần qua vệ tinh chưa thấy gì mới trên ruộng."
- Ngày không có việc: thẻ kính "Hôm nay chưa có việc gấp. App sẽ báo trong bản tin sáng khi có việc."
- Ngày không có nguy cơ bệnh: thẻ kính "Hôm nay không có nguy cơ bệnh đáng lo." Bệnh mức theo dõi (báo đầu vụ) hiện thành thẻ kính nhỏ, không có viên cảnh báo.
- Việc mức khẩn: viên cảnh báo màu "Làm ngay" đặt **trên cùng**, trước thẻ tiến độ.
- Nút bật "Chữ to, biểu tượng việc" của bản demo chuyển vào màn hình cài đặt.

### 8.3. Sơ đồ vụ (không có trong mẫu, dựng bằng cùng thành phần)

Thứ tự theo bản demo: chọn vụ → tên vụ và chú thích → luồng các bước → ghi chú.

```
 ( Lúa Thu Đông ) ( Lúa chịu mặn, gieo sớm )        ← SeasonChips, vụ đang xem tô lime
 ╭────────────────────────────────────────────╮
 │ Lúa Thu Đông                    ngày 35/95 │
 │ ✓ đã làm  ● đang ở đây  ○ sắp tới  ◆ chọn vụ tới ⌄│   ← chạm thì mở: cách đọc sơ đồ và nhánh
 ╰────────────────────────────────────────────╯
 ╭────────────────────────────────────────────╮
 │ ✓ Làm đất          xong · 24/8              │   ← đã qua: đường nối liền màu lime
 │ ✓ Gieo sạ          xong · 27/8              │
 │ ● Đẻ nhánh  ╭──────────────────────────╮   │   ← đang ở đây: ô glassTile, viền lime
 │             │ ĐANG Ở ĐÂY · ngày 35/95  │   │
 │             │ dễ nhiễm: đạo ôn         │   │   ← nhãn vàng nhỏ
 │             ╰──────────────────────────╯   │
 │ ✓ Cho nước vào ruộng   1/10                 │   ← việc gắn vào bước
 │   Đã chọn: Bơm nước vào hôm nay             │
 │   [✓ Đã làm (chắc), vệ tinh thấy nước lên]  │   ← ô kết quả tự kiểm, nền mint
 │ ○ Làm đòng         dự kiến 9/10             │   ← sắp tới: nét đứt, chữ mờ
 │ ◆ Chọn cách làm vụ Đông Xuân  dự kiến 8/11  │   ← hình thoi lime
 │   A Lúa Đông Xuân  ━━━━━━━━┅┅┅┅▒▒▒          │   ← biểu đồ 3 nhánh
 │   B Lúa chịu mặn   ━━━━━━━┅┅┅┅▒▒▒           │
 │   C Đậu xanh       (mờ, khóa: …)            │
 │   Liền: chọn thật · đứt: tạm tính · mờ: xác suất│
 │ ○ Gặt              dự kiến 30/11            │
 ╰────────────────────────────────────────────╯
 Việc sắp tới chỉ hiện khi đã có trong dự báo.
```

- Biểu đồ 3 nhánh: mỗi cây một màu (lúa `lime`, đậu xanh `#C9A27A`, bắp `#E8B04A`). Khoảng ruộng bỏ trống vẽ nét chấm, có chữ "nghỉ 15 ngày". Nhánh khóa vẽ mờ, kèm lý do.
- Bước đang mở mà chưa chọn: nút `lime` "Chọn cách làm" hoặc "Xem 3 cách" ngay trong bước.

### 8.4. Tình trạng cây (không có trong mẫu)

Thứ tự theo bản demo: chọn vụ → tên vụ → 3 ô số → độ xanh → mưa → bệnh trong vụ → việc trong vụ.

```
 ( Lúa Thu Đông ) ( … )                              ← SeasonChips
 ┌──────────┐ ┌──────────┐ ┌──────────┐
 │ Tiến độ  │ │[[Nhiệt   │ │ Ngày nóng│              ← StatTile ×3, như ô Soil/Water/Health
 │ −2 ngày  │ │ tích lũy]]│ │ >35 °C   │
 │ chậm hơn │ │ 578      │ │ 0        │
 │ dự kiến  │ │ dự kiến  │ │ mọi năm 1│
 └──────────┘ └──────────┘ └──────────┘
 ╭ [[Độ xanh]] theo tuần ─────── chắc: thấp ──╮
 │ 10┤      ╱‾‾‾●vụ này                        │   ← lime: vụ này
 │  5┤ ┄┄┄╱┄┄┄┄┄┄┄┄┄┄┄┄┄ mọi năm                 │   ← trắng nét đứt: mọi năm
 │  0┼──T1─────T7─────T14                      │
 │ Tuần 5 · vụ này 6,1 · mọi năm 6,6           │   ← dòng đọc số, đổi khi chạm vào tuần
 ╰────────────────────────────────────────────╯
 ╭ Mưa theo tuần ──────────────── chắc: vừa ──╮
 │  ▁▃▅▂  (cột lime)   ─ mọi năm (vạch trắng)  │
 │ Tuần 5 · vụ này 12 mm · mọi năm 45 mm       │
 ╰────────────────────────────────────────────╯
 ╭ Bệnh trong vụ ─────────── số ngày có nguy cơ╮
 │ Bạc lá  ▓▓▓▓░░░░░░░░  4 chuẩn bị · 0 khẩn   │   ← thanh vàng/đỏ/kính
 │ giai đoạn dễ nhiễm: bạc lá, khô vằn         │
 ╰────────────────────────────────────────────╯
 ╭ Việc trong vụ ─────────────────────────────╮
 │ Việc đã báo 3 │ Đã chọn cách làm 2 │ Vệ tinh đã kiểm 1 │
 ╰────────────────────────────────────────────╯
 Chạm vào biểu đồ để xem số từng tuần.
```

- Mỗi thẻ có chip "chắc: cao / vừa / thấp" ở góc phải, chạm vào thì xem lý do.
- Ô số có chấm độ tin cậy (`ConfidenceDot`) ở góc; cuối tab có dòng chú thích màu.
- Thẻ nào chưa có số vẫn hiện, ghi "Chưa có số"; không vẽ đồ thị giả.
- Thẻ **So với ruộng bên cạnh** (tài liệu ý tưởng mục 3.4), ngay sau đồ thị độ xanh: câu chính "Ruộng mình kém xanh hơn" (màu `watch`), "Xanh ngang ruộng bên cạnh" hay "Ruộng mình xanh hơn"; dòng "chênh −2 trên thang 10" (cùng thang với đồ thị độ xanh); dòng "86% ruộng quanh đây cũng trồng lúa"; lý do nhỏ (so với bao nhiêu ruộng, ảnh ngày nào); chip độ tin cậy. Ngưỡng "kém hơn" lấy từ kho tri thức (`indicators.peer_ndvi_gap.warn_below`).
- Mục **Vệ tinh vừa kiểm** ở tab Hôm nay: sang vụ mới thì có dòng "Kiểm cách làm đã chọn: lúa" kèm "Đúng như đã chọn…", "Khác với đã chọn…" hay "Đã qua ngày gieo dự kiến … mà chưa thấy ruộng được gieo".
- Thẻ nguy cơ bệnh: chạm vào thì mở cách đọc thanh (dài theo số ngày, màu theo mức). Không có bệnh nào thì ghi "Hôm nay không có nguy cơ bệnh đáng lo."
- Nhãn chuyên môn gạch chân chấm (`TermText`), mở thẻ giải thích.
- **[thêm từ mẫu]** Số lớn nhất của mỗi biểu đồ đặt trên đầu thẻ, cỡ `number`, như "3.4 tons" của mẫu (ví dụ "6,1 trên 10").

### 8.5. Sổ đất (bố cục theo màn hình thứ hai của mẫu)

Nội dung theo bản demo: trạng thái đất → 15 vụ gần nhất → từng dòng. Bố cục theo mẫu: bản đồ ở trên, khung kính ở dưới.

```
 [ảnh vệ tinh của thửa, viền nét đứt trắng]        ← [thêm từ mẫu] bản đồ thửa
              ╭────────────╮
              │ 🌾 Thửa mẫu │                       ← MapBubble
              ╰─────v──────╯
 ruộng bên cạnh                     ruộng bên cạnh  ← nhãn chữ trắng nhỏ
                                              (◎)  ← nút về đúng thửa
 ╭────────────────────────────────────────────╮    ← khung kính kéo lên được
 │ Sổ đất của thửa      ● Đất làm liên tục lâu năm│
 │ App tự lập từ ảnh vệ tinh từ 2015 tới nay.  │
 │ Không chấm điểm sức khỏe đất.               │
 │ 15 vụ gần nhất                              │
 │ ▮▮▮•▮▮•▮▮•▮▮•▮▮▮                            │   ← mỗi vụ một ô màu theo cây, chấm đỏ: đốt rơm
 │ ■ Lúa  ■ Đậu xanh  ■ Bắp  ● Có đốt rơm      │
 │ ┌──────────┐ ┌──────────┐ ┌──────────┐      │   ← StatTile ×3, như Soil/Water/Health
 │ │ Lúa liền │ │ Ngày nghỉ│ │ Đốt rơm  │      │
 │ │ nhau     │ │ mỗi năm  │ │ 15 vụ gần│      │
 │ │ 9 vụ     │ │ 15 ngày  │ │ 4 lần    │      │
 │ └──────────┘ └──────────┘ └──────────┘      │
 │ Từng dòng                                   │   ← danh sách như bản demo, mỗi dòng
 │ Cây màu 5 năm  5 năm qua chưa có vụ đậu…    │     có IndexTag nguồn (FIRMS, SoilGrids…)
 │ Nền đất        Đất sét nặng, hơi chua.      │
 │                (ước tính cả vùng)           │
 ╰────────────────────────────────────────────╯
```

- **Không có ô phần trăm "sức khỏe đất"** (mục 3.1: không chấm điểm đất). Trạng thái đất ghi bằng chữ, 3 mức.
- Bản đồ chỉ để xem. Sửa ranh thửa ở màn hình cài đặt.
- Chạm "Sổ đất của thửa" thì mở ra hai câu: sổ lập từ đâu, ngưỡng 3 mức chưa có nguồn.
- Từng dòng: dòng đã có số hiện riêng, kèm `IndexTag` nguồn. Các dòng chưa có số gộp thành một dòng "Đang chờ số: …"; chạm vào thì mở ra từng dòng, mỗi dòng ghi "Chưa có số" và nguồn sẽ dùng.

### 8.6. Thẻ việc, thẻ cảnh báo, thẻ bệnh (bố cục theo màn hình thứ ba của mẫu)

Mở khi chạm vào việc, viên cảnh báo, thông báo hay widget. Nội dung theo bản demo, từ trên xuống:

1. Đầu màn hình: nút tròn quay lại, tên màn hình ("Thẻ việc", "Thẻ cảnh báo", "Thẻ bệnh").
2. **Chỉ thẻ bệnh, [thêm từ mẫu]:** khung ảnh bệnh ở giữa, bo 24, 4 góc khung trắng như khung quét lá của mẫu. Nền là chính ảnh đó làm mờ mạnh. Chưa có ảnh rõ quyền dùng thì để khung trống ghi "Chờ ảnh".
3. `GlassCard`: chip mức (Theo dõi / Chuẩn bị / Khẩn); tiêu đề; **Lý do** (thẻ bệnh: **Vì sao app báo**), chữ khó gạch chân; hàng `IndexTag` các chỉ số đã dùng.
4. Chỉ thẻ bệnh: **Bệnh này là gì**, **Nhìn thế nào**, **Nên làm ngay** (danh sách), **Nếu đã thấy bệnh**. Không có tên thuốc, liều thuốc.
5. **Chắc cỡ nào:** mức và lý do.
6. `GlassCard` **Chọn cách làm:** dòng nhắc "Chọn trước khi bắt đầu làm. Không phải quay lại bấm Đã làm: vệ tinh tự kiểm." Rồi các `OptionButton`, mỗi nút có dòng nhỏ "vệ tinh kiểm: mặt nước tăng". Đã chọn thì nút đó tô `lime`, có chữ "đã chọn". Dưới cùng là ô kết quả tự kiểm (nền `mint` nếu khớp, nền vàng nếu khác).
7. Việc khẩn và bệnh: nút `glassBar` rộng hết hàng "Gọi khuyến nông" ở đáy màn hình, như nút "Cancel" của mẫu.

### 8.7. Màn hình 3 cách làm

Nội dung theo bản demo:

```
 (←)  3 cách làm · Vụ Đông Xuân
 Xếp theo ưu tiên của bạn: An toàn là chính. Hạng 1: cách B.
 ┌──────────┐ ┌──────────┐ ┌──────────┐
 │    A     │ │    B     │ │    C     │    ← 3 ô chọn; ô đang xem viền lime; ô khóa mờ
 │ Lúa Đông │ │ Lúa chịu │ │ Đậu xanh │
 │ Xuân     │ │ mặn      │ │          │
 │cách đang │ │          │ │          │
 │   làm    │ │          │ │          │
 └──────────┘ └──────────┘ └──────────┘
 ╭ Cách B: Lúa chịu mặn, gieo sớm ────────────╮
 │ Vì sao nên làm   (mỗi dòng + IndexTag)      │
 │ Được gì                                     │
 │ Lợi để lại cho đất            [sổ đất]      │
 │ Rủi ro                                      │
 │ Cần chuẩn bị                                │
 │ Ruộng bỏ trống                              │
 │ Chắc cỡ nào                                 │
 │ [        Chọn cách B        ]  ← nút lime   │
 ╰────────────────────────────────────────────╯
 ╭ Code đã kiểm 6/6 luật ─────────── ● Đạt ──╮   ← bấm để xem 6 luật
 ╰────────────────────────────────────────────╯
 Chỉ vụ kế tiếp được chọn thật. Các vụ sau là tạm tính.
```

- **[thêm từ mẫu]** Đầu thẻ có thanh lịch nhỏ kiểu `ProgressGradient`: gặt → bỏ trống → gieo → gặt vụ tới.
- Khi app đang chờ AI soạn: dùng màn hình chờ ở mục 8.9.

### 8.8. Thẻ giải thích chữ khó

Khung kính trượt từ dưới lên (theo bản demo), nền phía sau tối lại:

- Tên thường gọi trước, tên chuyên môn sau: "Độ xanh của ruộng (NDVI)".
- 1–2 câu giải thích.
- Ô nền `mint`: "Ruộng nhà mình: tuần này ruộng xanh 6,1 trên 10. Mọi năm cùng lúc khoảng 6,6."
- Nút "Đóng".

### 8.9. Màn hình chờ AI soạn 3 cách làm (theo màn hình thứ ba của mẫu)

Nền ảnh ruộng làm mờ mạnh. Giữa là khung có 4 góc trắng, trong là hình minh họa ruộng. Dưới khung là `SegmentTicks` và viên `limeSoft` "✦ Đang soạn 3 cách làm". Nút dưới cùng: "Để sau". Chờ quá lâu hoặc mất sóng thì app dùng kết quả lưu sẵn (mục 4.4), không bắt nông hộ chờ.

### 8.10. Cài đặt lần đầu

4 bước như bản demo. Đầu mỗi bước có dòng nhỏ "Bước 1/4 · Chọn ruộng", tiêu đề `title`, một câu giải thích.

**Bước 1. Chọn ruộng (khung chữ nhật thay cho tô ô lưới)**

```
 Bước 1/4 · Chọn ruộng
 Ruộng tôi ở đây
 ╭────────────────────────────────────────────╮
 │ ( 🔍 Tìm xã, ấp…                     )      │   ← ô tìm, như "Type name field" của mẫu
 │                                            │
 │           ●──────────○──────────●   ↻      │   ← ↻ nút xoay
 │           │                     │          │
 │           ○     ruộng nhà mình  ○          │   ← khung chữ nhật, nền lime 20%
 │           │                     │          │
 │           ●──────────○──────────●          │
 │                                  (◎)       │   ← về vị trí của tôi
 ╰────────────────────────────────────────────╯
 Khoảng 1,2 công (0,12 ha)                         ← diện tích cập nhật khi kéo
 [ Vẽ lại ]          [ Xong, đây là ruộng nhà tôi ]
```

1. Mở bước này, app xin quyền vị trí (một câu giải thích: "Để mở bản đồ đúng chỗ ruộng nhà mình"). Có vị trí thì bản đồ vệ tinh bay tới chỗ điện thoại đang đứng, phóng đủ gần để thấy bờ ruộng, có chấm xanh "Tôi đang ở đây".
2. Không cho quyền, hoặc không lấy được vị trí: bản đồ mở ở giữa tỉnh đặt thửa mẫu, ô tìm xã, ấp hiện sẵn.
3. Nông hộ lia, phóng to, thu nhỏ bản đồ như bình thường. Nút (◎) đưa bản đồ về vị trí hiện tại.
4. **Chạm một lần vào ruộng nhà mình** thì hiện khung chữ nhật đặt giữa chỗ chạm, cỡ ban đầu khoảng 1 công **[chưa xác minh cỡ mặc định hợp lý]**. Khi đã có khung, chạm chỗ khác không tạo khung mới. Muốn làm lại thì bấm "Vẽ lại".
5. Sửa khung như kéo hình trong Word:
   - **4 nút tròn ở 4 góc:** kéo để đổi cả chiều dài và chiều rộng, góc đối diện đứng yên.
   - **4 nút tròn nhỏ hơn ở giữa 4 cạnh:** kéo để đổi một chiều.
   - **Nút xoay ↻** trên cạnh trên: kéo vòng để xoay khung cho khớp hướng bờ ruộng (ruộng ít khi nằm đúng hướng bắc nam).
   - **Kéo bên trong khung:** dời cả khung.
   - Khi đang kéo một nút, bản đồ không lia theo.
6. Nút tròn trên khung: trắng, viền `lime`, đường kính 22. Vùng chạm thật rộng 48 để ngón tay to vẫn bấm trúng. Khung viền trắng 2 px, nền `lime` độ đục 20%.
7. Dưới bản đồ, diện tích cập nhật ngay khi kéo, ghi theo công và ha.
8. Khung nhỏ quá (dưới 1 ô ảnh vệ tinh 30 m) hay lớn quá (trên 5 ha) **[chưa xác minh ngưỡng]**: dòng diện tích đổi màu vàng, kèm một câu nhắc. Vẫn cho bấm "Xong".
9. Bản đồ đang xa (sau khi tìm cả một xã) mà nông hộ chạm vào ruộng: bản đồ phóng gần tới chỗ chạm trước, rồi mới đặt khung, để khung không bị nhỏ xíu.

**Ô tìm địa chỉ.** Nằm trong thẻ kính trên cùng, dưới câu giải thích. Gõ tên xã, ấp, huyện rồi bấm tìm (nút → hoặc phím tìm trên bàn phím). Hiện tối đa 5 kết quả ngay dưới ô; chạm một kết quả thì bản đồ thu vừa nơi đó (hoặc phóng tới mức 17 nếu nơi đó không có khung bao). Không tìm thấy hay mất mạng thì hiện một câu ngắn dưới ô.
- Dịch vụ: Photon (photon.komoot.io), dự phòng Nominatim (nominatim.openstreetmap.org). Cả hai dùng dữ liệu OpenStreetMap, miễn phí, không cần khóa. Photon đứng trước vì có mạng chặn Nominatim. Đổi thứ tự lúc build: `--dart-define=GEOCODER=nominatim`.
- Theo điều khoản Nominatim: chỉ tìm khi bấm (không gợi ý theo từng chữ gõ), tối đa 1 lần mỗi giây, ghi tên app trong User-Agent, nhớ kết quả đã tìm, ghi "© OpenStreetMap contributors" cạnh dòng nguồn Esri.
- Chỉ tìm trong Việt Nam.

**Ruộng không vuông: "Sửa từng góc".** Khung chữ nhật hợp với phần lớn thửa. Thửa méo, hình thang hay nhiều góc thì bấm nút chữ "Sửa từng góc" trong thẻ dưới cùng. Khung đổi thành hình nhiều góc, bắt đầu từ 4 góc của khung:
- **Kéo nút tròn ở góc:** chỉ góc đó di chuyển.
- **Kéo dấu + nhỏ ở giữa cạnh:** thêm một góc mới tại đó rồi kéo tiếp, để ôm bờ cong hay bờ gãy khúc.
- **Giữ lâu một góc:** bỏ góc đó. Luôn giữ ít nhất 3 góc.
- **Kéo bên trong hình:** dời cả hình.
- Diện tích tính lại ngay khi kéo. "Vẽ lại" xóa hình và quay về bước chạm vào ruộng.
- Dấu +: tròn trắng viền `lime`, đường kính 20, hơi trong. Vùng chạm vẫn rộng 48.

Kết quả lưu là các góc của khung hoặc của hình nhiều góc (kinh độ, vĩ độ), theo thứ tự đi quanh ruộng. App tự suy ra các ô 30 m nằm trong khung để pipeline dùng như cũ. Cần thêm trường ranh thửa vào hợp đồng thửa (`contracts/field.example.json`), xem bảng việc.

**Bước 2. Cây đang trồng.** Thẻ kính: "Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng 27/8. Có vẻ đang trồng lúa." Hai nút: `lime` "Đúng, ruộng lúa", kính "Không phải".
- Bấm "Không phải": màn "Ruộng đang trồng cây gì?" với 3 nút Đậu xanh, Bắp, Cây khác. App chỉ ghi lại là "nông hộ báo" (hiện trong cài đặt nhỏ), chưa đổi cách tính: bản nộp chỉ chạy cho ruộng lúa.
- Vệ tinh chưa rõ ngày gieo: màn "Gieo khoảng tuần nào?" với 4 nút "Trong 2 tuần qua", "2 tới 4 tuần trước", "1 tới 2 tháng trước", "Hơn 2 tháng trước", mỗi nút ghi khoảng ngày bên dưới. Có chữ "Không nhớ, để vệ tinh tự tìm" để bỏ qua. App lưu ngày giữa khoảng, nhãn "nông hộ báo", không ghi đè ngày vệ tinh thấy.

**Bước 3. Ưu tiên.** Hai `OptionButton` lớn: "An toàn là chính · ít rủi ro" và "Lời nhiều là chính · chịu rủi ro hơn". Nút "Tiếp".

**Bước 4. Đưa trợ lý ra màn hình chính.** Tiêu đề "Để báo mặn về, báo việc cần làm". Ảnh xem trước widget. Hai nút: "Cho phép gửi thông báo", "Đưa ra màn hình chính" (gắn widget sau một lần bấm). Xong cả hai thì vào tab Hôm nay.

### 8.11. Thông báo và widget

- **Thông báo: hướng A.** Dùng kiểu chuẩn của Android, không tự vẽ khung (khung tự vẽ dễ vỡ chữ trên máy của nhiều hãng). Biểu tượng nhỏ là hình lá một màu (`res/drawable/ic_stat_tro_ly.xml`).
  - Tiêu đề có chữ mức đứng sau: "Bản tin sáng 20/2 · Cần để ý", "Làm ngay · Dễ bị bạc lá vi khuẩn". Màu nhấn theo mức: xanh lá `#5E8C3A`, vàng `#C98A1E`, đỏ cam `#D2553A` (đậm hơn màu trong app cho dễ thấy trên khay sáng). Màu luôn đi kèm chữ.
  - Ảnh nhỏ bên phải: biểu tượng việc trên nền tròn `lime` (vẽ từ cùng biểu tượng của app), ảnh bệnh với tin bệnh, biểu tượng 3 nhánh với mốc quyết định.
  - Dòng phụ cạnh tên app: "Lúa Đông Xuân · ngày 45/95". Bản tin và thông báo ghim có thanh tiến độ vụ.
  - Bản tin sáng kéo xuống thành từng dòng, chữ đầu dòng in đậm: Hôm nay, Ruộng, Bệnh, Trời, Số liệu tính đến. Thu gọn chỉ hiện việc và "thêm N mục".
  - Tin bệnh kéo xuống hiện ảnh bệnh lớn. Nút phương án do Android vẽ; nút trên widget dùng nhãn ngắn (trường `short` của phương án).
- **Widget: kiểu ảnh ruộng.** Jetpack Glance (`TroLyWidget.kt`). Nền là ảnh ruộng (`res/drawable-nodpi/widget_nen.webp`, cắt từ `nen-tren-cao.webp`) phủ lớp tối `#C7151B0C`, bo 26, chữ trắng. Việc chính chữ to, có biểu tượng trong ô tròn `lime`. Chip mức nền màu đặc kèm chữ.
- Widget tự đổi bố cục theo cỡ:
  - 2×2 (hẹp hơn 250dp): vòng tiến độ vụ có số ngày ở giữa, tên việc, chip mức.
  - 4×2: tên cây, giai đoạn, ngày trong vụ, chip mức; việc chính kèm dòng bệnh (hay lý do); giờ cập nhật và nút phương án đầu.
  - 4×3 (cao từ 200dp): tên vụ, việc chính, thanh tiến độ có "Gieo …" và "Gặt ~…", ô bệnh có ảnh, ô thời tiết 3 ngày tới, đủ 3 nút phương án.
- Chạm từng vùng của widget: thanh tiến độ → Sơ đồ vụ, dòng việc → thẻ việc (tới mốc thì 3 cách làm), dòng cảnh báo bệnh → thẻ bệnh, nơi khác → mở app. Nút phương án chạy nền, lưu lựa chọn, không mở app.
- Biểu tượng việc (N2): ô tròn `glassTile`, hình `lime`, đặt trước chip mức trên thẻ việc. Loại việc lấy từ trường `icon` của mẫu việc: `nuoc`, `nuoc_ngot`, `bon_phan`, `phun`, `gat`, `gieo`, `lam_dat`, `tham_dong`; loại lạ dùng biểu tượng chung.

### 8.12. Tên app và biểu tượng

- Tên hiện dưới biểu tượng: **FieldMate** (tạm). Tên dự án trong bài nộp vẫn là "Trợ lý mùa vụ".
- Biểu tượng: bông lúa cong, vòng quỹ đạo và chấm vệ tinh, trên nền xanh ngọc đậm chuyển màu; lúa chuyển lime sang xanh lục, chấm xanh lơ. Chi tiết, màu và file: `docs/03-thiet-ke/logo/README.md`.

## 9. Trạng thái đặc biệt

| Trạng thái | Cách hiện |
|---|---|
| Chưa có số liệu | Thẻ ruộng ghi "Chưa có số liệu", biểu tượng mây gạch; không vẽ thanh tiến độ rỗng |
| Mất sóng, số cũ hơn 2 ngày | Chip vàng trên cùng: "Chưa cập nhật được, mở app khi có sóng" |
| Đang dùng file mẫu | Chip "Số liệu mẫu" cố định ở đầu màn hình (đã có trong code: `usingSampleDataProvider`) |
| Độ tin cậy thấp | Số vẫn hiện, kèm chữ "chắc: thấp"; không làm mờ số |
| Đang tải lần đầu | Thẻ kính rỗng, có vệt sáng chạy ngang; không dùng vòng xoay giữa màn hình |

## 10. Ghi chú cho người code (Flutter)

- Token đặt trong `app/lib/ui/theme/` (`colors.dart`, `typography.dart`, `glass.dart`), gói thành một `ThemeExtension` để màn hình gọi `context.tokens`. Theme là file dùng chung: báo nhóm trước khi sửa.
- Kính mờ dùng `BackdropFilter.grouped` trong một `BackdropGroup` (đặt sẵn trong `AppBackground`): các thẻ cùng màn hình làm mờ chung một lần, nhẹ hơn nhiều so với mỗi thẻ làm mờ riêng (bản đầu chỉ tô màu đục, chữ kém nổi so với mẫu). Các lớp làm mờ chồng lên nhau (thanh điều hướng đè lên thẻ) thì dùng `BackdropFilter` thường. Kiểm trên máy ảo cấu hình thấp trước khi quay video.
- Chữ hiển thị để trong `lib/l10n/app_vi.arb`, không viết cứng.
- Biểu tượng: kiểu tròn của Material, có sẵn trong Flutter (`Icons.*_rounded`), cho giống nét tròn của mẫu.
- Widget màn hình chính (Kotlin) dùng cùng mã màu: nền ảnh ruộng phủ lớp tối, chữ trắng, nút `lime` (mục 8.11).
