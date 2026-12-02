---
name: cad-deployment-master-rule
description: Nguyên tắc điều phối tổng thể, Quy định nghiêm ngặt về tái sử dụng & mở rộng LISP (Ma trận 4 trường hợp + Header @PURPOSE chống trùng), quy trình 4 giai đoạn và quy tắc an toàn MCP cho mọi dự án AutoCAD.
trigger: always_on
---

# QUY TẮC ĐIỀU PHỐI TRIỂN KHAI BẢN VẼ AUTOCAD (UNIVERSAL MASTER RULE)

> **Tâm thế:** Bản rule này quy định **điều phối, tái sử dụng công cụ và an toàn MCP** cho MỌI dự án AutoCAD. Toàn bộ thông số kỹ thuật chi tiết theo từng loại bản vẽ nằm trong **10 Skills chuyên môn** tại `.agents/skills/`.

---

## 1. BẢNG ĐIỀU PHỐI TỰ ĐỘNG (AUTO-DISPATCH 10 SKILLS)

Khi nhận yêu cầu AutoCAD/CAD, AI **BẮT BUỘC** đọc và kích hoạt Skill tương ứng trước khi viết code:

| Loại bản vẽ / Hạng mục | Skill tương ứng (`.agents/skills/`) | Từ khóa nhận diện |
|---|---|---|
| **Lưới trục, Khung tên & Drawing List** | `cad-arch-grid-frame` | lưới trục, grid, bubble, ATAD_FRAME, dim lưới, drawing list, sheet index |
| **Mặt bằng Kiến trúc (Plan)** | `cad-arch-ground-plan` | mặt bằng tầng, ground floor, 1st floor, tường, cửa, ngạch, hatch nền, cầu thang |
| **Mặt bằng Mái (Roof Plan)** | `cad-arch-roof-plan` | mặt bằng mái, roof plan, độ dốc, slope, máng xối, ống xối, hatch tôn |
| **Mặt đứng & Mặt cắt Kiến trúc** | `cad-arch-elevations` | mặt đứng, elevation, cao độ, level tag, opening, downspout mặt đứng |
| **Mặt bằng Bu lông neo (Plan)** | `cad-anchor-bolt-plan` | mặt bằng bu lông, anchor bolt plan, chân cột, bản mã đế, khoanh nhóm |
| **Chi tiết Bu lông neo (Mặt bằng)** | `cad-anchor-detail-plan` | chi tiết bu lông, detail anchor, 1/10, tag lục giác, out side / in side |
| **Chi tiết Bu lông neo (Mặt cắt)** | `cad-anchor-detail-section` | mặt cắt bu lông, section anchor, sikagrout, bê tông đài móng |
| **Hệ Giàn Thép & Xà gồ Fascia** | `cad-steel-fascia-truss` | hệ giàn, mặt dựng, fascia truss, end bay, V50, ANGLE, STRU_BOLT, STRU_NUT, xà gồ, sagrod |
| **Mặt bằng Giằng mái (Roof Bracing)** | `cad-steel-roof-bracing` | giằng mái, roof bracing, giằng X, ROD D20, ROD D16, T100x2.5, thanh chống |
| **Viewport Paper Space (Model -> Layout)** | `cad-viewport-zoom` | zoom viewport, mview, paper space, layout, lệch DXF 12, khóa viewport |

---

## 2. QUY ĐỊNH NGHIÊM NGẶT VỀ TÁI SỬ DỤNG & MỞ RỘNG LISP (MANDATORY LISP-FIRST GATE)

**Nguyên tắc cứng (KHÔNG NGOẠI LỆ):** TUYỆT ĐỐI CẤM viết lại hàm/script vẽ hoặc xử lý CAD cho nghiệp vụ đã có sẵn, CẤM dùng `cad_batch` thủ công cho tác vụ đã có LISP, và CẤM nhồi logic vẽ tái sử dụng vào file tạm `scratch/`.

