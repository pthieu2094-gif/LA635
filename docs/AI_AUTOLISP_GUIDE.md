# HƯỚNG DẪN TÍCH HỢP & TÁI SỬ DỤNG AUTOLISP / SCRIPT CHO AI (MỌI DỰ ÁN CAD)

> Thư viện công cụ tập trung tại `scripts/lisp/`, tự động nạp toàn bộ bằng `acaddoc.lsp` hoặc lệnh **`CAD_LOAD_ALL`** (`load_all_lisps.lsp` — 8 module); riêng khi AI chạy qua MCP, ưu tiên **`CAD_LOAD_MCP`** (`load_mcp_lisps.lsp` — nạp nhanh toàn bộ nhóm file lõi `[LIB-FUNC]`/`[MCP-AUTO]` trong `< 0.2s`, mở rộng không giới hạn).

---

## 0. QUY TẮC TÁI SỬ DỤNG LISP & PHÂN LOẠI NHÃN AN TOÀN (BẮT BUỘC ĐỌC)

- **Tuân thủ Ma trận 4 trường hợp (LISP-First Gate)** tại Mục 2 của [cad-deployment-master-rule.md](../.agents/rules/cad-deployment-master-rule.md): trước khi viết code mới phải rà soát bảng bên dưới **VÀ** quét header đầu file `.lsp` trong thư mục module tương ứng của `scripts/lisp/` để tránh viết trùng.
- **Quy chuẩn Header đầu file `.lsp`:** Mọi file `.lsp` mới hoặc sửa đổi bắt buộc đặt khối 6 thẻ ngay đầu file (`@FILE`, `@MODULE`, `@MODE`, `@PURPOSE`, `@FUNCS`, `@DEPENDS`) mô tả rõ chức năng chính để AI nhận diện nhanh mà không cần đọc hết toàn bộ source.

Trước khi chạy bất kỳ lệnh hay viết file `.lsp` mới, AI phải kiểm tra nhãn của tool:

| Nhãn | Ý nghĩa | Cách AI sử dụng |
|---|---|---|
| **`[MCP-AUTO]`** | Lệnh không đòi chọn chuột tương tác, chạy thẳng được qua `system_run_command` (hoặc truyền đủ đối số trên dòng lệnh). | Gọi trực tiếp qua `(load ...)` hoặc sau `CAD_LOAD_MCP` / `CAD_LOAD_ALL`. |
| **`[LIB-FUNC]`** | Hàm AutoLISP thuần (`mcp:*`, `_zml:*`, `MakeInsert`, `LM:*`) nhận tọa độ/vla-object làm tham số. | Gọi trực tiếp bên trong file `.lsp` batch do AI tạo ra — **KHÔNG tự viết lại**. |
| **`[INTERACTIVE-PICK]`** | Tool thiết kế cho **họa viên CAD bấm chuột** (`getpoint`, `entsel`, `nentsel`, `ssget` thủ công). | **CẤM AI gọi trần qua `system_run_command`** (sẽ treo AutoCAD chờ click chuột!). AI chỉ đọc để lấy logic/công thức, gọi hàm con `[LIB-FUNC]` bên trong (nếu có), hoặc hướng dẫn User tự gõ lệnh. |

---

## 0.1. TƯƠNG THÍCH MCP AUTOCAD & POWERSHELL WINDOWS

- **Quy tắc vận hành & cạm bẫy MCP AutoCAD** (`system_run_lisp`, `block_insert` vs `entity_create_block_ref`, `block_define` `ByLayer`, `cad_batch`, `WIPEOUT`, timeout `60s`): xem bản chuẩn duy nhất tại **Mục 5** của [cad-deployment-master-rule.md](../.agents/rules/cad-deployment-master-rule.md).
- **PowerShell trên Windows:** Tên biến **không phân biệt hoa/thường** (`$a` ghi đè `$A`, `$l` ghi đè `$L`, `$r` trùng alias `Invoke-History` — tránh đặt tên 1 ký tự); escape cẩn thận dấu ngoặc kép với đường dẫn có khoảng trắng (`"Duong dan co dau cach\file.dwg"`).

