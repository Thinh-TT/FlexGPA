# T08 — Liên Kết Lịch Thi ↔ Môn Học Tab 2, Điểm Mục Tiêu & Xuất Lịch Điện Thoại

> **Epic:** `T08` (Phase 2 – Chặng 1 • `v1.1.0`) | **Trạng thái:** `[x] Hoàn thành`  
> **Prerequisites:** Hoàn thành Phase 1 ([T01](./T01_project_setup_and_theme.md) – [T07](./T07_qa_polish_and_closed_testing.md)).  
> **Tài liệu tham chiếu:** [Product Spec §4 (Nhóm 4)](../flexgpa_product_spec.md) • [Phase 2 Overview](./phase2_overview.md) • [T04](./T04_hot_calc_retake.md) • [T06](./T06_exam_schedule_and_settings.md)

---

## 1. Mục Tiêu & Bài Toán Giải Quyết

Giải quyết trực diện phản hồi từ tester: *"Phần lưu lịch để thông báo khó thay thế ứng dụng lịch có sẵn của điện thoại."*

Thay vì biến Tab 4 thành một ứng dụng lịch chung chung, `T08` nâng cấp Lịch thi thành **"Chiến trường Điểm số" (Exam Battle Plan)** với 3 giá trị mà lịch mặc định điện thoại không có — đồng thời kết nối mượt với lịch mặc định bằng 1 chạm:
1. **Liên kết 2 chiều Lịch thi ↔ Môn học kỳ này (Tab 2):** Chọn nhanh môn từ Tab 2 (không phải gõ lại tên môn, mã HP, tín chỉ, trọng số), đồng thời có lối tắt đặt/xem lịch thi ngay trên thẻ môn ở Tab 2.
2. **Hiển thị trực tiếp Điểm thi cuối kỳ tối thiểu cần đạt & Checklist ôn thi:** Tự động lấy điểm quá trình từ Tab 2 (qua `HotCalcEngine`) để hiển thị ngay trên Hero Countdown và thẻ lịch thi (ví dụ: *"🎯 Đã có QT 8.5 → Cần thi CK ≥ 8.5 để đạt A"*), cho phép đổi nhanh hạng mục tiêu (`A / B+ / B / Qua môn`) và tick tiến độ ôn tập gọn (3–5 mục).
3. **Xuất 1 chạm sang Lịch điện thoại (An toàn Google Play):** Nút **`📅 Thêm vào Lịch`** mở thẳng ứng dụng Lịch mặc định (Google Calendar / Samsung Calendar / Apple Calendar) điền sẵn tiêu đề, giờ thi, phòng thi và ghi chú điểm mục tiêu thông qua **Android Calendar Intent** (và fallback chia sẻ file `.ics` chuẩn iCalendar) — **tuyệt đối không khai báo quyền `READ_CALENDAR` / `WRITE_CALENDAR`**.

---

## 2. Thiết Kế Dữ Liệu & Kiến Trúc

### 2.1. Nâng Cấp Schema Drift (`AppDatabase`: `schemaVersion` `1 → 2`)

Thêm **3 cột mới** vào bảng `ExamSchedules` ([exam_schedules_table.dart](../../lib/data/database/tables/exam_schedules_table.dart)):

| Cột mới | Kiểu Drift | Mặc định / Nullable | Mục đích |
| :--- | :--- | :--- | :--- |
| `linkedCourseId` | `TextColumn` | `nullable()` | Lưu `id` tham chiếu mềm tới `CurrentTermCourses`. **Không dùng `ON DELETE CASCADE`** để khi user xóa/dọn môn ở Tab 2, lịch thi đã tạo vẫn tồn tại an toàn (chuyển về trạng thái lịch độc lập, giữ nguyên tên môn/mã HP/TC). |
| `targetTierLetter` | `TextColumn` | `nullable()` | Hạng điểm chữ mục tiêu user muốn theo dõi trên thẻ thi & Widget (vd `'A'`, `'B+'`). Nếu `null`, engine tự chọn hạng cao nhất còn khả thi (ưu tiên `A+` / `A` → `B+` → `B` → ...). |
| `studyChecklistJson` | `TextColumn` | `default('[]')` | Mảng JSON các mục ôn tập `[{"id":"...","title":"...","isDone":false}]` (tối đa 8 mục để UI luôn gọn). |