Trước khi sinh bất kỳ đoạn code `.lsp` / `.py` / `cad_batch` nào, AI **BẮT BUỘC** rà soát:
1. Bảng LISP cuối Skill đang kích hoạt & danh mục tổng tại [docs/AI_AUTOLISP_GUIDE.md](../../docs/AI_AUTOLISP_GUIDE.md).
2. Quét nhanh phần header đầu file (`@FILE`, `@MODE`, `@PURPOSE`, `@FUNCS`) của các file `.lsp` trong thư mục module tương ứng thuộc [scripts/lisp/](../../scripts/lisp/) (8 module: `_common/`, `cad_cleanup/`, `layers_views_print/`, `blocks/`, `architecture/`, `structure/`, `annotation/`, `text_tables/`) để phát hiện cả các file mới bổ sung chưa ghi vào bảng.
3. **Nêu rõ trong kế hoạch/trả lời** sẽ tận dụng hay mở rộng file `.lsp` cụ thể nào theo **Ma trận 4 trường hợp**:

- **TH1 — Đã có `[LIB-FUNC]` / `[MCP-AUTO]` khớp 100%:**
  - Nạp nhanh toàn bộ nhóm LISP lõi MCP qua [load_mcp_lisps.lsp](../../scripts/lisp/load_mcp_lisps.lsp) (`CAD_LOAD_MCP`, không giới hạn số file — tự nạp mọi file đã đăng ký và mở rộng tự do khi có thêm tool mới) và **gọi trực tiếp** các file sẵn có tại:
    - Lõi dùng chung & quét DWG 1-chạm: [cad_mcp_lib.lsp](../../scripts/lisp/_common/cad_mcp_lib.lsp) (`mcp:inspect-dwg-summary`, `mcp:ensure-dimstyle`, `mcp:is-frame-block-p`, `mcp:export-atad-frames`, `mcp:draw-lwpolyline`, `mcp:insert-grid-bubble`, `mcp:draw-linear-dim`, `mcp:insert-level-tag`, `mcp:draw-level-line`, `mcp:insert-downspout`, `mcp:set-stru-bolt-props`, `mcp:set-stru-nut-props`, `mcp:draw-wipeout-rect`)
    - Dọn hatch explode: [clean_all_exploded_hatch.lsp](../../scripts/lisp/cad_cleanup/clean_all_exploded_hatch.lsp) (`mcp:clean-exploded-hatch-in-bbox`)
    - Lưới trục + Bubble + 2 hàng Dim: [TT_DRAW_GRID_SYSTEM.lsp](../../scripts/lisp/architecture/TT_DRAW_GRID_SYSTEM.lsp) (`mcp:draw-grid-lines`, `mcp:annotate-grid-system`, `mcp:draw-grid-system`)
    - Giàn fascia & chuẩn hóa bulông: [TT_DRAW_FASCIA_TRUSS.lsp](../../scripts/lisp/structure/TT_DRAW_FASCIA_TRUSS.lsp) (`mcp:rebuild-fascia-elevation`, `mcp:rebuild-fascia-elevation-bays`, `mcp:draw-fascia-bay`, `mcp:clear-fascia-web-in-bbox`, `mcp:clear-fascia-bay-strict`), [TT_SET_STRU_BOLT_M12.lsp](../../scripts/lisp/structure/TT_SET_STRU_BOLT_M12.lsp) (`mcp:fix-truss-bolts-in-bbox`)
    - Mặt bằng giằng mái X & thanh chống: [TT_DRAW_ROOF_BRACING.lsp](../../scripts/lisp/structure/TT_DRAW_ROOF_BRACING.lsp) (`mcp:draw-bracing-x-bay`, `mcp:draw-bracing-x-batch`, `mcp:draw-roof-strut`)
    - Viewport Paper Space, Layer & Drawing List: [ZoomModelToLayout.lsp](../../scripts/lisp/layers_views_print/ZoomModelToLayout.lsp) (`ZML_AUDIT`, `ZML_FIX`, `mcp:batch-align-vps-to-frames`), [TT_LAYON_ALL.lsp](../../scripts/lisp/layers_views_print/TT_LAYON_ALL.lsp) (`T5`), [TT_SYNC_DRAWING_LIST.lsp](../../scripts/lisp/text_tables/TT_SYNC_DRAWING_LIST.lsp) (`mcp:sync-drawing-list`)
    - *(Và mọi file `[LIB-FUNC]` / `[MCP-AUTO]` bổ sung thêm trong [scripts/lisp/](../../scripts/lisp/))*
  - **CẤM** viết lại hàm trùng chức năng (`add_level`, `add_bubble`, `add_dim`, `add_spout`, `set-stru-bolt`...).
