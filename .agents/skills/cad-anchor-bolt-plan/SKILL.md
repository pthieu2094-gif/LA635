---
name: cad-anchor-bolt-plan
description: Triển khai mặt bằng bu lông neo (Anchor Bolt Plan): giải mã tiết diện thép H.tw-B.tf (W là lọt lòng bụng), công thức bản mã L=W+2*tf+20, đóng block cụm chân cột, khoanh nhóm nét đứt & tag lục giác.
---

# SKILL: MẶT BẰNG BU LÔNG NEO (ANCHOR BOLT PLAN)

> Kích hoạt khi dựng cụm chân cột kết cấu, bản mã đế, bu lông neo mặt bằng, đóng gói block chân cột chuẩn hóa, vẽ đường khoanh nhóm nét đứt và gắn tag lục giác.

---

## 1. CÔNG THỨC GIẢI MÃ TIẾT DIỆN THÉP & BẢN MÃ CHÂN CỘT

1. **Giải mã ký hiệu cột thép `H.tw-B.tf` (vd: `(300-600).5-150.8` hay `250.5-150.6`):**
   - **$W$ (`H`) là CHIỀU CAO LỌT LÒNG BỤNG giữa mặt trong 2 bản cánh!**
   - **Tổng chiều cao phủ bì tiết diện cột:** $D = W + 2 t_f$.
   - Với cột vát (`H1-H2`): lấy giá trị chân cột $H_1$ làm $W$ tại mặt bằng bu lông neo.
2. **Kích thước Bản mã đế (`42 Steel plate`):**
   - **Chiều dài bản mã:** $L = W + 2 t_f + 20\text{ mm}$ (mỗi đầu cánh nhô ra đúng $10\text{ mm}$).
   - **Chiều rộng bản mã:** $B = \max(F,\; 185\text{ mm})$ (trong đó $F$ là bề rộng bản cánh `B`).
3. **Cột thép (`33 Flange steel`) & Bu lông neo (`TT - M20`):**
   - Cột thép hình chữ H vẽ bằng **1 `Closed LWPOLYLINE` 12 đỉnh** trên layer `33 Flange steel`.
   - Số lượng bu lông neo (`TT - M20`): **4 bu lông** khi $W \le 300\text{ mm}$; **6 bu lông** khi $W > 300\text{ mm}$ (bước tim dọc/ngang theo quy chuẩn `50 mm` so với tâm/mép cánh, kiểm tra lại với bảng chi tiết dự án).
   - **Thứ tự hiển thị (DrawOrder):** Bản mã dưới cùng -> Cột thép & Bu lông neo ở trên.

---

## 2. ĐÓNG GÓI BLOCK & KHOANH NHÓM TRÊN ANCHOR BOLT PLAN

1. **Quy tắc đặt tên & tái sử dụng Block Cụm Chân Cột:**
   - Gộp 3 thành phần (`Bản mã + Cột thép + Bu lông neo`) thành 1 Block thống nhất.
   - Quy tắc đặt tên: `<MãDựÁn>_<W>x<F>_PL<L>x<B>_<n>M20` (vd: `B01_250x150_PL282x185_4M20`, `B01_300x165_PL336x185_4M20`).
   - Các cột có **cùng tiết diện cột + cùng kích thước bản mã + cùng số lượng bu lông** BẮT BUỘC dùng **chung 1 Block Definition**.
2. **Đồng bộ View & Lưới trục từ Mặt bằng Trệt:**
   - Copy hệ lưới trục (`32 Gridline`), Bubble (`ATAD_GRIDLINE_TAG`), và Dim 2 hàng (`21 Dim`) từ Mặt bằng trệt (dùng cùng tỷ lệ User đã chốt cho Mặt bằng trệt/bu lông neo).
3. **Đường khoanh nhóm nét đứt & Tag lục giác:**
   - Các chân cột cùng loại đứng gần nhau trên 1 trục hoặc 1 cụm được khoanh chung bằng **hình chữ nhật bo góc `FILLET R = 250` nét đứt** (`DASHED`, layer `TT-DB` hoặc `R5 Green` / Color `3`, tham khảo `c:BDT` với khoảng lề 600mm).
   - Gắn block tag lục giác `QHP_AnchorBolt_Tag_2022` (scale theo tỉ lệ khung) vào mép/tâm từng cụm (`A1`, `A2`...) và đồng bộ tên nhóm sang Sheet Chi tiết 1/10 (`cad-anchor-detail-plan`).
   - Ghi chú cao độ chân cột `FFL` (`ATAD_LEVEL_TAG`) và tiêu đề `%%UANCHOR BOLT PLAN` (`12 Text-title`).

---

## 3. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/lisp/structure/TT_DUONG_BAO_BU_LONG.lsp` | `BDT` | `[INTERACTIVE-PICK]` | Khoanh đường bao góc bo `FILLET R=250` nét đứt `HIDDEN`/`DASHED` layer `TT-DB` quanh nhóm chân cột. |
| `scripts/lisp/structure/TT_BAN_MA_PLATE.lsp`, `TT_BAN_MA_NGAM.lsp` | `BM`, `BMN` | `[INTERACTIVE-PICK]` | Vẽ bản mã đế & bản mã ngàm chân cột. |
| `scripts/lisp/structure/TT_DAT_COT_TRUC.lsp` | `SCL1` | `[INTERACTIVE-PICK]` | Rải cột thép hàng loạt theo lưới trục. |
| `scripts/lisp/structure/TT_SLOT_HOLE.lsp` | `OV` | `[INTERACTIVE-PICK]` | Vẽ lỗ oval cho bản mã/bu lông. |
| `scripts/lisp/structure/TT_BU_LONG_NEO_V4.VLX` | (interactive VLX) | `[INTERACTIVE-PICK]` | Tool dựng cụm bu lông neo chuẩn V4 khi họa viên làm tay. |
| `scripts/b01_anchor_bolts/deploy_project_aligned.lsp` + `gen_project_aligned.mjs` | `DEPLOY_PROJECT_ALIGNED` | Script mẫu B01 | Mẫu Node.js + LISP tự động rải cụm chân cột, đường bao xanh và hex tag theo dữ liệu bảng cột (`b01_col_instances.txt`). |
| `scripts/b01_anchor_bolts/patch_sheet1_a2a.lsp` | `PatchSheet1A2A` | Script mẫu B01 | Mẫu vá/đồng bộ các cụm nhóm và dim trên Anchor Bolt Plan. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:draw-lwpolyline ...)`, `(mcp:ensure-dimstyle ...)` | `[LIB-FUNC]` | Vẽ khung bản mã, cột H 12 đỉnh và tạo DimStyle an toàn. |
