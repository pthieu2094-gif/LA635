# QUY TẮC TRIỂN KHAI BẢN VẼ AUTOCAD (DRAFTING RULES — BẢN TÓM TẮT ĐỒNG BỘ)

> **Lưu ý:** Tài liệu này đã được chuẩn hóa về làm **tổng hợp tóm tắt cho họa viên/kỹ sư**, áp dụng chung cho mọi dự án AutoCAD, đồng bộ 100% với **10 Skills** tại [.agents/skills/](../.agents/skills/), Master Rule điều phối tại [cad-deployment-master-rule.md](../.agents/rules/cad-deployment-master-rule.md) và danh mục LISP tại [AI_AUTOLISP_GUIDE.md](AI_AUTOLISP_GUIDE.md). Khi triển khai chi tiết từng hạng mục, luôn ưu tiên tra cứu trực tiếp Skill tương ứng.

---

## 1. Hệ thống Layer & DimStyle chuẩn ATAD (Mặc định công ty)

> **Quy tắc Template:** Hệ Layer/Block/DimStyle bên dưới là quy chuẩn mặc định của công ty. Nếu dự án mới dùng file DWG/Template riêng của khách hàng, luôn quét kiểm tra bảng Layer/Block/DimStyle thực tế trong bản vẽ đang mở trước khi triển khai.

| Tên Layer | Nhóm đối tượng chính |
| :--- | :--- |
| `31 Drawing` | Nét chính kiến trúc: tường kín, cửa, viền mái, bubble trục, ống xối plan, giàn `MLINE V50`, Sagrod D12 (`Color 61`) |
| `32 Gridline` | Lưới trục & đường cao độ (`LWPOLYLINE`) |
| `33 Flange steel` | Thép hình kết cấu, bản cánh cột/kèo H |
| `37 Purlin` | Xà gồ |
| `34 Border (bold wide)_Bracing_Flashing` | Thanh giằng chéo chữ X trên Mặt bằng Giằng mái (`ROOF BRACING PLAN`) |
| `41 Steel section` | Máng xối (`WIPEOUT`), tiết diện thép phụ |
| `42 Steel plate` | Bản mã đế chân cột, bản mã góc giàn fascia (`ANGLE`), tấm thép liên kết |
| `21 Dim` | Đường kích thước (`ATAD1-<mẫu số tỉ lệ>`) & Leader |
| `22 Hatch` | Hatch nền/móng, ngạch cửa (`Color 149`), nét hatch/nan/kính trong block (`ByLayer`), block thiết bị/site |
| `23 Tole Hatch` | Hatch tôn (`STEEL`) mái (`135°`/`45°`) & diềm mặt đứng (`45°`) |
| `12 Text-title` | Tiêu đề bản vẽ |
| `HIDDEN` | Đường chéo Opening (2 `LWPOLYLINE` rời), nét khuất bản mã & thanh chống |

- **DimStyle:** Dạng `ATAD1-<mẫu số tỉ lệ>`, tạo từ `ATAD1-1` bằng `c:DS` hoặc `(mcp:ensure-dimstyle scale "ATAD1-1")`.

---

## 2. Quy chuẩn nền tảng mọi bản vẽ
1. **Không hardcode tỉ lệ hay tọa độ từ dự án cũ:** Luôn quét DWG hiện tại, tách biệt gốc lưới trục với gốc khung `ATAD_FRAME`, dựng lưới `1:1` (`LWPOLYLINE`, `32 Gridline`) rồi hỏi User chốt tỉ lệ từng bản vẽ.
2. **Làm phẳng `Z = 0` & khép kín nét:** Chạy `ZZZ` để đưa cao độ về `0.0`; tường, cột H và viền bao phải là `Closed LWPOLYLINE` sạch (`nn`), dọn sạch hatch rã thành line rời bằng `CLEAN_EXPLODED_HATCH` / `(mcp:clean-exploded-hatch-in-bbox ...)`.
3. **Block & thuộc tính `ByLayer`:** Cửa đi, cửa sổ, cửa cuốn, louver, thiết bị, cụm chân cột đóng Block chuẩn; riêng các nét hatch/nan/kính trong block đặt ở layer `22 Hatch` bắt buộc gán **`Color/Lineweight = ByLayer`** (không để `ByBlock`).
4. **An toàn lưu file:** Không tự ghi đè file đang mở khi chưa có chỉ thị `Ctrl+S` / lưu file từ người dùng.

---

## 3. Tra cứu chi tiết theo từng loại bản vẽ
- **Lưới trục, Khung & Drawing List:** [.agents/skills/cad-arch-grid-frame/SKILL.md](../.agents/skills/cad-arch-grid-frame/SKILL.md)
- **Mặt bằng tầng:** [.agents/skills/cad-arch-ground-plan/SKILL.md](../.agents/skills/cad-arch-ground-plan/SKILL.md)
- **Mặt bằng mái:** [.agents/skills/cad-arch-roof-plan/SKILL.md](../.agents/skills/cad-arch-roof-plan/SKILL.md)
- **Mặt đứng kiến trúc:** [.agents/skills/cad-arch-elevations/SKILL.md](../.agents/skills/cad-arch-elevations/SKILL.md)
- **Bu lông neo (Plan / Detail / Section):**
  - [.agents/skills/cad-anchor-bolt-plan/SKILL.md](../.agents/skills/cad-anchor-bolt-plan/SKILL.md)
  - [.agents/skills/cad-anchor-detail-plan/SKILL.md](../.agents/skills/cad-anchor-detail-plan/SKILL.md)
  - [.agents/skills/cad-anchor-detail-section/SKILL.md](../.agents/skills/cad-anchor-detail-section/SKILL.md)
- **Giàn fascia & Giằng mái:**
  - [.agents/skills/cad-steel-fascia-truss/SKILL.md](../.agents/skills/cad-steel-fascia-truss/SKILL.md)
  - [.agents/skills/cad-steel-roof-bracing/SKILL.md](../.agents/skills/cad-steel-roof-bracing/SKILL.md)
- **Viewport Paper Space:** [.agents/skills/cad-viewport-zoom/SKILL.md](../.agents/skills/cad-viewport-zoom/SKILL.md)
- **Bộ công cụ AutoLISP (nạp nhanh cho AI bằng `CAD_LOAD_MCP` hoặc nạp đủ cho họa viên bằng `CAD_LOAD_ALL`):** [docs/AI_AUTOLISP_GUIDE.md](AI_AUTOLISP_GUIDE.md)
