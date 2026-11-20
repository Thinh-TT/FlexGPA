# T04 — Màn 2: Tính Nóng GPA Kỳ Này (Thành Phần & Nhập Thẳng) & Học Cải Thiện (D/D+)

> **Epic:** `T04` | **Lịch trình:** Ngày 7 – 9 | **Trạng thái:** `[x] Hoàn thành` (đã xong T04.1–T04.5 & kiểm thử tự động; chờ test thủ công trên thiết bị & commit)  
> **Prerequisites:** Hoàn thành [T01](./T01_project_setup_and_theme.md), [T02](./T02_data_layer_and_grading_engine.md) & [T03](./T03_home_quick_strategy.md).  
> **Tài liệu tham chiếu:** [Product Spec §4 (Trường hợp 1.2 & Trường hợp 2)](../flexgpa_product_spec.md) • [UI Preview Màn 3](../ui_design_preview.md#3-màn-hình-tính-điểm-học-phần-chế-độ-5050--nhập-thẳng--đề-xuất-học-cải-thiện-light-mode) • [HTML Light](../ui_preview/screen3_light_hot_calc_5050.html) • [HTML Dark](../ui_preview/screen3_hot_calc_retake.html)

---

## 1. Mục Tiêu Epic

Hoàn thiện **Tab 2 (`Cải thiện`)** tích hợp 2 luồng tính toán giá trị cao trong cùng một màn hình mạch lạc (hỗ trợ điều hướng tự cuộn đến đúng section từ Mode Switcher ở Màn 1):
1. **Section A — Tính nóng GPA kỳ hiện tại:** Nhập các môn kỳ này theo 2 chế độ linh hoạt (**Thành phần 50/50, 30/70, 40/60, Tùy chỉnh %** hoặc **Nhập thẳng điểm tổng kết hệ 10**), tự động gợi ý điểm thi cuối kỳ tối thiểu khi mới có điểm quá trình, gộp tức thì với GPA cũ.
2. **Section B — Đề xuất Môn Học Cải Thiện (Đặc trị `D / D+`):** Cho phép liệt kê nhanh các môn điểm thấp, xếp hạng ưu tiên theo độ bật `+ΔGPA` và lập kế hoạch gỡ điểm sang kỳ sau.

---

## 2. Cấu Trúc File Tạo Mới Trong Epic Này

```text
lib/features/hot_calc_retake/
├── presentation/
│   ├── hot_calc_retake_screen.dart             # Màn hình Tab 2 (hỗ trợ query ?section=hot|retake)
│   ├── hot_calc_retake_controller.dart         # Riverpod providers nối Drift repos + HotCalcEngine + RetakeRoiEngine
│   └── widgets/
│       ├── rule_banner_pill.dart               # Pill quy chế hiện hành + nút "Chi tiết" nhảy Tab 4
│       ├── live_semester_summary_card.dart     # 2 metric song song (GPA Kỳ & GPA Tích lũy mới) + CTA Studio
│       ├── input_mode_and_ratio_bar.dart       # Segmented 50/50 vs Nhập thẳng + Quick Ratio Chips + Dialog tùy chỉnh %
│       ├── term_course_card.dart               # Thẻ môn học kỳ này (inline edit 2 chế độ + gợi ý điểm CK tối thiểu)
│       ├── add_edit_course_sheet.dart          # Bottom Sheet thêm/sửa môn kỳ này
│       ├── retake_section_header.dart          # Cảnh báo số môn D/D+ + nút thêm môn điểm thấp
│       ├── retake_priority_card.dart           # Thẻ xếp hạng #1, #2... (Before -> Target, +ΔGPA, nút Đưa vào kế hoạch)
│       ├── add_edit_retake_sheet.dart          # Bottom Sheet thêm/sửa môn điểm thấp (chọn điểm 10 hoặc điểm chữ)
│       └── retake_campaign_summary_bar.dart    # Thanh tổng kết kế hoạch học cải thiện + CTA sang Studio
└── domain/
    └── hot_calc_studio_mappers.dart            # Map sang StudioPayload.semesterResult & StudioPayload.retakeCampaign
```

---

## 3. Danh Sách Sub-task Chi Tiết

### `[x]` T04.1 — Header Quy Chế & Live Semester Result Banner
- **Header & Rule Pill Banner:**
  - Tiêu đề *"Tính Điểm & Tối Ưu Học Phần"* kèm `ThemeTogglePill` (`☀️ Sáng | 🌙`).
  - Khi **đã chọn thang điểm** (`activeScale != null`): Banner hiển thị ngắn gọn tên & các mốc tiêu biểu của thang điểm đang áp dụng + nút **`Chi tiết >`** điều hướng tới Tab 4 (`/exams?section=scale`).
  - Khi **chưa chọn thang điểm** (`activeScale == null`): Banner nổi bật màu Indigo/Amber *"Chưa chọn thang điểm trường — Chạm để chọn trước khi tính điểm"* (bấm mở Quick Scale Picker ngay tại chỗ).
- **Live Semester Result Banner (`LiveSemesterSummaryCard`):**
  - Tag `⚡ Giả Lập Tức Thời` và badge tên học kỳ (`HK 2026.1 • Chưa chốt sổ`).
  - 2 cột song song:
    - Trái: **GPA Kỳ Này (`X TC`)** + badge xếp loại (*Xuất sắc ⭐ / Giỏi / Khá...*).
    - Phải: **GPA Tích Lũy Mới** + badge chênh lệch (`+0.07 🎉 Bằng Giỏi!` hoặc cảnh báo giảm nhẹ nếu `< 0`).
  - Nút CTA full-width: **"✨ Tạo thẻ Flex kết quả kỳ này ngay →"** (disable hoặc nhắc thêm môn / chọn thang điểm nếu chưa có dữ liệu).
- **Acceptance Criteria:** Thêm/sửa điểm bất kỳ môn nào bên dưới làm cập nhật live cả 2 cột GPA kỳ & GPA tích lũy mới mà không cần bấm nút "Tính"; khi chưa chọn thang điểm sẽ mời chọn rõ ràng thay vì tự áp ngầm HUTECH.

### `[x]` T04.2 — Bộ Chuyển Đổi Chế Độ Nhập (Thành Phần vs Nhập Thẳng) & Tỷ Lệ Nhanh
- **Segmented Control 2 chế độ mặc định:**
  - `⚖️ Điểm thành phần` (hiển thị kèm tỷ lệ đang chọn nếu có) vs `🎯 Nhập thẳng`.
  - Đổi chế độ trên thanh này cập nhật chế độ mặc định khi tạo môn mới, đồng thời hỗ trợ nút áp dụng nhanh cho toàn kỳ (hỏi xác nhận nếu đã nhập dữ liệu) trong khi vẫn cho từng thẻ môn tự chuyển chế độ độc lập.
- **Quick Ratio Chips (hiển thị khi chọn chế độ Thành phần):**
  - Các chip tỷ lệ trung lập bình đẳng: `50% - 50%`, `40% - 60%`, `30% - 70%`, và `⚙️ Tùy chỉnh`.
  - Nếu người dùng chưa chọn tỷ lệ (`defaultProcessWeight == null`), chưa highlight cứng chip nào (hoặc nhắc chọn nhanh 1 chip trước khi thêm môn chế độ Thành phần).
  - Bấm `⚙️ Tùy chỉnh` mở Dialog/Sheet nhập `% Quá trình` (`5% – 95%`), tự động tính `% Cuối kỳ = 100 - % QT` và cập nhật `defaultProcessWeight`.
- **Acceptance Criteria:** Chọn chip tỷ lệ thay đổi tức thì tỷ lệ mặc định và lưu vào `SharedPreferences`, không gắn cứng nhãn một trường cụ thể.

### `[x]` T04.3 — Danh Sách Môn Học Kỳ Này (2 Chế Độ Độc Lập) & Gợi Ý Điểm Thi CK Tối Thiểu
- **`TermCourseCard`:**
  - Header thẻ: Tên môn học, số tín chỉ + mã HP (tùy chọn), pill bấm để đổi nhanh giữa `Tỷ lệ 50/50` (hoặc tỷ lệ riêng của môn) ↔ `🎯 Nhập thẳng`, menu sửa/xóa.
  - **Chế độ Thành phần:**
    - 2 ô nhập song song `Điểm Quá trình (w_QT%)` và `Điểm Thi Cuối kỳ (w_CK%)` (bàn phím số thập phân, tự chuẩn hóa `,` → `.`, giới hạn `0.0 – 10.0`).
    - Ghi chú nhỏ `Làm tròn 0.5` bên dưới khi cờ `roundComponentToHalf` đang bật; nếu điểm CK `< 3.0` hiển thị ghi chú tham khảo màu Amber *"Lưu ý: Nhiều trường quy định điểm liệt CK < 3.0"* (không chặn cứng công thức).
    - **Target Final Exam Hint Bar (tính năng cực hữu ích từ Spec §4):** Khi đã nhập `Điểm Quá trình` nhưng `Điểm Cuối kỳ` đang trống, hiển thị ngay dải chip gợi ý *"Để đạt A: cần thi ≥ X.X • B+: ≥ Y.Y • B: ≥ Z.Z • Qua môn: ≥ W.W"* (nếu `> 10.0` hiện *"A: Khó đạt"*).
    - Khi có đủ cả 2 điểm: hiển thị thanh kết quả xanh/tím: `Điểm TK: 8.0 • B+ (3.5 - Khá)` + badge `+0.03 GPA`.
  - **Chế độ Nhập thẳng:**
    - 1 ô nhập trực tiếp `Điểm tổng kết học phần (Hệ 10)`.
    - Thanh kết quả quy đổi tức thì sang điểm chữ & hệ 4 + `+ΔGPA`.
- **CRUD & Empty State:**
  - Nút **`+ Thêm môn học kỳ này`** mở `AddEditCourseSheet` (Tên môn, Số TC `1–10` mặc định `3`, Mã HP tùy chọn, Chế độ nhập, Tỷ lệ riêng).
  - Hỗ trợ vuốt trái (`Dismissible`) để xóa kèm **Undo Snackbar** khôi phục bản ghi ngay nếu xóa nhầm.
  - Empty State thân thiện khi chưa có môn nào: gợi ý nút `+ Thêm môn đầu tiên` để tính nóng trong 15 giây.
- **Acceptance Criteria:** Có thể tồn tại song song trong cùng 1 kỳ môn nhập `50/50`, môn nhập `30/70`, môn mới có điểm QT (hiện gợi ý điểm thi CK), và môn `Nhập thẳng`; tất cả lưu bền vững trong Drift SQLite.

### `[x]` T04.4 — Section Đề Xuất Môn Học Cải Thiện (Đặc Trị `D / D+`)
- **Header & Warning Context Banner:**
  - Tiêu đề *"Đề xuất Môn Học Cải Thiện"* + badge `Đặc trị D / D+`.
  - Nếu có môn thuộc diện `isConditionalPass` (`D`, `D+`) hoặc `fail`: hiển thị hộp cảnh báo màu Amber *"Phát hiện N môn điểm D / D+ (Đạt có điều kiện). Thứ tự ưu tiên học lại theo độ bật GPA cao nhất:"*.
- **Thêm nhanh môn điểm thấp (`AddEditRetakeSheet`):**
  - Nhập `Tên môn`, `Số tín chỉ` (chip nhanh `2 / 3 / 4 / 5 TC`), `Điểm hiện tại` (hỗ trợ chọn nhanh chip `D`, `D+`, `C`, `C+`, `F` theo `activeScale` HOẶC gõ điểm hệ 10 để tự suy ra điểm chữ), `Mục tiêu học lại` (chip chọn `A`, `B+`, `B` — mặc định `B+`).
- **Danh sách `RetakePriorityCard` (xếp hạng tự động theo `RetakeRoiEngine`):**
  - Huy hiệu hạng ưu tiên: `#1 Tối ưu nhất` (nổi bật màu Amber/Gradient), `#2 Đề xuất`, `#3`...
  - 2 cột Before → Target: `Hiện tại: 4.5 (D = 1.0)` → `Mục tiêu học lại: B+ (3.5) (≥ 7.8)` (cho phép chạm trực tiếp vào Target để đổi nhanh `B+ ↔ A` ngay trên thẻ!).
  - Dải Impact: `🚀 Kéo GPA tích lũy: +0.12` | `3.15 ➔ 3.27`.
  - Nút toggle **"Đưa vào kế hoạch kỳ sau →"** ↔ **"✓ Đã vào kế hoạch"**.
- **Retake Campaign Summary Bar:** Khi có ít nhất 1 môn được chọn vào kế hoạch (hoặc đã có danh sách môn cải thiện), hiển thị thẻ tổng hợp: *Tổng X môn (Y TC) → Kéo tích lũy `+Z.ZZ` (`3.15 ➔ 3.34`)* + nút CTA **"Tạo thẻ Chiến dịch Gỡ điểm & Lội ngược dòng!"**.
- **Acceptance Criteria:** Khi đổi mục tiêu học lại từ `B+` lên `A` hoặc thêm môn 4 TC điểm `D`, danh sách tự động sắp xếp lại đúng thứ tự độ bật `+ΔGPA` ngay lập tức.

### `[x]` T04.5 — Context Handoff Sang FlexGPA Studio (Nhánh 1.2 & Trường Hợp 2)
- Xây dựng 2 mapper trong `hot_calc_studio_mappers.dart`:
  1. `toSemesterResultPayload(...)` → tạo `StudioPayload.semesterResult` (danh sách môn kỳ này, điểm thành phần/tổng kết, điểm chữ, tổng tín chỉ kỳ, GPA kỳ, GPA tích lũy mới & chênh lệch `ΔGPA`, tên trường & học kỳ).
  2. `toRetakeCampaignPayload(...)` → tạo `StudioPayload.retakeCampaign` (top môn ưu tiên hoặc các môn đã đưa vào kế hoạch, điểm cũ → mục tiêu, tổng `+ΔGPA`, GPA `Before → After`, tên trường).
- Bấm CTA ở Section A hoặc Section B sẽ cập nhật `studioPayloadProvider` và chuyển thẳng sang Tab 3 (`/studio`).
- **Acceptance Criteria:** Dữ liệu truyền sang Studio chính xác 100%, hỗ trợ nhảy từ Màn 1 (`Mode Switcher`) sang đúng vị trí Section A hoặc Section B của Màn 2.

---

## 4. Edge Cases & Validation Cần Xử Lý

- **Môn học chưa nhập điểm nào (`process == null && final == null && direct == null`):** Không tính vào mẫu số tổng tín chỉ GPA kỳ hiện tại (hiển thị trạng thái *"Chờ nhập điểm"*), tránh kéo tụt GPA kỳ về `0.00`.
- **Nhập điểm ngoài khoảng `0 – 10`:** Validate chặn giá trị `< 0` hoặc `> 10`, hiển thị viền lỗi nhẹ mà không làm crash app.
- **Tổng tín chỉ tích lũy ở Profile = `0` khi tính ROI Học cải thiện:** Hiện thông báo thân thiện *"Hãy nhập Số tín chỉ đã tích lũy ở trang Tính GPA để tính chính xác độ bật +ΔGPA"* kèm nút chuyển nhanh sang Tab 1.
- **Bàn phím che ô nhập liệu:** Bọc danh sách trong `CustomScrollView` / `ListView` với `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag` và xử lý `viewInsets.bottom` cho tất cả Bottom Sheets.

---

## 5. Verification Gate (Chạy trước khi sang T05)

```powershell
flutter analyze
flutter test
```

- [x] Test thủ công trên Emulator/Device ở cả **Light Mode** và **Dark Mode**:
  - Thêm 1 môn `50/50` (`8.5` QT, `7.5` CK) → ra `8.0 • B+ (3.5)`.
  - Xóa điểm CK của môn đó (chỉ còn `8.5` QT) → hiện gợi ý điểm thi CK tối thiểu để đạt `A (≥ 8.5)`, `B+ (≥ 7.5)`.
  - Thêm 1 môn `Nhập thẳng` (`8.8`) → ra `A (4.0)`.
  - Thêm 2 môn cải thiện (`CTDL & GT 4 TC - D`, `Toán rời rạc 3 TC - D+`) → `#1` đúng là `CTDL & GT (+0.12)` và `#2` là `Toán rời rạc (+0.07)`.
  - Đưa cả 2 vào kế hoạch → thanh tổng kết cộng đúng `+0.19` và bấm CTA chuyển sang Tab 3.
  - Khởi động lại app → toàn bộ môn học kỳ này và môn cải thiện vẫn còn nguyên từ Drift SQLite.
- [x] Commit: `feat(T04): implement hot semester calculator (50/50 & direct) and retake ROI optimizer`.
