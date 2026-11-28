# T09 — Home Screen Widget Đếm Ngược Lịch Thi & Điểm Mục Tiêu (`home_widget`)

> **Epic:** `T09` (Phase 2 – Chặng 1 • `v1.1.0`) | **Trạng thái:** `[x] Hoàn thành (Đã kiểm chứng bản Release v1.1.0+3 trên máy thật; sẵn sàng upload Closed Testing)`  
> **Prerequisites:** Hoàn thành [T08](./T08_exam_course_link_and_calendar_export.md) (để Widget đọc được điểm thi CK mục tiêu từ `ExamTargetResolver`).  
> **Tài liệu tham chiếu:** [Product Spec §4 (Nhóm 4), §6.2](../flexgpa_product_spec.md) • [Phase 2 Overview](./phase2_overview.md) • [T08](./T08_exam_course_link_and_calendar_export.md)

---

## 1. Mục Tiêu & Phạm Vi Nền Tảng

Đưa **"Chiến trường Điểm số"** của FlexGPA ra ngay **màn hình chính điện thoại (Home Screen)** để sinh viên nhìn thấy môn thi sắp tới và điểm cần đạt mỗi lần mở khóa máy — tạo tần suất tiếp xúc hằng ngày mà không làm phiền bằng thông báo dày đặc:

1. **Hiển thị thông tin đắt giá nhất ngay ngoài màn hình chính:**
   - Môn thi gần nhất (`subjectName`) + số lịch còn lại (`+N môn khác`).
   - Đồng hồ đếm ngược rõ nét (**Ngày / Giờ**, tự đổi màu cảnh báo khi `≤ 3 ngày`).
   - Thời gian & Phòng thi (`dd/MM • HH:mm • Phòng E1.08`).
   - **Dải điểm mục tiêu từ `T08`** (*"🎯 Cần thi CK ≥ 8.5 để đạt A"* — điểm khác biệt lớn nhất so với widget lịch mặc định!).
2. **Đồng bộ tự động & Chạm mở thẳng Tab 4:**
   - Tự cập nhật ngay khi user thêm/sửa/xóa/hoàn thành lịch thi, sửa điểm quá trình ở Tab 2, đổi thang điểm hoặc đổi giao diện Sáng/Tối.
   - Chạm vào widget mở thẳng Tab 4 (`/exams`) trong cả hai trường hợp app đang đóng hoàn toàn (cold start) lẫn đang chạy nền (warm resume).
3. **Phạm vi nền tảng ở `v1.1.0`:**
   - Triển khai đầy đủ **Android AppWidget** (Kotlin `AppWidgetProvider` + XML `RemoteViews` hỗ trợ **Light Mode & Dark Mode** và 2 cỡ hiển thị `4×2` / `2×2`), sẵn sàng build `.aab` phát hành bản **`v1.1.0+3`** lên Google Play Closed Testing từ môi trường Windows.
   - *(Ghi chú iOS: WidgetKit yêu cầu Extension target bằng Swift trên Xcode/macOS — tách thành hạng mục mở rộng độc lập khi build bản iOS; tầng Flutter `HomeWidgetSyncService` được thiết kế trừu tượng sẵn sàng cắm thêm `iOSName` mà không đổi logic Dart).*

---

## 2. Kiến Trúc Đồng Bộ & Nguyên Tắc An Toàn Google Play

### 2.1. Dòng Chảy Dữ Liệu (`Flutter → home_widget SharedPreferences → Android AppWidgetProvider`)

```mermaid
flowchart LR
    DB["Drift SQLite\n(ExamSchedules + CurrentTermCourses)"] --> BUILDER["HomeWidgetSnapshotBuilder\n(Pure Dart • Unit Tested)"]
    PREFS["AppSettingsRepository\n(Active Scale + ThemeMode)"] --> BUILDER
    BUILDER -->|"HomeWidgetSnapshot"| SYNC["HomeWidgetSyncService\n(home_widget saveWidgetData + updateWidget)"]
    SYNC -->|"SharedPreferences\n(HomeWidgetPreferences)"| PROVIDER["Android ExamCountdownWidgetProvider\n(Kotlin AppWidgetProvider)"]
    PROVIDER -->|"Tính lại remainingDays/Hours\ntừ exam_epoch_ms"| UI["RemoteViews\n(4×2 Medium / 2×2 Compact\nLight & Dark)"]
    UI -->|"PendingIntent\nflexgpa://exams"| ROUTER["Flutter GoRouter\n→ Tab 4 (/exams)"]
```

