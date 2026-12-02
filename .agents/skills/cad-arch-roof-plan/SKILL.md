---
name: cad-arch-roof-plan
description: Triển khai mặt bằng mái (Roof Plan): copy lưới trục chuẩn từ Plan, viền mái diềm 150mm, hatch STEEL 135/45 độ theo hướng dốc, ký hiệu ATAD_SLOPE_TOP, máng xối Wipeout và ống xối Ø100.
---

# SKILL: MẶT BẰNG MÁI (ROOF PLAN)

> Kích hoạt khi triển khai mặt bằng mái, mái hiên (canopy), hatch sóng tôn, ký hiệu độ dốc, máng xối và vị trí ống thu nước mái.

---

## 1. QUY CÁCH HÌNH HỌC MÁI & DIỀM (`31 Drawing`)

1. **Đồng bộ trục từ Mặt bằng Trệt:**
   - Copy nguyên hệ lưới trục (`32 Gridline`), Bubble (`ATAD_GRIDLINE_TAG`), và Dim 2 hàng (`21 Dim`) từ Mặt bằng trệt sang vị trí bản vẽ Mái (đọc tọa độ/bước dịch khung thực tế bằng `(mcp:export-atad-frames ...)` theo `cad-arch-grid-frame`, và scale bubble/dimstyle theo tỉ lệ User chốt cho Mái).
2. **Viền mái & Diềm mái:**
   - Vẽ mép ngoài cùng của mái và mép trong diềm mái theo bề rộng diềm `b_trim` từ hồ sơ thiết kế dự án hiện tại (mặc định tham chiếu **`150 mm`**) bằng `LWPOLYLINE` trên layer `31 Drawing`.
   - Mái chính và các mái hiên (canopy) vẽ thành các vùng khép kín độc lập để kiểm soát hướng sóng tôn riêng.

---

## 2. HATCH TÔN & KÝ HIỆU ĐỘ DỐC (`23 Tole Hatch` & `21 Dim`)

1. **Hatch `STEEL` trên layer `23 Tole Hatch` — QUY TẮC GÓC QUAN TRỌNG:**
   - Mẫu hatch `STEEL` của bộ cài ATAD có sẵn **góc `45°` nội tại** trong file định nghĩa `.pat`!
   - Do đó: Muốn sóng tôn chạy **NGANG (trái ↔ phải)** phải đặt `Angle = 135°`; muốn sóng tôn chạy **DỌC (trên ↕ dưới)** phải đặt `Angle = 45°`. Luôn đặt hướng sóng tôn chạy **xuôi theo hướng thoát nước dốc mái**.
   - **Tỉ lệ Hatch (Scale) phân cấp & Đồng bộ giữa các bản vẽ:** Mái chính dùng scale lớn/thưa hơn (vd. `250`) so với mái hiên/canopy nhỏ (vd. `120`) để mật độ nét in bản vẽ dễ đọc và không đè nát text. Khi bộ hồ sơ có nhiều hạng mục hoặc đã triển khai mặt đứng, kiểm tra lại **layer (`23 Tole Hatch`), góc và scale hatch `STEEL`** để đồng bộ trực quan giữa mái chính, canopy và mặt đứng.
2. **Ký hiệu độ dốc `ATAD_SLOPE_TOP`:**
   - **Giá trị % độ dốc đọc trực tiếp từ PDF/hồ sơ nhà hiện tại** — tuyệt đối không tự đoán!
   - Scale block = mẫu số tỉ lệ khung Mái. Kiểm tra hướng mũi tên quay về đúng phía máng xối (lưu ý: `Rotation = 0` trong block ATAD mặc định chỉ sang trái `←`).
   - Rải đều hợp lý (vd. lưới `3 × 3` trên mái chính và tại các mái hiên).
   - **Kiểm tra Clash Chữ:** Nếu chữ độ dốc chạm/lẹm viền mũi tên, mở rộng khung viền mũi tên trong block định nghĩa (chừa khoảng hở ~`0.4` đơn vị block mỗi bên) theo thứ tự `wipeout -> nét -> attdef`, cập nhật block và chạy `ATTSYNC`.

---

## 3. MÁNG XỐI (`41 Steel section`) & ỐNG XỐI (`31 Drawing`)

1. **Máng xối (`WIPEOUT`):**
   - Bề rộng máng xối `b_gutter` đọc theo hồ sơ thiết kế dự án hiện tại (mặc định tham chiếu **`200 mm`**), chạy dọc suốt mép mái phía thoát nước (mép ngoài máng sát khít mép ngoài mái).
   - Tạo bằng `(mcp:draw-wipeout-rect p1 p2 "41 Steel section")` (`LWPOLYLINE` kín -> `WIPEOUT _P _Y` xóa polyline khung) để che phần hatch tôn bên dưới.
2. **Ống xối trên Mặt bằng (`CIRCLE Ød`):**
   - Vẽ `CIRCLE` bán kính **`R = d / 2`** theo đường kính thiết kế thoát nước (mặc định tham chiếu **`Ø100` / `R = 50`**) trên layer `31 Drawing`.
   - Tâm ống đặt chính xác tại **tim máng xối × giao điểm các đường lưới trục** tương ứng với thiết kế thoát nước.
   - **BẮT BUỘC `DRAWORDER _F` (Bring to Front)** toàn bộ các `CIRCLE` ống xối để nổi lên trên `WIPEOUT` máng xối!
   - Ghi nhận chính xác danh sách tọa độ và số lượng ống xối này để đồng bộ **khớp 100%** sang Mặt đứng (`cad-arch-elevations`).

---

## 4. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:draw-wipeout-rect p1 p2 "41 Steel section")` | `[LIB-FUNC]` | Tạo máng xối `WIPEOUT` 200mm che hatch tôn không để lại viền pline. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:insert-grid-bubble pt txt sc "31 Drawing")` | `[LIB-FUNC]` | Chèn bubble lưới trục mặt bằng mái. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:draw-lwpolyline pts T "31 Drawing" nil)` | `[LIB-FUNC]` | Vẽ viền mái ngoài/trong diềm 150mm. |
| `scripts/lisp/architecture/TT_VE_DO_DOC_SLOPE.lsp` | `S1`, hàm `(MakeInsert ...)` | `[INTERACTIVE-PICK]` / `[LIB-FUNC]` | Lệnh chèn `ATAD_SLOPE_TOP`; hàm con `MakeInsert` dùng để chèn block có ATT qua `entmakex`. |
| `scripts/lisp/architecture/TT_DRAW_SLOPE_XLINE.lsp` | `s2` | `[INTERACTIVE-PICK]` | Vẽ tia `XLINE` độ dốc kiểm tra góc mái. |
