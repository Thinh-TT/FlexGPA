# T02 — Tầng Dữ Liệu Offline (Drift + Prefs) & Core Calculation Engines

> **Epic:** `T02` | **Lịch trình:** Ngày 3 – 4 | **Trạng thái:** `[ ] Chưa bắt đầu`  
> **Prerequisites:** Hoàn thành [T01](./T01_project_setup_and_theme.md).  
> **Tài liệu tham chiếu:** [Product Spec §2, §4, §6.1](../flexgpa_product_spec.md)

---

## 1. Mục Tiêu Epic

Xây dựng hoàn chỉnh tầng lưu trữ **Offline-first** (`SharedPreferences` + `Drift` SQLite) và toàn bộ **Pure Dart Business Engines** (tách biệt 100% khỏi UI Flutter):
1. **Grading Scale Engine:** Đủ **5 Preset đại học Việt Nam + Preset 6 Custom Scale** + validator kiểm tra tính liên tục dải điểm `0.0 – 10.0`.
2. **GPA Strategy Engine:** Tính GPA kỳ tới cần đạt và sinh 2 phương án tổ hợp điểm chữ theo thang điểm hiện hành.
3. **Hot Calc & Retake ROI Engine:** Tính điểm học phần 2 chế độ (`50/50` & `Nhập thẳng`), tính ngược điểm thi cuối kỳ tối thiểu, tính GPA tích lũy mới và xếp hạng môn học cải thiện `D / D+ / C`.
4. Phủ **Unit Test toàn diện** cho toàn bộ logic tính toán và in-memory Drift DB trước khi dựng UI.

---

## 2. Cấu Trúc File Tạo Mới Trong Epic Này

```text
lib/
├── domain/
│   ├── models/
│   │   ├── grade_tier.dart              # 1 bậc điểm (A, B+, D+..., min10, max10, gpa4, status)
│   │   ├── grading_scale.dart           # 1 bộ thang điểm (id, name, shortLabel, tiers, defaultWeights, roundToHalf)
│   │   ├── quick_profile.dart           # 4 chỉ số nền tảng + targetGpa + thông tin hiển thị
│   │   ├── term_course.dart             # Học phần kỳ hiện tại (2 chế độ nhập)
│   │   ├── retake_course.dart           # Học phần điểm thấp cần cân nhắc học cải thiện
│   │   ├── exam_schedule.dart           # Lịch thi / Deadline đồ án
│   │   └── gpa_calculation_results.dart # StrategyPlan, CourseScoreResult, RetakeRoiResult, FinalExamHint
│   └── engines/
│       ├── preset_grading_scales.dart   # Định nghĩa chuẩn 5 Preset đại học VN
│       ├── grading_scale_engine.dart    # Quy đổi D10->Chữ->Hệ 4, làm tròn 0.5, xếp loại, Custom Validator
│       ├── gpa_strategy_engine.dart     # Tính GPA kỳ cần đạt + sinh 2 phương án tổ hợp điểm chữ
│       ├── hot_calc_engine.dart         # Tính nóng 2 chế độ + tính ngược điểm thi CK tối thiểu
│       └── retake_roi_engine.dart       # Thuật toán ROI học cải thiện (đặc trị D/D+)
└── data/
    ├── preferences/
    │   └── app_settings_repository.dart # SharedPreferences wrapper + Riverpod providers
    ├── database/
    │   ├── app_database.dart            # Drift database + .g.dart
    │   └── tables/
    │       ├── custom_scales_table.dart
    │       ├── current_term_courses_table.dart
    │       ├── retake_courses_table.dart
    │       └── exam_schedules_table.dart
    └── repositories/
        ├── grading_scale_repository.dart
        ├── term_course_repository.dart
        ├── retake_course_repository.dart
        └── exam_schedule_repository.dart
test/
└── domain/
    ├── grading_scale_engine_test.dart
    ├── gpa_strategy_engine_test.dart
    ├── hot_calc_engine_test.dart
    ├── retake_roi_engine_test.dart
    └── app_database_test.dart
```

---

## 3. Danh Sách Sub-task Chi Tiết

