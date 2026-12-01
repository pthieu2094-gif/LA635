---
name: cad-steel-fascia-truss
description: Triển khai hệ giàn thép fascia & xà gồ: quy tắc hướng vẽ MLINE V50, bản mã ANGLE t=5mm, quy tắc 2-Pass Dynamic Block STRU_BOLT (M12 rồi 2_PLATE_THK=6.5) đặt tại yChordOut ± 6.5, né bản mã đầu cột tại ±265mm và kiểm tra chéo 5 điểm.
---

# SKILL: HỆ GIÀN THÉP FASCIA & LIÊN KẾT BULÔNG (`STRU_BOLT` / `STRU_NUT`)

> Kích hoạt khi dựng giàn thép fascia (`V50`), thanh biên trên/dưới, thanh xiên/đứng, bản mã góc (`ANGLE t=5mm`), bulông liên kết `STRU_BOLT` / `STRU_NUT`, và kiểm tra đối xứng nửa nhịp.

---

## 1. QUY TẮC HÌNH HỌC THANH GIÀN (`MLINE V50`) & BẢN MÃ

1. **Hướng vẽ `MLINE` (`_ST V50 _J _T`) để cánh thép quay đúng chiều:**
   - Khi dùng `MLINE` style `V50` (`Justification = Top`): hướng cánh thép V phụ thuộc **chiều di chuyển từ Điểm 1 -> Điểm 2**:
     - Biên trên/trái đi **Trái → Phải (`Angle = 0`)** hoặc từ ngoài vào trong để mặt lưng cánh V tựa đúng mặt ngoài giàn, cánh nhô quay vào lòng giàn.
   - Đọc mẫu thực tế trong DWG (như B02) bằng LISP xuất đỉnh MLINE ra `.txt` trước khi rải hàng loạt thanh đứng/chéo mới.
2. **Bản mã góc (`ANGLE t=5mm`, layer `41 Steel section` hoặc `42 Steel plate`):**
   - Mặt tựa bản mã đặt tại **`yChordOut ± 1.5 mm`** (chừa `1.5 mm` bề dày xà gồ).
   - Vạch độ dày `5 mm` của bản mã nằm tại **`yChordOut ± 6.5 mm`** (`yTopOut - 6.5` đối với biên trên, `yBotOut + 6.5` đối với biên dưới).
3. **Né bản mã đầu cột (`±132 mm`):**
   - Bản mã đầu cột thép có bề rộng thường chiếm `±132 mm` quanh tim cột.
   - Do đó thanh chéo `V50` và bản mã ở đầu nhịp / đầu dưa **BẮT BUỘC đặt nút giao tại `±265 mm`** (bản mã trải rộng trong khoảng **`±185 .. ±355 mm`**) để tránh tuyệt đối việc thanh chéo và bulông đâm trùng bản mã đầu cột!
4. **Nửa phải đối xứng (`MIRROR`):**
   - Dựng chuẩn nửa trái từ tim cột đến giữa nhịp (`X_mid`), sau đó `MIRROR` qua trục đứng giữa nhịp để tạo nửa phải (lưu ý `MIRRTEXT = 0` nếu có chữ/tag đi kèm).

---

## 2. QUY TẮC VÀNG CHO DYNAMIC BLOCK `STRU_BOLT` & `STRU_NUT`

> Đây là lỗi hay gặp nhất nếu bỏ qua thứ tự nạp Dynamic Properties hoặc tọa độ đặt bulông:

1. **Thứ tự 2-Pass BẮT BUỘC ngay sau khi Insert/`entmakex` `STRU_BOLT`:**
   - Mặc định khi insert mới, `STRU_BOLT` có `Bolt Size = M10`, `2_PLATE_THK = 20.0` (rất dài/hở).
   - **Pass 1:** Set **`Bolt Size = "M12"` TRƯỚC**.
   - **Pass 2:** Set **`2_PLATE_THK = 6.5` SAU** (`5 mm` ANGLE + `1.5 mm` xà gồ = `6.5 mm`). *(Đặt ngược thứ tự hoặc set chung 1 vòng lặp trước khi Size đổi sang M12 sẽ làm mất/sai giá trị chiều dài kẹp!).*
   - Với **`STRU_NUT`**: BẮT BUỘC set **`Bolt Size = "M12"`**.
   - **Cách chuẩn:** Luôn gọi `(mcp:set-stru-bolt-props vlaObj "M12" 6.5)` và `(mcp:set-stru-nut-props vlaObj "M12")` hoặc batch `FIX_FASCIA_BOLTS_M12` / `(mcp:fix-truss-bolts-in-bbox ...)`.
