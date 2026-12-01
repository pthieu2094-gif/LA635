---
name: cad-arch-elevations
description: Triển khai mặt đứng kiến trúc: kiểm tra hướng nhìn qua bubble trục, đường cao độ LWPOLYLINE kéo hết nhà, xử lý clash tag cao độ bằng MIRROR / polyline gãy khúc, block cửa/xe tải, Opening HIDDEN và ống xối đồng bộ Plan.
---

# SKILL: MẶT ĐỨNG KIẾN TRÚC (ELEVATIONS)

> Kích hoạt khi triển khai các hướng nhìn Mặt đứng (Elevation 1..4), đặt tag cao độ, dựng cửa/cổng/opening, hatch diềm tôn và gắn ống xối mặt đứng.

---

## 1. HỆ TỌA ĐỘ HƯỚNG NHÌN & LƯỚI TRỤC DƯỚI CHÂN

1. **Xác định gốc & chiều thuận/nghịch (`ox`, `oy`):**
   - Mỗi mặt đứng có thể dùng tỷ lệ khung tên riêng theo xác nhận của User.
   - Kiểm tra thứ tự trục trái ↔ phải bằng **bubble `ATAD_GRIDLINE_TAG` dưới chân mặt đứng** (`1→8` hay `8→1`, `A→C` hay `C→A`) TRƯỚC KHI tính tọa độ cửa, vách, ống xối (`X_elev = ox ± X_plan`).
   - Đặt Dim 2 hàng (chi tiết trục + tổng) trên layer `21 Dim` bằng `(mcp:draw-linear-dim ...)` và tiêu đề `"%%UELEVATION n"` / `"%%UDIRECTION OF ELEVATION n"` trên layer `12 Text-title`.

---

## 2. ĐƯỜNG CAO ĐỘ & XỬ LÝ CLASH `ATAD_LEVEL_TAG` (RẤT QUAN TRỌNG)

1. **Đường cao độ (`32 Gridline`):**
   - Mọi đường gióng cao độ (`±0.000`, `+0.200`, `+1.000`, đỉnh cột, đỉnh mái...) **BẮT BUỘC là `LWPOLYLINE`** trên layer `32 Gridline`.
   - Phải kéo dài **từ mũi tag xuyên suốt đến hết mép ngoài cùng của công trình** (mép diềm mái/cột xa nhất).
   - Bắt buộc đẩy xuống dưới **`DRAWORDER _B`** (Under Back) để không đè lên cửa, cột hay nét mặt đứng.
2. **Xếp cột & Quy tắc giải quyết Clash `ATAD_LEVEL_TAG`:**
   - Tất cả `ATAD_LEVEL_TAG` đặt thẳng hàng dọc thành **1 cột gọn bên trái** (nếu không clash nhau thì giữ nguyên!).
   - **Nếu tag thấp sát nhau bị đè** (ví dụ `±0.000` và `+0.200` cách chỉ 200mm):
     - Lật tag dưới (`±0.000`) hướng xuống bằng lệnh **`_.MIRROR`** quanh trục ngang tại điểm chèn, đặt **`MIRRTEXT = 0`** để chữ không bị lộn ngược! *(Dùng `(mcp:insert-level-tag pt lvl note sc T)` — **CẤM dùng XScale âm + Rotation `pi`** gây lỗi text/mũi tên).*
   - **Nếu vẫn còn tag thứ 3 gần kề bị clash** (ví dụ `+1.000` sát `+0.200` ở tỉ lệ nhỏ):
     - Chỉ nâng tag trên lên thêm khoảng **`+500 mm`** trên cùng cột thẳng đứng, sau đó vẽ đường cao độ bằng **Polyline gãy khúc 4 đỉnh** (`(mcp:draw-level-line (list pTag pKneeTop pKneeTrueLevel pFarEnd))`): chạy ngang từ mũi tag qua khỏi vùng chữ -> bẻ xuống đúng cao độ thật -> chạy ngang hết công trình!

---

## 3. CỬA, XE TẢI, OPENING & MÁI DIỀM TRÊN MẶT ĐỨNG