### `[ ]` T02.1 — Preferences Layer (`AppSettingsRepository` + `QuickProfile`)
- Xây dựng `AppSettingsRepository` bọc `SharedPreferences` lưu các khóa:
  - `theme_mode` (`'light'` mặc định | `'dark'` | `'system'`)
  - `active_scale_id` (`String?`, **mặc định `null` — để trống cho người dùng tự chọn** giữa `'hutech'` | `'standard_plus'` | `'a_plus_37'` | `'ueh'` | `'basic_5'` | `'custom'`)
  - `round_component_to_half` (`bool`, **mặc định `false`** — chỉ tự bật khi người dùng chọn Preset có quy tắc làm tròn `0.5` như HUTECH, và người dùng luôn bật/tắt tự do)
  - `default_process_weight` (`double?`, **mặc định `null` — để trống cho người dùng chọn** hoặc tự điền theo tỷ lệ đề xuất của Preset khi user chọn trường; `finalWeight = 1.0 - processWeight`)
  - `has_completed_quick_setup` (`bool`, mặc định `false`)
  - `quick_profile_json` (JSON của `QuickProfile`: `totalProgramCredits` = `135`, `accumulatedCredits` = `85`, `currentGpa` = `3.15`, `nextTermCredits` = `18`, `targetGpa` = `3.25`, `semesterLabel` = `'HK 2026.1'`, `universityDisplayName` = `''` *(để trống đến khi user chọn trường hoặc tự nhập)*, `facultyName` = `''`, `maskedStudentId` = `''`).
- Tạo các Riverpod `NotifierProvider` tương ứng (`quickProfileProvider`, `activeScaleIdProvider` kiểu `String?`, `activeGradingScaleProvider` kiểu `GradingScale?`, `gradingSettingsProvider`) để mọi màn hình tự đồng bộ khi người dùng chọn hoặc đổi thang điểm.
- **Acceptance Criteria:** Lần đầu khởi chạy `activeScaleId == null` (không gắn cứng trường nào); khi user chọn 1 Preset hoặc Custom Scale thì toàn bộ cài đặt được lưu bền vững ngay lập tức và khôi phục đúng khi mở lại app.

### `[ ]` T02.2 — Drift SQLite Schema (`AppDatabase`) & Repositories
- Thiết kế 5 bảng Drift:
  1. `custom_grade_scales`: `id (text PK)`, `name`, `defaultProcessWeight (real)`, `roundToHalf (bool)`, `updatedAt (dateTime)`.
  2. `custom_grade_tiers`: `id (int AI PK)`, `scaleId (FK)`, `letter (text)`, `minScore10 (real)`, `maxScore10 (real)`, `gpa4 (real)`, `status (text: pass | conditionalPass | fail)`, `classificationLabel (text)`, `sortOrder (int)`.
  3. `current_term_courses`: `id (text PK)`, `name`, `courseCode (nullable)`, `credits (int)`, `inputMode (text: component | direct)`, `processScore (real nullable)`, `finalScore (real nullable)`, `processWeight (real)`, `finalWeight (real)`, `directScore10 (real nullable)`, `applyHalfRounding (bool)`, `sortOrder (int)`, `updatedAt (dateTime)`.
  4. `retake_courses`: `id (text PK)`, `name`, `courseCode (nullable)`, `credits (int)`, `currentScore10 (real nullable)`, `currentLetter (text)`, `currentGpa4 (real)`, `targetLetter (text)`, `targetGpa4 (real)`, `isPlanned (bool)`, `updatedAt (dateTime)`.
  5. `exam_schedules`: `id (text PK)`, `subjectName`, `courseCode (nullable)`, `credits (int nullable)`, `examDateTime (dateTime)`, `room (text)`, `examType (text)`, `weightLabel (text)`, `reminderEnabled (bool)`, `isCompleted (bool)`, `notificationIdsJson (text)`, `createdAt (dateTime)`.
- Tạo `AppDatabase` có constructor hỗ trợ truyền `QueryExecutor` tùy chọn để dễ tạo in-memory DB trong unit test (`NativeDatabase.memory()`).
- Chạy `dart run build_runner build --delete-conflicting-outputs`.
- Tạo 4 Repository (`GradingScaleRepository`, `TermCourseRepository`, `RetakeCourseRepository`, `ExamScheduleRepository`) expose `watch*()` (`Stream`) và CRUD methods qua Riverpod providers.
- **Acceptance Criteria:** `app_database.g.dart` sinh thành công không lỗi; các stream repository tự emit lại khi thêm/sửa/xóa bản ghi.