---

## 1. MODULE CỐT LÕI: `_common/cad_mcp_lib.lsp` `[LIB-FUNC]`

Được nạp **đầu tiên** bởi `CAD_LOAD_MCP` và `CAD_LOAD_ALL`. Mọi script AI sinh ra đều phải ưu tiên gọi trực tiếp các hàm này:

| Hàm `[LIB-FUNC]` | Tác dụng |
|---|---|
| `(mcp:ensure-dimstyle scaleNum baseStyle)` | Tạo/kích hoạt DimStyle `ATAD1-<scale>` từ `ATAD1-1`. |
| `(mcp:draw-lwpolyline pts closedP layer colorOpt)` | Vẽ `LWPOLYLINE` DXF an toàn (không lệ thuộc `OSMODE`). |
| `(mcp:insert-grid-bubble pt txt sc layerName)` | Chèn `ATAD_GRIDLINE_TAG` và điền attribute `SYMBOL`. |
| `(mcp:draw-linear-dim p1 p2 pDimLine dimStyle layer)` | Vẽ `DIMLINEAR` với `_non` trên layer `21 Dim`. |
| `(mcp:insert-level-tag pt lvl note sc flipP)` | Chèn `ATAD_LEVEL_TAG` (`LEVEL`/`NOTE`), lật ngược chuẩn bằng `_.MIRROR` + `MIRRTEXT=0` (không dùng XScale âm). |
| `(mcp:draw-level-line pts)` | Vẽ đường cao độ `LWPOLYLINE` thẳng hoặc gãy khúc (`32 Gridline`) + `DRAWORDER _B`. |
| `(mcp:insert-downspout x y leng dia)` | Chèn `TT-Dowspout 2021-12-07-D`, set `Leng`/`Diameter`, `DRAWORDER _F`. |
| `(mcp:set-stru-bolt-props vlaObj boltSize plateThk)` | Set `STRU_BOLT` đúng 2-Pass: Pass 1 `Bolt Size` -> Pass 2 `2_PLATE_THK`. |
| `(mcp:set-stru-nut-props vlaObj boltSize)` | Set `STRU_NUT` `Bolt Size`. |
| `(mcp:draw-wipeout-rect p1 p2 layerName)` | Vẽ `LWPOLYLINE` kín -> `_.WIPEOUT _P _Y` sạch. |
| `(mcp:is-frame-block-p vlaObj blkPattern)` | Nhận diện động block khung tên (`ATAD_FRAME`, `*FRAME*`, hoặc block `A$C*` có attribute `DRAWINGNAME`/`NO.`). |
| `(mcp:export-atad-frames blkPattern outTxtPath)` | Auto-Discovery toàn bộ khung tên (tự nhận diện động khi truyền `nil`, hoặc theo `blkPattern`) trong Model, sort trái->phải, ghi ra `.txt`. |
| `(mcp:inspect-dwg-summary outTxtPath blkPatternOpt)` | Quét tổng hợp 1-chạm toàn bộ DWG (Tổng quan, Khung tên, Lưới trục chính `32 Gridline`, Layer & Top 30 Block) ra 1 file `.txt` trong 1 lượt MCP. |

---

## 2. DANH MỤC CÔNG CỤ THEO MODULE (`scripts/lisp/`)

