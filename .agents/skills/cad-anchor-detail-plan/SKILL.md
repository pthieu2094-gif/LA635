---
name: cad-anchor-detail-plan
description: Triển khai mặt bằng chi tiết bu lông neo (Anchor Bolt Detail Plan tỷ lệ chi tiết vd 1/10): đồng bộ nhóm A1..An với Plan, cặp Detail + Section, chuỗi dim tim bu lông & mép bản mã, OUT SIDE/IN SIDE và thứ tự sửa block có Wipeout/ATTDEF.
---

# SKILL: CHI TIẾT BU LÔNG NEO — MẶT BẰNG (ANCHOR DETAIL PLAN)

> Kích hoạt khi triển khai khung bản vẽ Chi tiết Bu lông neo (thường tỉ lệ `1/10` — xác nhận với User trước), bố trí các cặp `DETAIL A1..An` & `SECTION A1..An`, chuỗi dim chi tiết và ghi chú hướng `OUT SIDE` / `IN SIDE`.

---

## 1. BỐ CỤC GHÉP CẶP & ĐỒNG BỘ NHÓM (`A1..An`)

1. **Đồng bộ danh sách với `cad-anchor-bolt-plan`:**
   - Số lượng cụm chi tiết (`A1`..`An`) trên Sheet Detail **PHẢI khớp 100%** danh sách Block Chân Cột & Hex Tag (`QHP_AnchorBolt_Tag_2022`) trên Anchor Bolt Plan.
   - Đặt trong khung `ATAD_FRAME` tỷ lệ chi tiết (vd. `1/10` -> xác nhận từ User; tiêu đề từng cụm: `%%UDETAIL A1`..`%%UANCHOR BOLT DETAILS`).
2. **Thành phần bắt buộc trên mỗi Mặt bằng Chi tiết (`DETAIL A_k`):**
   - **Hình học 1:1 chuẩn theo kích thước thật:** Bản mã (`PL<L>x<B>`, `42 Steel plate`), Cột thép H (`33 Flange steel`), Bu lông neo (`TT - M20`, 4 hoặc 6 con đúng loại).
   - **Chuỗi Dimension chi tiết (`21 Dim`, Style theo tỉ lệ chi tiết vd `ATAD1-10`):** Dim khoảng cách từ tim bu lông đến mép bản mã, khoảng cách giữa các tim bu lông, bề rộng & chiều dài tổng bản mã.
   - **Tag trục đối xứng / trục cột:** Ký hiệu trục theo nhóm (vd. `A MIRROR E` hoặc tên trục thực tế của dự án).
   - **Ký hiệu đường cắt mặt cắt (Section Cut Callout):** Chỉ đúng hướng nhìn thẳng sang `SECTION A_k` tương ứng kế bên.
   - **Hộp chữ định hướng `OUT SIDE` / `IN SIDE`:** Ghi rõ mép nào hướng ra ngoài nhà (`OUT SIDE`), mép nào hướng vào trong nhà (`IN SIDE`).
   - **Ghi chú quy cách:** `4AB M20` / `6AB M20`, `PL-16mm` (hoặc chiều dày bản mã thực tế của dự án).

---

## 2. KỸ THUẬT CHỈNH SỬA / ĐỊNH NGHĨA LẠI BLOCK CÓ WIPEOUT & ATTDEF

- Khi tạo hoặc sửa định nghĩa Block chi tiết/callout có chứa **Wipeout + Nét vẽ + Attribute (`ATTDEF`)** trong AutoCAD:
  1. Dựng tạm các đối tượng ở vị trí trống xa (vd. `(500000, 500000)`).
  2. Sắp xếp thứ tự tạo đối tượng: **Wipeout trước -> Nét hình học/Text -> ATTDEF sau cùng**.
  3. Dùng `(command "_.-BLOCK" "TEN_BLOCK" "_Y" basePt ss "")`.
  4. Chạy ngay **`(command "_.ATTSYNC" "_N" "TEN_BLOCK")`** để đồng bộ thuộc tính toàn bộ bản chèn.

---

## 3. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/b01_anchor_bolts/deploy_views_1_10.lsp` + `gen_views_1_10.mjs` | `DeployViews110` | Script mẫu B01 | Mẫu Node.js + LISP hoàn chỉnh để dựng đồng bộ lưới các cặp `DETAIL A1..An` & `SECTION A1..An` trên khung `1/10`. |
| `scripts/lisp/structure/TT_ENDPLATE_SIKAGROUT.lsp` | `1E` | `[INTERACTIVE-PICK]` | Vẽ bản mã đầu/chân cột kèm lớp vữa `SIKAGROUT`. |
| `scripts/lisp/structure/TT_SLOT_HOLE.lsp`, `TT_BAN_MA_PLATE.lsp` | `OV`, `BM` | `[INTERACTIVE-PICK]` | Vẽ lỗ oval, bản mã. |
| `scripts/lisp/annotation/Auto_Cut_Dimension_CD_BD.lsp` | `CD`, `BD` | `[INTERACTIVE-PICK]` | Cắt/gióng đều chân chuỗi dim chi tiết. |
| `scripts/lisp/annotation/TT_TAG_MULTILEADER.lsp`, `TT_ADD_LEADER.lsp` | `TAG`, `AD1` | `[INTERACTIVE-PICK]` | Đánh tag MultiLeader & leader chỉ dẫn chi tiết. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:ensure-dimstyle ...)`, `(mcp:draw-linear-dim ...)` | `[LIB-FUNC]` | Tạo `ATAD1-10` và rải dim tim bu lông/mép bản mã không bị lệch OSNAP. |
