---
name: cad-deployment-master-rule
description: Nguyên tắc điều phối tổng thể, Cổng kiểm tra tái sử dụng LISP 3 bước, quy trình 4 giai đoạn và quy tắc an toàn MCP cho mọi dự án triển khai bản vẽ AutoCAD.
trigger: always_on
---

# QUY TẮC ĐIỀU PHỐI TRIỂN KHAI BẢN VẼ AUTOCAD (UNIVERSAL MASTER RULE)

> **Tâm thế:** Bản rule này quy định **điều phối, tái sử dụng công cụ và an toàn MCP** cho MỌI dự án AutoCAD (LA635/B01/B02 chỉ là ví dụ tham chiếu). Toàn bộ thông số kỹ thuật chi tiết theo từng loại bản vẽ nằm trong **9 Skills chuyên môn** tại `.agents/skills/`.

---

## 1. BẢNG ĐIỀU PHỐI TỰ ĐỘNG (AUTO-DISPATCH 9 SKILLS)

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
| **Hệ Giàn Thép & Xà gồ Fascia** | `cad-steel-fascia-truss` | hệ giàn, fascia truss, V50, ANGLE, STRU_BOLT, STRU_NUT, xà gồ |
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
- Luôn chạy LISP quét đọc dữ liệu thật trong file DWG đang mở (ghi kết quả ra `.txt` trong `scratch/` rồi `read_file`), hoặc gọi `(mcp:export-atad-frames nil "path/frames.txt")`.
- Tuyệt đối **KHÔNG copy cứng tọa độ X/Y hay danh sách handle** từ dự án cũ (B01/B02/LA325) áp sang nhà mới. User thường sửa tay xen kẽ giữa các bước nên handle/tọa độ cũ luôn có thể thay đổi.
- Kiểm tra PDF/bản mẫu đối chiếu bằng script đọc tọa độ vector hoặc ảnh chụp màn hình User gửi (đối chiếu tỷ lệ pixel theo kích thước đã biết, vd. diềm 150 mm).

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
| `41 Steel section` | Máng xối (WIPEOUT), bản mã giàn fascia |
| `42 Steel plate` | Bản mã đế chân cột, tấm thép liên kết |
| `21 Dim` | Đường kích thước (`ATAD1-<scale>`) |
| `22 Hatch` | Hatch nền/cửa (ngạch cửa Color 149), block thiết bị/site, hatch kính |
| `23 Tole Hatch` | Hatch tôn (`STEEL`) mái & diềm |
| `12 Text-title` | Tiêu đề bản vẽ |
| `HIDDEN` | Đường chéo Opening (không block), nét khuất bản mã |

- **DimStyle:** Dạng `ATAD1-<mẫu số tỉ lệ>` (tạo bằng `(mcp:ensure-dimstyle scale "ATAD1-1")` hoặc `c:DS`).

---

## 5. QUY TẮC AN TOÀN MCP AUTOCAD (GOLDEN RULES)

1. **KHÔNG tự động Save (`drawing_save`):** Chỉ lưu file khi User ra lệnh rõ ràng ("Ctrl+S", "save", "lưu file").
2. **Hạn chế của `system_run_lisp`:** Tool này chỉ chạy biểu thức đọc thuần túy (`entget`, `getvar`, `vla-get-*`); nó **CHẶN** `load`, `vlax-for`, `vla-item`, `vla-get-blocks`. Mọi xử lý đọc/ghi phức tạp PHẢI viết thành file `.lsp` và nạp qua `system_run_command` theo cú pháp `(load "C:/path/file.lsp") TEN_LENH ` (có dấu cách ở cuối).
3. **Timeout 60s khi `REGEN` / file nặng:** Nếu `system_run_command` báo timeout, AutoCAD có thể vẫn đã thực thi xong — **BẮT BUỘC đọc/kiểm tra lại DWG trước khi chạy lại** để tránh nhân đôi đối tượng.
4. **Hành vi `vla-Copy` khi lệch vị trí:** Nếu sao chép đối tượng chứa Dynamic Properties/Block cần khớp chuẩn gốc, kiểm tra lại `InsertionPoint` và thuộc tính sau khi copy.
5. **Tôn trọng dữ liệu chi tiết trong 9 Skills:** Các công thức cụ thể (công thức chân cột $L = W + 2t_f + 20$, quy tắc `MIRROR` tag cao độ chống clash, tọa độ `STRU_BOLT` 2-Pass tại `yChordOut ± 6.5`, hatch tôn `135°`/`45°`, v.v.) phải tra cứu trực tiếp trong Skill tương ứng ở `.agents/skills/` trước khi thực thi.