### 2.1. Dọn dẹp & Chuẩn hóa Hình học (`cad_cleanup/`)
| File | Lệnh | Nhãn | Chức năng |
|---|---|---|---|
| `TT_CHUYEN_Z_VE_0.lsp` | `ZZZ` | `[INTERACTIVE-PICK]` / batch ssget | Ép toàn bộ đối tượng về cao độ `Z = 0` (Flatten). |
| `clean_all_exploded_hatch.lsp` | `(mcp:clean-exploded-hatch-in-bbox ...)`, `CLEAN_EXPLODED_HATCH` | `[LIB-FUNC]` / `[INTERACTIVE-PICK]` | Quét và xóa các đoạn `LINE` chéo ngắn sinh ra do hatch bị explode trong vùng bbox chỉ định. |
| `joinline.lsp` | `nn` | `[INTERACTIVE-PICK]` | PEDIT Join nối các Line/Arc/Pline chạm đầu thành Polyline liên tục. |
| `Break_Curve_Tai_1_Diem_BRN.lsp` | `brn` | `[INTERACTIVE-PICK]` | Cắt đối tượng (Line, Pline, Arc...) tại 1 điểm pick. |
| `LC_Chuyen_Ve_ByLayer.lsp` | `LC` | `[INTERACTIVE-PICK]` | Đưa Color, Linetype, Lineweight về `ByLayer`. |
| `TT_CANH_DIEM_DAU_LINE.lsp` | `BLB, BLT, BLL, BLR` | `[INTERACTIVE-PICK]` | Căn chỉnh điểm đầu đoạn thẳng theo Bottom/Top/Left/Right. |
| `Rai_Doi_Tuong_RDT.lsp` | `rdt` | `[INTERACTIVE-PICK]` | Rải đối tượng dọc đường dẫn với bước cố định. |
| `TT_SNAP_ON.lsp`, `tl.lsp`, `TT_SHOW_DXF_CODE.lsp` | `5`, `TL`, `show` | `[INTERACTIVE-PICK]` | Bật Snap, cắt tỉa `TL`, soi DXF code đối tượng. |
| `TT_BUI_THANH_TRI.lsp` | Gói tổng hợp | `[INTERACTIVE-PICK]` | Gói tiện ích cá nhân cũ (chứa nhiều tên lệnh trùng `DS, CD, BD, BM, VKN...` — cẩn trọng xung đột!). |

### 2.2. Layer, Viewport & In ấn (`layers_views_print/`)
| File | Lệnh | Nhãn | Chức năng |
|---|---|---|---|
| `ZoomModelToLayout.lsp` | `ZML_AUDIT`, `ZML_FIX`, `ZML_ALIGN1`, `ZML_BATCH_MATCH` | `[MCP-AUTO]` (`AUDIT`/`FIX`/hàm `mcp:batch-align-vps-to-frames`) + `[INTERACTIVE-PICK]` (`ALIGN1`/`BATCH_MATCH`) | Kiểm tra DXF 12/68/Lock của toàn bộ Viewport Layout; tự căn tâm khớp khung Model; `mcp:batch-align-vps-to-frames` tự động can đồng loạt toàn bộ Layout. |
| `TT_FIELD_SCALE_VIEWPORT.lsp` | `FS`, hàm `LM:setattributevalue` | `[INTERACTIVE-PICK]` / `[LIB-FUNC]` | Gán Field `CustomScale` tự động của Viewport vào Attribute khung tên (`ATAD_FRAME`). |
| `VIEWPORT_LOCK_Z.lsp` / `TT_KHOA_VIEWPORT.lsp` | `Z` / `W` | `[INTERACTIVE-PICK]` | Khóa/mở khóa hiển thị Viewport (`DisplayLocked`). |
| `TT_LAYON_ALL.lsp` | `T5` | `[MCP-AUTO]` | Bật sáng và mở khóa toàn bộ Layer (`LAYON`, `LAYTHW`). |
| `FFx_Loc_Doi_Tuong.lsp` | `FF, ffd, fft, ffh, ffb, ffv` | `[INTERACTIVE-PICK]` | Lọc chọn nhanh theo loại đối tượng (Dim, Text, Hatch, Block, Viewport). |
| `TONG_HOP_Chinh_Layer.lsp` / `TONG_HOP_Chuyen_Layer.lsp` | `31, 32, 33, 21, 22, 41...` | `[INTERACTIVE-PICK]` | Gán nhanh đối tượng chọn về Layer chuẩn ATAD. |
| `TT_LAYOUT_MODEL_TAB.lsp`, `TT_SCALE_NHANH.lsp`, `TT_TIEN_ICH_KHAC.lsp` | `MM`, `GG`, `KL, WW, SS...` | `[INTERACTIVE-PICK]` | Đổi tab Model/Layout, scale nhanh, ẩn/hiện tạm đối tượng. |
| `IN_TPL_MP_Hang_Loat.VLX`, `convertfont.VLX` | `IN`, `convertfont` | `[INTERACTIVE-PICK]` | In hàng loạt khung tên TPL/MP; chuyển đổi bảng mã font chữ CAD. |

