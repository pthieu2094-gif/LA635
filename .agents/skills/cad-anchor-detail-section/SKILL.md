---
name: cad-anchor-detail-section
description: Triển khai mặt cắt chi tiết bu lông neo (Anchor Bolt Section): cột thép cắt ngọn, bản mã đế PL, vữa SIKAGROUT 50mm, khối bê tông đài móng AR-CONC, 2 bu lông neo + đai ốc, cao độ FFL và leader vật liệu.
---

# SKILL: CHI TIẾT BU LÔNG NEO — MẶT CẮT (ANCHOR DETAIL SECTION)

> Kích hoạt khi dựng hoặc kiểm tra các mặt cắt `SECTION A1..An` đi cặp cạnh bên `DETAIL A1..An` trên Sheet Chi tiết Bu lông neo.

---

## 1. CẤU TẠO KỸ THUẬT MẶT CẮT CHÂN CỘT

Mỗi mặt cắt `SECTION A_k` phải thể hiện đầy đủ từ trên xuống dưới theo đúng tỉ lệ thật `1:1` bên trong khung tỷ lệ chi tiết (`1/10` hoặc tỷ lệ User chọn):

1. **Cột thép cắt ngọn:** Vẽ 2 nét cánh + đường tim/bụng cột (chiều rộng phủ bì $D = W + 2t_f$ khớp 100% `DETAIL A_k`), đầu trên kết thúc bằng **đường cắt lượn sóng ngọn cột**.
2. **Bản mã đế (`42 Steel plate`):** Chiều dài $L = W + 2t_f + 20\text{ mm}$, chiều dày thực tế (vd. `PL-16mm`), đặt trực tiếp dưới chân cột.
3. **Lớp đệm vữa không co ngót (`SIKAGROUT`):** Bề dày chuẩn **`50 mm`** ngay bên dưới bản mã (trên mặt đỉnh bê tông đài móng).
4. **Đài móng bê tông cốt thép:** Khối bê tông bao quanh phía dưới lớp `SIKAGROUT`, tô **hatch `AR-CONC`** đúng vùng (layer `22 Hatch`), thể hiện cổ cột/mép móng cân đối theo chiều cắt.
5. **Bu lông neo cắm sâu vào móng:**
   - Vẽ **2 đường/thanh bu lông neo** xuyên qua bản mã + `SIKAGROUT` + cắm sâu xuống khối bê tông (có móc/tán neo ở đáy và **2 đai ốc + long đen khóa phía trên mặt bản mã**).
   - Vị trí theo phương ngang trên mặt cắt PHẢI thẳng hàng 100% với tim hàng bu lông khi chiếu từ `DETAIL A_k` và khớp định hướng **`OUT SIDE` / `IN SIDE`**.
6. **Cao độ, Trục & Ghi chú chỉ dẫn (Leaders):**
   - Ký hiệu cao độ nền hoàn thiện **`FFL`** (vd `FFL +0.100`, `ATAD_LEVEL_TAG`) và trục cột (`A MIRROR E` hoặc trục tương ứng).
   - Các Leader mũi tên chỉ dẫn rõ ràng vật liệu: **`STEEL COLUMN`**, **`PL-16mm`**, **`SIKAGROUT (BY OTHERS)`**, **`ANCHOR BOLT`**, **`CONCRETE PEDESTAL`**.
   - Tiêu đề bên dưới: `%%USECTION A1`..`%%USECTION An`.

---

## 2. BẢNG TÁI SỬ DỤNG LISP / SCRIPT HIỆN CÓ

| Công cụ / File | Lệnh / Hàm | Nhãn | Công dụng & Lưu ý dùng lại |
|---|---|---|---|
| `scripts/b01_anchor_bolts/deploy_views_1_10.lsp` + `gen_views_1_10.mjs` | `DeployViews110` | Script mẫu B01 | Mẫu tạo đồng bộ cả cột/đế/SIKAGROUT/bê tông `AR-CONC`/bu lông/leaders cho `SECTION A1..An`. |
| `scripts/lisp/structure/TT_ENDPLATE_SIKAGROUT.lsp` | `1E` | `[INTERACTIVE-PICK]` | Vẽ nhanh mặt cắt bản mã + lớp `SIKAGROUT`. |
| `scripts/lisp/structure/TT_BAN_MA_NGAM.lsp`, `TT_SLOT_HOLE.lsp` | `BMN`, `OV` | `[INTERACTIVE-PICK]` | Vẽ chi tiết bản mã ngàm & lỗ bu lông. |
| `scripts/lisp/annotation/TT_ADD_LEADER.lsp`, `TT_CANH_LEADER_TEXT.lsp` | `AD1`, `alr`, `all` | `[INTERACTIVE-PICK]` | Tạo leader và căn thẳng hàng toàn bộ text chú thích trên mặt cắt. |
| `scripts/lisp/_common/cad_mcp_lib.lsp` | `(mcp:insert-level-tag ...)`, `(mcp:draw-linear-dim ...)` | `[LIB-FUNC]` | Chèn tag `FFL` (MIRROR an toàn nếu cần) và dim bề dày `SIKAGROUT 50mm` / chiều dài neo. |