- **TH2 — Đã có `[LIB-FUNC]` khớp 70–90% nhưng dự án mới có biến thể/thông số khác:**
  - **CẤM copy tạo file trùng hoặc viết mới từ đầu!**
  - **BẮT BUỘC mở rộng trực tiếp file `.lsp` hiện có** bằng tham số tùy chọn (`Opt`, kiểm tra `nil` để giữ mặc định tương thích ngược 100%) và cập nhật lại thẻ `@PURPOSE` / `@FUNCS` ở đầu file.
- **TH3 — Đã có `[INTERACTIVE-PICK]` cùng nghiệp vụ:** *(tool đòi `getpoint`/`entsel`/`nentsel` thiết kế cho họa viên bấm chuột)*
  - **CẤM AI gọi trần qua `system_run_command`** (treo AutoCAD chờ click!).
  - **BẮT BUỘC đọc source file đó** để kế thừa đúng 100% công thức, layer, tên block và bọc lõi thành hàm `[LIB-FUNC]` `(mcp:...)` phi tương tác — không tự đoán lại công thức.
- **TH4 — Nghiệp vụ hoàn toàn mới chưa có trong `scripts/lisp/`:**
  - **Nếu lặp lại cho nhiều bản vẽ/dự án:** BẮT BUỘC đóng gói ngay thành `[LIB-FUNC]` tham số hóa 100% (nhận gốc/bbox/nhịp/tỉ lệ/layer/block; **cấm hardcode** tọa độ, đường dẫn máy, mã dự án, `fboundp`; có `*error*`, `UndoMark`, `OSMODE=0`, `REGENMODE=0` + `vla-Regen`), lưu vào đúng module trong `scripts/lisp/`, **đăng ký vào [load_mcp_lisps.lsp](../../scripts/lisp/load_mcp_lisps.lsp)**, và cập nhật **Bảng LISP của Skill + [docs/AI_AUTOLISP_GUIDE.md](../../docs/AI_AUTOLISP_GUIDE.md)**.
  - **Giới hạn của `scratch/*.lsp`:** CHỈ ĐƯỢC PHÉP làm **driver mỏng (thin caller)** truyền tọa độ/tham số bản vẽ hiện tại vào các hàm `mcp:*` đã có, hoặc script kiểm tra/vá 1 lần đặc thù.

- **Quy chuẩn Header đầu file `.lsp` (BẮT BUỘC chống trùng chức năng):** Mọi file `.lsp` mới tạo hoặc chỉnh sửa BẮT BUỘC có khối 6 thẻ ngay đầu file (`@FILE`, `@MODULE`, `@MODE`, `@PURPOSE`, `@FUNCS`, `@DEPENDS`) mô tả rõ chức năng chính để AI quét kiểm tra nhanh trước khi viết mới, tránh hoàn toàn việc tạo 2 file trùng hoặc gần giống tính năng.

---

## 3. QUY TRÌNH TRIỂN KHAI 4 GIAI ĐOẠN (CHUẨN MỌI DỰ ÁN)