### 2.3. Quản lý Block (`blocks/`)
| File | Lệnh | Nhãn | Chức năng |
|---|---|---|---|
| `TT_THAY_THE_BLOCK.lsp` | `TTB` | `[INTERACTIVE-PICK]` | Thay thế block hàng loạt giữ nguyên tỉ lệ & góc xoay. |
| `LM_ChangeBlockBasePoint.lsp` | `CBP`, `CBC` | `[INTERACTIVE-PICK]` | Đổi điểm chèn (Base Point) Block không làm dịch vị trí các bản chèn hiện có. |
| `LM_CopyRenameBlock.lsp` | `cb`, `rr` | `[INTERACTIVE-PICK]` | Copy và đổi tên thành Block mới độc lập. |
| `DTB_Doi_Ten_Block.lsp`, `TT_RENAME_BLOCK_RB1.lsp` | `DTB`, `RB1` | `[INTERACTIVE-PICK]` | Đổi tên định nghĩa Block / đánh số lại Block. |

### 2.4. Kiến trúc (`architecture/`)
| File | Lệnh | Nhãn | Chức năng |
|---|---|---|---|
| `TT_DOOR.lsp` | `door` | `[INTERACTIVE-PICK]` | Vẽ nhanh cửa mặt đứng/mặt bằng (tham khảo kích thước khung chuẩn 65mm). |
| `TT_STAIRCASE_V1.lsp` | `cc` | `[INTERACTIVE-PICK]` | Vẽ cầu thang tự động chia bậc và chiếu nghỉ. |
| `TT_VE_DO_DOC_SLOPE.lsp` | `S1`, hàm `MakeInsert` | `[INTERACTIVE-PICK]` / `[LIB-FUNC]` | Chèn ký hiệu dốc mái `ATAD_SLOPE_TOP`. |
| `TT_DRAW_SLOPE_XLINE.lsp` | `s2` | `[INTERACTIVE-PICK]` | Dựng `XLINE` tia dốc mái theo độ dốc %. |
| `TT_DRAW_GRID_SYSTEM.lsp` | `(mcp:draw-grid-lines ...)`, `(mcp:annotate-grid-system ...)`, `(mcp:draw-grid-system ...)` | `[LIB-FUNC]` | Dựng lưới trục 1:1 (`32 Gridline`), gắn bubble `ATAD_GRIDLINE_TAG` chạm khít và 2 hàng dim `ATAD1-<sc>`. |
| `Pick_Dien_Tich_Phong.lsp` | `32` | `[INTERACTIVE-PICK]` | Pick đo diện tích phòng và xuất Text ghi chú. |