### 2.2. Hợp Đồng Dữ Liệu Key-Value (`HomeWidgetKeys`)

Tất cả khóa được chuẩn hóa trong 1 file hằng số Dart và khớp chính xác 100% ở file Kotlin `ExamCountdownWidgetProvider.kt`:

| Key | Kiểu | Ví dụ giá trị | Ghi chú |
| :--- | :---: | :--- | :--- |
| `widget_state` | `String` | `'upcoming'` \| `'all_done'` \| `'empty'` | Xác định layout hiển thị |
| `exam_id` | `String` | `'uuid-...'` | ID lịch thi gần nhất |
| `subject_name` | `String` | `'Cấu trúc dữ liệu & Giải thuật'` | Tên môn thi |
| `exam_epoch_ms` | `int` | `1796520600000` | Epoch milliseconds UTC để **Kotlin tự tính lại số ngày/giờ còn lại** mỗi lần hệ thống refresh, tránh số bị đứng yên khi user không mở app |
| `exam_date_label` | `String` | `'05/12 • 07:30'` | Ngày giờ thi định dạng sẵn |
| `room_label` | `String` | `'Khu E - E1.08.04'` | Phòng thi / Địa điểm |
| `target_hint_short` | `String` | `'🎯 Cần thi CK ≥ 8.5 để đạt A'` | Rỗng nếu không liên kết / chưa có điểm QT |
| `target_hint_compact` | `String` | `'CK ≥ 8.5 (A)'` | Bản siêu gọn cho widget cỡ `2×2` |
| `upcoming_extra_count` | `int` | `2` | Số lịch thi sắp tới khác (`+2 môn khác`) |
| `theme_mode` | `String` | `'light'` \| `'dark'` \| `'system'` | Đồng bộ màu nền widget với giao diện app |

### 2.3. Chiến Lược Cập Nhật Đếm Ngược Không Tốn Pin & Chuẩn Google Play
- **KHÔNG khai báo `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`**, **KHÔNG dùng Foreground Service**.
- Widget được làm mới theo 3 cơ chế chuẩn của Android:
  1. **Tức thì từ Flutter:** Bất cứ khi nào thay đổi `ExamSchedules`, `CurrentTermCourses`, `activeScaleId`, `themeMode`, hoặc khi app quay lại foreground (`AppLifecycleState.resumed`), `HomeWidgetSyncService` ghi lại snapshot và gọi `HomeWidget.updateWidget(...)`.
  2. **Định kỳ nhẹ của hệ thống Android:** `android:updatePeriodMillis="1800000"` (30 phút — mức chuẩn tối thiểu được Android hỗ trợ) kết hợp nhận các broadcast hệ thống (`ACTION_DATE_CHANGED`, `ACTION_TIME_CHANGED`, `ACTION_TIMEZONE_CHANGED`, `ACTION_BOOT_COMPLETED`).
  3. **Tự tính lại thời gian còn lại trong Kotlin:** Tại `onUpdate()`, Kotlin lấy `diffMs = exam_epoch_ms - System.currentTimeMillis()`:
     - `diffMs >= 24h`: hiển thị `X NGÀY` + `Y GIỜ` (ví dụ `04 NGÀY • 12 GIỜ`).
     - `0 < diffMs < 24h`: hiển thị `Y GIỜ` + `Z PHÚT` (nổi bật màu Amber/Rose báo gấp).
     - `diffMs <= 0`: **không bao giờ hiện số âm** — tự đổi sang trạng thái *"⏰ Đã tới giờ thi! Chạm để mở FlexGPA"*.

---

## 3. Cấu Trúc File Tạo Mới / Cập Nhật

