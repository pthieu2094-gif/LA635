---
name: cad-viewport-zoom
description: >-
  ALWAYS activate this skill when the user asks to zoom from Model to Layout
  ("zoom từ model qua layout", "zoom layout", "tạo viewport", "căn viewport",
  "khung xanh khớp khung trắng", "sửa lệch viewport", "fix viewport"), or when
  creating, aligning, locking, or auditing AutoCAD Paper Space viewports in
  project LA635 or future CAD projects.
---

# AutoCAD Viewport Zoom: Model → Layout Standard

Quy trình chuẩn để đưa bản vẽ từ Model sang Layout trên AutoCAD qua MCP hoặc AutoLISP, đảm bảo **khung Model (xanh) khớp khít 100% vào khung bản vẽ (trắng/hồng) trên Layout** và **không bao giờ lệch viewport**.

---

## 1. Quy tắc Vàng về Lỗi Lệch Viewport (`DXF 12` & `DXF 68`)

> [!CAUTION]
> **Nguyên nhân gốc rễ hay gặp nhất khi tạo viewport tự động:**
> 1. Tool COM `viewport_create` đặt đúng Target `DXF 17`, nhưng thường để sót `DXF 12` (ViewCenter trong DCS) bằng tâm viewport active trước đó (ví dụ `(1135.0, 240.0, 0.0)`), làm toàn bộ khung Model bị trượt lệch hẳn khỏi khung giấy.
> 2. `entmod` **không sửa được** mã `DXF 12` của đối tượng `VIEWPORT`.
> 3. Lệnh `._MSPACE (setvar "CVPORT" k) ._ZOOM _C <x>,<y> <h> ._PSPACE` **chỉ có tác dụng khi viewport `k` đang nằm trong màn hình (`DXF 68 > 0`)**. Mọi viewport nằm ngoài vùng nhìn màn hình có `DXF 68 = -1` (inactive), nên `(setvar "CVPORT" k)` sẽ **thất bại âm thầm** và giữ nguyên tâm lệch cũ.

### Giải pháp bắt buộc
1. **Mở khóa toàn bộ viewport** trước khi chỉnh: `._-VPORTS _L _OFF _ALL  `.
2. **Chia cụm 6–8 sheet/lần** (hoặc zoom từng viewport), gọi `view_zoom_window` trên Paper Space sao cho cụm viewport đó **nằm trọn trên màn hình** (`DXF 68 > 0`).
3. Chỉ khi cụm đang hiện trên màn hình, chạy lần lượt cho từng viewport `k`:
   ```lisp
   ._MSPACE (setvar "CVPORT" k) ._ZOOM _C <vcx>,<vcy> <view_height> ._PSPACE
   ```
   Trong đó `view_height = H_vp_paper / scale`.
4. **Khóa lại toàn bộ viewport** sau khi căn xong: `._-VPORTS _L _ON _ALL  `.

---

## 2. Quy trình 4 Bước Triển khai (Linh hoạt — Mặc định chuẩn ATAD)

### Bước 1: Khảo sát bản vẽ (Auto-Discovery)
Không hardcode mù quáng cho dự án mới. Trước khi tạo/zoom:
1. **Quét khung Model:** Tìm block/polyline khung (mặc định ATAD: layer `A$Ce291ec07`), đọc bounding box `(W_model, H_model)`, tâm `(vcx, vcy)`, tên bản vẽ, và text tỷ lệ `1/S` đi kèm.
   - Phát hiện khung trùng lặp / bản vẽ cũ bỏ đi (nếu có) và xác nhận danh sách cuối cùng với user trước khi bố trí.
2. **Đo thông số Layout mẫu:** Đọc 1–2 sheet sẵn có trên Layout (ví dụ Cover, `S-01`, `S-02` trên layout `APD`, khung lớp `A$C3E861914` / `P1 Print`) để lấy:
   - Kích thước viewport giấy `W_vp x H_vp` và tọa độ `center_y` (mặc định ATAD: `415.503 x 292.0` mm, `center_y ≈ 241.33`).
   - Bước nhảy ngang giữa 2 sheet liên tiếp `dx = X_sheet(n) - X_sheet(n-1)` (mặc định ATAD: `dx = +420.5` mm).
   - Công thức tỷ lệ chuẩn xác từ khung thực tế:
     `scale = min(W_vp / W_model, H_vp / H_model)`
     *(Với chuẩn ATAD: `scale = 1.0 / (1.4 * S)` và `view_height = H_vp / scale = 408.8 * S`)*.

