---
name: cad-arch-ground-plan
description: Triển khai mặt bằng kiến trúc (Ground/Floor Plan): căn tường phẳng mép ngoài cột thép, union polyline kín, block cửa + ngạch cửa Color 149, cầu thang, block thiết bị/site kèm Wipeout.
---

# SKILL: MẶT BẰNG KIẾN TRÚC (FLOOR PLAN)

> Kích hoạt khi dựng/sửa tường bao, tường ngăn, lỗ cửa, ngạch cửa, cầu thang, thiết bị vệ sinh/máy móc hoặc site layout trên mặt bằng tầng.

---

## 1. QUY TẮC HÌNH HỌC TƯỜNG & CỘT THÉP

1. **Mép ngoài tường phẳng khít mép ngoài cánh cột thép:**
   - **QUY TẮC CỨNG:** Khi tường bao bị lệch so với cột thép kết cấu, **CHỈ DỜI TƯỜNG — TUYỆT ĐỐI KHÔNG DỜI CỘT THÉP** (cột gắn với lưới trục & bu lông neo).
2. **Cắt tỉa & Union Polyline kín (`31 Drawing`):**
   - Cắt gọt sạch mọi chỗ giao chữ L, chữ T, ngã tư (không để tường chồng đè 2 lớp hay chừa góc hở chéo).
   - Dùng `nn` hoặc tạo lại thành các vùng `Closed LWPOLYLINE` liên tục trên layer `31 Drawing` (mỗi đoạn/vùng tường giữa các lỗ cửa là 1 polyline kín sạch).
   - **Kiểm tra quy ước hatch tường theo mặt bằng chuẩn cùng dự án:** Trước khi hatch tường cho tầng trên (`1st/2nd Floor`), kiểm tra xem mặt bằng trệt mẫu có hatch tường hay để trống; chỉ hatch tường (`22 Hatch`) khi mặt bằng gốc của dự án có dùng hatch tường, và xóa mọi hatch đã bị explode thành nghìn đoạn LINE rời (`(mcp:clean-exploded-hatch-in-bbox ...)` / `CLEAN_EXPLODED_HATCH`).

---

## 2. QUY CÁCH CỬA, NGẠCH CỬA, THIẾT BỊ & SITE

1. **Block Cửa Mặt Bằng (`<Rộng>x<Cao>` / `<Rộng>x<Cao>_T<DàyTường>`):**
   - **Phân biệt đúng Cửa đi vs Cửa sổ trên PDF/Mặt bằng** trước khi rải block (không đặt nhầm cửa sổ thành cửa đi hoặc ngược lại).
   - Đặt tên Block chuẩn theo kích thước thực tế từ hồ sơ thiết kế (dạng `<Rộng>x<Cao>_T<DàyTường>`, vd: `900x2100_T200`, khung bao mặc định tham chiếu `65 mm` nếu hồ sơ không ghi khác) trên layer `31 Drawing`. Các block cửa cùng họ phải đồng bộ kiểu cánh, chiều mở (mở trong/mở ngoài), điểm chèn tại mép tường ngoài và độ dày tường với mặt bằng tham chiếu cùng dự án.
   - Má khung cửa phải ăn khít 100% vào đầu tường cắt (không chồng nét đè lên thân tường, không hở khe). Mọi nét hatch phụ trong block (nếu có) đặt Layer `22 Hatch` với **`Color/Lineweight = ByLayer`**.
2. **Ngạch cửa (Door Sill / Threshold — BẮT BUỘC):**
   - Mọi lỗ cửa (đơn, đôi, cửa đi) phải có hình chữ nhật **ngạch cửa nằm gọn trong chiều dày tường** (`Width = B`, `Depth = T_wall`).
   - Dựng bằng `Closed LWPOLYLINE`, **Layer `22 Hatch`**, **Color `149`** (DXF `(62 . 149)`), và bắt buộc đẩy xuống dưới cùng **`DRAWORDER _B`**.
3. **Thiết bị & Nội thất (`EQUIPMENT_LAYOUT`):**
   - Gom toàn bộ thiết bị/máy móc/bố trí vệ sinh thành **1 Block `EQUIPMENT_LAYOUT`** đặt ở `(0,0)` trên layer `22 Hatch`.
   - Chèn `WIPEOUT` (`(mcp:draw-wipeout-rect p1 p2 "22 Hatch")` hoặc lệnh `WIPEOUT _P _Y`) bên dưới thân máy/bồn để che sạch nét tường hoặc hatch bên dưới.
4. **Hạ tầng ngoài nhà (`SITE_LAYOUT`):**
   - Gom bậc thang ngoài, ramp dốc, lối đi, bãi đỗ xe thành **1 Block `SITE_LAYOUT`** trên layer `22 Hatch`.
   - Nếu `SITE_LAYOUT` chạm vào bubble lưới trục -> đẩy lưới trục & bubble `ATAD_GRIDLINE_TAG` ra xa hơn công trình.
5. **Tag cao độ sàn (`ATAD_LEVEL_TAG`) & Tiêu đề (`12 Text-title`):**
   - Chèn tag cao độ cho từng khu vực sàn (theo tỉ lệ khung đã chốt), tiêu đề bản vẽ (`%%UGROUND FLOOR PLAN`, `%%U1ST FLOOR PLAN`...) đặt layer `12 Text-title`.

---

## 3. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/cad_cleanup/clean_all_exploded_hatch.lsp` | `(mcp:clean-exploded-hatch-in-bbox ...)` / `CLEAN_EXPLODED_HATCH` | `[LIB-FUNC]` / `[INTERACTIVE-PICK]` | Quét và xóa các đoạn `LINE` chéo ngắn sinh ra do hatch bị explode trong vùng bbox. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:draw-lwpolyline pts T lay col)` | `[LIB-FUNC]` | Tạo `Closed LWPOLYLINE` tường (`col=nil`) hoặc ngạch cửa (`"22 Hatch"` `149`). |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:draw-wipeout-rect p1 p2 "22 Hatch")` | `[LIB-FUNC]` | Tạo WIPEOUT che dưới thiết bị/máy móc sạch sẽ. |
| `scripts/lisp/cad_cleanup/joinline.lsp` | `nn` | `[INTERACTIVE-PICK]` | Nối LINE thành Polyline liên tục. |
| `scripts/lisp/cad_cleanup/LC_Chuyen_Ve_ByLayer.lsp` | `LC` | `[INTERACTIVE-PICK]` | Đưa Color/Linetype đối tượng về `ByLayer`. |
| `scripts/lisp/architecture/TT_DOOR.lsp` | `door` | `[INTERACTIVE-PICK]` | Vẽ cửa tham khảo kích thước khung chuẩn 65mm. |
| `scripts/lisp/architecture/TT_STAIRCASE_V1.lsp` | `cc` | `[INTERACTIVE-PICK]` | Vẽ nhanh bậc cầu thang & chiếu nghỉ. |
| `scripts/lisp/architecture/Pick_Dien_Tich_Phong.lsp` | `32` | `[INTERACTIVE-PICK]` | Pick tính diện tích phòng tự động. |
| `scripts/python/process_all_walls_and_hatch.py` | Python COM script | Script mẫu | Mẫu xử lý hàng loạt polyline tường + hatch `LINE`. |
| `scripts/python/execute_mirror_wc.py` | Python COM script | Script mẫu | Mẫu mirror cụm WC / thiết bị chuẩn không đảo text. |