### Giai đoạn 1: Phân Tích & Khám Phá Động (Auto-Discovery — KHÔNG ĐOÁN TỌA ĐỘ)
- **Nhận diện Template / Layer / Block thực tế:** Mặc định sử dụng hệ Layer, DimStyle (`ATAD1-<sc>`) và Block chuẩn ATAD của công ty; tuy nhiên khi mở file DWG/Template của dự án mới, luôn quét kiểm tra bảng Layer/Block/DimStyle thực tế đang có trong bản vẽ nếu khách hàng/dự án yêu cầu hệ quy chuẩn khác.
- **Phân tách PDF đa Revision (BẮT BUỘC):** Nếu dự án có nhiều bản vẽ/PDF ở các Revision khác nhau (vd. `Rev0` và `Rev1`), **phải hỏi xác nhận rõ với User** bản nào dùng làm chuẩn **lưới trục/nhịp trục**, bản nào dùng làm chuẩn **mặt bằng/cửa/mặt đứng** — tuyệt đối không trộn số đo nhịp của Rev cũ vào lưới trục của Rev mới.
- **Đọc chi tiết PDF độ phân giải cao:** Không đoán kích thước hay chi tiết nhỏ (cửa đi, cửa sổ, louver, ram dốc, diềm mái) từ ảnh thumbnail mờ; dùng script đọc text/vector và/hoặc **crop ảnh độ phân giải cao (`4x`)** từng vùng chi tiết trước khi vẽ.
- **Tách biệt gốc lưới trục với gốc khung `ATAD_FRAME`:** Luôn chạy 1-chạm `(mcp:inspect-dwg-summary "path/summary.txt" nil)` (hoặc `(mcp:export-atad-frames nil "path/frames.txt")`) đọc dữ liệu thật trong file DWG đang mở để lấy tổng hợp **khung tên + lưới trục chính (`X_axis1`, `Y_axisA`) + layer + top block** trong 1 lượt duy nhất. Tuyệt đối không dùng tọa độ mép khung thay cho gốc trục khi quy đổi sang tầng trên hoặc mặt đứng.
- Tuyệt đối **KHÔNG copy cứng tọa độ X/Y hay danh sách handle** từ bản vẽ hoặc dự án trước áp sang công trình mới. User thường sửa tay xen kẽ giữa các bước nên handle/tọa độ cũ luôn có thể thay đổi.

### Giai đoạn 2: Dựng Lưới 1:1 & Chốt Tỉ Lệ Với User (BẮT BUỘC DỪNG HỎI)
- **Nguyên tắc Vàng về Tỉ Lệ:** Không bao giờ mặc định `1/100`, `1/120`, `1/150` hay `1/80` cho dự án mới.
- Trình tự chuẩn: Vẽ **chỉ lưới trục 1:1 (`LWPOLYLINE`, `32 Gridline`)** -> Zoom & chụp ảnh cho user xem -> Dùng `ask_question` **hỏi User chốt tỉ lệ từng bản vẽ** (Plan, Roof, Elevations, Anchor Details) -> Chờ xác nhận rồi mới chèn khung tên, bubble, DimStyle (`ATAD1-<scale>`), tag và hatch theo đúng tỉ lệ đó.
- Khi có prompt/spec phức tạp hoặc thay đổi đa file: hoàn tất hỏi làm rõ và xuất `implementation_plan.md` chờ user duyệt ("ok" / "xác nhận") trước khi chạy lệnh sửa DWG.

### Giai đoạn 3: Thực Thi Chuẩn Hóa (Batch LISP & Chunking)
- Dùng `entmake` hoặc `vla-*` trong file `.lsp` nạp qua `system_run_command` theo từng cụm nhỏ (`chunk` <= 50–100 đối tượng/lần) để tránh treo AutoCAD.
- Mọi thao tác vẽ phải gán `OSMODE = 0` hoặc `"_non"`, tách Undo Mark (`vla-StartUndoMark` / `vla-EndUndoMark`), và phục hồi biến hệ thống qua `*error*`.

