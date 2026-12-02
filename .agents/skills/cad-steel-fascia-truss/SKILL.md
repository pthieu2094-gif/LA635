---
name: cad-steel-fascia-truss
description: Triển khai hệ giàn thép fascia & xà gồ cho mọi dự án: bước thanh đứng 1500–1800 mm ưu tiên khoang chẵn (hỏi User nhịp biên), thép góc V cho tất cả end bay (trên & dưới), Sagrod D12 dày 12mm (bay <= 6.5m mặc định 1 hàng, bay > 6.5m hỏi User), bản mã ANGLE, STRU_BOLT 2-Pass (M12 / t_gusset + t_purlin), né bản mã đầu cột, xóa sạch tim đứng dư 32 Gridline, chỉnh LEADER và kiểm tra chéo 8 điểm.
---

# SKILL: HỆ GIÀN THÉP FASCIA & LIÊN KẾT BULÔNG (`STRU_BOLT` / `STRU_NUT`)

> Kích hoạt khi dựng hoặc làm lại giàn thép fascia (`V50` / thép góc V), thanh biên trên/dưới, thanh xiên/đứng, end bay (đầu vươn), Sagrod, bản mã góc (`ANGLE`), bulông liên kết `STRU_BOLT` / `STRU_NUT`, và kiểm tra đối xứng nửa nhịp.
>
> **Quy tắc thông số:** Luôn đọc tiết diện giàn, bề dày thành xà gồ (`t_purlin`), bề dày bản mã (`t_gusset`), cỡ bulông (`<d_bolt>`) và bề rộng bản mã đầu cột (`w_colPlate`) từ hồ sơ kết cấu / mặt dựng mẫu của dự án hiện tại trước; các giá trị số bên dưới là **mặc định tham chiếu chuẩn ATAD** (`V-50x1.5`, `t_purlin = 1.5 mm`, `t_gusset = 5.0 mm`, `M12`, `Sagrod D12`).

---

## 1. QUY TẮC HÌNH HỌC THANH GIÀN (`MLINE V50`), END BAY & BẢN MÃ