### `[ ]` T02.3 — 5 Preset Thang Điểm Chuẩn + Preset 6 Custom Scale & `GradingScaleEngine`
- Khai báo chính xác **5 Preset có sẵn** trong `preset_grading_scales.dart`:
  1. **Preset 1 — `hutech` (ĐH Công nghệ TP.HCM – Điều 15, tỷ lệ đề xuất `50/50`, làm tròn `0.5`):**
     - `A` (`8.5–10.0` = `4.0`, pass) • `B+` (`7.8–8.4` = `3.5`, pass) • `B` (`7.0–7.7` = `3.0`, pass) • `C+` (`6.3–6.9` = `2.5`, pass) • `C` (`5.5–6.2` = `2.0`, pass) • `D+` (`4.8–5.4` = `1.5`, **conditionalPass**) • `D` (`4.0–4.7` = `1.0`, **conditionalPass**) • `F+` (`3.0–3.9` = `0.5`, fail) • `F` (`0.0–2.9` = `0.0`, fail).
  2. **Preset 2 — `standard_plus` (IUH / HUIT / VLU / HUST / NEU / PTIT):**
     - `A` (`8.5–10.0` = `4.0`) • `B+` (`8.0–8.4` = `3.5`) • `B` (`7.0–7.9` = `3.0`) • `C+` (`6.5–6.9` = `2.5`) • `C` (`5.5–6.4` = `2.0`) • `D+` (`5.0–5.4` = `1.5`, conditionalPass) • `D` (`4.0–4.9` = `1.0`, conditionalPass) • `F` (`0.0–3.9` = `0.0`, fail).
  3. **Preset 3 — `a_plus_37` (HCMUTE / VNU / CTU – Có A+ & A = 3.7):**
     - `A+` (`9.0–10.0` = `4.0`) • `A` (`8.5–8.9` = `3.7`) • `B+` (`8.0–8.4` = `3.5`) • `B` (`7.0–7.9` = `3.0`) • `C+` (`6.5–6.9` = `2.5`) • `C` (`5.5–6.4` = `2.0`) • `D+` (`5.0–5.4` = `1.5`, conditionalPass) • `D` (`4.0–4.9` = `1.0`, conditionalPass) • `F` (`0.0–3.9` = `0.0`, fail).
  4. **Preset 4 — `ueh` (UEH – Khóa mới, qua môn ≥ 5.0):**
     - `A+` (`9.0–10.0` = `4.0`, pass) • `A` (`8.5–8.9` = `3.7`, pass) • `B+` (`8.0–8.4` = `3.5`, pass) • `B` (`7.0–7.9` = `3.0`, pass) • `C+` (`6.5–6.9` = `2.5`, pass) • `C` (`5.5–6.4` = `2.0`, pass) • `D+` (`5.0–5.4` = `1.5`, **conditionalPass**) • `D` (`4.0–4.9` = `1.0`, **fail**) • `F+` (`3.0–3.9` = `0.5`, **fail**) • `F` (`0.0–2.9` = `0.0`, **fail**).
  5. **Preset 5 — `basic_5` (ĐHQG-HCM / TDTU – Khung 5 mức Bộ GD&ĐT):**
     - `A` (`8.5–10.0` = `4.0`) • `B` (`7.0–8.4` = `3.0`) • `C` (`5.5–6.9` = `2.0`) • `D` (`4.0–5.4` = `1.0`, conditionalPass) • `F` (`0.0–3.9` = `0.0`, fail).
- Cài đặt `GradingScaleEngine`:
  - `roundToHalf(double score)` → `((score.clamp(0.0, 10.0) * 2).round()) / 2.0`.
  - `roundToOneDecimal(double score)` → `(score.clamp(0.0, 10.0) * 10).round() / 10.0` (chống lỗi floating point trước khi so mốc).
  - `convertScore10(double score10, GradingScale scale)` → trả về `GradeTier` khớp khoảng `[minScore10, maxScore10]` (so sánh theo điểm làm tròn 1 chữ số thập phân để không rơi vào khe giữa `7.7` và `7.8`).
  - `classifyCumulativeGpa(double gpa)` → Xuất sắc (`≥ 3.60`), Giỏi (`3.20–3.59`), Khá (`2.50–3.19`), Trung bình (`2.00–2.49`), Yếu (`1.00–1.99`), Kém (`< 1.00`).
  - `validateCustomScale(List<GradeTier> tiers)` → kiểm tra: có ít nhất 2 bậc, bậc thấp nhất bắt đầu `0.0`, bậc cao nhất kết thúc `10.0`, không trùng khoảng (`prev.max + 0.1 == next.min` sau khi quy chuẩn 1 chữ số thập phân), điểm hệ 4 trong `[0.0, 4.0]` giảm dần hợp lệ, không trùng tên điểm chữ.
- **Acceptance Criteria:** Mọi điểm từ `0.0` đến `10.0` (bước `0.05` và `0.1`) đều quy đổi ra đúng 1 `GradeTier` trên cả 5 Preset, không bao giờ trả `null` hay rơi vào khe hở biên.