### 2.5. Kết cấu & Thép hình (`structure/`)
| File | Lệnh / Hàm | Nhãn | Chức năng |
|---|---|---|---|
| `TT_SET_STRU_BOLT_M12.lsp` | `FIX_FASCIA_BOLTS_M12`, `(mcp:fix-truss-bolts-in-bbox ...)` | `[MCP-AUTO]` (hàm bbox) / `[INTERACTIVE-PICK]` | Chuẩn hóa `STRU_BOLT` (`M12`, `2_PLATE_THK=6.5`) & `STRU_NUT` (`M12`), dịch flush bù khoảng hở `1.5 mm` nếu cần. |
| `TT_DRAW_FASCIA_TRUSS.lsp` | `(mcp:rebuild-fascia-elevation ...)`, `(mcp:rebuild-fascia-elevation-bays ...)`, `(mcp:draw-fascia-bay ...)`, `(mcp:clear-fascia-bay-strict ...)`, `(mcp:draw-fascia-sagrod-1seg ...)`, `(mcp:clear-fascia-web-in-bbox ...)` | `[LIB-FUNC]` | Dựng/làm lại trọn bộ hệ giàn fascia `MLINE V50`, bản mã `ANGLE t=5mm`, `STRU_BOLT`/`STRU_NUT` M12 2-Pass (`6.5mm`, nhân bản nhanh bằng `vla-Copy`), và `Sagrod D12` (`Color 61`, `12mm`, hỗ trợ 1 hoặc 2 đoạn). |
| `TT_DRAW_ROOF_BRACING.lsp` | `(mcp:draw-bracing-x-bay ...)`, `(mcp:draw-bracing-x-batch ...)`, `(mcp:draw-roof-strut ...)` | `[LIB-FUNC]` | Rải hàng loạt giằng chéo chữ X lùi nút `150 mm`, ghi chú `ROD D..` và vẽ cặp thanh chống `HIDDEN`. |
| `TT_DUONG_BAO_BU_LONG.lsp` | `BDT` | `[INTERACTIVE-PICK]` | Khoanh đường bao góc bo `FILLET R=250` nét đứt layer `TT-DB` màu đỏ/xanh cho nhóm chân cột bu lông neo. |
| `TT_BAN_MA_PLATE.lsp`, `TT_BAN_MA_NGAM.lsp` | `BM`, `BMN` | `[INTERACTIVE-PICK]` | Vẽ chi tiết bản mã đế & bản mã ngàm chân cột kết cấu. |
| `TT_ENDPLATE_SIKAGROUT.lsp` | `1E` | `[INTERACTIVE-PICK]` | Vẽ nhanh bản mã đầu cột kèm vữa chèn `SIKAGROUT`. |
| `TT_SLOT_HOLE.lsp` | `OV` | `[INTERACTIVE-PICK]` | Vẽ nhanh lỗ oval (Slot Hole) cho liên kết bulông. |
| `TT_TI_GIANG_2V25.lsp`, `TT_V45_KEO_TI.lsp`, `TT_VE_GIANG_X.lsp` | `TI`, `VKN/VKD`, `x1/x2` | `[INTERACTIVE-PICK]` | Giằng mái & kết cấu mái: ty giằng `2V25` (`38 Solid rod`), V giằng kèo (`VKN`/`VKD`, `36 Tole`), giằng chéo chữ X (`x1`/`x2` tự lùi nút `150 mm` trên layer `34 Border (bold wide)_Bracing_Flashing` — xem Skill `cad-steel-roof-bracing`). |
| `TT_DAT_COT_TRUC.lsp`, `TT_TIET_DIEN_TD1.lsp`, `TT_VE_MAT_CAT_THEP_TO_HOP.lsp`, `TT_COT_DAM_MC6.lsp` | `SCL1`, `TD1`, `VI`, `fc, wc, BMC6, DMC6, ST` | `[INTERACTIVE-PICK]` | Rải cột, vẽ tiết diện thép chữ I/H tổ hợp & mặt cắt. |
| `Tien_Ich_Ve_Ket_Cau.lsp`, `Q_TRUC_PRO.lsp`, `VLT_Ve_Luoi_Truc_V7.VLX`, `DLT_Danh_So_Luoi_Truc.VLX`, `TT_PORTAL.VLX`, `TT_BRACING_X.VLX`, `TT_BU_LONG_NEO_V4.VLX`, `TT_MC1..MC6.VLX`, `TT_LIEN_KET_DAU_HOI_EW1.VLX` | `CLD, N, XG...`, `R1..R4`, `VLT`, `DLT`, `PORTAL`... | `[INTERACTIVE-PICK]` | Bộ lệnh dựng khung/lưới/kết cấu VLX tương tác dành cho kỹ sư thao tác tay. |