> **An toàn Migration (`AppDatabase.migration.onUpgrade`):**
> ```dart
> onUpgrade: (Migrator m, int from, int to) async {
>   if (from < 2) {
>     await m.addColumn(examSchedules, examSchedules.linkedCourseId);
>     await m.addColumn(examSchedules, examSchedules.targetTierLetter);
>     await m.addColumn(examSchedules, examSchedules.studyChecklistJson);
>   }
> }
> ```
> Bắt buộc viết unit test xác minh nâng cấp từ dữ liệu v1 (không có 3 cột này) lên v2 giữ nguyên toàn bộ bản ghi cũ với `linkedCourseId == null`, `targetTierLetter == null`, `studyChecklist == []`.

### 2.2. Pure Dart Domain Engine (`ExamTargetResolver`)

Tạo engine thuần Dart (không import Flutter) tại `lib/domain/engines/exam_target_resolver.dart` nhận đầu vào `(ExamSchedule exam, TermCourse? linkedCourse, GradingScale? activeScale)` và trả về `ExamTargetInsight`:

| Trạng thái (`ExamTargetStatus`) | Điều kiện kích hoạt | Thông điệp ngắn hiển thị trên UI / Widget |
| :--- | :--- | :--- |
| `unlinked` | `exam.linkedCourseId == null` hoặc môn tham chiếu không còn tồn tại trong Tab 2 | *Chưa liên kết môn kỳ này* (hiện nút gợi ý nhỏ để liên kết) |
| `noScaleSelected` | Có `linkedCourse`, nhưng `activeScale == null` | *Chọn thang điểm trường để tính điểm CK cần đạt* (**không fallback ngầm HUTECH**) |
| `alreadyGraded` | Môn liên kết đã có đủ điểm (`hasFinalGrade == true`) | *Đã có điểm tổng kết: `8.0` (`B+` • `3.5`)* |
| `directModeCourse` | Môn liên kết đang ở chế độ `direct` và chưa nhập điểm | *Môn đang ở chế độ Nhập thẳng — chuyển sang Thành phần để dự báo điểm CK* |
| `missingProcessScore` | Môn ở chế độ `component` nhưng `processScore == null` | *Chưa có điểm quá trình — nhập ở Tab 2 để tính điểm CK cần thi* |
| `targetComputed` | Đã có `processScore`, chưa có `finalScore`, có `activeScale` | Gọi `HotCalcEngine.calculateFinalExamHints(...)`:<br/>• Nếu `alreadyGuaranteed`: *"🎉 Đã chắc chắn đạt `<tier>` (QT: `<qt>`)"*<br/>• Nếu `isImpossible`: *"⚠️ `<tier>` vượt 10.0 — khả thi cao nhất: `<bestTier>` (≥ `<score>`)"*<br/>• Bình thường: *"🎯 Cần thi CK ≥ `<score>` để đạt `<tier>` (QT: `<qt>`)"* |

Ngoài `primaryHint`, `ExamTargetInsight` trả về kèm `selectableHints` (các bậc đạt trên `activeScale`) để user chạm đổi nhanh mục tiêu `A ↔ B+ ↔ B ↔ Qua môn` ngay trên thẻ!

### 2.3. Kiến Trúc Xuất 1 Chạm Sang Lịch Điện Thoại (`CalendarExportService`)

