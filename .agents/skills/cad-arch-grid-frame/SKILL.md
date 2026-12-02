---
name: cad-arch-grid-frame
description: Thiết lập hệ lưới trục LWPOLYLINE, quy tắc dừng hỏi tỉ lệ từng bản vẽ, chèn Bubble chạm khít, Dim 2 hàng ATAD1, khung ATAD_FRAME và đồng bộ bảng danh mục bản vẽ (Drawing List / Sheet Index).
---

# SKILL: LƯỚI TRỤC, KHUNG BẢN VẼ & DRAWING LIST

> Kích hoạt khi thiết lập lưới trục mới, chuyển đổi LINE -> PLINE, đặt khung `ATAD_FRAME` (hoặc block khung của dự án), tạo DimStyle hoặc đồng bộ bảng danh mục bản vẽ (`Drawing List` / `Sheet Index`).

---

## 1. QUY TẮC BẮT BUỘC VỀ TỈ LỆ & THỨ TỰ DỰNG (ANTI-HARDCODE)

1. **KHÔNG BAO GIỜ giả định tỉ lệ (`1/100`, `1/120`, `1/150`, `1/80`) từ dự án cũ!**
2. **Kiểm tra Template & Phân tách PDF đa Revision trước khi đọc lưới:**
   - Mặc định dùng hệ Layer, DimStyle (`ATAD1-<sc>`) và Block chuẩn ATAD; khi mở DWG/Template dự án mới, quét kiểm tra bảng Layer/Block/DimStyle thực tế nếu khách hàng dùng quy chuẩn riêng.
   - Nếu có nhiều Revision PDF (`Rev0`, `Rev1`...), **hỏi xác nhận rõ với User** bản nào làm chuẩn **khoảng cách lưới trục**, bản nào làm chuẩn **bố trí kiến trúc**. Tuyệt đối không trộn số đo nhịp của Rev cũ vào lưới trục Rev mới.
   - Đọc khoảng cách trục từ dim/text PDF (ưu tiên số ghi trên dim hơn đo hình vector).
3. **Bước dựng lưới 1:1 -> Dừng hỏi tỉ lệ (`ask_question`):**
   - Đặt gốc tọa độ `(0, 0)` tại giao trục đầu tiên (`A/1`) của Mặt bằng trệt (hoặc đọc chính xác `X_axis1`, `Y_axisA` thực tế nếu triển khai trên file có sẵn).
   - **Tách biệt gốc lưới trục (`X_axis1`, `Y_axisA`) với gốc khung tên (`X_frame`)** để các bản vẽ tiếp theo (lầu, mái, mặt đứng) không bao giờ quy đổi nhầm tọa độ theo mép khung.
   - Vẽ **CHỈ các đường lưới trục tổng quát** (`1:1`, `LWPOLYLINE`, layer `32 Gridline`) cho mặt bằng, mái, mặt đứng. **Chưa chèn bubble, dim, khung tên, tag, hatch.**
   - Zoom tổng thể + chụp screenshot cho user xem -> dùng `ask_question` hỏi tỉ lệ cho TỪNG view (Trệt, Mái, từng Mặt đứng, Chi tiết). Chỉ triển khai phần tử ăn theo tỉ lệ sau khi User trả lời.

---

## 2. QUY CÁCH KỸ THUẬT CHI TIẾT

### 2.1. Lưới trục (`32 Gridline`) & Bubble (`31 Drawing`)
- Mọi đường lưới trục **BẮT BUỘC là `LWPOLYLINE`** trên layer `32 Gridline` (nếu có `LINE` cũ hoặc tách đoạn từ PDF -> convert/join thành 1 `LWPOLYLINE` liên tục).
- Chiều dài đầu trục: Kéo ra khỏi công trình đủ chỗ đặt 2 hàng dim (chi tiết từng nhịp + dim tổng) và bubble trục. Nếu khu vực Site/Parking (`SITE_LAYOUT`) ở ngoài đụng bubble -> kéo dài lưới trục và đẩy bubble ra xa hơn nữa.
- **Bubble Touch Rule:** Block `ATAD_GRIDLINE_TAG` chèn trên layer `31 Drawing` với Scale đồng nhất = mẫu số tỉ lệ `sc` (vd `100.0` cho 1/100). **Đầu đường lưới trục phải chạm khít mép vòng tròn ngoài của bubble**, tuyệt đối không đâm xuyên vào trong lòng bubble!

### 2.2. Dim lưới trục 2 hàng (`21 Dim`)
- DimStyle theo tỷ lệ khung: `ATAD1-<sc>` (tạo tự động từ `ATAD1-1` bằng `(mcp:ensure-dimstyle sc "ATAD1-1")`).
- Hàng 1 (trong): Khoảng cách từng nhịp trục liên tiếp.
- Hàng 2 (ngoài): Dim tổng từ trục đầu đến trục cuối.