### `[ ]` T02.4 — Engine Dự Báo Chiến Lược Kỳ Tới (`GpaStrategyEngine`)
- Công thức cốt lõi:
  $$\text{requiredTermGpa} = \frac{\text{targetGpa} \times (C_{\text{acc}} + C_{\text{next}}) - \text{currentGpa} \times C_{\text{acc}}}{C_{\text{next}}}$$
- Xác định mức độ khả thi (`StrategyFeasibility`):
  - `alreadyAchieved` (`requiredTermGpa <= 0.0` hoặc `currentGpa >= targetGpa` và `requiredTermGpa <= currentGpa`)
  - `comfortable` (`<= 3.00`)
  - `balanced` (`3.01 – 3.49`)
  - `challenging` (`3.50 – 3.85`)
  - `extreme` (`3.86 – 4.00`)
  - `impossible` (`> 4.00` — tính thêm `maxAchievableCumulativeGpa` nếu kỳ tới đạt `4.00`, và số tín chỉ tối thiểu đạt `4.0` cần thêm để chạm `targetGpa`).
- Thuật toán sinh **2 Phương án tổ hợp điểm chữ** (`StrategyPlan`) thích ứng với `activeScale`:
  - Chia `nextTermCredits` thành danh sách số môn tiêu chuẩn ưu tiên môn `3 TC` (ví dụ `18 TC = 6 môn × 3 TC`; `17 TC = 5 môn × 3 TC + 1 môn × 2 TC`; `16 TC = 4 môn × 3 TC + 1 môn × 4 TC`; `<= 4 TC = 1 môn`).
  - **Phương án 1 (Cân bằng & An toàn):** Tìm tổ hợp điểm chữ gần `requiredTermGpa` nhất (≥ `requiredTermGpa` nếu khả thi) với độ phân tán điểm thấp nhất (ví dụ `4A + 2B+`).
  - **Phương án 2 (Bứt phá toàn diện):** Tìm tổ hợp có GPA kỳ nhỉnh hơn Phương án 1 (`+0.05` đến `+0.20`, ví dụ `5A + 1B` hoặc tăng thêm 1 môn điểm cao nhất của `activeScale`) giúp vượt mục tiêu rõ rệt; nếu Phương án 1 đã là toàn bộ điểm cao nhất (`Full A`/`Full A+`), Phương án 2 hiển thị phương án tối đa hoặc giữ dự phòng an toàn.
  - Tính kèm `projectedTermGpa`, `projectedCumulativeGpa`, `deltaCumulativeGpa` cho từng phương án.
- **Acceptance Criteria:** Với input demo từ Spec (`135 TC`, `85 TC`, `GPA 3.15`, `18 TC`, `target 3.25`), `requiredTermGpa = 3.72` (làm tròn 2 chữ số) và sinh đúng 2 phương án tổ hợp điểm hợp lệ theo HUTECH.

### `[ ]` T02.5 — Engine Tính Nóng Học Phần & ROI Học Cải Thiện (`HotCalcEngine` & `RetakeRoiEngine`)
- **`HotCalcEngine`:**
  - Chế độ **Thành phần:** Áp dụng `roundToHalf` lên `processScore` và `finalScore` nếu `applyHalfRounding == true`, sau đó tính `D10 = roundToOneDecimal(D_QT * w_QT + D_CK * w_CK)`.
  - Chế độ **Nhập thẳng:** Dùng trực tiếp `D10 = roundToOneDecimal(directScore10)`.
  - **Tính ngược điểm thi cuối kỳ tối thiểu (`calculateFinalExamHints`):** Khi môn ở chế độ Thành phần đã có `processScore` nhưng `finalScore == null`, với mỗi bậc điểm đạt (`A+ / A / B+ / B / C+ / C / D+ / D` của `activeScale`), tính:
    $$D_{\text{CK, min}} = \frac{\text{tier.minScore10} - D_{\text{QT}} \times w_{\text{QT}}}{w_{\text{CK}}}$$
    - Nếu `applyHalfRounding == true`, làm tròn lên bội số `0.5` gần nhất bảo đảm đạt được `tier.minScore10` sau công thức; đánh dấu `isImpossible = true` nếu `> 10.0`, hoặc `alreadyGuaranteed = true` nếu `<= 0.0`.
  - Tính tổng hợp kỳ: `termCredits`, `termGpa`, `newCumulativeGpa = (C_acc * currentGpa + sum(c_i * g_i)) / (C_acc + termCredits)`, `deltaCumulativeGpa`, và tác động ước tính của từng môn.