- **Phương án ưu tiên trên Android (0 quyền nhạy cảm, 0 thư viện ngoài nặng):**
  - Tạo MethodChannel gọn `com.flexgpa.app/calendar` trong `MainActivity.kt` (~25 dòng Kotlin) mở `Intent(Intent.ACTION_INSERT).setData(CalendarContract.Events.CONTENT_URI)`:
    - `EXTRA_EVENT_BEGIN_TIME`: `examDateTime.millisecondsSinceEpoch`
    - `EXTRA_EVENT_END_TIME`: `examDateTime + 90 phút` (mặc định 90 phút thi)
    - `TITLE`: `"[Thi] ${exam.subjectName}"` (hoặc `exam.subjectName` nếu là Đồ án)
    - `EVENT_LOCATION`: `exam.room`
    - `DESCRIPTION`: Tự động ghép ngữ cảnh gồm Mã HP / Số TC / Trọng số + **Điểm mục tiêu cần thi** (nếu có từ `ExamTargetResolver`, vd: *"Mục tiêu: Cần thi CK ≥ 8.5 để đạt A (Đã có QT 8.5)"*) + *"Tạo từ FlexGPA"*.
- **Fallback an toàn (iOS hoặc máy Android không cài app Lịch):**
  - Sinh chuỗi file `.ics` chuẩn RFC 5545 (`VEVENT` với `DTSTART`, `DTEND`, `SUMMARY`, `LOCATION`, `DESCRIPTION`, kèm 2 `VALARM` nhắc trước 1 ngày và 2 giờ) lưu ra `getTemporaryDirectory()` rồi mở Share Sheet bằng `share_plus` (đã có sẵn trong `pubspec.yaml`).
- **Google Play Compliance:** Không thêm `READ_CALENDAR` hay `WRITE_CALENDAR` vào `AndroidManifest.xml`.

---

## 3. Cấu Trúc File Tạo Mới / Cập Nhật

```text
lib/
├── domain/
│   ├── models/
│   │   ├── exam_schedule.dart                    # [Update] Thêm linkedCourseId, targetTierLetter, studyChecklist
│   │   └── exam_target_insight.dart              # [New] ExamChecklistItem, ExamTargetStatus, ExamTargetInsight
│   └── engines/
│       └── exam_target_resolver.dart             # [New] Pure Dart engine tính điểm CK mục tiêu từ HotCalcEngine
├── data/
│   ├── database/
│   │   ├── app_database.dart                     # [Update] schemaVersion = 2 + onUpgrade migration
│   │   └── tables/
│   │       └── exam_schedules_table.dart         # [Update] Thêm 3 cột mới
│   └── repositories/
│       └── exam_schedule_repository.dart         # [Update] Map 3 trường mới + updateChecklist / updateTargetTier
└── features/
    ├── exam_schedule/
    │   ├── data/
    │   │   └── calendar_export_service.dart      # [New] MethodChannel Android Calendar Intent + RFC5545 .ics builder
    │   └── presentation/
    │       ├── exam_schedule_controller.dart     # [Update] Provider examTargetInsightsProvider, toggleChecklist, updateTargetTier
    │       └── widgets/
    │           ├── add_edit_exam_sheet.dart      # [Update] Picker chọn môn từ Tab 2, chọn hạng mục tiêu, tạo nhanh checklist
    │           ├── exam_countdown_hero_card.dart # [Update] Battle Target Banner, Checklist mini, nút "Thêm vào Lịch"
    │           └── exam_timeline_list.dart       # [Update] Pill điểm CK mục tiêu, badge tiến độ checklist, nút nhanh Calendar
    └── hot_calc_retake/
        └── presentation/
            └── widgets/
                └── term_course_card.dart         # [Update] Lối tắt 1 chạm "Đặt lịch thi" / badge "Thi còn X ngày"
android/
└── app/src/main/kotlin/com/flexgpa/flexgpa/
    └── MainActivity.kt                           # [Update] Đăng ký MethodChannel com.flexgpa.app/calendar
test/
├── domain/
│   ├── exam_target_resolver_test.dart            # [New] Unit test đủ 6 trạng thái ExamTargetStatus
│   └── app_database_test.dart                    # [Update] Test migration schema v1 -> v2 & CRUD 3 cột mới
└── features/
    └── exam_schedule/
        └── calendar_export_service_test.dart     # [New] Unit test sinh payload Calendar & file .ics chuẩn RFC 5545
```

