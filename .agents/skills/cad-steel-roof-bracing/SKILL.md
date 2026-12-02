---
name: cad-steel-roof-bracing
description: Triển khai mặt bằng giằng mái (Roof Bracing Plan): khung kèo/dầm/cột thép, giằng chéo chữ X trên layer 34 Border (bold wide)_Bracing_Flashing (lùi nút khỏi cánh cột/kèo), thanh chống dọc T/V/HIDDEN, ghi chú ROD/T và đồng bộ thông số kết cấu từ hồ sơ thiết kế của dự án hiện tại.
---

# SKILL: MẶT BẰNG GIẰNG MÁI (ROOF BRACING PLAN)

> Kích hoạt khi dựng hoặc hoàn thiện bản vẽ **Mặt bằng Giằng mái (`ROOF BRACING PLAN`)**, bố trí hệ giằng chéo chữ X (`ROD D16/D20/D24...`), thanh chống dọc mái (`T100x2.5`, `T120x2.5`...), khung kèo/cột (`33 Flange steel`) và ghi chú kết cấu mái.

---

## 1. NGUYÊN TẮC DỮ LIỆU ĐẦU VÀO & TỈ LỆ (KHÔNG HARDCODE)

1. **Đọc thông số thật từ hồ sơ thiết kế đầu vào của dự án hiện tại:**
   - Tuyệt đối **KHÔNG copy cứng** cỡ thanh giằng (`ROD D16/D20/D24`), cỡ ống chống (`T100x2.5`, `T120x2.5`), tiết diện kèo (`300.5-150.6`...) hay sơ đồ khoang giằng từ dự án/hạng mục trước sang công trình mới.
   - Bắt buộc kiểm tra bản vẽ Kết cấu / `Section Building` / PDF đầu vào của dự án hiện tại để lấy chính xác:
     - Khoang trục nào bố trí giằng chéo chữ X, khoang nào có thanh chống dọc/đỉnh mái.
     - Đường kính thanh giằng tròn (`ROD D...`), tiết diện thanh chống ống/thép hình (`T...` / `V...`), tiết diện kèo/dầm biên/cột.
2. **Đồng bộ lưới trục & Tỉ lệ khung:**
   - Giữ nguyên hệ lưới trục `LWPOLYLINE` (`32 Gridline`), Bubble `ATAD_GRIDLINE_TAG` (`31 Drawing`), Dim 2 hàng `ATAD1-<sc>` (`21 Dim`) theo đúng tỉ lệ User đã chốt (`cad-arch-grid-frame`).
   - Tiêu đề chuẩn đặt trên layer `12 Text-title`: `%%UROOF BRACING PLAN` (hoặc `%%UROOF BRACING PLAN (<MãNhà>)`).

---

## 2. QUY CÁCH KỸ THUẬT HÌNH HỌC & LAYER CHUẨN

### 2.1. Khung vì kèo, dầm & cột thép (`33 Flange steel`)
- Dựng đầy đủ bản cánh cột, vì kèo và dầm biên tại đúng tim các trục bằng **`Closed LWPOLYLINE`** trên layer **`33 Flange steel`**.
- Ghi chú tiết diện kèo/cột (vd. `300.5-150.6`) dọc theo các trục chính bằng Text trên layer **`31 Drawing`**.

### 2.2. Thanh giằng chéo chữ X (`34 Border (bold wide)_Bracing_Flashing`)
- Mọi thanh giằng chéo chữ X trên mặt bằng giằng mái đặt trên layer **`34 Border (bold wide)_Bracing_Flashing`** bằng **`LWPOLYLINE`** (2 đỉnh mỗi thanh chéo).
- **Quy tắc khoảng lùi đầu nút (`Offset >= 150 mm` hoặc theo bề rộng cánh kèo/bản mã thực tế):**
  - Điểm đầu và điểm cuối của mỗi thanh giằng chéo **PHẢI lùi vào phía trong khoang** một khoảng (chuẩn tham chiếu `150 mm` theo phương giằng, như logic của `x1`/`x2` trong `TT_VE_GIANG_X.lsp`, hoặc căn đúng mép cánh cột/kèo thực tế) để nét giằng **không đâm chồng qua tâm cột/nút trục**.
  - Hai thanh chéo của một chữ X phải **đối xứng qua tâm khoang** (`MIRROR` qua trục giữa khoang với `MIRRTEXT = 0`).
- Đối với khoang giằng nhiều nhịp hoặc nửa mái (chia theo xà gồ/thanh chống dọc tại giữa nhịp hay đỉnh mái), bố trí các cụm chữ X đối xứng hai bên đường đỉnh mái / thanh chống.

