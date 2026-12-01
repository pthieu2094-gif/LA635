# HƯỚNG DẪN KHÔNG GIAN LÀM VIỆC DỰ ÁN CAD (LA635 / UNIVERSAL)

Không gian làm việc này được thiết kế chuẩn hóa để triển khai nhanh bản vẽ **Kiến trúc, Bu lông neo, Hệ giàn Thép & Viewport Paper Space** trên AutoCAD thông qua MCP `autocad`.

## 1. Hệ thống Quy tắc & 10 Skills Cốt lõi (`.agents/`)
* **Master Rule điều phối & an toàn:** [.agents/rules/cad-deployment-master-rule.md](file:///E:/02.%20PART%20TIME/LA635/.agents/rules/cad-deployment-master-rule.md)
* **10 Skills chuyên môn** tại `.agents/skills/` (mỗi Skill chứa đầy đủ quy tắc kỹ thuật + Bảng tái sử dụng LISP/Script riêng):
  1. `cad-arch-grid-frame` — Lưới trục (`LWPOLYLINE`), hỏi tỉ lệ, Bubble, Dim 2 hàng, `ATAD_FRAME` & đồng bộ Drawing List.
  2. `cad-arch-ground-plan` — Mặt bằng tầng, dời tường phẳng cột thép, join polyline, block cửa + ngạch cửa (`22 Hatch` Color 149), thiết bị/site & Wipeout.
  3. `cad-arch-roof-plan` — Mặt bằng mái, diềm 150, `STEEL` hatch (`135°`/`45°`), `ATAD_SLOPE_TOP`, máng xối Wipeout (`41 Steel section`), ống xối Ø100.
  4. `cad-arch-elevations` — Mặt đứng, đường cao độ kéo hết công trình, xử lý clash tag cao độ (`MIRROR` / pline gãy khúc), opening `HIDDEN`, downspout dynamic block.
  5. `cad-anchor-bolt-plan` — Mặt bằng bu lông neo, giải mã tiết diện thép `H.tw-B.tf` ($W$ lọt lòng), bản mã $L = W+2t_f+20$, đóng block cụm chân cột, khoanh nét đứt & hex tag.
  6. `cad-anchor-detail-plan` — Chi tiết mặt bằng 1/10 (plan + section ghép cặp), callout, `OUT SIDE`/`IN SIDE`, thứ tự block wipeout/attdef.
  7. `cad-anchor-detail-section` — Mặt cắt chi tiết bu lông neo, `SIKAGROUT 50mm`, bê tông đài móng `AR-CONC`, `FFL`, leaders.
  8. `cad-steel-fascia-truss` — Hệ giàn fascia `MLINE V50` (end bay đủ `V50` trên & dưới), `Sagrod D12` (`LWPOLYLINE` dày `12mm`: bay `<= 6.5m` = 1 hàng, bay `> 6.5m` hỏi User), bản mã `ANGLE t=5mm`, quy tắc 2-Pass `STRU_BOLT` (`Bolt Size` -> `2_PLATE_THK=6.5` tại `yChordOut ± 6.5`), `STRU_NUT`.
  9. `cad-steel-roof-bracing` — Mặt bằng giằng mái (`ROOF BRACING PLAN`): khung kèo/cột `33 Flange steel`, giằng X lùi nút `34 Border (bold wide)_Bracing_Flashing`, thanh chống `T100/T120` (`HIDDEN`), `ROD` & leader từ `01. INPUT/`.
  10. `cad-viewport-zoom` — Audit & căn khít Viewport Model -> Layout (`ZML_AUDIT`, `ZML_FIX`, `ZML_ALIGN1`, `ZML_BATCH_MATCH`, `FS`, `Z`).

## 2. Hệ thống Thư viện & Danh mục LISP/Script (`scripts/`)
* **BẮT BUỘC tuân thủ Cổng 3 bước (LISP Reuse Gate):** Tra Skill LISP Map & [docs/AI_AUTOLISP_GUIDE.md](file:///E:/02.%20PART%20TIME/LA635/docs/AI_AUTOLISP_GUIDE.md) trước khi viết bất kỳ code mới nào.
* **Master Loader:** [scripts/lisp/load_all_lisps.lsp](file:///E:/02.%20PART%20TIME/LA635/scripts/lisp/load_all_lisps.lsp) (lệnh `LA635_LOAD`) nạp đầu tiên module `_common` ([cad_mcp_lib.lsp](file:///E:/02.%20PART%20TIME/LA635/scripts/lisp/_common/cad_mcp_lib.lsp)), tiếp theo là 8 module chuyên môn (`cad_cleanup`, `layers_views_print`, `blocks`, `architecture`, `structure`, `annotation`, `text_tables`, `b02_implementation`).
* **Lưu ý phân biệt nhãn:** Chỉ gọi `[MCP-AUTO]` và `[LIB-FUNC]` (`mcp:*`) trong script tự động qua MCP; **tuyệt đối không gọi trần** các lệnh `[INTERACTIVE-PICK]` (đòi click chuột `getpoint`/`entsel`) qua `system_run_command`.
* **Thư mục dữ liệu tham khảo dự án mẫu:** `01. INPUT/`, `02. OUTPUT/` (`B01/LA635-B01.dwg`, `B02/LA635-B02.dwg`), `docs/DRAFTING_RULES.md`, `docs/PROJECT_STATUS.md`, `scripts/b01_anchor_bolts/`, `scripts/python/`.

## 3. Lưu ý Vận hành MCP AutoCAD
* Không tự ý gọi `drawing_save` khi chưa có chỉ thị lưu từ người dùng.
* Đọc dữ liệu phức tạp qua file `.lsp` ghi ra `.txt` trong `scratch/` + `read_file` thay vì dùng `load`/`vlax-for` bên trong `system_run_lisp`.
* Trong dự án mới: vẽ lưới trục 1:1 trước -> hỏi User chốt tỉ lệ cho từng view bằng `ask_question` -> triển khai đồng bộ theo tỉ lệ đã chốt.