- **`RetakeRoiEngine`:**
  - Công thức độ bật GPA cho môn $i$ có số tín chỉ $c_i$ cải thiện từ $g_{\text{old}}$ lên $g_{\text{new}}$:
    $$\Delta \text{GPA}_i = \frac{c_i \times (g_{\text{new}} - g_{\text{old}})}{C_{\text{acc}}}$$
    *(Nếu `C_acc <= 0` hoặc `g_new <= g_old`, trả `0.0` an toàn).*
  - Xếp hạng danh sách ưu tiên: ưu tiên cao nhất cho môn có `isConditionalPass` (`D`, `D+`) hoặc `isFail`, sau đó sắp giảm dần theo `deltaGpa` và `roiPerCredit = (g_new - g_old) / C_acc`.
  - Tính tổng cộng dồn (`RetakeCampaignSummary`) cho các môn được người dùng đánh dấu `isPlanned == true`: tổng tín chỉ học lại, tổng `+ΔGPA`, GPA sau cải thiện và hạng bằng mới.
- **Acceptance Criteria:** Công thức khớp chính xác với ví dụ trong [Product Spec §4](../flexgpa_product_spec.md#L140-L143) và HTML màn 3 (`CTDL & GT 4 TC: D 1.0 → B+ 3.5` trên `85 TC` tăng `+0.118 ≈ +0.12`).

### `[ ]` T02.6 — Bộ Unit Tests Bao Phủ Toàn Bộ Domain Engines & Drift In-Memory
- Viết 5 file unit test trong `test/domain/`:
  1. `grading_scale_engine_test.dart`: test tất cả điểm biên của cả 5 Preset, làm tròn `0.5`, xếp loại học lực, và các case hợp lệ/không hợp lệ của `validateCustomScale`.
  2. `gpa_strategy_engine_test.dart`: test trường hợp chuẩn, đã vượt mục tiêu, mục tiêu `> 4.0` (bất khả thi), `accumulatedCredits = 0`, `nextTermCredits` không chia hết cho 3 (`17`, `16`, `2`).
  3. `hot_calc_engine_test.dart`: test chế độ `50/50`, `30/70`, `40/60`, `Nhập thẳng`, tính ngược điểm thi CK tối thiểu (có và không có làm tròn `0.5`), gộp GPA kỳ với GPA cũ.
  4. `retake_roi_engine_test.dart`: test công thức `ΔGPA`, thứ tự xếp hạng `D / D+ / C`, cộng dồn nhiều môn, edge case `C_acc = 0` và `g_new <= g_old`.
  5. `app_database_test.dart`: test CRUD 4 bảng chính trên Drift `NativeDatabase.memory()`.
- **Acceptance Criteria:** Toàn bộ test suite chạy xanh 100%, không có cảnh báo lint.

---

## 4. Edge Cases & Validation Cần Xử Lý

- **Sai số số thực (Floating-point precision):** Ví dụ `8.5 * 0.5 + 7.5 * 0.5 = 8.0`, nhưng `7.7 * 0.4 + 7.8 * 0.6 = 7.76` → làm tròn 1 chữ số thập phân ra `7.8` (HUTECH `B+`). Phải chuẩn hóa `roundToOneDecimal` nhất quán ở 1 nơi duy nhất trong `GradingScaleEngine`.
- **Sinh viên năm nhất (`accumulatedCredits == 0`):** Tránh chia cho `0` ở cả `GpaStrategyEngine`, `HotCalcEngine` và `RetakeRoiEngine`.
- **Trạng thái chưa chọn trường (`activeScale == null`):** Các engine nhận `GradingScale` non-null; ở tầng controller/UI khi `activeScale == null` phải guard an toàn, hiển thị trạng thái trống mời người dùng chọn trường/thang điểm thay vì fallback ngầm về HUTECH hay ném `NullError`.
- **Đổi thang điểm giữa chừng:** Khi user đổi từ Preset này sang Preset khác hoặc Custom, điểm chữ của các môn kỳ hiện tại tự tính lại động từ `D10` theo `activeScale` mới (không hardcode điểm chữ cố định trong DB cho môn kỳ hiện tại).

---

## 5. Verification Gate (Chạy trước khi sang T03)

```powershell
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test test/domain/
```

- [ ] Toàn bộ 5 file unit test pass 100%.
- [ ] `flutter analyze` sạch **0 issues**.
- [ ] Commit: `feat(T02): implement Drift DB, settings repository, 5+1 grading scales and GPA engines with unit tests`.