2. **Tọa độ chèn `STRU_BOLT` chuẩn khít 100% (`yChordOut ± 6.5`):**
   - Gốc `(0, 0)` của block `STRU_BOLT` là **MẶT DƯỚI ĐẦU BULÔNG**, chiều kẹp `2_PLATE_THK` hướng về phía đai ốc (`STRU_NUT`).
   - Do vạch dày `5 mm` của `ANGLE` nằm tại `yChordOut ± 6.5`:
     - **Biên dưới (`Rotation = 0`):** chèn tại **`yBotOut + 6.5`**.
     - **Biên trên (`Rotation = pi`):** chèn tại **`yTopOut - 6.5`**.
   - *Không chèn tại `yChordOut ± 5.0` vì sẽ bị hở khe `1.5 mm` giữa đầu bulông và vạch bản mã!*

---

## 3. CHECKLIST KIỂM TRA CHÉO 5 ĐIỂM TRƯỚC KHI BÁO XONG

1. Zoom cận cảnh tại **nút đầu cột (`±265 mm`)**: kiểm tra thanh chéo `V50` không đè bản mã đầu cột (`±132 mm`).
2. Zoom cận cảnh **mối liên kết trên (`Rot = pi`)** & **dưới (`Rot = 0`)**: đầu bulông `STRU_BOLT` tựa khít vạch `5 mm`, `2_PLATE_THK = 6.5`, long-đen/đai ốc ép sát mép cánh thép.
3. Kiểm tra toàn bộ `STRU_BOLT` & `STRU_NUT` đều là `M12` (không sót con `M10` mặc định).
4. Kiểm tra các thanh chéo ở ô đầu dưa / giữa nhịp đúng đối xứng trái-phải.
5. Kiểm tra tag/chú thích ký hiệu hệ giàn đồng bộ với mặt bằng mái / mặt đứng.

---

## 4. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:set-stru-bolt-props obj "M12" 6.5)`, `(mcp:set-stru-nut-props obj "M12")` | `[LIB-FUNC]` | Áp chuẩn 2-Pass cho mọi `STRU_BOLT` & `STRU_NUT` vừa chèn hoặc quét sửa. |
| `scripts/lisp/structure/TT_SET_STRU_BOLT_M12.lsp` | `(mcp:fix-truss-bolts-in-bbox ...)` / `FIX_FASCIA_BOLTS_M12` | `[MCP-AUTO]` / `[INTERACTIVE-PICK]` | Quét chuẩn hóa toàn bộ `STRU_BOLT`/`STRU_NUT` trong vùng bbox và dịch bù `1.5 mm` / `6.0 mm` nếu cần. |
| `scripts/lisp/structure/TT_TI_GIANG_2V25.lsp` | `TI` | `[INTERACTIVE-PICK]` | Vẽ ty giằng `2V25` chia đều giữa 2 trục trên layer `38 Solid rod`. |
| `scripts/lisp/structure/TT_V45_KEO_TI.lsp` | `VKN`, `VKD` | `[INTERACTIVE-PICK]` | Vẽ thép góc V45 giằng kèo ngang/đứng trên layer `36 Tole`. |
| `scripts/lisp/structure/TT_VE_GIANG_X.lsp` | `x1`, `x2` | `[INTERACTIVE-PICK]` | Vẽ nhanh thanh giằng chữ X. |
| `scripts/lisp/structure/TT_TIET_DIEN_TD1.lsp`, `TT_VE_MAT_CAT_THEP_TO_HOP.lsp`, `TT_COT_DAM_MC6.lsp` | `TD1`, `VI`, `BMC6`, `DMC6` | `[INTERACTIVE-PICK]` | Vẽ tiết diện thép I/H tổ hợp & dầm cột MC6. |
| `scripts/lisp/structure/TT_PORTAL.VLX`, `TT_MC1..MC6.VLX`, `TT_LIEN_KET_DAU_HOI_EW1.VLX` | `PORTAL`... | `[INTERACTIVE-PICK]` | Bộ lệnh kết cấu thép tổng hợp VLX cho kỹ sư vẽ tay. |
