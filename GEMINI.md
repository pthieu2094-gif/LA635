# HƯỚNG DẪN KHÔNG GIAN LÀM VIỆC TRIỂN KHAI BẢN VẼ AUTOCAD (UNIVERSAL)

Không gian làm việc này được thiết kế chuẩn hóa để triển khai nhanh bản vẽ **Kiến trúc, Bu lông neo, Hệ giàn Thép & Viewport Paper Space** trên mọi dự án AutoCAD thông qua MCP `autocad`.

## 1. Hệ thống Quy tắc & 10 Skills Cốt lõi (`.agents/`)
* **Master Rule điều phối & an toàn:** [.agents/rules/cad-deployment-master-rule.md](.agents/rules/cad-deployment-master-rule.md)
* **10 Skills chuyên môn** tại `.agents/skills/` (chi tiết kỹ thuật & Bảng LISP nằm tại từng Skill — chỉ đọc tóm tắt điều phối dưới đây):
  1. [cad-arch-grid-frame](.agents/skills/cad-arch-grid-frame/SKILL.md) — Lưới trục `LWPOLYLINE`, hỏi tỉ lệ, Bubble, Dim 2 hàng, `ATAD_FRAME` & Drawing List.
  2. [cad-arch-ground-plan](.agents/skills/cad-arch-ground-plan/SKILL.md) — Mặt bằng tầng, dời tường phẳng cột thép, tường kín, cửa + ngạch cửa, thiết bị/site & Wipeout.
  3. [cad-arch-roof-plan](.agents/skills/cad-arch-roof-plan/SKILL.md) — Mặt bằng mái, diềm, `STEEL` hatch, `ATAD_SLOPE_TOP`, máng xối Wipeout & ống xối.
  4. [cad-arch-elevations](.agents/skills/cad-arch-elevations/SKILL.md) — Mặt đứng đối chiếu mặt bằng, cao độ `LWPOLYLINE` + `MIRROR`, block cửa `22 Hatch` `ByLayer`, Opening `HIDDEN`, downspout.
  5. [cad-anchor-bolt-plan](.agents/skills/cad-anchor-bolt-plan/SKILL.md) — Mặt bằng bu lông neo, bản mã chân cột, block cụm chân cột, khoanh nét đứt & hex tag.
  6. [cad-anchor-detail-plan](.agents/skills/cad-anchor-detail-plan/SKILL.md) — Chi tiết mặt bằng bu lông neo (ghép cặp `DETAIL`/`SECTION`), callout, `OUT SIDE`/`IN SIDE`.
  7. [cad-anchor-detail-section](.agents/skills/cad-anchor-detail-section/SKILL.md) — Mặt cắt chi tiết bu lông neo (`SIKAGROUT`, `AR-CONC`, `FFL`, leaders).
  8. [cad-steel-fascia-truss](.agents/skills/cad-steel-fascia-truss/SKILL.md) — Hệ giàn fascia `1500–1800 mm` ưu tiên khoang chẵn (`TT_DRAW_FASCIA_TRUSS.lsp`), end bay, `Sagrod D12`, `STRU_BOLT` M12, xóa tim đứng dư & chỉnh `LEADER`.
  9. [cad-steel-roof-bracing](.agents/skills/cad-steel-roof-bracing/SKILL.md) — Mặt bằng giằng mái (`ROOF BRACING PLAN`): khung kèo/cột, giằng X lùi nút, thanh chống & `ROD` theo hồ sơ thiết kế kết cấu của dự án.
  10. [cad-viewport-zoom](.agents/skills/cad-viewport-zoom/SKILL.md) — Audit & căn khít Viewport Model → Layout (`ZML_AUDIT`, `ZML_FIX`, `FS`, khóa viewport).

## 2. Hệ thống Thư viện & Danh mục LISP/Script (`scripts/`)
* **BẮT BUỘC tuân thủ Ma trận 4 trường hợp (LISP-First Gate)** tại Mục 2 của [cad-deployment-master-rule.md](.agents/rules/cad-deployment-master-rule.md): CẤM viết lại hàm đã có hoặc nhồi logic tái sử dụng vào `scratch/`; trước khi viết mới phải quét Bảng LISP trong Skill, [docs/AI_AUTOLISP_GUIDE.md](docs/AI_AUTOLISP_GUIDE.md) và header `@FILE / @PURPOSE / @FUNCS` đầu các file `.lsp` trong `scripts/lisp/`.
* **Master Loader:** [scripts/lisp/load_mcp_lisps.lsp](scripts/lisp/load_mcp_lisps.lsp) (lệnh `CAD_LOAD_MCP` — nạp nhanh toàn bộ nhóm file lõi `[LIB-FUNC]`/`[MCP-AUTO]` cho AI/MCP trong `< 0.2s`, mở rộng không giới hạn khi thêm tool) và [scripts/lisp/load_all_lisps.lsp](scripts/lisp/load_all_lisps.lsp) (lệnh `CAD_LOAD_ALL` — nạp toàn bộ 8 module gồm `_common` ([cad_mcp_lib.lsp](scripts/lisp/_common/cad_mcp_lib.lsp)), `cad_cleanup`, `layers_views_print`, `blocks`, `architecture`, `structure`, `annotation`, `text_tables`).
* **Lưu ý phân biệt nhãn:** Chỉ gọi `[MCP-AUTO]` và `[LIB-FUNC]` (`mcp:*`) trong script tự động qua MCP; **tuyệt đối không gọi trần** các lệnh `[INTERACTIVE-PICK]` (đòi click chuột `getpoint`/`entsel`) qua `system_run_command`.
* **Tài liệu chuẩn hóa & script tham khảo:** [docs/DRAFTING_RULES.md](docs/DRAFTING_RULES.md), [docs/AI_AUTOLISP_GUIDE.md](docs/AI_AUTOLISP_GUIDE.md), `scripts/python/`.

## 3. Lưu ý Vận hành MCP AutoCAD
* Không tự ý gọi `drawing_save` khi chưa có chỉ thị lưu từ người dùng.
* Đọc dữ liệu phức tạp qua file `.lsp` ghi ra `.txt` trong `scratch/` + `read_file` thay vì dùng `load`/`vlax-for` bên trong `system_run_lisp`.
* Trong dự án mới: quét kiểm tra Layer/Block/DimStyle của file DWG hiện tại, vẽ lưới trục 1:1 trước -> hỏi User chốt tỉ lệ cho từng view bằng `ask_question` -> triển khai đồng bộ theo tỉ lệ đã chốt.
