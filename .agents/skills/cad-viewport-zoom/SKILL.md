---
name: cad-viewport-zoom
description: Kiểm tra, sửa lệch tâm (DXF 12/68), căn đồng loạt Model -> Layout cho Viewport Paper Space, gán Field tỷ lệ và khóa bảo vệ Viewport.
---

# SKILL: VIEWPORT PAPER SPACE (MODEL -> LAYOUT ZOOM)

> Kích hoạt khi tạo `MVIEW`, kiểm tra Viewport bị trắng/lệch khung (DXF 12 ≠ 0 hoặc DXF 68 ≤ 0), đồng bộ hàng loạt khung `ATAD_FRAME` sang Layout, hoặc gắn Field Scale.

---

## 1. CHẨN ĐOÁN NGUYÊN NHÂN LỆCH VIEWPORT TRONG AUTOCAD

- Mỗi đối tượng `VIEWPORT` trên Paper Space lưu các mã DXF cốt lõi:
  - **DXF `68` (`Status`)**: Nếu `<= 0`, Viewport chưa được kích hoạt/render -> lệnh pan/zoom có thể bị bỏ qua.
  - **DXF `17` (`ViewTarget` trong Model)**: Tâm điểm vùng cần nhìn trong Model Space.
  - **DXF `12` (`ViewCenter` lệch sau Pan/Zoom)**: Khi đúng chuẩn tâm, `DXF 12 ≈ (0, 0)`. Nếu `|DXF 12| > 0.1`, khung nhìn đang bị lệch hoặc tụt ra ngoài biên Viewport dù `DXF 17` đúng!
  - **DXF `45` (`ViewHeight`)**: Chiều cao vùng Model hiển thị (`vh_model = max(mH, vh_ps * mW / vw_ps)`).
  - **DXF `90` bit `16384`**: Cờ khóa `DisplayLocked`. Phải mở khóa trước khi vào `MSPACE` zoom, rồi khóa lại ngay sau khi zoom xong!

---

## 2. QUY TRÌNH CHUẨN KHỚP 100% KHUNG MODEL -> LAYOUT

1. **Bước 1 — Kiểm kê & Audit Layout hiện tại (`ZML_AUDIT`):**
   - Chuyển sang tab Layout đích (`PSPACE`), chạy `ZML_AUDIT` để in danh sách tất cả Viewport (bỏ qua hệ thống `DXF 69 = 1`), báo cáo ngay các Viewport lệch `DXF 12`, `inactive (68<=0)` hoặc chưa khóa.
2. **Bước 2 — Sửa tự động hoặc Căn đồng loạt:**
   - **Nếu Viewport đã có đúng `DXF 17` nhưng lệch `DXF 12` / `68 <= 0`:** Chạy `ZML_FIX` (tự động zoom paper space vào từng VP để ép `68 > 0`, mở khóa, `ZOOM _C` vào `DXF 17` với `DXF 45`, rồi khóa lại toàn bộ).
   - **Nếu cần khớp 1 Viewport với 1 khung Model:** Dùng `ZML_ALIGN1` (interactive) hoặc hàm `_zml:align-vp-to-bbox`.
   - **Nếu cần căn đồng loạt hàng loạt Layout <-> Danh sách `ATAD_FRAME` trong Model:** Gọi `(mcp:batch-align-vps-to-frames blkPattern skipN)` (truyền `nil` để tự nhận diện động `ATAD_FRAME`, `*FRAME*` và block khung `A$C*` có attribute `DRAWINGNAME`/`NO.`, hoặc truyền pattern tên block khung riêng của dự án; hàm tự sắp xếp trái → phải cả Viewport và khung Model, tính `fitScale = min(vw/mW, vh/mH)` vừa khít từng khung và khóa ngay).
3. **Bước 3 — Gán Field tỷ lệ & Khóa bảo vệ:**
   - Khi khung tên Paper Space cần hiển thị tỷ lệ tự cập nhật theo CustomScale của Viewport -> dùng `FS` (`TT_FIELD_SCALE_VIEWPORT.lsp`) hoặc logic `LM:setattributevalue` với chuỗi `%<\AcObjProp Object(%<\_ObjId ...>%,1).CustomScale \f 1:%lu2%ct1%qf2816>%`.
   - Chốt khóa toàn bộ Viewport (`DisplayLocked = :vlax-true`) sau khi kiểm tra xong.

---

## 3. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/layers_views_print/ZoomModelToLayout.lsp` | `ZML_AUDIT` | `[MCP-AUTO]` | Kiểm tra DXF 12, DXF 68, Lock toàn bộ VP trên Layout hiện tại. |
| `scripts/lisp/layers_views_print/ZoomModelToLayout.lsp` | `ZML_FIX` | `[MCP-AUTO]` | Tự sửa mọi VP lệch DXF 12 > 0.1 & inactive, tự khóa lại sau khi xong. |
| `scripts/lisp/layers_views_print/ZoomModelToLayout.lsp` | `(mcp:batch-align-vps-to-frames pat skipN)` | `[MCP-AUTO]` / `[LIB-FUNC]` | Căn hàng loạt VP trái->phải khớp bbox các `ATAD_FRAME` trái->phải trong Model. |
| `scripts/lisp/layers_views_print/ZoomModelToLayout.lsp` | `ZML_ALIGN1`, `ZML_BATCH_MATCH` | `[INTERACTIVE-PICK]` | Căn 1 VP hoặc hàng loạt VP theo prompt khi họa viên chạy tay. |
| `scripts/lisp/layers_views_print/TT_FIELD_SCALE_VIEWPORT.lsp` | `FS`, `(LM:setattributevalue ...)` | `[INTERACTIVE-PICK]` / `[LIB-FUNC]` | Gán Field `CustomScale` của Viewport vào Attribute khung tên. |
| `scripts/lisp/layers_views_print/VIEWPORT_LOCK_Z.lsp`, `TT_KHOA_VIEWPORT.lsp` | `Z`, `W` | `[INTERACTIVE-PICK]` | Khóa/mở khóa Viewport nhanh. |
| `scripts/lisp/layers_views_print/TT_LAYON_ALL.lsp` | `T5` | `[MCP-AUTO]` | Bật toàn bộ layer trước khi audit/in ấn. |
| `scripts/lisp/layers_views_print/IN_TPL_MP_Hang_Loat.VLX` | `IN` | `[INTERACTIVE-PICK]` | In PDF hàng loạt theo khung TPL/MP. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:export-atad-frames pat outTxt)` | `[LIB-FUNC]` | Xuất danh sách bbox `ATAD_FRAME` trong Model ra `.txt` để đối chiếu. |