1. **Cửa & Xe tải PHẢI là Block:**
   - Cửa đi, cửa cuốn, cửa sổ, xe tải minh họa trên mặt đứng bắt buộc đóng Block (`D_ELEV_<Rộng>x<Cao>`, `TRUCK_ELEV`) trên layer `31 Drawing`.
   - Block cửa phải gom **ĐẦY ĐỦ**: khung bao, cánh, tay nắm, kính, và nét **hatch kính tròn/chéo nằm trên layer `22 Hatch`**. Nếu các bản copy bị lệch hatch kính -> lấy 1 bản chuẩn, xóa hatch thừa.
2. **Opening (ô trống bến bốc dỡ, cửa mở thông...) — CẤM ĐÓNG BLOCK:**
   - Opening phải **để đối tượng rời (KHÔNG đóng block)**.
   - 2 đường chéo chữ X bên trong ô opening bắt buộc là **2 `LWPOLYLINE` nguyên vẹn nối góc-góc trên layer `HIDDEN`** (`ByLayer`). Nếu nhập từ PDF có hàng chục đoạn LINE đứt khúc nhỏ -> xóa sạch và thay bằng 2 `LWPOLYLINE` `HIDDEN`.
3. **Diềm mái & Hatch tôn:**
   - Vẽ khung diềm mái, các nét chia múi diềm đứng và cột/khung sườn lộ thiên (`31 Drawing`).
   - Tô hatch `STEEL` góc **`45°`** trên layer `23 Tole Hatch` giới hạn gọn trong khung diềm.

---

## 4. ỐNG XỐI MẶT ĐỨNG (`TT-Dowspout 2021-12-07-D`)

- **Đồng bộ 100% với Mặt bằng Mái:** Kiểm tra danh sách vị trí trục & số lượng ống xối `Ø100` đã đặt trên Roof Plan, đặt đúng từng vị trí đó trên Mặt đứng!
- Chèn dynamic block `TT-Dowspout 2021-12-07-D` (`(mcp:insert-downspout x yBottomEave leng dia)`):
  - Điểm chèn nằm ở **đầu trên ống (đáy diềm mái / đáy máng xối)**.
  - Chỉnh tham số Dynamic **`Leng`** = `(cao độ đáy diềm - 0.000)` để ống chạy chạm đúng cos `±0.000`, **`Diameter`** = đường kính theo thiết kế (vd. `100` hoặc `140`).
  - Bắt buộc **`DRAWORDER _F`** để ống xối nổi lên trên tường và nét mặt đứng.

---

## 5. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:insert-level-tag pt lvl note sc flipP)` | `[LIB-FUNC]` | Chèn `ATAD_LEVEL_TAG`; tự động lật bằng `MIRROR` + `MIRRTEXT=0` khi `flipP=T`. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:draw-level-line pts)` | `[LIB-FUNC]` | Vẽ đường cao độ thẳng hoặc polyline gãy khúc `32 Gridline` + `DRAWORDER _B`. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:insert-downspout x y leng dia)` | `[LIB-FUNC]` | Chèn `TT-Dowspout 2021-12-07-D`, set `Leng`/`Diameter`, `DRAWORDER _F`. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:insert-grid-bubble pt txt sc lay)` & `(mcp:draw-linear-dim ...)` | `[LIB-FUNC]` | Đặt bubble trục & chuỗi dim dưới chân mặt đứng. |
| `scripts/lisp/annotation/TT_UPDATE_CAO_DO.lsp` | `CAODO` | `[INTERACTIVE-PICK]` | Cập nhật cao độ tự động theo mốc gốc (dành cho user pick tay). |
| `scripts/lisp/architecture/TT_DOOR.lsp` | `door` | `[INTERACTIVE-PICK]` | Vẽ nhanh cửa mặt đứng/cửa cuốn tham khảo kích thước. |
| `scripts/python/create_rolling_blocks.py`, `create_window_blocks.py` | Python COM scripts | Script mẫu | Mẫu tạo block cửa cuốn, cửa sổ mặt đứng chuẩn có hatch kính `22 Hatch`. |
| `scripts/lisp/b02_implementation/draw_b02_elevs.lsp`, `anno_b02_elevs.lsp` | `DRAW_B02_ELEVS`, `COMPLETE_B02_ELEVS` | Mẫu B02 | Script tham khảo luồng hoàn thiện 4 mặt đứng của nhà B02. |
