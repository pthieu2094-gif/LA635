---
name: cad-deployment-master-rule
description: Nguyên tắc điều phối tổng thể, Cổng kiểm tra tái sử dụng LISP 3 bước, quy trình 4 giai đoạn và quy tắc an toàn MCP cho mọi dự án triển khai bản vẽ AutoCAD.
trigger: always_on
---

# QUY TẮC ĐIỀU PHỐI TRIỂN KHAI BẢN VẼ AUTOCAD (UNIVERSAL MASTER RULE)

> **Tâm thế:** Bản rule này quy định **điều phối, tái sử dụng công cụ và an toàn MCP** cho MỌI dự án AutoCAD (LA635/B01/B02 chỉ là ví dụ tham chiếu). Toàn bộ thông số kỹ thuật chi tiết theo từng loại bản vẽ nằm trong **10 Skills chuyên môn** tại `.agents/skills/`.

---

## 1. BẢNG ĐIỀU PHỐI TỰ ĐỘNG (AUTO-DISPATCH 10 SKILLS)

Khi nhận yêu cầu AutoCAD/CAD, AI **BẮT BUỘC** đọc và kích hoạt Skill tương ứng trước khi viết code:

| Loại bản vẽ / Hạng mục | Skill tương ứng (`.agents/skills/`) | Từ khóa nhận diện |
|---|---|---|
| **Lưới trục, Khung tên & Drawing List** | `cad-arch-grid-frame` | lưới trục, grid, bubble, ATAD_FRAME, dim lưới, S01, drawing list |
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

## 2. CỔNG KIỂM TRA & TÁI SỬ DỤNG LISP / SCRIPT (3-STEP LISP REUSE GATE — BẮT BUỘC)

TUYỆT ĐỐI KHÔNG tự viết lại hàm/script vẽ hoặc xử lý CAD cho những nghiệp vụ đã có sẵn trong dự án. Trước khi sinh bất kỳ đoạn code `.lsp` / `.py` / `.mjs` nào, AI phải thực hiện đủ 3 bước:

1. **Bước 1 — Tra cứu danh mục sẵn có:**
   - Đọc mục **"Bảng Tái Sử Dụng LISP / Script Hiện Có"** ngay trong Skill đang kích hoạt và kiểm tra `docs/AI_AUTOLISP_GUIDE.md`.
   - Đối chiếu nhãn thực thi an toàn của tool:
     - **`[MCP-AUTO]`**: Chạy trực tiếp tự động qua `system_run_command` (sau khi đã `LA635_LOAD`).
     - **`[LIB-FUNC]`**: Gọi lại các hàm lõi phi tương tác (`mcp:*` trong `scripts/lisp/_common/cad_mcp_lib.lsp`, `_zml:*`, `MakeInsert`, `LM:setattributevalue`) bên trong script của bạn. **Cấm viết lại `add_level`, `add_bubble`, `add_dim`, `add_spout`, `set-stru-bolt`...**
     - **`[INTERACTIVE-PICK]`**: Tool dùng `getpoint`/`entsel`/`nentsel` thiết kế cho họa viên bấm chuột. **CẤM AI gọi trần qua `system_run_command`** (sẽ treo AutoCAD chờ click!). Chỉ đọc để lấy công thức/logic, gọi hàm `[LIB-FUNC]`, hoặc hướng dẫn User tự chạy.
2. **Bước 2 — Ưu tiên gọi sẵn trước khi chế mới:**
   - Luôn đảm bảo đã nạp thư viện bằng lệnh `LA635_LOAD` (từ `scripts/lisp/load_all_lisps.lsp`, tự nạp `_common` trước tiên).
   - Dùng ngay `mcp:ensure-dimstyle`, `mcp:export-atad-frames`, `ZML_AUDIT`, `ZML_FIX`, `mcp:batch-align-vps-to-frames`, `mcp:sync-drawing-list`, `mcp:fix-truss-bolts-in-bbox` khi khớp bài toán.
