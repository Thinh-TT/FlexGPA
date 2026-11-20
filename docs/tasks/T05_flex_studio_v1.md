# T05 — Màn 3: FlexGPA Studio v1 (Context-Aware, 3 Mẫu Thẻ, 15 Sticker & Export)

> **Epic:** `T05` | **Lịch trình:** Ngày 10 – 12 | **Trạng thái:** `[x] Hoàn thành`  
> **Prerequisites:** Hoàn thành [T01](./T01_project_setup_and_theme.md) – [T04](./T04_hot_calc_retake.md).  
> **Tài liệu tham chiếu:** [Product Spec §4 (Nhóm 3)](../flexgpa_product_spec.md#nhóm-3-tính-năng-chủ-chốt---vũ-khí-viral-flexgpa-studio--xưởng-chế-ảnh--meme-điểm-số) • [UI Preview Màn 2](../ui_design_preview.md#2-màn-hình-chủ-chốt-light-mode-flexgpa-studio--xưởng-chế-thẻ-điểm--meme-viral) • [HTML Light](../ui_preview/screen2_light_flex_studio.html) • [HTML Dark](../ui_preview/screen2_flex_studio.html)

---

## 1. Mục Tiêu Epic

Xây dựng **FlexGPA Studio v1** — tính năng chủ chốt tạo hiệu ứng lan truyền (viral) cho ứng dụng:
- **Context-Aware Auto-Fill:** Tự động nhận payload từ cả 3 nhánh (*Chiến lược kỳ tới*, *Tính nóng kỳ này*, *Học cải thiện D/D+*) hoặc đọc trực tiếp dữ liệu hiện tại nếu người dùng bấm thẳng Tab 3; tự chọn mẫu thẻ và đề xuất bộ sticker khớp ngữ cảnh + mức điểm (`SSR / SR / R / N`).
- **3 Mẫu thẻ cốt lõi (hỗ trợ cả Nền Sáng Pastel & Nền Tối Cyber):** *Receiptify GPA*, *GPA Wrapped*, và *Thẻ Bài Gacha / Quest Card*, tất cả đều tích hợp **Subtle Brand Footer** kèm mã vạch Barcode.
- **Kho 15 Sticker/Meme Viral + Canvas kéo-thả-xoay-phóng to mượt mà.**
- **Xuất ảnh sắc nét `9:16` (`1080×1920`) & `1:1` (`1080×1080`)** qua `RepaintBoundary`, lưu vào thư viện bằng `gal` và chia sẻ 1 chạm bằng `share_plus`.

> **Lưu ý ranh giới Phase 1:** **KHÔNG** hiển thị tab `🖼️ Ảnh` (*Android Photo Picker*) và **KHÔNG** làm Mẫu 4 (*Sớ / Bùa Hộ Mệnh*) ở Phase 1 — hai hạng mục này được chuyển sang **Phase 2** đúng theo lộ trình trong [phase1_overview.md](./phase1_overview.md#4-ranh-giới-phạm-vi-phase-1-vs-phase-2-chống-scope-creep).

---

## 2. Cấu Trúc File Tạo Mới Trong Epic Này

```text
lib/features/flex_studio/
├── domain/
│   ├── studio_payload.dart              # Sealed class: TargetStrategyPayload | SemesterResultPayload | RetakeCampaignPayload
│   ├── studio_models.dart               # StudioTemplateType, StudioAspectRatio, StudioColorPalette, StickerItem, PlacedSticker
│   ├── studio_sticker_catalog.dart      # Đủ 15 sticker viral chia 3 nhóm + hàm auto-suggest theo payload
│   └── studio_export_service.dart       # Chụp RepaintBoundary đúng độ phân giải 1080px, lưu gal, share_plus
└── presentation/
    ├── flex_studio_screen.dart          # Màn hình chính Tab 3
    ├── flex_studio_controller.dart      # Riverpod Notifier quản lý state canvas, stickers, palette, ratio, hideCumulative
    └── widgets/
        ├── studio_top_toolbar.dart      # Tỉ lệ 9:16 / 1:1, Toggle Ẩn GPA tích lũy, Đổi nhanh palette, Reset
        ├── studio_canvas_stage.dart     # Khung canvas chấm bi + RepaintBoundary + Interactive Sticker Overlay Layer
        ├── interactive_sticker_node.dart # Widget sticker hỗ trợ tap select, drag, pinch-zoom, rotate, delete handle
        ├── subtle_brand_footer.dart     # Footer thương hiệu tinh tế + Barcode + Google Play badge
        ├── templates/
        │   ├── receiptify_template.dart # Mẫu 1: Hóa đơn nhân phẩm có răng cưa SawtoothClipper
        │   ├── gpa_wrapped_template.dart # Mẫu 2: GPA Wrapped (Typography lớn + Gradient rực rỡ)
        │   └── gacha_quest_template.dart # Mẫu 3: Thẻ Bài Gacha (SSR/SR/R/N) & Quest Card
        └── studio_editor_dock.dart      # Dock đáy: Carousel 3 mẫu thẻ, Tab (Meme / Màu / Chữ), Nút Tải HD & Share
```

---

## 3. Danh Sách Sub-task Chi Tiết

### `[x]` T05.1 — Context-Aware Studio State (`StudioPayload`) & Auto-Fill Engine
- Định nghĩa `sealed class StudioPayload` gồm 3 biến thể:
  1. `TargetStrategyPayload`: `universityName`, `semesterLabel`, `currentGpa`, `targetGpa`, `requiredTermGpa`, `nextTermCredits`, `feasibility`, `recommendedPlans` (tổ hợp `4A + 2B+`...).
  2. `SemesterResultPayload`: `universityName`, `semesterLabel`, `termGpa`, `termCredits`, `newCumulativeGpa`, `deltaCumulativeGpa`, `courses` (tên môn, TC, tỉ lệ/điểm 10, điểm chữ, hệ 4).
  3. `RetakeCampaignPayload`: `universityName`, `currentGpa`, `projectedGpa`, `totalDeltaGpa`, `retakeItems` (tên môn, TC, điểm cũ → mục tiêu, `+ΔGPA`).
- Tạo hàm **Fallback Builder:** Khi người dùng mở trực tiếp Tab 3 mà chưa đi qua CTA từ Tab 1/2, tự động lấy dữ liệu có sẵn theo thứ tự ưu tiên: *(a) Có môn kỳ này có điểm → `SemesterResultPayload`*, *(b) Có môn học cải thiện → `RetakeCampaignPayload`*, *(c) Mặc định lấy từ 4 chỉ số Trang chủ → `TargetStrategyPayload`*.
- Logic **Auto-Rank & Auto-Suggest:**
  - Phân hạng Gacha từ GPA đại diện: `≥ 3.60 → SSR (Xuất sắc)`, `3.20–3.59 → SR (Giỏi)`, `2.00–3.19 → R (Sinh tồn / Khá TB)`, `< 2.00 → N (Báo động đỏ)`.
  - Gợi ý mặc định mẫu thẻ phù hợp nguồn (`SemesterResult → Receiptify`, `RetakeCampaign → GPA Wrapped Before→After`, `TargetStrategy → Quest/Gacha Card`) + dán sẵn 1–2 sticker hợp tông cảm xúc (người dùng tự do đổi mẫu & sửa/xóa sticker).
- **Acceptance Criteria:** Chuyển từ cả 3 nhánh vào Studio đều tự điền đúng dữ liệu thật và chọn sẵn phong cách khớp bảng Context-Aware ở [Product Spec §4](../flexgpa_product_spec.md#L153-L157).

### `[x]` T05.2 — 3 Mẫu Thẻ Cốt Lõi (Light Pastel & Dark Cyber) + Subtle Brand Footer
- Xây dựng **6 bảng màu (`StudioColorPalette`)** cho phép chọn tự do (3 tông Sáng Pastel: *Kem Pastel*, *Indigo Fresh*, *Mint Peach*; 3 tông Tối Cyber: *Cyber Neon Violet*, *Midnight Cyan*, *Obsidian Gold*).
- **Mẫu 1 — `ReceiptifyTemplate` (Hóa đơn nhân phẩm):**
  - Tạo `SawtoothClipper extends CustomClipper<Path>` cắt viền răng cưa xé giấy chân thực ở cạnh trên và cạnh dưới.
  - Header: `★ HÓA ĐƠN NHÂN PHẨM HỌC KỲ ★` (đổi tiêu đề thông minh theo 3 loại payload), dòng tên trường lấy động theo trường/Preset user đã chọn hoặc tự nhập (**để trống / ẩn dòng tên trường nếu user chưa chọn, tuyệt đối không hardcode tên HUTECH**), học kỳ, dòng cắt `- - - CẮT TẠI ĐÂY NẾU MUỐN GIẤU BA MẸ - - -`.
  - Khối 2 cột Hero Stats (ví dụ `GPA KỲ NÀY` + badge hạng `SSR/SR/R/N` và `GPA TÍCH LŨY` + `+ΔGPA`). Khi bật **Ẩn GPA tích lũy**, làm mờ/ẩn sạch khối GPA tích lũy hoặc đổi thành `**** / 4.0`.
  - Bảng chi tiết các dòng chấm bi (`monospace` / tabular figures): danh sách môn + điểm chữ (Nhánh 1.2), hoặc tổ hợp điểm cần đạt (Nhánh 1.1), hoặc top môn học lại kèm `+ΔGPA` (Nhánh 2).
- **Mẫu 2 — `GpaWrappedTemplate` (Cảm hứng Spotify Wrapped):**
  - Nền gradient đa lớp + vòng sáng trang trí geometric.
  - Typography cực lớn (`56px ExtraBold`) tôn vinh con số nổi bật nhất (GPA kỳ / GPA mục tiêu / `Before ➔ After` với `+ΔGPA`).
  - Danh hiệu tự động theo mức điểm (*"Chiến thần săn học bổng"*, *"Chuyên gia lội ngược dòng"*, *"Sinh tồn mùa thi"*), kèm 2–3 thẻ thống kê ngắn (Tổng tín chỉ, Top môn điểm cao/ưu tiên).
- **Mẫu 3 — `GachaQuestTemplate` (Thẻ Bài Gacha SSR/SR/R/N & Quest Game):**
  - Khung viền bài sưu tầm có ánh kim/viền gradient theo hạng (`SSR` Vàng-Hồng, `SR` Tím-Indigo, `R` Cyan-Xanh, `N` Cam-Xám).
  - Huy hiệu cấp độ góc trên (`SSR ★★★★★` hoặc `MAIN QUEST • HK MỚI`), bảng chỉ số dạng RPG (`GPA`, `TÍN CHỈ`, `ĐỘ KHẢ THI / +ΔGPA`), danh sách mục tiêu/kỹ năng (tổ hợp môn hoặc môn cải thiện).
- **`SubtleBrandFooter` (dùng chung dưới đáy cả 3 mẫu):**
  - Trái: Icon **FlexGPA Studio** + tagline *"Tính & Flex GPA chuẩn tín chỉ"*.
  - Phải: Mã vạch **Barcode** sắc nét (`barcode_widget` dạng Code128 với nội dung `FLEXGPA-4.0`) + nhãn nhỏ `Google Play`. Màu chữ/mã vạch tự thích ứng theo nền sáng/tối của palette.
- **Acceptance Criteria:** Cả 3 mẫu thẻ hiển thị sắc nét, không bị cắt chữ hay tràn bố cục ở cả tỉ lệ `9:16` và `1:1` (giới hạn hiển thị tối đa 6 dòng môn + dòng `... và +N môn khác` nếu sinh viên nhập quá nhiều môn).

### `[x]` T05.3 — Kho 15 Sticker/Meme Viral & Canvas Tương Tác Mượt Mà
- Khai báo đúng **15 sticker** trong `studio_sticker_catalog.dart` (render bằng Widget vector + gradient + emoji + typography sắc nét, không phụ thuộc ảnh bitmap độ phân giải thấp):
  - **Nhóm 1 — Flex Tinh Tế (5 sticker):**
    1. `👑 Chiến thần săn học bổng`
    2. `🏋️ Quá trình gánh còng lưng Cuối kỳ`
    3. `💎 4.0 là chân ái`
    4. `🔥 Áp lực tạo kim cương`
    5. `✨ SSR Nhân phẩm cực đại`
  - **Nhóm 2 — Tự Trào & Sinh Tồn (5 sticker):**
    6. `🐱 Qua môn là thắng đời 1-0`
    7. `🎲 Học tài thi phận`
    8. `😿 Mèo khóc tràn bờ đê`
    9. `☕ Cà phê cứu vớt GPA`
    10. `🙏 Chỉ còn nước cầu cứu tổ tiên`
  - **Nhóm 3 — Manifest & Lội Ngược Dòng (5 sticker):**
    11. `🧿 Bùa hộ mệnh kỳ sau full A`
    12. `⚡ Còn thở là còn gỡ`
    13. `🧹 Chiến dịch tẩy trắng D/D+`
    14. `🚀 GPA 3.60 tới đây!`
    15. `📚 Chế độ ôn thi bật max công suất`
- Thêm hỗ trợ **Chèn Text Sticker tùy chỉnh** (nhập nhanh 1 dòng caption cá nhân, chọn style badge nền sáng/tối).
- **`InteractiveStickerNode`:**
  - Lưu trạng thái mỗi sticker đã dán: `id`, `stickerId` (hoặc `customText`), `offset` (tọa độ tương đối theo `%` kích thước canvas để đổi `9:16 ↔ 1:1` không bị văng ra ngoài!), `scale` (`0.5 – 2.2`), `rotation` (`radians`).
  - Hỗ trợ `GestureDetector` (`onScaleStart` / `onScaleUpdate`) cho phép kéo thả + phóng to/thu nhỏ + xoay bằng 2 ngón mượt mà.
  - Khi sticker đang được chọn (`selectedStickerId == item.id`): hiện viền đứt/bounding box Indigo + nút `✕` xóa ở góc + thanh trượt nhanh *Cỡ / Góc xoay* ở dock cho thao tác 1 tay; chạm ra vùng trống trên canvas sẽ bỏ chọn.
- **Acceptance Criteria:** Dán, kéo, xoay, phóng to, xóa nhiều sticker cùng lúc ổn định 60fps; chuyển đổi tỉ lệ `9:16 ↔ 1:1` giữ sticker nằm gọn bên trong khung thẻ.

### `[x]` T05.4 — Studio Editor Dock & Thanh Công Cụ Phía Trên
- **Top Toolbar:**
  - Nút chuyển đổi tỉ lệ: **`9:16 Story`** | **`1:1 Post`** (canvas tự chuyển tỉ lệ mượt bằng `AnimatedContainer` / `AspectRatio`).
  - Nút toggle nhanh: **`👁️ Ẩn GPA Tích lũy: Hiện / Ẩn`** (rất thực tế khi sinh viên chỉ muốn khoe GPA kỳ mà giấu GPA tích lũy!).
  - Nút **Chuyển nguồn dữ liệu nhanh** (pill chọn giữa *Chiến lược kỳ tới* / *Kết quả kỳ này* / *Học cải thiện*) và nút **Reset sticker**.
- **Bottom Studio Editor Dock:**
  - Hàng 1: Carousel chọn **3 mẫu thẻ** (`🧾 Hóa đơn Receipt`, `🌈 GPA Wrapped`, `🃏 Thẻ Gacha / Quest`).
  - Hàng 2: 3 Tab công cụ (KHÔNG có tab Ảnh ở Phase 1):
    - `🔥 Meme` (lọc theo 3 nhóm + danh sách 15 sticker chạm để dán ngay).
    - `🎨 Màu` (chọn 6 bảng màu Light Pastel & Dark Cyber).
    - `✏️ Chữ` (thêm text sticker cá nhân, chỉnh nhanh tiêu đề học kỳ / tên khoa hiển thị trên thẻ).
  - Hàng 3: Nút chia sẻ nhanh (`Chia sẻ ngay` mở Share Sheet) + nút chính **`Tải ảnh HD ⬇️`**.
- **Acceptance Criteria:** Toàn bộ workspace Studio vừa vặn trên màn hình `360×800` đến `412×915` mà không bị tràn dọc khó thao tác (canvas luôn thấy rõ khi chỉnh dock).

### `[x]` T05.5 — Xuất Ảnh Độ Phân Giải Cao (`RepaintBoundary`) & Chia Sẻ 1 Chạm
- Xây dựng `StudioExportService`:
  - Bước 1: Tự động đặt `selectedStickerId = null` và chờ 1 frame (`WidgetsBinding.instance.endOfFrame`) để **ẩn hoàn toàn bounding box & nút xóa** trước khi chụp!
  - Bước 2: Tính `pixelRatio = targetWidth / renderBox.size.width` với `targetWidth = 1080.0` (cho ra ảnh chuẩn **1080×1920** ở `9:16` và **1080×1080** ở `1:1`, giới hạn an toàn không gây OOM trên máy RAM thấp).
  - Bước 3: Xuất PNG bytes (`boundary.toImage(pixelRatio: ratio)` → `toByteData(format: ImageByteFormat.png)`).
  - **Lưu thư viện ảnh (`Tải ảnh HD`):** Lưu tạm ra `getTemporaryDirectory()` rồi gọi `Gal.putImage(filePath, album: 'FlexGPA')` (xử lý xin quyền mượt nếu Android < 10, Android 10+ ghi trực tiếp qua MediaStore không cần `READ_MEDIA_IMAGES`). Hiển thị feedback `Đang xuất HD...` → `Đã lưu vào thư viện!`.
  - **Chia sẻ 1 chạm (`Chia sẻ`):** Gọi `Share.shareXFiles([XFile(filePath)], text: 'Tạo bằng FlexGPA Studio ✨')` mở native Share Sheet để đẩy thẳng lên Instagram Story, Facebook Story, TikTok, Threads, Zalo.
- **Acceptance Criteria:** Ảnh xuất ra có đúng độ phân giải `1080×1920` (9:16) hoặc `1080×1080` (1:1), chữ tiếng Việt + mã vạch + sticker sắc nét, không dính khung chọn sticker; lưu thành công vào Gallery và mở được Share Sheet trên máy thật.

---

## 4. Edge Cases & Validation Cần Xử Lý

- **Danh sách môn học quá dài (ví dụ 9–12 môn trong 1 kỳ):** Trong `ReceiptifyTemplate` ở tỉ lệ `1:1`, chỉ hiển thị tối đa 5–6 môn đầu (ưu tiên điểm cao nhất) + dòng tóm tắt `"+ N học phần khác"`, tránh `RenderFlex overflowed` bên trong `RepaintBoundary`.
- **Thiết bị RAM thấp khi export 4K:** Chốt độ phân giải xuất là **Full HD chuẩn mạng xã hội (`1080×1920` và `1080×1080`)** thay vì 4K dư thừa để tránh crash `OutOfMemoryError` trên máy Android phổ thông.
- **Người dùng từ chối quyền lưu ảnh (Android 9 trở xuống):** Hiển thị Snackbar hướng dẫn mở Cài đặt hoặc gợi ý dùng nút `Chia sẻ` trực tiếp (không cần ghi Gallery).

---

## 5. Verification Gate (Chạy trước khi sang T06)

```powershell
flutter analyze
flutter test
```

- [x] Test thủ công trên Emulator/Device:
  - Đi từ **Tab 1 → Flex ngay** → Studio tự điền Mục tiêu kỳ tới & tổ hợp điểm.
  - Đi từ **Tab 2 (Tính nóng) → Tạo thẻ Flex** → Studio tự điền danh sách môn & GPA kỳ này.
  - Đi từ **Tab 2 (Cải thiện) → Tạo thẻ Chiến dịch** → Studio tự điền top môn cải thiện & `+ΔGPA`.
  - Chuyển đủ 3 mẫu thẻ (`Receiptify`, `GPA Wrapped`, `Gacha/Quest`), đổi 6 bảng màu, bật/tắt **Ẩn GPA tích lũy**, đổi `9:16 ↔ 1:1`.
  - Dán 3 sticker từ đủ 3 nhóm, kéo/xoay/phóng to, rồi bấm **Tải ảnh HD** → mở Gallery kiểm tra ảnh thực tế không bị vỡ chữ, không dính khung chọn bounding box.
  - Bấm **Chia sẻ** → mở được Share Sheet có đính kèm đúng file PNG.
- [x] Đã kiểm chứng thực tế 100% trên thiết bị thật Samsung SM-A566B (Android 17, API 37) với 0 overflow, lưu MediaStore thành công và mở Share Sheet mượt mà.
- [x] Commit: `feat(T05): implement FlexGPA Studio v1 with 3 templates, 15 stickers, gestures and HD export`.