### 2.6. Kích thước & Ghi chú (`annotation/`)
| File | Lệnh | Nhãn | Chức năng |
|---|---|---|---|
| `TT_TAO_DIM.lsp` | `DS` | `[MCP-AUTO]` (chạy `(command "_.DS" "100")` nếu cần) / `[INTERACTIVE-PICK]` | Khởi tạo nhanh DimStyle `ATAD1-<scale>` từ `ATAD1-1`. (Khuyến nghị AI dùng `(mcp:ensure-dimstyle ...)`). |
| `TT_TDTL_LAYER_DIM.lsp`, `TT_SPACE_DIM.lsp`, `TT_TEXT_DIM_BELOW.lsp` | `TDTL`, `SD`, `TD` | `[INTERACTIVE-PICK]` | Dọn layer Dim, căn đều khoảng cách chân Dim (`DIMSPACE`), chèn chữ chú thích dưới đường Dim. |
| `Auto_Cut_Dimension_CD_BD.lsp` | `CD`, `BD` | `[INTERACTIVE-PICK]` | Cắt chân Dim (`CD`) và gióng hàng chân Dim (`BD`) đồng loạt. |
| `TT_TAG_MULTILEADER.lsp`, `TT_ADD_LEADER.lsp`, `TT_CANH_LEADER_TEXT.lsp` | `TAG`, `AD1`, `alr`, `all` | `[INTERACTIVE-PICK]` | Đánh tag MultiLeader, thêm mũi tên Leader, căn thẳng hàng Text Leader. |
| `TT_KHOANH_MAY_REV.lsp`, `TT_UPDATE_CAO_DO.lsp`, `LISP_TAG_GHI_CHU.lsp` | `REV`, `CAODO`, `TG` | `[INTERACTIVE-PICK]` | Khoanh đám mây sửa đổi `REV`, cập nhật cao độ tự động `CAODO`, tag ghi chú. |

### 2.7. Bảng biểu & Text (`text_tables/`)
| File | Lệnh / Hàm | Nhãn | Chức năng |
|---|---|---|---|
| `TT_SYNC_DRAWING_LIST.lsp` | `SYNC_DWG_LIST`, `(mcp:sync-drawing-list ...)` | `[MCP-AUTO]` (hàm) / `[INTERACTIVE-PICK]` (lệnh) | Quét Attribute khung tên (`NO.`, `DRAWINGNAME`, `REV`) và tự động điền/sắp xếp bảng `ACAD_TABLE` Drawing List. |
| `TT_XUAT_DANH_SACH_KHUNG_TEN_ATAD.lsp`, `TT_XUAT_DANH_SACH_BAN_VE.lsp` | `EAT1`, `eatt` | `[INTERACTIVE-PICK]` | Xuất danh sách khung tên ATAD / bản vẽ ra bảng CAD hoặc Excel. |
| `TT_CONVERT_FIELD_TO_TEXT.lsp`, `Copy_Tang_Dan_COT.lsp`, `TT_COPY_TEXT.lsp` | `f2t`, `cot`, `d1` | `[INTERACTIVE-PICK]` | Chuyển Field sang Text tĩnh, copy text tăng số thứ tự (`cot`), copy ghi đè (`d1`). |
| `Edit_Truc_Tiep_Text_ATT.lsp`, `Match_Text_Vao_ATT_Block.lsp`, `Thong_Ke_Text_Ra_Bang.lsp` | `edt`, `t2a`, `tkt` | `[INTERACTIVE-PICK]` | Sửa nhanh Attribute, gán Text vào Attribute, thống kê Text ra bảng. |
| `Xuat_Toa_Do_CAD_Excel_XTD.lsp`, `Xuat_Toa_Do_Nhieu_Doi_Tuong_ATX.lsp` | `XTD`, `atx` | `[INTERACTIVE-PICK]` | Xuất tọa độ tâm/đỉnh đối tượng sang Excel. |
| `Tien_Ich_Text_Toan_Dien.lsp`, `TONG_HOP_Chinh_Sua_Text.lsp` | `RT`, `CTT`, `TC`... | `[INTERACTIVE-PICK]` | Xoay text, tìm & thay thế text hàng loạt (Lưu ý: cả 2 file cùng định nghĩa `TC`). |

### 2.8. Script Mẫu Tham Khảo Python COM (`scripts/python/`)
- **`scripts/python/`**: `process_all_walls_and_hatch.py`, `execute_mirror_wc.py`, `create_rolling_blocks.py`, `create_window_blocks.py`, `fix_all_issues.py`, `capture_screen.py` (mẫu automation Python COM / xử lý tường / hatch / block cửa).