3. **Bước 3 — Tham số hóa & lưu trữ khi viết mới cho case lặp lại:**
   - Nếu tác vụ chưa có tool và mang tính tổng quát cho nhiều dự án: viết dưới dạng hàm **nhận tham số (tọa độ gốc, bbox, scale, layer, block name — KHÔNG hardcode tọa độ cố định)**, lưu vào thư mục module thích hợp trong `scripts/lisp/` và cập nhật `docs/AI_AUTOLISP_GUIDE.md`. Chỉ dùng `scratch/` cho script kiểm tra/vá 1 lần đặc thù của bản vẽ hiện tại.

---

## 3. QUY TRÌNH TRIỂN KHAI 4 GIAI ĐOẠN (CHUẨN MỌI DỰ ÁN)

### Giai đoạn 1: Phân Tích & Khám Phá Động (Auto-Discovery — KHÔNG ĐOÁN TỌA ĐỘ)
- **Phân tách PDF đa Revision (BẮT BUỘC):** Nếu dự án có nhiều bản vẽ/PDF ở các Revision khác nhau (vd. `Rev0` và `Rev1`), **phải hỏi xác nhận rõ với User** bản nào dùng làm chuẩn **lưới trục/nhịp trục**, bản nào dùng làm chuẩn **mặt bằng/cửa/mặt đứng** — tuyệt đối không trộn số đo nhịp của Rev cũ vào lưới trục của Rev mới.
- **Đọc chi tiết PDF độ phân giải cao:** Không đoán kích thước hay chi tiết nhỏ (cửa đi, cửa sổ, louver, ram dốc, diềm mái) từ ảnh thumbnail mờ; dùng script đọc text/vector và/hoặc **crop ảnh độ phân giải cao (`4x`)** từng vùng chi tiết trước khi vẽ.
- **Tách biệt gốc lưới trục với gốc khung `ATAD_FRAME`:** Luôn chạy LISP quét đọc dữ liệu thật trong file DWG đang mở (ghi `.txt` trong `scratch/` rồi `read_file`, hoặc `(mcp:export-atad-frames nil "path/frames.txt")`) để xác định riêng **tọa độ giao trục đầu tiên (`X_axis1`, `Y_axisA`)** và **gốc khung `ATAD_FRAME`**. Tuyệt đối không dùng tọa độ mép khung thay cho gốc trục khi quy đổi sang tầng trên hoặc mặt đứng.
- Tuyệt đối **KHÔNG copy cứng tọa độ X/Y hay danh sách handle** từ dự án cũ (B01/B02/LA325) áp sang nhà mới. User thường sửa tay xen kẽ giữa các bước nên handle/tọa độ cũ luôn có thể thay đổi.

### Giai đoạn 2: Dựng Lưới 1:1 & Chốt Tỉ Lệ Với User (BẮT BUỘC DỪNG HỎI)
- **Nguyên tắc Vàng về Tỉ Lệ:** Không bao giờ mặc định `1/100`, `1/120`, `1/150` hay `1/80` cho dự án mới.
- Trình tự chuẩn: Vẽ **chỉ lưới trục 1:1 (`LWPOLYLINE`, `32 Gridline`)** -> Zoom & chụp ảnh cho user xem -> Dùng `ask_question` **hỏi User chốt tỉ lệ từng bản vẽ** (Plan, Roof, Elevations, Anchor Details) -> Chờ xác nhận rồi mới chèn khung tên, bubble, DimStyle (`ATAD1-<scale>`), tag và hatch theo đúng tỉ lệ đó.
- Khi có prompt/spec phức tạp hoặc thay đổi đa file: hoàn tất hỏi làm rõ và xuất `implementation_plan.md` chờ user duyệt ("ok" / "xác nhận") trước khi chạy lệnh sửa DWG.

### Giai đoạn 3: Thực Thi Chuẩn Hóa (Batch LISP & Chunking)
- Dùng `entmake` hoặc `vla-*` trong file `.lsp` nạp qua `system_run_command` theo từng cụm nhỏ (`chunk` <= 50–100 đối tượng/lần) để tránh treo AutoCAD.
- Mọi thao tác vẽ phải gán `OSMODE = 0` hoặc `"_non"`, tách Undo Mark (`vla-StartUndoMark` / `vla-EndUndoMark`), và phục hồi biến hệ thống qua `*error*`.