### 2.3. Khung tên `ATAD_FRAME` & Đồng bộ Bảng Danh Mục Bản Vẽ (`Drawing List` / `Sheet Index`)
- Khung `ATAD_FRAME` đặt scale = mẫu số tỉ lệ `sc` tại góc mỗi bản vẽ. Khi đặt khung bản vẽ mới kế bên bản vẽ đã có (vd. tầng 2 cạnh trệt, mái, mặt đứng), **BẮT BUỘC dùng `(mcp:export-atad-frames nil "path/frames.txt")` (tự nhận diện động khung tên) đọc `InsertionPoint` và `BoundingBox` thực tế trên Model** để căn thẳng đáy `Y` và dịch bước `X` đều nhau — tuyệt đối không hardcode tọa độ từ dự án cũ.
- Sau khi tạo/đổi tên sheet, đồng bộ bảng `ACAD_TABLE` danh mục bản vẽ bằng `mcp:sync-drawing-list` (điền tự động `NO.`, `DRAWINGNAME`, `REV` và dòng `DRAWING TOTAL: N`).

---

## 3. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

> Tuân thủ **Ma trận 4 trường hợp (LISP-First Gate)** tại Master Rule và quét header `@PURPOSE` trong `scripts/lisp/` trước khi viết mới. Chỉ gọi `[MCP-AUTO]` hoặc `[LIB-FUNC]` trong script tự động; **không gọi trần `[INTERACTIVE-PICK]` qua MCP**.

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:ensure-dimstyle sc "ATAD1-1")` | `[LIB-FUNC]` | Tạo & kích hoạt `ATAD1-<sc>` không treo prompt. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:insert-grid-bubble pt txt sc lay)` | `[LIB-FUNC]` | Chèn `ATAD_GRIDLINE_TAG` + ghi attribute `SYMBOL`. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:draw-linear-dim p1 p2 pDim ds lay)` | `[LIB-FUNC]` | Vẽ chuỗi dim an toàn với `_non` trên layer `21 Dim`. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:export-atad-frames pat outTxt)`, `(mcp:inspect-dwg-summary outTxt pat)` | `[LIB-FUNC]` | Auto-Discovery khung tên (sort trái->phải) hoặc quét tổng hợp 1-chạm toàn bộ DWG ra `.txt`. |
| `scripts/lisp/architecture/TT_DRAW_GRID_SYSTEM.lsp` | `(mcp:draw-grid-lines ...)`, `(mcp:annotate-grid-system ...)`, `(mcp:draw-grid-system ...)` | `[LIB-FUNC]` | Dựng lưới trục 1:1 (`LWPOLYLINE`), gắn bubble `ATAD_GRIDLINE_TAG` chạm khít và 2 hàng dim `ATAD1-<sc>`. |
| `scripts/lisp/text_tables/TT_SYNC_DRAWING_LIST.lsp` | `(mcp:sync-drawing-list tab pat log)` / `SYNC_DWG_LIST` | `[MCP-AUTO]` | Cập nhật bảng Drawing List `ACAD_TABLE` từ attributes khung tên. |
| `scripts/lisp/cad_cleanup/joinline.lsp` | `nn` | `[INTERACTIVE-PICK]` | Nối LINE/ARC thành Polyline (họa viên dùng tay). |
| `scripts/lisp/annotation/TT_TAO_DIM.lsp` | `DS` | `[MCP-AUTO]`/`[INTERACTIVE-PICK]` | Chuyển/tạo `ATAD1-N` (AI ưu tiên `mcp:ensure-dimstyle`). |
| `scripts/lisp/annotation/TT_TDTL_LAYER_DIM.lsp`, `TT_SPACE_DIM.lsp` | `TDTL`, `SD` | `[INTERACTIVE-PICK]` | Căn đều khoảng cách Dim, chuẩn hóa layer Dim. |
| `scripts/lisp/structure/Q_TRUC_PRO.lsp`, `VLT_Ve_Luoi_Truc_V7.VLX`, `DLT_Danh_So_Luoi_Truc.VLX` | `R1..R4`, `VLT`, `DLT` | `[INTERACTIVE-PICK]` | Tool dựng/đánh số lưới trục thủ công cho họa viên. |
| `scripts/lisp/text_tables/TT_XUAT_DANH_SACH_KHUNG_TEN_ATAD.lsp`, `TT_XUAT_DANH_SACH_BAN_VE.lsp` | `EAT1`, `eatt` | `[INTERACTIVE-PICK]` | Xuất danh sách khung tên ra bảng/Excel cho user dùng tay. |