---

## 4. Danh Sách Sub-task Chi Tiết (`T08.1 → T08.6`)

### `[x]` T08.1 — Schema Drift v2, Model Mở Rộng & Repository
- Cập nhật `ExamSchedules` table thêm `linkedCourseId`, `targetTierLetter`, `studyChecklistJson`; tăng `AppDatabase.schemaVersion = 2` kèm `onUpgrade` an toàn.
- Tạo `ExamChecklistItem` (immutable, `toJson`/`fromJson`) và cập nhật `ExamSchedule` model (`copyWith`, `==`, `hashCode`).
- Cập nhật `ExamScheduleRepository` ánh xạ 3 trường mới, bổ sung helper `updateStudyChecklist(id, items)` và `updateTargetTier(id, tierLetter)`.
- Chạy `dart run build_runner build --delete-conflicting-outputs`.
- **Acceptance Criteria:** Unit test xác nhận nâng cấp DB từ v1 → v2 giữ nguyên 100% lịch thi cũ; JSON lỗi trong `studyChecklistJson` fallback an toàn về `[]` không crash.

### `[x]` T08.2 — Pure Dart `ExamTargetResolver` & Reactive Providers
- Xây dựng `ExamTargetResolver.resolve(...)` tái sử dụng `HotCalcEngine.calculateCourse` và `HotCalcEngine.calculateFinalExamHints` (không nhân bản công thức tính điểm!).
- Tạo computed provider `examTargetInsightsProvider` kết hợp `examSchedulesStreamProvider`, `termCoursesStreamProvider`, và `activeGradingScaleProvider` thành `Map<String, ExamTargetInsight>` tự động cập nhật tức thì mỗi khi user sửa điểm quá trình ở Tab 2 hoặc đổi thang điểm ở Tab 4.
- Viết `test/domain/exam_target_resolver_test.dart` phủ đủ 6 trạng thái (`unlinked`, `noScaleSelected`, `alreadyGraded`, `directModeCourse`, `missingProcessScore`, `targetComputed` kể cả trường hợp làm tròn `0.5`, `alreadyGuaranteed`, `isImpossible`).
- **Acceptance Criteria:** Toàn bộ unit tests của `ExamTargetResolver` pass 100%; sửa điểm QT ở Tab 2 làm `examTargetInsightsProvider` emit giá trị mới lập tức.

### `[x]` T08.3 — Dịch Vụ Xuất 1 Chạm Sang Lịch Điện Thoại (`CalendarExportService`)
- Viết `CalendarExportService` gồm:
  - `buildEventPayload(ExamSchedule exam, ExamTargetInsight? insight)` tạo tiêu đề, mô tả (có sẵn điểm CK cần đạt), phòng thi, giờ bắt đầu/kết thúc (+90 phút).
  - `buildIcsContent(...)` sinh chuẩn RFC 5545 (escape ký tự đặc biệt, định dạng UTC/local đúng chuẩn).
  - `exportToDeviceCalendar(...)`: ưu tiên gọi MethodChannel `com.flexgpa.app/calendar` trên Android; nếu platform không hỗ trợ hoặc `ActivityNotFoundException`, tự động fallback xuất file `.ics` qua `share_plus`.
- Cài đặt handler Kotlin gọn trong `MainActivity.kt` gọi `Intent(Intent.ACTION_INSERT)` với `CalendarContract.Events.CONTENT_URI`.
- **Acceptance Criteria:** Kiểm chứng trên máy thật Samsung `SM A566B`: bấm **"Thêm vào Lịch"** mở thẳng Samsung Calendar / Google Calendar điền sẵn đầy đủ môn, ngày giờ, phòng và dòng *"Cần thi CK ≥ ..."*; kiểm tra merged `AndroidManifest.xml` không phát sinh quyền `READ_CALENDAR` / `WRITE_CALENDAR`.