### Giai đoạn 4: Kiểm Tra Chéo & Báo Cáo (Verification)
- Sau mỗi lượt chạy LISP: đọc lại dữ liệu thật từ DWG ra `.txt` **VÀ/HOẶC** gọi `view_zoom_window` + `view_screenshot` tại các điểm nút/chi tiết nhỏ để xác nhận bằng mắt (nếu AutoCAD không bị minimize).
- Báo cáo cuối ngắn gọn: liệt kê đã làm gì, layer/block/số lượng, các điểm cần user kiểm tra thêm, và luôn ghi rõ trạng thái lưu file (**"File chưa lưu"** nếu chưa có lệnh lưu).

---

## 4. QUY ƯỚC LAYER & DIMSTYLE NỀN TẢNG (TÓM TẮT NHANH)

| Layer | Nhóm đối tượng chính |
|---|---|
| `31 Drawing` | Nét chính kiến trúc: tường, cửa, viền mái, bubble trục, ống xối plan |
| `32 Gridline` | Lưới trục & đường cao độ (`LWPOLYLINE`) |
| `33 Flange steel` | Thép hình kết cấu / cánh cột H |
| `34 Main steel` / `37 Purlin` | Khung kèo chính / xà gồ |
| `34 Border (bold wide)_Bracing_Flashing` | Thanh giằng chéo chữ X trên Mặt bằng Giằng mái (`ROOF BRACING PLAN`) |
| `41 Steel section` | Máng xối (WIPEOUT), bản mã giàn fascia |
| `42 Steel plate` | Bản mã đế chân cột, tấm thép liên kết |
| `21 Dim` | Đường kích thước (`ATAD1-<scale>`) |
| `22 Hatch` | Hatch nền/cửa (ngạch cửa Color 149), block thiết bị/site, hatch kính |
| `23 Tole Hatch` | Hatch tôn (`STEEL`) mái & diềm |
| `12 Text-title` | Tiêu đề bản vẽ |
| `HIDDEN` | Đường chéo Opening (không block), nét khuất bản mã |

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
6. **Tôn trọng dữ liệu chi tiết trong Skills:** Các công thức cụ thể (chân cột $L = W + 2t_f + 20$, `MIRROR` tag cao độ chống clash, `STRU_BOLT` 2-Pass tại `yChordOut ± 6.5`, tất cả end bay có `V50` trên/dưới, `Sagrod D12` dày `12mm` với bay `<= 6.5m` mặc định 1 hàng và bay `> 6.5m` BẮT BUỘC hỏi lại User số hàng, hatch tôn `135°`/`45°`, cửa mặt đứng theo mặt bằng, giằng X mái lùi nút...) phải tra cứu trực tiếp trong Skill tương ứng ở `.agents/skills/` trước khi thực thi.

---

## 6. QUY TRÌNH BACKUP, LƯU FILE & ĐẨY GIT (`.dwg` & REPO HYGIENE)

1. **Backup trước batch lớn:** Trước khi thực hiện sửa đổi hàng loạt trên `.dwg` đang mở, tạo bản sao lưu có ngày (vd. `<tên>_backup_YYYYMMDD.dwg`) nếu chưa có bản sao lưu cùng ngày.
2. **Kiểm tra `Ctrl+S` trước khi `git push` `.dwg`:** Mọi thao tác qua MCP sửa trên AutoCAD COM đang mở chưa tự ghi xuống đĩa. Trước khi `git add`/`commit`/`push` file `.dwg`, **BẮT BUỘC kiểm tra `LastWriteTime` trên đĩa và trạng thái `saved` trong `drawing_info`**; nếu chưa lưu bản mới nhất, nhắc User bấm **`Ctrl+S`** trong AutoCAD trước khi đẩy lên GitHub.
3. **Vệ sinh Git Repo:** Không commit/push các file rác và file tạm (`*.bak`, `*_recover.dwg`, `*_backup_*.dwg`, `acad.err`, `scratch/`). Khi chạy `git` tự động, đặt `$env:GIT_TERMINAL_PROMPT="0"` để tránh treo tiến trình chờ nhập mật khẩu.