### 2.3. Thanh chống dọc mái & nét khuất (`HIDDEN` / `33 Flange steel`)
- Các thanh chống dọc theo biên mái, đỉnh mái và giữa nhịp (`T100x2.5`, `T120x2.5`...) thể hiện theo đúng kiểu bản vẽ mẫu cùng dự án (thường gồm cặp đường thẳng song song trên layer **`HIDDEN`** chạy dọc qua các khoang giằng, kết hợp phần cánh/bản mã liên kết ở đầu cột nếu có).
- Khoảng cách và chiều dài thanh chống phải khớp thẳng hàng với tim trục và nút giằng chéo.

### 2.4. Ghi chú kích thước vật liệu & Leader (`31 Drawing`, `21 Dim`)
- Đặt Text ghi chú quy cách ngay cạnh từng nhóm thanh trên layer **`31 Drawing`**:
  - Thanh giằng tròn: `ROD D16`, `ROD D20`, `ROD D24`... (xoay song song hoặc dễ đọc theo thanh).
  - Thanh chống dọc: `T100x2.5`, `T120x2.5`... (hoặc ký hiệu tiết diện theo hồ sơ thiết kế kết cấu).
- Khi cần chỉ vào cặp thanh chống hoặc chi tiết nút giằng, dùng **`LEADER`** trên layer **`21 Dim`** (chữ đặt tại nhánh ngang của leader).

---

## 3. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

> Luôn tuân thủ **Ma trận 4 trường hợp (LISP-First Gate)** tại Master Rule và quét header `@PURPOSE` trước khi viết mới. Chỉ gọi `[MCP-AUTO]` hoặc `[LIB-FUNC]` trong script chạy tự động; **tuyệt đối không gọi trần `[INTERACTIVE-PICK]` qua `system_run_command`**.

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:draw-lwpolyline pts nil "34 Border (bold wide)_Bracing_Flashing" nil)` | `[LIB-FUNC]` | Vẽ hàng loạt thanh giằng chéo X, cánh kèo/cột `33 Flange steel`, an toàn `OSMODE = 0`. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:insert-grid-bubble ...)`, `(mcp:draw-linear-dim ...)`, `(mcp:ensure-dimstyle ...)` | `[LIB-FUNC]` | Dựng đồng bộ bubble trục & 2 hàng dim trên `ROOF BRACING PLAN`. |
| `scripts/lisp/structure/TT_DRAW_ROOF_BRACING.lsp` | `(mcp:draw-bracing-x-bay ...)`, `(mcp:draw-bracing-x-batch ...)`, `(mcp:draw-roof-strut ...)` | `[LIB-FUNC]` | Rải hàng loạt giằng chéo X lùi nút `150 mm`, ghi nhãn `ROD D..` & vẽ cặp thanh chống `HIDDEN`. |
| `scripts/lisp/structure/TT_VE_GIANG_X.lsp` | `x1` (phương Y), `x2` (phương X) | `[INTERACTIVE-PICK]` | Tham khảo công thức lùi `150 mm` hai đầu nút & `MIRROR` qua tâm trên layer `34 Border (bold wide)_Bracing_Flashing` (dành cho họa viên pick tay). |
| `scripts/lisp/structure/TT_TI_GIANG_2V25.lsp` | `TI` | `[INTERACTIVE-PICK]` | Chia đều `1..4` hàng ty giằng `2V25` trên layer `38 Solid rod` khi cần bổ sung hàng ty. |
| `scripts/lisp/structure/TT_V45_KEO_TI.lsp` | `VKN`, `VKD` | `[INTERACTIVE-PICK]` | Vẽ thép góc V45 giằng kèo lùi `40 mm` / vát `150 mm` trên `36 Tole`. |
| `scripts/lisp/structure/TT_BRACING_X.VLX`, `Tien_Ich_Ve_Ket_Cau.lsp` | `CLD`, `XG`... | `[INTERACTIVE-PICK]` | Bộ công cụ kết cấu VLX cho kỹ sư thao tác tay trên AutoCAD. |

---

## 4. CHECKLIST KIỂM TRA CHÉO TRƯỚC KHI BÁO XONG

1. **Khớp thiết kế kết cấu dự án:** Số lượng khoang giằng X, cỡ `ROD`, cỡ thanh chống `T` và tiết diện kèo khớp 100% hồ sơ kết cấu của dự án hiện tại.
2. **Kiểm tra nút giao (Zoom cận cảnh):** Đầu nút thanh giằng X có khoảng lùi sạch khỏi cánh cột/kèo (`>= 150 mm` hoặc sát mép bản mã), không đâm xuyên cắt nét cột.
3. **Đúng Layer & Cao độ `Z = 0`:** Giằng X nằm ở `34 Border (bold wide)_Bracing_Flashing`, kèo/cột ở `33 Flange steel`, nét khuất thanh chống ở `HIDDEN`, ghi chú ở `31 Drawing`, dim/leader ở `21 Dim`, tiêu đề ở `12 Text-title`.
4. **An toàn lưu file:** Không tự gọi `drawing_save`; báo rõ trạng thái chưa lưu cho User tự `Ctrl+S`.