```text
pubspec.yaml                                      # [Update] Thêm home_widget + bump version 1.1.0+3
lib/
├── features/
│   └── home_widget/
│       ├── domain/
│       │   ├── home_widget_snapshot.dart         # [New] Immutable snapshot + HomeWidgetKeys
│       │   └── home_widget_snapshot_builder.dart # [New] Pure Dart builder chọn môn gần nhất + format target_hint
│       ├── data/
│       │   └── home_widget_sync_service.dart     # [New] Wrapper package:home_widget (save, update, requestPin, click stream)
│       └── presentation/
│           ├── home_widget_sync_observer.dart    # [New] Riverpod listener tự đồng bộ widget & bắt deep-link click
│           └── pin_widget_banner_card.dart       # [New] Card gọn trong Tab 4: "📌 Ghim Widget ra màn hình chính"
├── app.dart                                      # [Update] Gắn HomeWidgetSyncObserver bọc MaterialApp.router
└── features/exam_schedule/presentation/
    └── exam_schedule_screen.dart                 # [Update] Đặt PinWidgetBannerCard gọn dưới ExamCountdownHeroCard
android/
└── app/
    ├── proguard-rules.pro                        # [Update] Keep rules cho ExamCountdownWidgetProvider & home_widget
    └── src/main/
        ├── AndroidManifest.xml                   # [Update] Khai báo <receiver> AppWidgetProvider + intent-filter URI flexgpa://exams
        ├── kotlin/com/flexgpa/flexgpa/
        │   └── ExamCountdownWidgetProvider.kt    # [New] Kotlin AppWidgetProvider hỗ trợ 4×2 & 2×2 + Light/Dark
        └── res/
            ├── drawable/
            │   ├── widget_bg_light.xml           # [New] Nền thẻ Light (#FFFFFF, viền #E2E8F0, bo 20dp)
            │   ├── widget_bg_dark.xml            # [New] Nền thẻ Dark (#131B2E, viền #26324D, bo 20dp)
            │   ├── widget_pill_indigo_light.xml  # [New] Pill mục tiêu Light
            │   ├── widget_pill_indigo_dark.xml   # [New] Pill mục tiêu Dark
            │   └── widget_pill_urgent.xml        # [New] Pill cảnh báo gấp (≤ 3 ngày)
            ├── layout/
            │   ├── widget_exam_countdown.xml     # [New] Layout chuẩn 4×2
            │   └── widget_exam_countdown_compact.xml # [New] Layout gọn 2×2
            └── xml/
                └── exam_countdown_widget_info.xml # [New] AppWidgetProviderInfo (minWidth, minHeight, resizeMode, updatePeriodMillis)
test/
└── features/
    └── home_widget/
        └── home_widget_snapshot_builder_test.dart # [New] Unit test snapshot builder cho mọi trạng thái & edge cases
```

---

## 4. Danh Sách Sub-task Chi Tiết (`T09.1 → T09.6`)

### `[x]` T09.1 — Khai Báo `home_widget` & Xây Dựng Pure Dart `HomeWidgetSnapshotBuilder`
- Thêm `home_widget` vào `pubspec.yaml` và chạy `flutter pub get`.
- Tạo `HomeWidgetSnapshot` + `HomeWidgetKeys` và Pure Dart `HomeWidgetSnapshotBuilder.build(...)`:
  - Lọc các `ExamSchedule` chưa hoàn thành và `examDateTime > now`, chọn môn gần nhất; đếm `upcomingExtraCount = upcoming.length - 1`.
  - Gọi `ExamTargetResolver.resolve(...)` (từ `T08`) cho môn gần nhất để tạo `targetHintShort` (vd `"🎯 Cần thi CK ≥ 8.5 để đạt A"`) và `targetHintCompact` (`"CK ≥ 8.5 (A)"`).
  - Xử lý rõ 3 trạng thái: `upcoming`, `all_done` (có lịch thi nhưng tất cả đã hoàn thành/đã qua), `empty` (chưa tạo lịch thi nào).