### `[x]` T08.4 — Nâng Cấp `AddEditExamSheet`: Chọn Môn Từ Tab 2 & Checklist Ôn Thi
- Đầu form `AddEditExamSheet`, nếu Tab 2 có ít nhất 1 môn học: hiển thị mục **"🔗 Liên kết nhanh môn kỳ này"** (hàng chip cuộn ngang tên các môn kỳ này + chip *"Tự nhập độc lập"*).
  - Chạm 1 môn: tự điền `subjectName`, `courseCode`, `credits`, `weightLabel` (tính từ `finalWeight`, vd `50% CK`), set `linkedCourseId`.
  - Hiển thị ngay dòng preview nhỏ điểm mục tiêu nếu môn đó đã có điểm quá trình (vd *"Đang có QT 8.5 • Chọn hạng mục tiêu:"* kèm ChoiceChip `A / B+ / B / Qua môn`).
- Thêm mục **"📝 Checklist ôn thi (Tùy chọn)"** gọn gàng:
  - Nút **"Tạo nhanh 3 việc mẫu"** (*Ôn slide & đề cương*, *Xem lại bài tập/lab*, *Làm đề năm trước*), nút `+ Thêm việc`, xóa từng dòng (tối đa 8 mục).
- Hỗ trợ tham số tùy chọn `initialCourse` trong `showAddEditExamSheet(context, initialCourse: course)` để Tab 2 gọi mở trực tiếp với môn đã chọn sẵn!
- **Acceptance Criteria:** Tạo lịch thi từ môn Tab 2 chỉ mất < 5 giây (chọn môn → chọn ngày giờ & phòng → Lưu); tạo lịch thi độc lập không liên kết vẫn hoạt động mượt như cũ.

### `[x]` T08.5 — Nâng Cấp `ExamCountdownHeroCard` & `ExamTimelineList`
- Trên **`ExamCountdownHeroCard`**:
  - Thêm **Battle Target Banner** (ngay dưới 3 info pills):
    - Khi `targetComputed`: hiển thị nổi bật *"🎯 Cần thi CK ≥ 8.5 để đạt A"* (hoặc badge màu xanh khi đã chắc chắn đạt, màu amber khi bất khả thi kèm bậc khả thi cao nhất). Chạm vào pill hạng mục tiêu (`A ▾`) cho phép đổi nhanh hạng mục tiêu ngay tại chỗ mà không cần mở form sửa!
    - Khi `missingProcessScore`: hiển thị nút gọn *"Nhập điểm QT để tính điểm cần thi →"* điều hướng sang Tab 2 (`/calc-retake?section=hot`).
  - Nếu lịch thi có Checklist: hiển thị dải tiến độ gọn (*`Ôn tập: 2/3`*) có thể mở/đóng nhanh để tick trực tiếp ngay trên Hero Card.
  - Thêm nút **`📅 Thêm vào Lịch`** nằm gọn trên thanh hành động cùng nút nhắc lịch (đạt tương phản WCAG AA trên cả Light & Dark Mode).
- Trên **`ExamTimelineList`** (`_ExamItemCard`):
  - Hiển thị thêm 1 pill gọn *"🎯 CK ≥ 8.5 (A)"* (khi `targetComputed`) và tiến độ checklist mini (`✓ 2/3`) nếu có.
  - Thêm nút icon nhỏ `Icons.event_available_outlined` (tooltip *"Thêm vào Lịch điện thoại"*) ở cạnh phải để đẩy từng môn sang Calendar bằng 1 chạm.
- **Acceptance Criteria:** Không tràn bố cục (`0 overflow`) ở chiều rộng `360dp` và cỡ chữ `1.3x` trên cả Light Mode và Dark Mode.

