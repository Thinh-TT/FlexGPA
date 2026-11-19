# T03 — Onboarding 1 Chạm & Màn 1: Trang Chủ – Chiến Lược Điểm Kỳ Tới

> **Epic:** `T03` | **Lịch trình:** Ngày 5 – 6 | **Trạng thái:** `[ ] Chưa bắt đầu`  
> **Prerequisites:** Hoàn thành [T01](./T01_project_setup_and_theme.md) & [T02](./T02_data_layer_and_grading_engine.md).  
> **Tài liệu tham chiếu:** [Product Spec §3, §4 (Trường hợp 1.1)](../flexgpa_product_spec.md) • [UI Preview Màn 1](../ui_design_preview.md#1-màn-hình-trang-chủ-light-mode-nhập-nhanh-4-chỉ-số--chiến-lược-điểm-kỳ-tới) • [HTML Light](../ui_preview/screen1_light_home_strategy.html) • [HTML Dark](../ui_preview/screen1_home_strategy.html)

---

## 1. Mục Tiêu Epic

Hoàn thiện luồng trải nghiệm đầu tiên (**Fast-Track 10 giây, không đăng nhập**) giúp sinh viên mở app là chọn trường 1 chạm, nhập 4 chỉ số nền tảng, kéo thanh mục tiêu GPA và nhận ngay 2 phương án tổ hợp điểm chữ cụ thể, sẵn sàng đẩy dữ liệu sang FlexGPA Studio.

---

## 2. Cấu Trúc File Tạo Mới Trong Epic Này

```text
lib/features/
├── onboarding/
│   └── presentation/
│       └── quick_university_setup_sheet.dart   # Chọn trường 1 chạm lần đầu mở app
└── home_strategy/
    ├── presentation/
    │   ├── home_strategy_screen.dart           # Màn hình chính Tab 1
    │   ├── home_strategy_controller.dart       # Riverpod computed state nối QuickProfile + GpaStrategyEngine
    │   └── widgets/
    │       ├── home_header_section.dart        # Brand FlexGPA + ThemeTogglePill + University Pill
    │       ├── gpa_gauge_hero_card.dart        # Circular GPA Gauge + Standing Pill + Progress Bar + 4 Metrics Grid
    │       ├── quick_metric_edit_sheet.dart    # Modal sửa nhanh Tổng TC / TC tích lũy / GPA hiện tại
    │       ├── mode_switcher_pills.dart        # 3 pills điều hướng nhanh 3 kịch bản
    │       ├── target_simulator_card.dart      # Slider mục tiêu + Quick Target + Mission Box + 2 Phương án
    │       └── studio_cta_banner.dart          # Banner CTA "Tạo thẻ Mục tiêu & Bùa hộ mệnh kỳ tới!"
    └── domain/
        └── studio_handoff_mapper.dart          # Map HomeStrategyState -> StudioPayload.targetStrategy
```

---

## 3. Danh Sách Sub-task Chi Tiết

### `[ ]` T03.1 — Onboarding Chọn Trường 1 Chạm (Để Trống Mặc Định, Không Đăng Nhập)
- Khi `hasCompletedQuickSetup == false` (hoặc `activeScaleId == null`), mở Bottom Sheet / Dialog gọn nhẹ ngay khi vào Màn 1:
  - Tiêu đề chào thân thiện: *"Chọn quy chế trường của bạn để bắt đầu trong 10 giây"*.
  - Hiển thị danh sách **5 Preset đại học bình đẳng** (**không chọn sẵn / không highlight mặc định trường nào**, để trống cho người dùng tự chạm chọn) + nút **Tùy chỉnh (Custom)** (nếu chọn sẽ mở trình sửa Custom Scale ngay).
  - Nút chính **"Bắt đầu ngay (Không cần đăng nhập)"** chỉ kích hoạt sau khi người dùng đã chọn 1 thang điểm (kèm nút phụ nhỏ *"Để sau"* nếu muốn xem giao diện trước ở trạng thái chưa chọn trường).
  - Khi người dùng chạm chọn 1 Preset → lưu `activeScaleId`, tự áp dụng tỷ lệ `defaultProcessWeight` & cờ `roundToHalf` đặc trưng của Preset đó, lưu `hasCompletedQuickSetup = true`.
- Hỗ trợ hiển thị sẵn 4 chỉ số mẫu có gắn nhãn dễ chỉnh để người dùng thấy ngay sức mạnh của app ngay lần mở đầu tiên, kèm nút **"Xóa / Nhập số của tôi"** hoặc chạm trực tiếp từng ô để sửa.
- **Acceptance Criteria:** Lần đầu mở app không có trường nào bị chọn cứng sẵn; người dùng tự chọn trường chỉ với 1 chạm rồi vào thẳng Trang chủ; hoàn toàn không có màn hình đăng nhập/tạo tài khoản.

### `[ ]` T03.2 — Home Header & Thanh Chọn Quy Chế Trường
- Xây dựng `HomeHeaderSection` khớp [screen1_light_home_strategy.html](../ui_preview/screen1_light_home_strategy.html) và bản Dark Mode:
  - Dòng trên: Logo gradient `FlexGPA` + tagline *"Trợ lý Chiến lược GPA & Xưởng Flex Điểm"* bên trái; `ThemeTogglePill` (`☀️ Sáng | 🌙`) bên phải.
  - Dòng dưới:
    - Khi **đã chọn trường** (`activeScale != null`): Pill hiển thị `🎓 <Tên trường / Preset đang chọn> (Thang 4.0 • <w_QT>/<w_CK>)` + badge phụ tên quy chế ngắn gọn.
    - Khi **chưa chọn trường** (`activeScale == null`): Pill hiển thị trạng thái để trống **`🎓 Chọn trường / Thang điểm của bạn ▾`** kèm badge `Chưa chọn` để người dùng bấm chọn ngay.
  - Chạm vào pill mở **Quick University Picker Bottom Sheet** cho phép chọn/đổi nhanh giữa 5 Preset hoặc nhảy tới trình chỉnh sửa Custom Scale.
- **Acceptance Criteria:** Khi chưa chọn trường hiển thị rõ lời mời chọn (không hiện nhầm HUTECH); chọn/đổi Preset ngay tại Header làm cập nhật tức thì nhãn quy chế và 2 phương án tổ hợp điểm chữ bên dưới.

### `[ ]` T03.3 — Hero Summary Card & Lưới Nhập Nhanh 4 Chỉ Số (2×2 Grid)
- **Circular GPA Gauge (`CustomPainter` + `TweenAnimationBuilder`):**
  - Hiển thị vòng tròn tiến độ `currentGpa / 4.00` mượt mà với con số `38px ExtraBold` ở giữa, tự đổi màu accent theo Light/Dark.
- **Current Standing Pill:** Hiển thị xếp loại học lực (`Xuất sắc / Giỏi / Khá / Trung bình / Yếu`) kèm gợi ý khoảng cách lên hạng kế tiếp (ví dụ `🔥 Khá (Còn 0.05 chạm Giỏi)`).
- **Cumulative Credits Progress Bar:** Thanh tiến độ `accumulatedCredits / totalProgramCredits` kèm phần trăm `(63%)`.
- **Lưới 2×2 cho 4 chỉ số nền tảng:**
  1. `Tổng TC khóa` (tap mở sheet nhập số nguyên `30 – 250`).
  2. `TC đã tích lũy` (tap mở sheet nhập số nguyên `0 – totalProgramCredits`).
  3. `GPA hiện tại` (tap mở sheet nhập số thập phân `0.00 – 4.00`, hỗ trợ nhập dấu `,` tự đổi sang `.`).
  4. `ĐK kỳ tới` (stepper `− / +` trực tiếp trên thẻ trong khoảng `1 – 30 TC`, có `HapticFeedback.selectionClick()`, bấm vào số giữa để gõ trực tiếp).
- **Acceptance Criteria:** Sửa bất kỳ chỉ số nào trong 4 ô đều cập nhật real-time Gauge, thanh tiến độ, `requiredTermGpa` và 2 phương án tổ hợp điểm, đồng thời persist ngay xuống `SharedPreferences`.

### `[ ]` T03.4 — Mode Switcher Pills & Target GPA Simulator Card
- **Mode Switcher Pills (3 nút ngang):**
  - `🎯 Chiến lược kỳ tới` (active tại Màn 1).
  - `⚡ Tính nhanh kỳ này` → điều hướng sang Tab 2 (`/calc-retake`) focus phần Nhập điểm kỳ này.
  - `🔁 Cải thiện (D/D+)` → điều hướng sang Tab 2 (`/calc-retake`) tự cuộn tới section Đề xuất Học cải thiện.
- **Target GPA Simulator Card:**
  - Header hiển thị giá trị `Mục tiêu ra trường` (`targetGpa / 4.00`) + huy hiệu hạng bằng tương ứng (`BẰNG GIỎI 🏆`, `XUẤT SẮC 👑`, `KHÁ ✨`).
  - **Interactive Slider:** Kéo mượt từ `2.00` đến `4.00` (bước `0.05`) với 3 mốc nhãn (`2.50 Khá`, `3.20 Giỏi`, `3.60 Xuất sắc`).
  - **Quick Target Badges:** 3 nút chọn nhanh `Khá (2.80)`, `Giỏi (3.20 / 3.25)`, `Xuất sắc (3.60)`.
  - **Mission Callout Box (`NHIỆM VỤ KỲ TỚI (X TC)`):**
    - Nếu khả thi (`<= 4.00`): Hiển thị nổi bật *"Cần đạt GPA học kỳ: X.XX"*, badge độ khó (*Thoải mái / Cân bằng / Cần tập trung / Thử thách cực đại*) và lời khuyên cụ thể.
    - Nếu bất khả thi (`> 4.00`): Hiển thị cảnh báo rõ ràng *"Mục tiêu vượt 4.00 trong 1 kỳ — tối đa đạt Y.YY nếu kỳ tới Full 4.0"*, gợi ý kéo giảm mục tiêu hoặc bổ sung học cải thiện ở Tab 2.
  - **2 Thẻ Phương Án Tổ Hợp Điểm Chữ:**
    - Khi `activeScale != null`: hiển thị *Phương án 1 • Cân bằng & An toàn 🛡️* và *Phương án 2 • Bứt phá toàn diện ⚡* (chips tổ hợp điểm chữ theo thang điểm đã chọn + GPA kỳ + `+ΔGPA` tích lũy).
    - Khi `activeScale == null` (user bấm *"Để sau"* lúc onboarding): hiển thị card gợi ý gọn *"Chọn trường / thang điểm để xem tổ hợp điểm chữ đề xuất phù hợp quy chế trường bạn"* kèm nút **`Chọn thang điểm ngay`**.
- **Acceptance Criteria:** Kéo slider ở 60fps không lag; mọi trường hợp biên (`alreadyAchieved`, `impossible`, `accumulatedCredits = 0`) đều hiển thị UI rõ ràng, thân thiện, không hiện `NaN` hay `Infinity`.

### `[ ]` T03.5 — Bottom Studio CTA Banner & Context Handoff (Nhánh 1.1)
- Xây dựng Banner CTA gradient rực rỡ cuối màn hình:
  - Badge `HOT FLEX • Story Card`, tiêu đề *"Tạo thẻ Mục tiêu & Bùa hộ mệnh kỳ tới!"*, nút **`Flex ngay →`**.
- Tạo provider chia sẻ `studioPayloadProvider` (khung cơ bản từ Epic này để `T05` tiêu thụ trọn vẹn): khi bấm **`Flex ngay`**, đóng gói `StudioPayload.targetStrategy` (GPA hiện tại, GPA mục tiêu, GPA kỳ cần đạt, 2 tổ hợp điểm chữ, độ khả thi, tên trường) và chuyển sang Tab 3 (`/studio`).
- **Acceptance Criteria:** Bấm `Flex ngay` chuyển đúng sang Tab 3 và truyền đầy đủ dữ liệu ngữ cảnh Nhánh 1.1 vào `studioPayloadProvider`.

---

## 4. Edge Cases & Validation Cần Xử Lý

- Người dùng nhập `TC đã tích lũy > Tổng TC khóa`: báo lỗi validation rõ ngay trong modal, hoặc tự gợi ý nâng `Tổng TC khóa`.
- Người dùng nhập `GPA hiện tại` bằng bàn phím tiếng Việt có dấu phẩy (ví dụ `3,15`): tự động chuẩn hóa `,` → `.` trước khi parse.
- Người dùng năm nhất (`TC đã tích lũy = 0`, `GPA hiện tại = 0.00`): Gauge hiển thị `0.00`, Mission Box hiển thị `requiredTermGpa == targetGpa` chính xác, không chia 0.
- Kiểm tra trên màn nhỏ (`360dp` width): các chip tổ hợp điểm dùng `Wrap` thay vì `Row` cố định để không bị `RenderFlex overflowed`.

---

## 5. Verification Gate (Chạy trước khi sang T04)

```powershell
flutter analyze
flutter test
```

- [ ] Test thủ công trên Emulator/Device ở cả **Light Mode** và **Dark Mode**:
  - Xóa dữ liệu app → mở lại thấy Onboarding chọn trường 1 chạm **ở trạng thái để trống (chưa chọn sẵn trường nào)**.
  - Bấm *"Để sau"* → Header hiển thị `🎓 Chọn trường / Thang điểm của bạn ▾`, không crash.
  - Chọn 1 Preset bất kỳ (vd HUTECH hoặc IUH), sửa 4 chỉ số (`135`, `85`, `3.15`, `18`), kéo slider `3.25` → hiển thị `3.72` và 2 phương án đúng theo Preset vừa chọn.
  - Đổi Preset sang `HCMUTE / VNU (Có A+)` → tổ hợp điểm chuyển sang có `A+` / `A`.
  - Kéo slider lên `3.60` (bất khả thi trong 1 kỳ với `85 TC` & `3.15`) → hiển thị cảnh báo hợp lý, không crash.
- [ ] Commit: `feat(T03): implement 1-tap onboarding and home quick strategy screen`.