- Viết `test/features/home_widget/home_widget_snapshot_builder_test.dart` phủ đủ 3 trạng thái, trường hợp `activeScale == null`, trường hợp môn chưa liên kết, và trường hợp có nhiều lịch thi cùng ngày.
- **Acceptance Criteria:** 100% unit tests pass, không import `package:flutter/...` trong `home_widget_snapshot_builder.dart`.

### `[x]` T09.2 — `HomeWidgetSyncService` & `HomeWidgetSyncObserver` (Tự Động Đồng Bộ & Deep Link)
- Xây dựng `HomeWidgetSyncService` bọc `HomeWidget`:
  - `syncSnapshot(HomeWidgetSnapshot snapshot)`: lưu toàn bộ key-value rồi gọi `HomeWidget.updateWidget(androidName: 'ExamCountdownWidgetProvider', qualifiedAndroidName: 'com.flexgpa.flexgpa.ExamCountdownWidgetProvider')`.
  - `isPinSupported()` & `requestPinWidget()`: hỗ trợ nút ghim nhanh Widget ra màn hình chính trên Android 8+ (API 26+).
  - `getInitialLaunchUri()` & `widgetClickedStream`: bắt sự kiện click từ Widget.
  - Mọi lời gọi platform channel đều bọc `try/catch` an toàn (không bao giờ làm crash widget test hoặc nền tảng chưa hỗ trợ).
- Xây dựng `HomeWidgetSyncObserver` (Riverpod `ConsumerStatefulWidget` kèm `WidgetsBindingObserver`):
  - Tự động đồng bộ mỗi khi `examSchedulesStreamProvider`, `termCoursesStreamProvider`, `activeGradingScaleProvider`, hoặc `themeModeProvider` thay đổi (có debounce nhẹ `250ms` tránh spam ghi đĩa khi người dùng đang gõ điểm liên tục ở Tab 2!).
  - Đồng bộ lại khi `AppLifecycleState.resumed`.
  - Khi nhận URI `flexgpa://exams` (từ cold start hoặc warm resume) → điều hướng ngay tới `AppConstants.routeExams` (Tab 4).
- **Acceptance Criteria:** Sửa giờ thi hoặc sửa điểm quá trình ở Tab 2 → `HomeWidgetSyncService.syncSnapshot` được gọi tự động đúng 1 lần sau debounce; bấm widget mở thẳng Tab 4.

### `[x]` T09.3 — Native Android AppWidget (`ExamCountdownWidgetProvider.kt` + XML Layouts Light/Dark)
- Tạo bộ drawable bo góc (`widget_bg_light.xml`, `widget_bg_dark.xml`, các pill màu Indigo / Amber) khớp bảng màu **Design System** (`#FFFFFF` / `#F8FAFC` / `#6366F1` cho Light và `#131B2E` / `#0B1326` / `#8B5CF6` cho Dark).
- Thiết kế 2 layout XML sạch, tương phản cao, chống cắt chữ (`ellipsize="end"`, `maxLines`):
  - **`widget_exam_countdown.xml` (`4×2` Medium):**
    - Hàng trên: Badge `FLEXGPA • MÔN THI GẦN NHẤT` (bên trái) + badge `+N môn` (bên phải nếu có).
    - Hàng giữa: Khối đếm ngược lớn bên trái (`04 NGÀY` / `12 GIỜ` — đổi màu nhấn Amber khi `≤ 3 ngày`) + Tên môn (tối đa 2 dòng) & Ngày giờ / Phòng thi bên phải.
    - Hàng đáy: Dải pill mục tiêu nổi bật (`🎯 Cần thi CK ≥ 8.5 để đạt A`, tự ẩn nếu rỗng để giữ bố cục cân đối).
  - **`widget_exam_countdown_compact.xml` (`2×2` Compact):**
    - Số ngày đếm ngược lớn (`04 NGÀY`), tên môn 1–2 dòng, phòng thi và pill siêu gọn (`CK ≥ 8.5`).