### `[x]` T08.6 — Lối Tắt 2 Chiều Ngay Trên `TermCourseCard` (Tab 2) & Widget Tests
- Trên `TermCourseCard` ở Tab 2:
  - Kiểm tra xem `course.id` đã được liên kết với `ExamSchedule` sắp tới nào chưa:
    - Nếu **đã có lịch thi**: hiện pill nhỏ màu Indigo/Amber *"⏰ Thi còn 4 ngày • Phòng E1.08"* — chạm vào chuyển thẳng sang Tab 4 (`/exams`).
    - Nếu **chưa có lịch thi**: hiện nút text/icon siêu gọn *"📅 Đặt lịch thi"* — chạm vào mở ngay `showAddEditExamSheet(context, initialCourse: course)` với dữ liệu môn đã điền sẵn!
- Cập nhật/bổ sung widget test trong `test/widget/exam_and_custom_scale_flow_test.dart`:
  - Luồng tạo môn ở Tab 2 (có QT `8.5`, 50/50) → bấm *"Đặt lịch thi"* → lưu → kiểm tra Tab 4 Hero Card hiển thị đúng *"Cần thi CK ≥ 8.5 để đạt A"* → đổi mục tiêu sang `B+` → cập nhật thành `≥ 7.5`.
  - Luồng xóa môn ở Tab 2 → xác minh lịch thi ở Tab 4 không bị mất và chuyển về trạng thái độc lập không crash.

---

## 5. Edge Cases & Validation Cần Xử Lý

- **Môn học ở Tab 2 bị xóa hoặc đổi tên sau khi đã liên kết:**
  - Nếu môn bị xóa: `ExamTargetResolver` trả `unlinked`, lịch thi vẫn giữ nguyên `subjectName` / `courseCode` / `credits` đã lưu lúc tạo, không lỗi null.
  - Nếu môn đổi điểm quá trình hoặc đổi tỷ lệ trọng số (`50/50 → 30/70`): `ExamTargetInsight` tự tính lại động ngay lập tức mà không cần user mở sửa lịch thi.
- **Đổi thang điểm trường giữa chừng (`HUTECH → HCMUTE có A+`):**
  - Nếu `targetTierLetter` lưu trước đó không còn tồn tại trong thang mới (vd lưu `A+` rồi đổi sang thang không có `A+`), `ExamTargetResolver` tự động fallback sang bậc cao nhất khả thi trên thang mới thay vì trả lỗi.
- **Chưa chọn thang điểm (`activeScale == null`):**
  - Không tính nhầm theo HUTECH; hiển thị lời mời chọn thang điểm gọn đẹp đúng quy tắc bất biến.
- **Nhiều lịch thi cùng liên kết 1 môn (vd Thi Giữa kỳ & Thi Cuối kỳ):**
  - Cho phép liên kết nhiều lịch thi tới cùng 1 `linkedCourseId`; trên `TermCourseCard` ở Tab 2 hiển thị lịch thi **sắp tới gần nhất** của môn đó.

---

## 6. Verification Gate (`T08`)

```powershell
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

- [x] `flutter analyze`: 0 errors, 0 warnings.
- [x] `flutter test`: 100% pass (93/93 tests, bao gồm `exam_target_resolver_test.dart`, migration v1 → v2 test, `calendar_export_service_test.dart`, widget test hồi quy).
- [x] `flutter build apk --debug` thành công & xác minh merged `AndroidManifest.xml` không có `READ_CALENDAR` / `WRITE_CALENDAR`.
- [x] Test thủ công trên Samsung `SM A566B` (`R5GYB384RRM`) ở cả Light & Dark Mode:
  - Tạo lịch thi từ môn Tab 2 → Hero Card hiển thị đúng điểm CK cần đạt → bấm đổi mục tiêu `A ↔ B+` hoạt động tức thì.
  - Tick checklist ôn thi → khởi động lại app vẫn giữ nguyên trạng thái.
  - Bấm **Thêm vào Lịch** → mở thẳng ứng dụng Lịch của máy với đầy đủ tiêu đề, giờ, phòng và ghi chú điểm mục tiêu.
  - Kiểm tra merged manifest không có `READ_CALENDAR` / `WRITE_CALENDAR`.
- [x] Commit: `feat(T08): link exam schedules with semester courses, target final scores and 1-tap calendar export`.
