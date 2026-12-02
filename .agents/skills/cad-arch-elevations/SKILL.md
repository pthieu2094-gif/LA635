---
name: cad-arch-elevations
description: Triển khai mặt đứng kiến trúc: kiểm tra hướng nhìn qua bubble trục, đường cao độ LWPOLYLINE kéo hết nhà, xử lý clash tag cao độ bằng MIRROR / polyline gãy khúc, block cửa/xe tải, Opening HIDDEN và ống xối đồng bộ Plan.
---

# SKILL: MẶT ĐỨNG KIẾN TRÚC (ELEVATIONS)

> Kích hoạt khi triển khai các hướng nhìn Mặt đứng (Elevation 1..4), đặt tag cao độ, dựng cửa/cổng/opening, hatch diềm tôn và gắn ống xối mặt đứng.

---

## 1. HỆ TỌA ĐỘ HƯỚNG NHÌN, LƯỚI TRỤC & ĐỐI CHIẾU MẶT BẰNG LÀM CHUẨN

1. **Xác định gốc & chiều thuận/nghịch (`OX`, `OY`):**
   - Mỗi mặt đứng có thể dùng tỷ lệ khung tên riêng theo xác nhận của User.
   - Kiểm tra thứ tự trục trái ↔ phải bằng **bubble `ATAD_GRIDLINE_TAG` dưới chân mặt đứng** (`1→8` hay `8→1`, `A→C` hay `C→A`) TRƯỚC KHI tính tọa độ cửa, vách, ống xối.
   - **BẮT BUỘC lấy Mặt bằng làm chuẩn vị trí & bề rộng cửa (CRITICAL):**
     - Trước khi đặt/sửa cửa sổ, cửa đi, cửa cuốn trên Mặt đứng, phải **quét tọa độ chèn và bề rộng thực tế của từng block cửa trên Mặt bằng** (trệt + các lầu) trong chính file DWG đang làm việc.
     - Tính tọa độ X theo **đúng gốc trục thật `X_axis1_plan` (hoặc `Y_axisA_plan`) trên Mặt bằng** — **TUYỆT ĐỐI KHÔNG dùng gốc khung `ATAD_FRAME` thay cho gốc trục**:
       - Hướng nhìn thuận (`1→n`): `X_elev = OX + (X_plan - X_axis1_plan)`
       - Hướng nhìn nghịch (`n→1`): `X_elev = OX + L_grid - (X_plan - X_axis1_plan)` (căn đúng tâm hoặc biên đối xứng theo chiều rộng cửa).
     - **Bề rộng cửa trên Mặt đứng PHẢI khớp với Mặt bằng:** Nếu số liệu PDF cũ khác mặt bằng đã dựng, lấy Mặt bằng làm chuẩn (và kiểm tra lại bằng cách gióng thẳng trục/tâm cửa từ Mặt bằng lên).
   - **Đồng bộ nhiều mặt đứng trong cùng khung:** Khi đặt mặt đứng thứ 2 nằm dưới mặt đứng thứ 1 (vd. Elevation 2 bên dưới Elevation 1), phải đồng bộ kích thước/cao độ mái chính, mái phụ/canopy, chiều dày diềm và hatch `STEEL` (`23 Tole Hatch`, góc `45°`, cùng scale) theo mặt đứng chuẩn phía trên.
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

1. **Cửa, Louver & Xe tải PHẢI là Block chi tiết — KHÔNG thể hiện ký hiệu tag cửa:**
   - Cửa đi, cửa cuốn, cửa sổ, louver, xe tải minh họa trên mặt đứng bắt buộc đóng Block (vd. `<DựÁn>_DOOR_...`, `<DựÁn>_WINDOW_...`, `<DựÁn>_ROLLING_DOOR_...`, `TRUCK_ELEV`) trên layer `31 Drawing`.
   - **Mặc định KHÔNG thể hiện ký hiệu tag cửa/tường trên Mặt đứng:** Không vẽ vòng tròn tag (`D1`, `D4`, `D5`), lục giác (`W1`), chữ tag (`W2`), tam giác vật liệu (`P1/P2/P3`), hoặc mũi tên + vòng tròn hướng dẫn trên cửa cuốn, trừ khi User yêu cầu rõ cho dự án cụ thể.
   - **Mức độ chi tiết tối thiểu của Block:** Đối chiếu ảnh PDF độ phân giải cao (`4x`) để dựng đủ khung bao kép, bậu/mũ cửa, đố cánh, tay nắm, cánh mở nét đứt (`HIDDEN`), sidelight (`FIX`), nan cửa cuốn (đọc theo mẫu thực tế hoặc bước tham chiếu `100 mm`) & ram dốc chevron nếu có, khung chia khoang và lưới đan chéo louver.
   - **QUY TẮC LAYER & `ByLayer` CHO NÉT HATCH TRONG BLOCK (RẤT QUAN TRỌNG):**
     - Toàn bộ nét hatch/nan/kính bên trong block (3 nét chéo kính `W1`/`W2`, toàn bộ nan ngang & chevron cửa cuốn, lưới đan chéo louver) **BẮT BUỘC đặt trên Layer `22 Hatch` VÀ set `Color = 256 (ByLayer)`, `Lineweight = ByLayer`**.
     - **Cấm để `ByBlock` (`color = 0`)**: Nếu tạo block qua `block_define`, phải chạy thêm `entity_set_properties` chuyển các nét hatch đó về `ByLayer` để đổi màu đúng theo layer `22 Hatch` (không ăn theo màu của block cha `31 Drawing`). Nếu các bản copy bị lệch hatch kính -> lấy 1 bản chuẩn, xóa hatch thừa.
2. **Opening (ô trống bến bốc dỡ, cửa mở thông...) — CẤM ĐÓNG BLOCK:**
   - Opening phải **để đối tượng rời (KHÔNG đóng block)**.
   - 2 đường chéo chữ X bên trong ô opening bắt buộc là **2 `LWPOLYLINE` nguyên vẹn nối góc-góc trên layer `HIDDEN`** (`ByLayer`). Nếu nhập từ PDF có hàng chục đoạn LINE đứt khúc nhỏ -> xóa sạch và thay bằng 2 `LWPOLYLINE` `HIDDEN`.
3. **Diềm mái & Hatch tôn:**
   - Vẽ khung diềm mái, các nét chia múi diềm đứng và cột/khung sườn lộ thiên (`31 Drawing`).
   - Tô hatch `STEEL` góc **`45°`** trên layer `23 Tole Hatch` giới hạn gọn trong khung diềm.

---

## 4. ỐNG XỐI MẶT ĐỨNG (`TT-Dowspout 2021-12-07-D`)

- **Đồng bộ 100% với Mặt bằng Mái:** Kiểm tra danh sách vị trí trục, đường kính `Ød` & số lượng ống xối đã đặt trên Roof Plan, đặt đúng từng vị trí đó trên Mặt đứng!
- Chèn dynamic block `TT-Dowspout 2021-12-07-D` (`(mcp:insert-downspout x yBottomEave leng dia)`):
  - Điểm chèn nằm ở **đầu trên ống (đáy diềm mái / đáy máng xối)**.
  - Chỉnh tham số Dynamic **`Leng`** = `(cao độ đáy diềm - cos nền dưới)`, **`Diameter`** = đường kính theo thiết kế thoát nước của dự án (mặc định tham chiếu `100` hoặc `140`).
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