- Cài đặt `ExamCountdownWidgetProvider : HomeWidgetProvider()`:
  - Tự chọn Light hay Dark dựa trên `theme_mode` (`'light'`, `'dark'`, hoặc kiểm tra `Configuration.UI_MODE_NIGHT_MASK` khi `'system'`).
  - Tự chọn layout `compact` hay `medium` dựa vào `AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH` (`< 220dp → compact`, `>= 220dp → medium`), hỗ trợ cả `onAppWidgetOptionsChanged` khi user kéo co giãn widget trên launcher!
  - Tính lại `remaining` live từ `exam_epoch_ms` trên Android; xử lý gọn 3 trạng thái `upcoming`, `all_done`, `empty`.
  - Gắn `PendingIntent` mở `MainActivity` với URI `flexgpa://exams` (`FLAG_UPDATE_CURRENT | FLAG_IMMUTABLE`).
- Khai báo `res/xml/exam_countdown_widget_info.xml` (`minWidth="110dp"`, `minHeight="110dp"`, `targetCellWidth="4"`, `targetCellHeight="2"`, `resizeMode="horizontal|vertical"`, `updatePeriodMillis="1800000"`).
- **Acceptance Criteria:** Widget xuất hiện trong danh sách Widget của Android với tên tiếng Việt rõ ràng (*"FlexGPA — Đếm ngược Lịch thi"*), kéo ra màn hình chính hiển thị sắc nét ở cả cỡ `4×2` và `2×2`, chuyển theme Sáng/Tối trong app làm đổi theme Widget ngay lập tức.

### `[x]` T09.4 — AndroidManifest, Deep Link & Nút "Ghim Widget" Trong Tab 4
- Cập nhật `android/app/src/main/AndroidManifest.xml`:
  - Khai báo `<receiver android:name="com.flexgpa.flexgpa.ExamCountdownWidgetProvider" android:exported="true" android:label="FlexGPA — Đếm ngược Lịch thi">` với `APPWIDGET_UPDATE`, `ACTION_DATE_CHANGED`, `ACTION_TIMEZONE_CHANGED` và `<meta-data android:name="android.appwidget.provider" .../>`.
  - Bổ sung `<intent-filter>` cho `MainActivity` nhận `flexgpa://exams` (hoặc dùng `HomeWidgetLaunchIntent` của `home_widget`).
  - **Không thêm bất kỳ quyền mới nào** vào `AndroidManifest.xml`.
- Tạo `PinWidgetBannerCard` đặt gọn trong `ExamScheduleScreen` (Tab 4):
  - Tiêu đề: *"📌 Ghim đồng hồ đếm ngược ra màn hình chính"* + mô tả ngắn *"Xem ngày thi & điểm cần đạt ngay ngoài màn hình chính không cần mở app"*.
  - Nếu `isPinSupported() == true`: nút **"Ghim ngay"** gọi `requestPinWidget()`.
  - Nếu launcher không hỗ trợ pin trực tiếp: mở Dialog hướng dẫn 2 bước đơn giản (*Nhấn giữ màn hình chính → Chọn Widget → FlexGPA*).
- **Acceptance Criteria:** Trên Samsung `SM A566B` (One UI), bấm **"Ghim ngay"** bật hộp thoại hệ thống thêm Widget ra màn hình chính thành công; bấm vào Widget khi app đang tắt mở thẳng Tab 4.

### `[x]` T09.5 — Cấu Hình ProGuard / R8 Cho Bản Release & Kiểm Thử Upgrade `v1.0.0 → v1.1.0`
- Cập nhật `android/app/proguard-rules.pro`:
  - Thêm keep rules cho `com.flexgpa.flexgpa.ExamCountdownWidgetProvider` và `es.antonborri.home_widget.**` để R8 minify không xóa hoặc đổi tên class Widget Provider.
- Nâng phiên bản trong `pubspec.yaml`: `version: 1.1.0+3` (tăng `versionCode` từ `2 → 3`).
- Chạy build Release thực tế:
  ```powershell
  flutter clean
  flutter pub get
  flutter build appbundle --release
  flutter build apk --release
  ```