### Bước 2: Bố trí Sheet & Tạo Viewport
1. Cập nhật bảng Drawing List (`S-01` nếu có: tổng số bản vẽ, tên, số hiệu, tỷ lệ).
2. Copy khung bản vẽ trên Paper Space theo bước `dx` (dùng `cad_batch` + `entity_copy`, cập nhật text số hiệu/tên/tỷ lệ từng sheet).
3. Tạo các `VIEWPORT` theo tọa độ `(center_x, center_y, W_vp, H_vp, vcx, vcy, scale)` bằng `viewport_create`.

### Bước 3: Căn chuẩn Tâm Viewport (Khắc phục triệt để `DXF 12` & `DXF 68`)
Ngay sau khi tạo viewport (hoặc khi sửa viewport bị lệch):
- **Cách 1 (Qua AutoCAD MCP — hàng loạt theo cụm 6–8 sheet):**
  - Mở khóa: `._-VPORTS _L _OFF _ALL  `
  - Với mỗi cụm `6–8` sheet: gọi `view_zoom_window` bao khung Paper Space của cụm đó -> kiểm tra hoặc chạy `system_run_lisp` với `progn` / `foreach` (xem mục giới hạn MCP bên dưới).
  - Khóa lại: `._-VPORTS _L _ON _ALL  `
- **Cách 2 (Chạy trực tiếp trong AutoCAD bằng AutoLISP đi kèm):**
  - Trong project `LA635`, file `scripts/lisp/layers_views_print/ZoomModelToLayout.lsp` được `load_all_lisps.lsp` nạp tự động. Gõ `ZML_FIX` để tự zoom kích hoạt từng viewport và căn lại toàn bộ layout hiện tại, hoặc `ZML_ALIGN1` để pick 1 khung Model + 1 Viewport căn riêng lẻ.

### Bước 4: Kiểm tra & Nghiệm thu 100% (Verify)
1. **Audit bằng LISP toàn bộ danh sách viewport (`100%`, không bỏ sót):**
   - `DXF 12`: `|car 12| <= 0.1` và `|cadr 12| <= 0.1` (tâm lệch bằng 0).
   - `DXF 90`: bit `16384` bật (`(/= (logand f90 16384) 0)` — đã khóa viewport).
   - `DXF 45`: khớp `H_vp / scale`.
2. **Audit trực quan bằng ảnh (`view_screenshot`):**
   - Zoom Paper Space từng cụm sheet (`view_zoom_window`) -> **chờ xong hoàn toàn** mới gọi `view_screenshot` -> dùng `read_file` kiểm tra khung xanh nằm khít trong khung trắng/hồng.
   - **TUYỆT ĐỐI KHÔNG** gọi `view_screenshot` song song cùng lượt với `view_zoom_window` hay lệnh chỉnh sửa AutoCAD (tránh race condition chụp ảnh cũ).
3. **Không tự ý Save file `.dwg`** trừ khi người dùng yêu cầu rõ.

---

## 3. Lưu ý khi dùng MCP `system_run_lisp`
Tool `system_run_lisp` từ chối `defun`, `let`, `open`, `apply`, `vla-*`, `vlax-*`. Khi cần chạy inline qua MCP:
- Dùng `(progn (setq ...) (foreach ...))` cho biểu thức đọc (`entget`, `handent`, `assoc`, `logand`).
- Để gửi lệnh zoom/unlock/lock hàng loạt, dùng `command` / script tool hoặc chạy trực tiếp `ZML_FIX` trong AutoCAD nếu `LISP_POLICY=read` chặn `command`/`setvar`.

## 4. Bộ lệnh AutoLISP đi kèm (`scripts/ZoomModelToLayout.lsp`)
- `ZML_AUDIT`: Thống kê nhanh trên layout hiện tại: tổng VP, số VP lệch `DXF 12 > 0.1`, số VP chưa khóa, số VP đang inactive (`DXF 68 <= 0`).
- `ZML_FIX`: Tự động mở khóa, zoom kích hoạt từng viewport (`DXF 68 > 0`), đưa `DXF 12` về `(0,0)` theo `DXF 17` & `DXF 45`, khóa lại toàn bộ và chạy `ZML_AUDIT`. Bỏ qua các VP có `DXF 17 = (0,0)` để tránh làm mất vùng pan thủ công.
- `ZML_ALIGN1`: Đang ở Layout -> chọn 1 Viewport -> tự sang Model chọn 1 khung (Block/Polyline) hoặc Pick 2 góc -> tính tỷ lệ khớp khung và tự động căn + khóa viewport đó.