### Giai đoạn 4: Kiểm Tra Chéo & Báo Cáo (Verification)
- Sau mỗi lượt chạy LISP: đọc lại dữ liệu thật từ DWG ra `.txt` **VÀ/HOẶC** gọi `view_zoom_window` + `view_screenshot` tại các điểm nút/chi tiết nhỏ để xác nhận bằng mắt (nếu AutoCAD không bị minimize).
- Khi làm lại/chia lại module trên bản vẽ có sẵn: **BẮT BUỘC kiểm tra đối tượng thừa còn sót** (như `LINE` tim đứng phụ trên `32 Gridline`) và rà soát dời lại các mũi tên **`LEADER`** bị trỏ vào khoảng trống sau khi dời nút.
- Báo cáo cuối ngắn gọn: liệt kê đã làm gì, layer/block/số lượng, các điểm cần user kiểm tra thêm, và luôn ghi rõ trạng thái lưu file (**"File chưa lưu"** nếu chưa có lệnh lưu).

---

## 4. QUY ƯỚC LAYER & DIMSTYLE NỀN TẢNG (TÓM TẮT NHANH)

| Layer | Nhóm đối tượng chính |
|---|---|
| `31 Drawing` | Nét chính kiến trúc: tường kín, cửa, viền mái, bubble trục, ống xối plan, giàn `MLINE V50`, Sagrod D12 (`Color 61`) |
| `32 Gridline` | Lưới trục & đường cao độ (`LWPOLYLINE`) |
| `33 Flange steel` | Thép hình kết cấu, bản cánh cột/kèo H |
| `37 Purlin` | Xà gồ |
| `34 Border (bold wide)_Bracing_Flashing` | Thanh giằng chéo chữ X trên Mặt bằng Giằng mái (`ROOF BRACING PLAN`) |
| `41 Steel section` | Máng xối (`WIPEOUT`), tiết diện thép phụ |
| `42 Steel plate` | Bản mã đế chân cột, bản mã góc giàn fascia (`ANGLE`), tấm thép liên kết |
| `21 Dim` | Đường kích thước (`ATAD1-<scale>`) & Leader |
| `22 Hatch` | Hatch nền/móng, ngạch cửa (`Color 149`), nét hatch/nan/kính trong block (`ByLayer`), block thiết bị/site |
| `23 Tole Hatch` | Hatch tôn (`STEEL`) mái (`135°`/`45°`) & diềm mặt đứng (`45°`) |
| `12 Text-title` | Tiêu đề bản vẽ |
| `HIDDEN` | Đường chéo Opening (2 `LWPOLYLINE` rời), nét khuất bản mã & thanh chống |

- **DimStyle:** Dạng `ATAD1-<mẫu số tỉ lệ>` (tạo bằng `(mcp:ensure-dimstyle scale "ATAD1-1")` hoặc `c:DS`).

---

## 5. QUY TẮC AN TOÀN & CẨM NANG LỖI MCP AUTOCAD (GOLDEN RULES)

1. **KHÔNG tự động Save (`drawing_save`):** Chỉ lưu file khi User ra lệnh rõ ràng ("Ctrl+S", "save", "lưu file").
2. **Hạn chế của `system_run_lisp` (chỉ đọc):**
   - Tool này **CHẶN** `load`, `vlax-for`, `vla-item`, `vla-get-blocks`, `defun`; hàm `prin1-to-string` không tồn tại (dùng `vl-prin1-to-string`). Mọi xử lý đọc/ghi phức tạp PHẢI viết thành file `.lsp` và nạp qua `system_run_command` theo cú pháp `(load "C:/path/file.lsp") TEN_LENH ` (có dấu cách ở cuối).
   - Khi biểu thức LISP lỗi, tool có thể trả lại kết quả cached của lần trước — luôn kiểm tra `"ok": true` và kiểm chứng nội dung trả về.
   - `ssget "_W"` / `"_C"` trả rỗng qua MCP → dùng `ssget "X"` kết hợp bộ lọc tọa độ DXF `((-4 . ">,>,*") (10 x1 y1 -1e6) (-4 . "<,<,*") (10 x2 y2 1e6))`.