1. **Chia khoang thanh đứng (`1500–1800 mm`), ưu tiên số khoang chẵn đối xứng chữ V:**
   - Khoảng cách chuẩn giữa các thanh đứng là **`1500–1800 mm`**, ưu tiên **số khoang chẵn** đều nhau tạo chữ V đối xứng (`\ \ / /`, nửa trái đi chéo xuống `\`, nút giữa hội tụ ở biên dưới, nửa phải đi chéo lên `/`), ví dụ `6000 mm → 4 khoang (1500 mm)`, `6250 mm → 4 khoang (1562.5 mm)`.
   - Với các **nhịp biên không rơi đúng dải `1500–1800 mm` khi chia chẵn** (vd. `3820`, `5000`, `5830`, `7500`, `8750 mm`): **BẮT BUỘC dùng `ask_question` hỏi User chốt số khoang từng nhịp** trước khi vẽ.
   - Nếu User chốt **số khoang lẻ** (vd. `3` khoang): dựng `\ / /` trên một mặt dựng và **đối xứng gương** `\ \ /` trên mặt dựng đối diện; hàng `Sagrod` (1 hàng mặc định nếu bay `<= 6.5 m`) vẫn đặt tại tim nhịp.
2. **End Bay (đầu vươn biên trái & phải) — BẮT BUỘC ĐẦY ĐỦ THANH XIÊN:**
   - **TẤT CẢ các khoang ở end bay (cả dải trên lẫn dải dưới)** đều phải có thanh xiên (`V-50x1.5` / `MLINE V50` hoặc tiết diện theo hồ sơ), bản mã `ANGLE`, `STRU_BOLT` & `STRU_NUT` (trừ khi User yêu cầu bỏ riêng).
   - Bên trái: đi lên từ đáy-ngoài lên đỉnh-trong (`/`). Bên phải: đi xuống từ đỉnh-trong xuống đáy-ngoài (`\`).
   - Đặt nút phía cột chính né bản mã đầu cột thực tế `±(w_colPlate / 2)` (mặc định tham chiếu `colX ± 265 mm` nếu đủ khoảng trống, hoặc tối đa cách mép ngoài bản mã cột `>= 45 mm` và cách mặt trong cột biên end bay `>= 5 mm`).
3. **Hướng, công thức cao độ & hình học `MLINE` (`_ST V50`):**
   - Trước khi rải hàng loạt thanh mới, luôn dùng LISP kiểm tra đỉnh/cánh `MLINE` mẫu và cao độ xà gồ biên trong chính file DWG hiện tại (mặc định `CMLSTYLE = "V50"`, `CMLSCALE = -1.0`, `CMLJUST = 1` `_Z`, layer `31 Drawing`).
   - **Công thức quy đổi cao độ mép xà gồ (`yOut`) sang mặt tựa bản mã (`yPlate`):**
     - `yBotPlate = yBotOut + t_purlin` (mặc định `yBotOut + 1.5`)
     - `yTopPlate = yTopOut - t_purlin` (mặc định `yTopOut - 1.5`)
   - Thanh đứng vẽ từ dưới → trên tại biên thanh đứng (`yBotPlate + 75.5` → `yTopPlate - 75.5`). Thanh xiên luôn vẽ từ trái → phải nối 2 tâm `STRU_NUT` (`colX ± 265` hoặc `v_k ± 78`) và **kéo dài thêm đúng `30.0 mm` qua mỗi tâm bu lông**.
4. **Bản mã góc (`ANGLE t = t_gusset`, mặc định `t = 5 mm`, layer `42 Steel plate` hoặc `41 Steel section`):**
   - Mặt tựa bản mã đặt tại **`yBotPlate` / `yTopPlate`** (`yChordOut ± t_purlin`), chiều cao bản mã `150 mm`, vạch độ dày `t_gusset` nằm tại **`yBotPlate + t_gusset = yBotOut + (t_purlin + t_gusset)`** và **`yTopPlate - t_gusset = yTopOut - (t_purlin + t_gusset)`** (mặc định `yBotOut + 6.5` / `yTopOut - 6.5`).
   - Dựng bằng 5 đoạn `LWPOLYLINE` 2 đỉnh (`(mcp:draw-fascia-gusset ...)`), với 4 bề rộng nút tham chiếu: đầu cột `170 mm` (`±185..±355`), nút 1 thanh `150 mm` (`±75`), nút 2 thanh `250 mm` (`-175/+75` hoặc `-75/+175`), nút 3 thanh `350 mm` (`±175`).
5. **Né bản mã đầu cột (`±w_colPlate / 2`, mặc định tham chiếu `±132 mm`):**
   - Đọc bề rộng bản mã đầu cột thép thực tế trong bản vẽ (thường chiếm `±132 mm` quanh tim cột).
   - Đặt tâm nút giao thanh chéo & bản mã ở đầu nhịp / đầu dưa tại **`colX ± offset_node`** (mặc định tham chiếu **`±265 mm`**, bản mã trải rộng **`±185 .. ±355 mm`**) để tránh tuyệt đối việc thanh chéo và bulông đâm trùng bản mã đầu cột.
6. **Nửa phải đối xứng (`MIRROR`):**
   - Dựng chuẩn nửa trái từ tim cột đến giữa nhịp (`X_mid`), sau đó `MIRROR` qua trục đứng giữa nhịp để tạo nửa phải (lưu ý `MIRRTEXT = 0` nếu có chữ/tag đi kèm).
7. **Lọc xóa an toàn & xóa sạch đường tim đứng dư khi làm lại module:**
   - Bắt buộc xóa sạch các **`LINE` tim đứng ngắn trên layer `32 Gridline`** nằm gọn trong dải giàn `[yBotPlate - 20, yTopPlate + 20]` (kiểm tra cả 2 đầu Y của đoạn thẳng để tuyệt đối giữ nguyên lưới trục chính chạy suốt chiều cao).
   - Lọc xóa chặt trong vùng nội nhịp (dùng `(mcp:clear-fascia-web-in-bbox ...)` hoặc `(mcp:clear-fascia-bay-strict ...)` trong `TT_DRAW_FASCIA_TRUSS.lsp`): chỉ xóa `MLINE V50` nội nhịp (giữ nguyên toàn bộ end bay), đối tượng bản mã nội nhịp trên `42 Steel plate` (giữ nguyên góc L đa đỉnh trên cột khi dùng `clear-fascia-web-in-bbox`), chỉ xóa `INSERT` Dynamic Block có `EffectiveName` = `STRU_BOLT`/`STRU_NUT` (bảo toàn tuyệt đối mọi block cột/liên kết khác, kể cả block anonymous hoặc block paste), và `Sagrod` thẳng đứng `Color 61`.

---

## 2. QUY TẮC SAGROD D12 (BẮT BUỘC)

1. **Hình học & Nét vẽ Sagrod (`D12` mặc định, hoặc theo thiết kế):**
   - BẮT BUỘC vẽ bằng **`LWPOLYLINE`** (2 đỉnh, không dùng `LINE` mảnh) trên **Layer `31 Drawing`**, **Color `61`**, **ConstantWidth = `<d_sagrod>`** (mặc định tham chiếu **`12.0 mm`**, `DXF 43 = 12.0`, `40 = 12.0`, `41 = 12.0`).
   - Hỗ trợ cả **1 đoạn thẳng đứng** (mặt dựng 1 dải liên tục — `(mcp:draw-fascia-sagrod-1seg ...)`) và **2 đoạn thẳng đứng lệch `+50 mm`** qua xà gồ giữa (mặt dựng nhiều dải — `(mcp:draw-fascia-sagrod ...)`). Luôn đọc chính xác cao độ Y đầu/cuối từng đoạn từ bản vẽ hiện có trước khi dựng lại.
2. **Quy tắc số hàng Sagrod theo chiều dài nhịp (`span`):**
   - **Bay `<= 6.5 m` (`<= 6500 mm`):** Mặc định **1 hàng Sagrod** đặt tại tim nhịp (nút chữ V giữa nhịp khi chia khoang chẵn).
   - **Bay `> 6.5 m` (`> 6500 mm`):** **BẮT BUỘC dùng `ask_question` hỏi lại User là bao nhiêu hàng Sagrod** (và vị trí/nút đặt nếu có nhiều phương án) trước khi vẽ! *(Ví dụ tham chiếu: nhịp `10m` đặt 2 hàng bước `3000-4000-3000`; nhịp `8m` đặt 2 hàng bước `3000-2000-3000` hoặc 1 hàng tùy chỉ định của User).*

---

## 3. QUY TẮC VÀNG CHO DYNAMIC BLOCK `STRU_BOLT` & `STRU_NUT`

> Đây là lỗi hay gặp nhất nếu bỏ qua thứ tự nạp Dynamic Properties hoặc tọa độ đặt bulông:

1. **Thứ tự 2-Pass BẮT BUỘC ngay sau khi Insert/`entmakex` `STRU_BOLT`:**
   - Mặc định khi insert mới, `STRU_BOLT` có `Bolt Size = M10`, `2_PLATE_THK = 20.0` (rất dài/hở).
   - **Pass 1:** Set **`Bolt Size = "<d_bolt>"` TRƯỚC** (mặc định tham chiếu `"M12"`).
   - **Pass 2:** Set **`2_PLATE_THK = t_gusset + t_purlin` SAU** (mặc định `5.0 + 1.5 = 6.5 mm`). *(Đặt ngược thứ tự hoặc set chung 1 vòng lặp trước khi Size đổi sẽ làm mất/sai giá trị chiều dài kẹp!).*
   - Với **`STRU_NUT`**: BẮT BUỘC set **`Bolt Size = "<d_bolt>"`** (mặc định `"M12"`).
   - **Cách chuẩn:** Luôn gọi `(mcp:set-stru-bolt-props vlaObj "M12" 6.5)` và `(mcp:set-stru-nut-props vlaObj "M12")` (thay giá trị theo thiết kế nếu khác) hoặc batch `FIX_FASCIA_BOLTS_M12` / `(mcp:fix-truss-bolts-in-bbox ...)`.
2. **Tọa độ chèn `STRU_BOLT` chuẩn khít 100% (`yChordOut ± (t_purlin + t_gusset)`):**
   - Gốc `(0, 0)` của block `STRU_BOLT` là **MẶT DƯỚI ĐẦU BULÔNG**, chiều kẹp `2_PLATE_THK` hướng về phía đai ốc (`STRU_NUT`).
   - Do vạch dày `t_gusset` của `ANGLE` nằm tại `yBotPlate + t_gusset` / `yTopPlate - t_gusset`:
     - **Biên dưới (`Rotation = 0`):** chèn tại **`yBotPlate + t_gusset`** = **`yBotOut + (t_purlin + t_gusset)`** (mặc định `yBotOut + 6.5`).
     - **Biên trên (`Rotation = pi`):** chèn tại **`yTopPlate - t_gusset`** = **`yTopOut - (t_purlin + t_gusset)`** (mặc định `yTopOut - 6.5`).
   - *Không chèn tại `yChordOut ± t_gusset` vì sẽ bị hở khe đúng bằng `t_purlin` (`1.5 mm`) giữa đầu bulông và vạch bản mã!*

---

## 4. CHECKLIST KIỂM TRA CHÉO 8 ĐIỂM TRƯỚC KHI BÁO XONG

1. Zoom cận cảnh tại **nút đầu cột**: kiểm tra thanh chéo `V50` không đè bản mã đầu cột (`±w_colPlate/2`).
2. Zoom cận cảnh **mối liên kết trên (`Rot = pi`)** & **dưới (`Rot = 0`)**: đầu bulông `STRU_BOLT` tựa khít vạch dày bản mã, `2_PLATE_THK = t_gusset + t_purlin`, long-đen/đai ốc ép sát mép cánh thép.
3. Kiểm tra toàn bộ `STRU_BOLT` & `STRU_NUT` đúng cỡ thiết kế (mặc định `M12`, không sót `M10` mặc định).
4. Kiểm tra **tất cả các khoang end bay (trái/phải, dải trên & dải dưới)** đều đã có thanh xiên + bản mã + bulông đầy đủ.
5. Kiểm tra **Sagrod**: vẽ bằng `LWPOLYLINE` đúng bề rộng (`12.0 mm`, `Color 61`), bay `<= 6.5 m` = `1` hàng giữa nhịp, bay `> 6.5 m` đúng số hàng User đã chốt.
6. Kiểm tra tag/chú thích ký hiệu hệ giàn đồng bộ với mặt bằng mái / mặt đứng.
7. Kiểm tra bằng LISP + zoom chụp ảnh **không còn đường tim đứng dư (`LINE` ngắn trên `32 Gridline`)** trong các khoang giàn sau khi chia lại khoang (trong khi lưới trục chính và góc L cột vẫn còn nguyên).
8. Rà soát và dời lại mũi tên các **`LEADER`** (`V-50x1.5`, `ANGLE t=5mm`, `SAGROD D12`) nếu bị trỏ vào khoảng trống do nút đứng/bản mã/sagrod vừa dịch chuyển.

---

## 5. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:set-stru-bolt-props obj "M12" 6.5)`, `(mcp:set-stru-nut-props obj "M12")` | `[LIB-FUNC]` | Áp chuẩn 2-Pass cho mọi `STRU_BOLT` & `STRU_NUT` vừa chèn hoặc quét sửa. |
| `scripts/lisp/structure/TT_SET_STRU_BOLT_M12.lsp` | `(mcp:fix-truss-bolts-in-bbox ...)` / `FIX_FASCIA_BOLTS_M12` | `[MCP-AUTO]` / `[INTERACTIVE-PICK]` | Quét chuẩn hóa toàn bộ `STRU_BOLT`/`STRU_NUT` trong vùng bbox và dịch bù `1.5 mm` / `6.0 mm` nếu cần. |
| `scripts/lisp/structure/TT_DRAW_FASCIA_TRUSS.lsp` | `(mcp:rebuild-fascia-elevation ...)`, `(mcp:rebuild-fascia-elevation-bays ...)`, `(mcp:draw-fascia-bay ...)`, `(mcp:clear-fascia-bay-strict ...)`, `(mcp:draw-fascia-sagrod-1seg ...)`, `(mcp:clear-fascia-web-in-bbox ...)` | `[LIB-FUNC]` | Dựng mới/làm lại nội nhịp giàn fascia (`MLINE V50`, bản mã `ANGLE t=5mm`, `STRU_BOLT`/`STRU_NUT` M12 nhân bản nhanh bằng `vla-Copy`, `Sagrod D12` 1 hoặc 2 đoạn, lọc C++ DXF bbox & `REGENMODE=0`). |
| `scripts/lisp/structure/TT_TI_GIANG_2V25.lsp` | `TI` | `[INTERACTIVE-PICK]` | Vẽ ty giằng `2V25` chia đều giữa 2 trục trên layer `38 Solid rod`. |
| `scripts/lisp/structure/TT_V45_KEO_TI.lsp` | `VKN`, `VKD` | `[INTERACTIVE-PICK]` | Vẽ thép góc V45 giằng kèo ngang/đứng trên layer `36 Tole`. |
| `scripts/lisp/structure/TT_VE_GIANG_X.lsp` | `x1`, `x2` | `[INTERACTIVE-PICK]` | Vẽ nhanh thanh giằng chữ X. |
| `scripts/lisp/structure/TT_TIET_DIEN_TD1.lsp`, `TT_VE_MAT_CAT_THEP_TO_HOP.lsp`, `TT_COT_DAM_MC6.lsp` | `TD1`, `VI`, `BMC6`, `DMC6` | `[INTERACTIVE-PICK]` | Vẽ tiết diện thép I/H tổ hợp & dầm cột MC6. |
| `scripts/lisp/structure/TT_PORTAL.VLX`, `TT_MC1..MC6.VLX`, `TT_LIEN_KET_DAU_HOI_EW1.VLX` | `PORTAL`... | `[INTERACTIVE-PICK]` | Bộ lệnh kết cấu thép tổng hợp VLX cho kỹ sư vẽ tay. |