- **Smoke test nâng cấp tại chỗ trên Samsung `SM A566B` (`R5GYB384RRM`):**
  - Cài đè `app-release.apk` (`v1.1.0+3`) lên bản `v1.0.0+2` đã có dữ liệu thật → xác nhận giữ nguyên 100% Profile, môn học, môn cải thiện, lịch thi cũ.
  - Thêm/ghim Widget trên bản Release → kiểm tra không crash R8, chạm Widget mở đúng Tab 4, sửa điểm QT ở Tab 2 → ra màn hình chính thấy điểm CK mục tiêu trên Widget đổi ngay!

### `[x]` T09.6 — Chuẩn Bị Release Notes `v1.1.0` Cho Google Play Closed Testing
- Soạn Release Notes tiếng Việt ngắn gọn nêu rõ 2 nâng cấp trực tiếp từ góp ý tester (*Liên kết điểm mục tiêu vào Lịch thi + Xuất 1 chạm Lịch điện thoại*, *Home Screen Widget đếm ngược*).
- Cập nhật trạng thái hoàn thành `T08`, `T09` trong [phase2_overview.md](./phase2_overview.md) và hướng dẫn tester cập nhật bản `v1.1.0` trên Play Store Closed Testing.

---

## 5. Edge Cases & Validation Cần Xử Lý

- **Widget đặt trên màn hình chính khi user chưa thêm lịch thi nào (`empty`) hoặc đã thi xong hết (`all_done`):** Hiển thị thẻ thân thiện (*"Chưa có lịch thi sắp tới — Chạm để thêm"* hoặc *"🎉 Bạn đã hoàn thành hết lịch thi!"*), chạm vào mở thẳng Tab 4.
- **Tên môn học rất dài (vd 50+ ký tự tiếng Việt có dấu):** Áp dụng `maxLines="2"` + `ellipsize="end"` để không đẩy văng dải điểm mục tiêu ở đáy widget.
- **Người dùng mở app lần đầu chưa chọn thang điểm (`activeScale == null`), nhưng đã thêm lịch thi liên kết môn:** Widget hiển thị đếm ngược + phòng thi bình thường, ẩn dải điểm mục tiêu (không fallback ngầm HUTECH).
- **Khởi động lại điện thoại (Device Reboot):** Android tự gọi `onUpdate` sau boot; Kotlin đọc từ SharedPreferences (`HomeWidgetPreferences`) và tính lại đúng số ngày/giờ mà user không cần mở lại app.
- **Nhiều instance Widget đặt cùng lúc trên các trang Home Screen khác nhau:** `onUpdate` duyệt qua toàn bộ `appWidgetIds` để cập nhật đồng bộ tất cả instance (kể cả khi 1 cái để cỡ `4×2` và 1 cái để cỡ `2×2`).

---

## 6. Verification Gate (`T09` & Release Chặng 1 `v1.1.0+3`)

```powershell
flutter analyze
flutter test
flutter build appbundle --release
flutter build apk --release
```

- [x] `flutter analyze`: 0 errors, 0 warnings.
- [x] `flutter test`: 100% pass (98/98 unit tests + widget tests).
- [x] `flutter build appbundle --release` & `flutter build apk --release` (`v1.1.0+3`) thành công; kiểm tra merged release `AndroidManifest.xml`: **không có** `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `READ_CALENDAR`, `WRITE_CALENDAR`, `READ_MEDIA_IMAGES`, `INTERNET`.
- [x] Test thực tế bản `app-release.apk` (`v1.1.0+3`) trên Samsung `SM A566B` (`R5GYB384RRM`):
  - Cài đặt & khởi chạy sạch với 0 crash / 0 lỗi R8.
  - Ghim Widget thành công từ nút trong Tab 4; kéo thử 2 cỡ `4×2` & `2×2`; đổi Light ↔ Dark Mode thấy Widget đổi màu đúng.
  - Sửa điểm QT ở Tab 2 → ra màn hình chính thấy dòng điểm CK mục tiêu trên Widget cập nhật tức thì.
  - Chạm vào Widget → mở thẳng Tab 4 (`/exams`).
- [ ] Upload `build/app/outputs/bundle/release/app-release.aab` (`v1.1.0+3`) lên Google Play Closed Testing.
- [x] Commit & Tag: `feat(T09): add Android home screen countdown widget with target final score and v1.1.0 release` + `git tag v1.1.0-closed-testing`.