3. **`entity_list` & `cad_batch` (Chunking & Timeout 60s):**
   - `entity_list` quét toàn bản vẽ dễ timeout 60s → lọc hẹp bằng LISP `ssget "X"` hoặc xuất `.txt`.
   - Chia `cad_batch` thành các lô **tối đa 60–70 bước/lần** (đặc biệt với `entity_set_properties` hoặc `block_define` lớn). Biến `$bind` không dùng xuyên qua nhiều lần gọi `cad_batch`.
   - Nếu `system_run_command` báo timeout 60s khi `REGEN` / file nặng, AutoCAD có thể vẫn đã thực thi xong — **BẮT BUỘC đọc/kiểm tra lại DWG trước khi chạy lại** để tránh nhân đôi đối tượng.
4. **Cạm bẫy tạo/chèn Block & Wipeout (`block_insert` / `block_define`):**
   - **`block_insert` bỏ qua tham số scale:** Dùng `entity_create_block_ref` (truyền `scale_x`, `scale_y`) rồi gọi `block_set_attributes`, hoặc dùng hàm LISP `mcp:insert-grid-bubble` / `MakeInsert`.
   - **`block_define` chỉ nhận** `line`, `circle`, `arc`, `polyline`, `text`, `solid` (**không hỗ trợ** `rectangle` → dùng `polyline` 4 điểm kín; **không hỗ trợ** `hatch`, `linetype` nội khối → vẽ nét rời hoặc set sau).
   - **Lỗi hiển thị `ByBlock` trong `block_define`:** Hình học tạo qua `block_define` mặc định mang `Color = ByBlock (0)`, nên dù đặt ở layer `22 Hatch` vẫn ăn màu của block cha (`31 Drawing`). Với mọi nét hatch/nan/kính cần lên màu theo layer `22 Hatch`, bắt buộc gọi thêm `entity_set_properties` đặt **`color = 256 (ByLayer)`** và **`lineweight = "ByLayer"`**.
   - **`entity_create_wipeout` không hỗ trợ trên COM:** Luôn dùng `mcp:draw-wipeout-rect` (`LWPOLYLINE` kín + `_.WIPEOUT _P _Y`).
5. **Hành vi `vla-Copy` khi lệch vị trí:** Nếu sao chép đối tượng chứa Dynamic Properties/Block cần khớp chuẩn gốc, kiểm tra lại `InsertionPoint` và thuộc tính sau khi copy.
6. **Tôn trọng nguồn chuẩn duy nhất trong 10 Skills (Single Source of Truth):** Mọi thông số, công thức và checklist chi tiết theo từng hạng mục bản vẽ phải tra cứu trực tiếp trong Skill tương ứng tại `.agents/skills/` trước khi thực thi (không suy đoán hay ghi trùng ở nơi khác).

---

## 6. QUY TRÌNH LƯU FILE & ĐẨY GIT (`.dwg` & REPO HYGIENE)

1. **KHÔNG tự tạo file `*_backup_*.dwg`:** Không tự động nhân bản thêm file backup trên đĩa khi sửa `.dwg` (chỉ tạo khi User yêu cầu rõ); sử dụng `vla-StartUndoMark` / `vla-EndUndoMark`, file `.bak` mặc định của AutoCAD và lịch sử Git.
2. **Kiểm tra `Ctrl+S` trước khi `git push` `.dwg`:** Mọi thao tác qua MCP sửa trên AutoCAD COM đang mở chưa tự ghi xuống đĩa. Trước khi `git add`/`commit`/`push` file `.dwg`, **BẮT BUỘC kiểm tra `LastWriteTime` trên đĩa và trạng thái `saved` trong `drawing_info`**; nếu chưa lưu bản mới nhất, nhắc User bấm **`Ctrl+S`** trong AutoCAD trước khi đẩy lên GitHub.
3. **Vệ sinh Git Repo:** Không commit/push các file rác và file tạm (`*.bak`, `*_recover.dwg`, `*_backup_*.dwg`, `acad.err`, `scratch/`). Khi chạy `git` tự động, đặt `$env:GIT_TERMINAL_PROMPT="0"` để tránh treo tiến trình chờ nhập mật khẩu.
